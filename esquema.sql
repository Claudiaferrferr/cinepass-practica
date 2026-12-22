-- =====================================================
-- CinePass · Actividad 8 · Creación de tablas
-- Ejecutar en Supabase: SQL Editor → New query → Run
-- Orden: primero las tablas "padre", luego las que
-- tienen claves foráneas hacia ellas.
-- =====================================================

-- Si quieres empezar de cero, descomenta estas líneas:
-- drop table if exists reserva, sesion, cliente, sala, pelicula, genero cascade;

-- -----------------------------------------------------
-- GENERO
-- -----------------------------------------------------
create table genero (
  id      int generated always as identity primary key,
  nombre  text not null unique
);

-- -----------------------------------------------------
-- PELICULA  (1 género : N películas)
-- -----------------------------------------------------
create table pelicula (
  id            int generated always as identity primary key,
  nombre        text not null,
  duracion_min  int  not null check (duracion_min > 0),
  id_genero     int  references genero(id)
);

-- -----------------------------------------------------
-- SALA
-- -----------------------------------------------------
create table sala (
  id         int generated always as identity primary key,
  nombre     text not null unique,
  capacidad  int  not null check (capacidad > 0)
);

-- -----------------------------------------------------
-- SESION  (1 película : N sesiones, 1 sala : N sesiones)
-- El tope "entradas_disponibles <= capacidad de la sala"
-- no se puede poner en un CHECK (no puede mirar otra
-- tabla), así que lo controla Dart (regla R06).
-- -----------------------------------------------------
create table sesion (
  id                    int generated always as identity primary key,
  id_pelicula           int not null references pelicula(id),
  id_sala               int not null references sala(id),
  fecha_hora            timestamp not null,
  precio                numeric(8,2) not null check (precio > 0),
  entradas_disponibles  int not null check (entradas_disponibles >= 0)
);

-- -----------------------------------------------------
-- CLIENTE
-- auth_id enlaza con el usuario de Supabase Auth
-- (tabla auth.users). Es opcional para poder insertar
-- datos de prueba sin crear usuarios reales.
-- -----------------------------------------------------
create table cliente (
  id          int generated always as identity primary key,
  auth_id     uuid unique references auth.users(id) on delete set null,
  nombre      text not null,
  email       text not null unique,
  telefono    text,
  fecha_alta  date not null default current_date,
  rol         text not null default 'cliente'
              check (rol in ('cliente', 'administrador'))
);

-- -----------------------------------------------------
-- RESERVA  (resuelve la relación N:M cliente - sesión)
-- -----------------------------------------------------
create table reserva (
  id             int generated always as identity primary key,
  id_sesion      int not null references sesion(id),
  id_cliente     int not null references cliente(id),
  num_entradas   int not null check (num_entradas > 0),
  precio_total   numeric(8,2) not null check (precio_total >= 0),
  fecha_reserva  timestamp not null default now(),
  estado         text not null default 'activa'
                 check (estado in ('activa', 'cancelada'))
);

-- =====================================================
-- ÍNDICES (y por qué)
-- PostgreSQL crea solo los índices de las PK y de los
-- UNIQUE. Las claves foráneas NO se indexan solas, y
-- son las columnas por las que más unimos y filtramos.
-- =====================================================

-- RF9: filtrar películas por género
create index idx_pelicula_genero on pelicula(id_genero);

-- RF8: buscar películas por título (sin distinguir mayúsculas)
create index idx_pelicula_nombre on pelicula(lower(nombre));

-- RF7: ver las sesiones de una película
create index idx_sesion_pelicula on sesion(id_pelicula);

-- R02: comprobar solapamientos de horario dentro de una sala
create index idx_sesion_sala_fecha on sesion(id_sala, fecha_hora);

-- RF9 y RF10: filtrar y ordenar la cartelera por fecha/hora
create index idx_sesion_fecha on sesion(fecha_hora);

-- RF16: reservas de una sesión (y estadísticas)
create index idx_reserva_sesion on reserva(id_sesion);

-- RF15 y R07: reservas de un cliente
create index idx_reserva_cliente on reserva(id_cliente);
