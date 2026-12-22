-- =====================================================
-- CinePass · Actividad 10 · Seguridad (RLS)
-- Idea general:
--   · La cartelera (géneros, películas, salas, sesiones)
--     la puede leer cualquiera, pero solo la modifica
--     un administrador.
--   · Un cliente solo ve y toca SUS datos y SUS reservas.
--   · El administrador lo ve y gestiona todo.
-- =====================================================

-- -----------------------------------------------------
-- 1. Funciones auxiliares
-- -----------------------------------------------------
create or replace function public.mi_cliente_id()
returns int
language sql stable security definer set search_path = public
as $$
  select id from public.cliente where auth_id = auth.uid()
$$;

create or replace function public.mi_rol()
returns text
language sql stable security definer set search_path = public
as $$
  select rol from public.cliente where auth_id = auth.uid()
$$;

create or replace function public.es_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select coalesce(public.mi_rol() = 'administrador', false)
$$;

-- -----------------------------------------------------
-- 2. Activar RLS en todas las tablas
-- Con RLS activado y sin políticas, nadie puede nada.
-- Cada política abre un permiso concreto.
-- -----------------------------------------------------
alter table genero   enable row level security;
alter table pelicula enable row level security;
alter table sala     enable row level security;
alter table sesion   enable row level security;
alter table cliente  enable row level security;
alter table reserva  enable row level security;

-- -----------------------------------------------------
-- 3. Cartelera: lectura pública, escritura solo admin
-- (RF7, RF8, RF9, RF10 y regla R12)
-- -----------------------------------------------------
create policy "genero: lectura pública"   on genero   for select to anon, authenticated using (true);
create policy "pelicula: lectura pública" on pelicula for select to anon, authenticated using (true);
create policy "sala: lectura pública"     on sala     for select to anon, authenticated using (true);
create policy "sesion: lectura pública"   on sesion   for select to anon, authenticated using (true);

create policy "genero: admin gestiona"   on genero   for all to authenticated using (public.es_admin()) with check (public.es_admin());
create policy "pelicula: admin gestiona" on pelicula for all to authenticated using (public.es_admin()) with check (public.es_admin());
create policy "sala: admin gestiona"     on sala     for all to authenticated using (public.es_admin()) with check (public.es_admin());
create policy "sesion: admin gestiona"   on sesion   for all to authenticated using (public.es_admin()) with check (public.es_admin());

-- -----------------------------------------------------
-- 4. Cliente (RF1, RF2, RF3, R12, R14)
-- -----------------------------------------------------
-- Cada usuario ve solo su fila; el admin ve todas
create policy "cliente: ver el propio perfil"
  on cliente for select to authenticated
  using (auth_id = auth.uid() or public.es_admin());

-- Al registrarse, solo puede crear SU fila y siempre como "cliente"
create policy "cliente: registrarse"
  on cliente for insert to authenticated
  with check (auth_id = auth.uid() and rol = 'cliente');

-- Puede editar sus datos, pero NO cambiarse el rol
create policy "cliente: editar el propio perfil"
  on cliente for update to authenticated
  using (auth_id = auth.uid())
  with check (auth_id = auth.uid() and rol = public.mi_rol());

-- El admin puede gestionar a cualquier cliente
create policy "cliente: admin gestiona"
  on cliente for all to authenticated
  using (public.es_admin()) with check (public.es_admin());

-- -----------------------------------------------------
-- 5. Reserva (RF13, RF14, RF15, RF16, R07)
-- -----------------------------------------------------
create policy "reserva: ver las propias o admin"
  on reserva for select to authenticated
  using (id_cliente = public.mi_cliente_id() or public.es_admin());

create policy "reserva: crear las propias"
  on reserva for insert to authenticated
  with check (id_cliente = public.mi_cliente_id());

create policy "reserva: modificar las propias (cancelar)"
  on reserva for update to authenticated
  using (id_cliente = public.mi_cliente_id())
  with check (id_cliente = public.mi_cliente_id());

create policy "reserva: admin elimina"
  on reserva for delete to authenticated
  using (public.es_admin());

-- =====================================================
-- 6. OPCIONAL: funciones de reserva
-- Problema: al reservar hay que restar entradas en "sesion" (R05), pero un cliente NO puede modificar
-- sesiones (solo el admin). Solución: estas funciones se ejecutan con permisos elevados y hacen las
-- comprobaciones R01, R04, R05, R09 y R10 de forma
-- atómica, sin que el cliente toque la tabla sesion.
-- =====================================================
create or replace function public.crear_reserva(p_sesion int, p_entradas int)
returns int
language plpgsql security definer set search_path = public
as $$
declare
  v_cliente int := public.mi_cliente_id();
  v_sesion  public.sesion%rowtype;
  v_id      int;
begin
  if v_cliente is null then
    raise exception 'Debes iniciar sesión como cliente';
  end if;

  select * into v_sesion from public.sesion where id = p_sesion for update;
  if not found then
    raise exception 'La sesión no existe';
  end if;
  if v_sesion.fecha_hora <= now() then
    raise exception 'La sesión ya ha empezado';                      -- R04
  end if;
  if p_entradas < 1 or p_entradas > v_sesion.entradas_disponibles then
    raise exception 'No hay entradas suficientes';                   -- R01, R13
  end if;

  update public.sesion
     set entradas_disponibles = entradas_disponibles - p_entradas    -- R05
   where id = p_sesion;

  insert into public.reserva (id_sesion, id_cliente, num_entradas, precio_total)
  values (p_sesion, v_cliente, p_entradas, p_entradas * v_sesion.precio)  -- R10
  returning id into v_id;

  return v_id;
end;
$$;

create or replace function public.cancelar_reserva(p_reserva int)
returns void
language plpgsql security definer set search_path = public
as $$
declare
  v_res public.reserva%rowtype;
begin
  select * into v_res
    from public.reserva
   where id = p_reserva
     and id_cliente = public.mi_cliente_id()                         -- R07
     and estado = 'activa'                                           -- R09
   for update;
  if not found then
    raise exception 'Reserva no encontrada o ya cancelada';
  end if;

  update public.reserva set estado = 'cancelada' where id = p_reserva;
  update public.sesion
     set entradas_disponibles = entradas_disponibles + v_res.num_entradas  -- R05
   where id = v_res.id_sesion;
end;
$$;

-- Solo usuarios con sesión iniciada pueden ejecutarlas
revoke execute on function public.crear_reserva(int, int)  from public, anon;
revoke execute on function public.cancelar_reserva(int)    from public, anon;
grant  execute on function public.crear_reserva(int, int)  to authenticated;
grant  execute on function public.cancelar_reserva(int)    to authenticated;
