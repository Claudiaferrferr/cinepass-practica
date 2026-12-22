-- =====================================================
-- CinePass · Actividad 9 · Datos de prueba
-- Ejecutar DESPUÉS de schema.sql y con las tablas vacías:
-- los id se generan solos (1, 2, 3...) y las claves
-- foráneas de abajo dependen de ese orden.
-- =====================================================

-- 5 géneros
insert into genero (nombre) values
  ('Drama'),            -- 1
  ('Ciencia ficción'),  -- 2
  ('Animación'),        -- 3
  ('Comedia'),          -- 4
  ('Terror');           -- 5

-- 6 películas
insert into pelicula (nombre, duracion_min, id_genero) values
  ('El Padrino',   175, 1),  -- 1
  ('Interstellar', 169, 2),  -- 2
  ('Coco',         105, 3),  -- 3
  ('Origen',       148, 2),  -- 4
  ('Superbad',     113, 4),  -- 5
  ('Scream',       112, 5);  -- 6

-- 5 salas
insert into sala (nombre, capacidad) values
  ('Sala 1',     120),  -- 1
  ('Sala 2',      80),  -- 2
  ('Sala 3',      60),  -- 3
  ('Sala VIP',    30),  -- 4
  ('Sala IMAX',  150);  -- 5

-- 6 clientes (el primero es administrador)
insert into cliente (nombre, email, telefono, fecha_alta, rol) values
  ('Laura Admin',   'laura@cinepass.com',  '600111222', '2026-01-10', 'administrador'),  -- 1
  ('Marcos Pérez',  'marcos@correo.com',   '611222333', '2026-03-05', 'cliente'),        -- 2
  ('Sofía Núñez',   'sofia@correo.com',    '622333444', '2026-04-18', 'cliente'),        -- 3
  ('Daniel Ortiz',  'daniel@correo.com',   '633444555', '2026-06-02', 'cliente'),        -- 4
  ('Lucía Romero',  'lucia@correo.com',    '644555666', '2026-09-21', 'cliente'),        -- 5
  ('Pablo Gil',     'pablo@correo.com',    null,        '2026-11-03', 'cliente');        -- 6

-- 9 sesiones (4 pasadas y 5 futuras, para estadísticas por mes)
-- entradas_disponibles = capacidad de la sala - entradas de reservas activas
insert into sesion (id_pelicula, id_sala, fecha_hora, precio, entradas_disponibles) values
  (2, 5, '2026-11-14 20:00', 11.50, 144),  -- 1  Interstellar, IMAX (150 - 6)
  (3, 2, '2026-11-21 17:00',  7.50,  77),  -- 2  Coco, Sala 2     (80 - 3)
  (1, 1, '2026-12-05 21:00',  8.50, 117),  -- 3  El Padrino, S1   (120 - 3)
  (5, 3, '2026-12-12 22:00',  7.00,  55),  -- 4  Superbad, S3     (60 - 5)
  (4, 5, '2026-12-27 19:30', 11.50, 145),  -- 5  Origen, IMAX     (150 - 5)
  (3, 2, '2026-12-28 16:30',  7.50,  76),  -- 6  Coco, Sala 2     (80 - 4)
  (6, 3, '2026-12-30 23:00',  8.00,  60),  -- 7  Scream, Sala 3   (60 - 0)
  (1, 4, '2027-01-03 20:30', 14.00,  28),  -- 8  El Padrino, VIP  (30 - 2)
  (2, 1, '2027-01-04 18:00',  8.50, 120);  -- 9  Interstellar, S1 (120 - 0)

-- 12 reservas (2 canceladas)
-- precio_total = num_entradas × precio de la sesión (regla R10)
insert into reserva (id_sesion, id_cliente, num_entradas, precio_total, fecha_reserva, estado) values
  (1, 2, 2, 23.00, '2026-11-10 12:00', 'activa'),     -- 1
  (1, 3, 4, 46.00, '2026-11-11 18:30', 'activa'),     -- 2
  (2, 4, 3, 22.50, '2026-11-15 10:15', 'activa'),     -- 3
  (2, 5, 2, 15.00, '2026-11-18 09:00', 'cancelada'),  -- 4
  (3, 2, 2, 17.00, '2026-11-30 20:00', 'activa'),     -- 5
  (3, 6, 1,  8.50, '2026-12-01 11:40', 'activa'),     -- 6
  (4, 3, 5, 35.00, '2026-12-08 19:20', 'activa'),     -- 7
  (5, 4, 2, 23.00, '2026-12-15 17:45', 'activa'),     -- 8
  (5, 5, 3, 34.50, '2026-12-16 13:10', 'activa'),     -- 9
  (6, 6, 4, 30.00, '2026-12-18 16:00', 'activa'),     -- 10
  (8, 2, 2, 28.00, '2026-12-20 21:00', 'activa'),     -- 11
  (7, 3, 1,  8.00, '2026-12-21 10:30', 'cancelada');  -- 12
