-- ============================================================
--  ARCHIVO 2/2: INSERCION DE DATOS
--  Base de datos: polizas_de_seguros
--  Ejecutar SIEMPRE después de 01_polizas_creacion_objetos.sql
-- ============================================================

USE polizas_de_seguros;

-- ============================================================
--  DIMENSIONES (tablas sin dependencias)
-- ============================================================

INSERT INTO Empresa (id_empresa, cuit, razon_social)
VALUES
    (1, 20363046607, 'VEOLIA SA'),
    (2, 20456789012, 'TRANSPORTE DEL SUR S.A.'),
    (3, 20567890123, 'LOGISTICA PATAGONICA SRL');

INSERT INTO Aseguradora (id_aseguradora, cuit, nombre)
VALUES
    (1, 20363046601, 'NACIONAL SEGUROS S.A.'),
    (2, 20363046602, 'PROVINCIAL SEGUROS S.A.'),
    (3, 20363046603, 'LA TERCERA S.A.'),
    (4, 20363046604, 'CAUTELAR S.A.');

INSERT INTO Tipo_de_seguro (id_tipo_seg, descripcion)
VALUES
    (1, 'AUTOMOTOR'),
    (2, 'MOTOVEHICULO'),
    (3, 'SEGURO TECNICO'),
    (4, 'RESPONSABILIDAD CIVIL'),
    (5, 'INCENDIO');

INSERT INTO Tipo_Siniestro (id_tipo_siniestro, descripcion)
VALUES
    (1, 'CHOQUE'),
    (2, 'ROBO'),
    (3, 'INCENDIO'),
    (4, 'GRANIZO'),
    (5, 'RESPONSABILIDAD CIVIL');

INSERT INTO Ciudad (id_ciudad, nombre, provincia)
VALUES
    (1, 'Buenos Aires', 'Buenos Aires'),
    (2, 'Córdoba',      'Córdoba'),
    (3, 'Rosario',      'Santa Fe'),
    (4, 'Mendoza',      'Mendoza'),
    (5, 'La Plata',     'Buenos Aires');

INSERT INTO Conductor (id_conductor, nombre, apellido, dni, licencia)
VALUES
    (1, 'Carlos',   'Rodríguez', 28456789, 'LIC-001-ARG'),
    (2, 'Martín',   'López',     32145678, 'LIC-002-ARG'),
    (3, 'Fernanda', 'García',    35987654, 'LIC-003-ARG'),
    (4, 'Diego',    'Martínez',  29876543, 'LIC-004-ARG');

-- ============================================================
--  VEHÍCULOS Y CONTENEDORES
-- ============================================================

INSERT INTO Vehiculo (id_vehiculo, patente, tipo, descripcion, id_ciudad, id_conductor)
VALUES
    (1, 'AB123CD', 'CAMION',       'Mercedes Benz Actros 2651', 1, 1),
    (2, 'EF456GH', 'FURGON',       'Ford Transit 350',          1, 2),
    (3, 'IJ789KL', 'MOTOVEHICULO', 'Honda CB500F',              2, 3),
    (4, 'MN012OP', 'CAMION',       'Scania R450',               3, 4),
    (5, 'QR345ST', 'FURGON',       'Renault Master',            5, 1);

INSERT INTO Contenedor (id_contenedor, codigo, tipo, id_ciudad)
VALUES
    (1, 'CONT-001', '20 pies', 1),
    (2, 'CONT-002', '40 pies', 3),
    (3, 'CONT-003', '20 pies', 5);

-- ============================================================
--  PÓLIZAS
--  El trigger trg_estado_poliza_insert asigna el estado
--  automáticamente; se pasa '' como valor inicial.
-- ============================================================

INSERT INTO Poliza (id_poliza, nro_poliza, f_inicio, f_fin, estado, importe, id_empresa, id_aseguradora, id_tipo_seg, id_vehiculo)
VALUES
    (1, '129876',   '2025-12-30', '2026-12-30', '', 90000,   1, 2, 1, 1),
    (2, '10939942', '2025-12-30', '2026-12-30', '', 100000,  1, 2, 2, 3),
    (3, '172730',   '2025-12-30', '2026-03-07', '', 50000,   1, 2, 3, NULL),
    (4, '611036',   '2025-12-30', '2026-12-30', '', 5000000, 1, 2, 4, NULL),
    (5, '26193',    '2025-12-30', '2026-12-30', '', 8000000, 1, 2, 5, NULL),
    (6, '334512',   '2026-01-01', '2027-01-01', '', 120000,  2, 1, 1, 2),
    (7, '445623',   '2026-02-01', '2027-02-01', '', 75000,   2, 3, 2, 4),
    (8, '556734',   '2026-03-01', '2027-03-01', '', 200000,  3, 4, 4, NULL);

-- ============================================================
--  ENDOSOS
-- ============================================================

INSERT INTO Endoso (id_endoso, descripcion, importe, id_poliza)
VALUES
    (1, 'Incorporación de conductor adicional',  5000,  1),
    (2, 'Ampliación de cobertura por granizo',   8000,  1),
    (3, 'Modificación de suma asegurada',       15000,  4),
    (4, 'Extensión territorial de cobertura',   12000,  5);

-- ============================================================
--  DOCUMENTOS DE PÓLIZA
-- ============================================================

INSERT INTO Documento_Poliza (id_documento, id_poliza, tipo_doc, descripcion, archivo, f_carga)
VALUES
    (1, 1, 'CERTIFICADO', 'Certificado de cobertura automotor', 'cert_129876.pdf',    '2025-12-30'),
    (2, 1, 'ENDOSO',      'Endoso por conductor adicional',     'endoso_001.pdf',     '2026-01-15'),
    (3, 2, 'CERTIFICADO', 'Certificado de cobertura moto',      'cert_10939942.pdf',  '2025-12-30'),
    (4, 4, 'FACTURA',     'Factura prima anual RC',             'factura_611036.pdf', '2026-01-05'),
    (5, 5, 'CERTIFICADO', 'Certificado cobertura incendio',     'cert_26193.pdf',     '2025-12-30'),
    (6, 6, 'CERTIFICADO', 'Certificado póliza camión',          'cert_334512.pdf',    '2026-01-01');

-- ============================================================
--  CUOTAS
-- ============================================================

INSERT INTO Cuotas (id_cuota, importe, f_venc, id_poliza)
VALUES
    -- POLIZA 1
    (1,  10000, '2026-01-10', 1),
    (2,  10000, '2026-02-10', 1),
    (3,  10000, '2026-03-10', 1),
    (4,  10000, '2026-04-10', 1),
    (5,  10000, '2026-05-10', 1),
    (6,  10000, '2026-06-10', 1),
    (7,  10000, '2026-07-10', 1),
    (8,  10000, '2026-08-10', 1),
    (9,  10000, '2026-09-10', 1),
    -- POLIZA 2
    (10, 12000, '2026-01-15', 2),
    (11, 12000, '2026-02-15', 2),
    (12, 12000, '2026-03-15', 2),
    (13, 12000, '2026-04-15', 2),
    (14, 12000, '2026-05-15', 2),
    (15, 12000, '2026-06-15', 2),
    (16, 12000, '2026-07-15', 2),
    (17, 12000, '2026-08-15', 2),
    (18, 12000, '2026-09-15', 2),
    -- POLIZA 3 (vence 2026-03-07 → 2 cuotas)
    (19, 25000, '2026-01-05', 3),
    (20, 25000, '2026-02-05', 3),
    -- POLIZA 4
    (28, 550000, '2026-01-20', 4),
    (29, 550000, '2026-02-20', 4),
    (30, 550000, '2026-03-20', 4),
    (31, 550000, '2026-04-20', 4),
    (32, 550000, '2026-05-20', 4),
    (33, 550000, '2026-06-20', 4),
    (34, 550000, '2026-07-20', 4),
    (35, 550000, '2026-08-20', 4),
    (36, 550000, '2026-09-20', 4),
    -- POLIZA 5
    (37, 900000, '2026-01-25', 5),
    (38, 900000, '2026-02-25', 5),
    (39, 900000, '2026-03-25', 5),
    (40, 900000, '2026-04-25', 5),
    (41, 900000, '2026-05-25', 5),
    (42, 900000, '2026-06-25', 5),
    (43, 900000, '2026-07-25', 5),
    (44, 900000, '2026-08-25', 5),
    (45, 900000, '2026-09-25', 5),
    -- POLIZA 6
    (46, 13500, '2026-02-01', 6),
    (47, 13500, '2026-03-01', 6),
    (48, 13500, '2026-04-01', 6),
    (49, 13500, '2026-05-01', 6),
    -- POLIZA 7
    (50,  8500, '2026-03-01', 7),
    (51,  8500, '2026-04-01', 7),
    (52,  8500, '2026-05-01', 7),
    -- POLIZA 8
    (53, 22500, '2026-04-01', 8),
    (54, 22500, '2026-05-01', 8),
    (55, 22500, '2026-06-01', 8);

-- ============================================================
--  PAGOS
-- ============================================================

INSERT INTO Pagos (id_pagos, importe, f_pago, id_cuota)
VALUES
    (1,  10000,  '2026-01-10', 1),    -- poliza 1  cuota 1  completa
    (2,  5000,   '2026-01-12', 2),    -- poliza 1  cuota 2  parcial
    (3,  12000,  '2026-01-15', 10),   -- poliza 2  cuota 10 completa
    (4,  6000,   '2026-01-05', 19),   -- poliza 3  cuota 19 parcial
    (5,  550000, '2026-01-20', 28),   -- poliza 4  cuota 28 completa
    (6,  300000, '2026-01-22', 29),   -- poliza 4  cuota 29 parcial
    (7,  900000, '2026-01-25', 37),   -- poliza 5  cuota 37 completa
    (8,  450000, '2026-02-25', 38),   -- poliza 5  cuota 38 parcial
    (9,  10000,  '2026-02-10', 3),    -- poliza 1  cuota 3  completa
    (10, 12000,  '2026-02-15', 11),   -- poliza 2  cuota 11 completa
    (11, 13500,  '2026-02-01', 46),   -- poliza 6  cuota 46 completa
    (12, 8500,   '2026-03-01', 50);   -- poliza 7  cuota 50 completa

-- ============================================================
--  SINIESTROS
-- ============================================================

INSERT INTO Siniestro (id_siniestro, fecha, descripcion, monto_estimado, estado, id_poliza, id_vehiculo, id_contenedor, id_tipo_siniestro, id_conductor)
VALUES
    (1, '2026-01-15', 'Choque en ruta 2 km 45',          150000, 'ABIERTO',    1, 1,    NULL, 1, 1),
    (2, '2026-02-01', 'Robo de contenedor en puerto',     500000, 'EN PROCESO', 4, NULL, 1,    2, NULL),
    (3, '2026-03-10', 'Incendio en depósito central',     800000, 'ABIERTO',    5, NULL, NULL, 3, NULL),
    (4, '2026-01-28', 'Granizo sobre flota en playa',      45000, 'CERRADO',    6, 2,    NULL, 4, 2),
    (5, '2026-02-14', 'Choque con daños a terceros',      220000, 'EN PROCESO', 7, 4,    NULL, 1, 4),
    (6, '2026-03-05', 'Robo de moto en vía pública',       80000, 'ABIERTO',    2, 3,    NULL, 2, 3);

-- ============================================================
--  SINIESTRO_DETALLE (tabla de hechos)
--  Registra cada acción/movimiento sobre un siniestro
-- ============================================================

INSERT INTO Siniestro_Detalle (id_detalle, id_siniestro, fecha, accion, descripcion, monto_parcial, responsable)
VALUES
    -- Siniestro 1: choque ruta 2
    (1,  1, '2026-01-16', 'NOTIFICACION', 'Se notificó a la aseguradora',               NULL,    'Área Legal'),
    (2,  1, '2026-01-20', 'PERICIA',      'Perito tasó daños en vehículo',               150000, 'Perito Díaz'),
    (3,  1, '2026-02-01', 'PAGO PARCIAL', 'Pago anticipado por gastos de grúa',           15000, 'Aseguradora'),

    -- Siniestro 2: robo contenedor
    (4,  2, '2026-02-02', 'NOTIFICACION', 'Denuncia policial presentada',                NULL,    'Área Logística'),
    (5,  2, '2026-02-10', 'PERICIA',      'Tasación del contenedor robado',              500000, 'Perito Gómez'),
    (6,  2, '2026-03-01', 'PAGO PARCIAL', 'Adelanto del 30% del monto estimado',        150000, 'Aseguradora'),

    -- Siniestro 3: incendio
    (7,  3, '2026-03-10', 'NOTIFICACION', 'Bomberos certificaron el siniestro',           NULL,    'Área Seguridad'),
    (8,  3, '2026-03-15', 'PERICIA',      'Perito especialista en incendios',            800000, 'Perito Torres'),

    -- Siniestro 4: granizo (cerrado)
    (9,  4, '2026-01-29', 'NOTIFICACION', 'Siniestro reportado por el asegurado',        NULL,    'Área Comercial'),
    (10, 4, '2026-02-03', 'PERICIA',      'Tasación de daños por granizo',               45000, 'Perito Ruiz'),
    (11, 4, '2026-02-10', 'RESOLUCION',   'Pago total aprobado y acreditado',            45000, 'Aseguradora'),

    -- Siniestro 5: choque con terceros
    (12, 5, '2026-02-15', 'NOTIFICACION', 'Tercero afectado presentó reclamo',           NULL,    'Área Legal'),
    (13, 5, '2026-02-20', 'PERICIA',      'Perito evaluó daños a tercero',              220000, 'Perito Fernández'),

    -- Siniestro 6: robo de moto
    (14, 6, '2026-03-06', 'NOTIFICACION', 'Denuncia radicada en comisaría 5ta',          NULL,    'Área Logística'),
    (15, 6, '2026-03-12', 'PERICIA',      'Tasación del vehículo robado',                80000, 'Perito Álvarez');
