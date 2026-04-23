-- ============================================================
--  ARCHIVO 1/2: CREACION DE OBJETOS
--  Base de datos: polizas_de_seguros
--  Versión: 4.0
--  Tablas:          15
--  Vistas:           6
--  Funciones:        4
--  Stored Procedures:3
--  Triggers:         4
-- ============================================================

CREATE DATABASE IF NOT EXISTS polizas_de_seguros;
USE polizas_de_seguros;

-- ============================================================
--  TABLAS
--  Orden: primero tablas sin dependencias, luego las que
--  referencian a otras (para que las FK se resuelvan).
-- ============================================================

-- [DIMENSIÓN] Empresa asegurada
CREATE TABLE Empresa (
    id_empresa   INT          NOT NULL,
    cuit         BIGINT       NOT NULL,
    razon_social VARCHAR(200) NOT NULL,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_empresa PRIMARY KEY (id_empresa)
);

-- [DIMENSIÓN] Compañía aseguradora
CREATE TABLE Aseguradora (
    id_aseguradora INT          NOT NULL,
    cuit           BIGINT       NOT NULL,
    nombre         VARCHAR(200) NOT NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_Aseguradora PRIMARY KEY (id_aseguradora)
);

-- [DIMENSIÓN] Clasificación de seguros
CREATE TABLE Tipo_de_seguro (
    id_tipo_seg INT          NOT NULL,
    descripcion VARCHAR(200) NOT NULL,
    CONSTRAINT PK_Tipo_de_seguro PRIMARY KEY (id_tipo_seg)
);

-- [DIMENSIÓN] Clasificación de siniestros
CREATE TABLE Tipo_Siniestro (
    id_tipo_siniestro INT          NOT NULL,
    descripcion       VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Tipo_Siniestro PRIMARY KEY (id_tipo_siniestro)
);

-- [DIMENSIÓN] Localidades
CREATE TABLE Ciudad (
    id_ciudad INT          NOT NULL,
    nombre    VARCHAR(100) NOT NULL,
    provincia VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Ciudad PRIMARY KEY (id_ciudad)
);

-- [DIMENSIÓN] Conductores asociados a vehículos
-- Nuevo: permite registrar quién conducía en cada siniestro
CREATE TABLE Conductor (
    id_conductor INT          NOT NULL,
    nombre       VARCHAR(100) NOT NULL,
    apellido     VARCHAR(100) NOT NULL,
    dni          BIGINT       NOT NULL,
    licencia     VARCHAR(50),
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_Conductor PRIMARY KEY (id_conductor)
);

-- [DIMENSIÓN] Contenedores asegurados
CREATE TABLE Contenedor (
    id_contenedor INT         NOT NULL,
    codigo        VARCHAR(50) NOT NULL,
    tipo          VARCHAR(50),
    id_ciudad     INT,
    CONSTRAINT PK_Contenedor PRIMARY KEY (id_contenedor),
    CONSTRAINT FK_Contenedor_Ciudad
        FOREIGN KEY (id_ciudad) REFERENCES Ciudad(id_ciudad)
);

-- [DIMENSIÓN] Vehículos asegurados
CREATE TABLE Vehiculo (
    id_vehiculo  INT          NOT NULL,
    patente      VARCHAR(20),
    tipo         VARCHAR(50),        -- CAMION, MOTO, FURGON, CONTENEDOR
    descripcion  VARCHAR(200),
    id_ciudad    INT,
    id_conductor INT,
    CONSTRAINT PK_Vehiculo PRIMARY KEY (id_vehiculo),
    CONSTRAINT FK_Vehiculo_Ciudad
        FOREIGN KEY (id_ciudad) REFERENCES Ciudad(id_ciudad),
    CONSTRAINT FK_Vehiculo_Conductor
        FOREIGN KEY (id_conductor) REFERENCES Conductor(id_conductor)
);

-- [TRANSACCIONAL] Pólizas contratadas
CREATE TABLE Poliza (
    id_poliza      INT           NOT NULL,
    nro_poliza     VARCHAR(200)  NOT NULL,
    f_inicio       DATE          NOT NULL,
    f_fin          DATE          NOT NULL,
    estado         VARCHAR(20)   NOT NULL,
    importe        DECIMAL(15,2) NOT NULL,
    id_empresa     INT           NOT NULL,
    id_aseguradora INT           NOT NULL,
    id_tipo_seg    INT           NOT NULL,
    id_vehiculo    INT           NULL,
    created_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_Poliza PRIMARY KEY (id_poliza),
    CONSTRAINT FK_Poliza_Vehiculo
        FOREIGN KEY (id_vehiculo) REFERENCES Vehiculo(id_vehiculo)
);

-- [DIMENSIÓN] Documentos adjuntos a cada póliza
-- Nuevo: permite registrar endosos, certificados, facturas, etc.
CREATE TABLE Documento_Poliza (
    id_documento  INT          NOT NULL,
    id_poliza     INT          NOT NULL,
    tipo_doc      VARCHAR(50)  NOT NULL,   -- ENDOSO, CERTIFICADO, FACTURA, OTRO
    descripcion   VARCHAR(200),
    archivo       VARCHAR(300),            -- ruta o nombre del archivo
    f_carga       DATE         NOT NULL,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_Documento_Poliza PRIMARY KEY (id_documento)
);

-- [TRANSACCIONAL] Endosos (modificaciones a la póliza)
CREATE TABLE Endoso (
    id_endoso   INT           NOT NULL,
    descripcion VARCHAR(200)  NOT NULL,
    importe     DECIMAL(15,2) NOT NULL,
    id_poliza   INT           NOT NULL,
    created_at  TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_endoso PRIMARY KEY (id_endoso)
);

-- [TRANSACCIONAL] Cuotas de cada póliza
CREATE TABLE Cuotas (
    id_cuota  INT           NOT NULL,
    importe   DECIMAL(15,2) NOT NULL,
    f_venc    DATE          NOT NULL,
    id_poliza INT           NOT NULL,
    CONSTRAINT PK_cuota PRIMARY KEY (id_cuota)
);

-- [TRANSACCIONAL] Pagos realizados sobre cuotas
CREATE TABLE Pagos (
    id_pagos INT           NOT NULL,
    importe  DECIMAL(15,2) NOT NULL,
    f_pago   DATE          NOT NULL,
    id_cuota INT           NOT NULL,
    CONSTRAINT PK_Pagos PRIMARY KEY (id_pagos)
);

-- [TRANSACCIONAL] Siniestros declarados
CREATE TABLE Siniestro (
    id_siniestro      INT           NOT NULL,
    fecha             DATE          NOT NULL,
    descripcion       VARCHAR(255),
    monto_estimado    DECIMAL(15,2),
    estado            VARCHAR(50)   NOT NULL DEFAULT 'ABIERTO',  -- ABIERTO, EN PROCESO, CERRADO
    id_poliza         INT           NOT NULL,
    id_vehiculo       INT           NULL,
    id_contenedor     INT           NULL,
    id_tipo_siniestro INT           NULL,
    id_conductor      INT           NULL,
    created_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_Siniestro PRIMARY KEY (id_siniestro),
    CONSTRAINT FK_Siniestro_Poliza
        FOREIGN KEY (id_poliza)         REFERENCES Poliza(id_poliza),
    CONSTRAINT FK_Siniestro_Vehiculo
        FOREIGN KEY (id_vehiculo)       REFERENCES Vehiculo(id_vehiculo),
    CONSTRAINT FK_Siniestro_Contenedor
        FOREIGN KEY (id_contenedor)     REFERENCES Contenedor(id_contenedor),
    CONSTRAINT FK_Siniestro_Tipo
        FOREIGN KEY (id_tipo_siniestro) REFERENCES Tipo_Siniestro(id_tipo_siniestro),
    CONSTRAINT FK_Siniestro_Conductor
        FOREIGN KEY (id_conductor)      REFERENCES Conductor(id_conductor)
);

-- [HECHOS] Movimientos y gestiones de cada siniestro
-- Es la tabla de hechos del modelo: registra cada acción
-- sobre un siniestro (pericias, pagos parciales, resoluciones, etc.)
CREATE TABLE Siniestro_Detalle (
    id_detalle     INT           NOT NULL,
    id_siniestro   INT           NOT NULL,
    fecha          DATE          NOT NULL,
    accion         VARCHAR(100)  NOT NULL,  -- PERICIA, PAGO PARCIAL, RESOLUCION, NOTIFICACION
    descripcion    VARCHAR(255),
    monto_parcial  DECIMAL(15,2) NULL,      -- monto involucrado en esa acción (si aplica)
    responsable    VARCHAR(100),            -- quién realizó la acción
    created_at     TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_Siniestro_Detalle PRIMARY KEY (id_detalle),
    CONSTRAINT FK_SiniestroDetalle_Siniestro
        FOREIGN KEY (id_siniestro) REFERENCES Siniestro(id_siniestro)
);

-- ============================================================
--  CLAVES FORÁNEAS
-- ============================================================

ALTER TABLE Poliza
    ADD CONSTRAINT FK_Poliza_Empresa
    FOREIGN KEY (id_empresa)     REFERENCES Empresa(id_empresa);

ALTER TABLE Poliza
    ADD CONSTRAINT FK_Poliza_Aseguradora
    FOREIGN KEY (id_aseguradora) REFERENCES Aseguradora(id_aseguradora);

ALTER TABLE Poliza
    ADD CONSTRAINT FK_Poliza_Tipo_Seguro
    FOREIGN KEY (id_tipo_seg)    REFERENCES Tipo_de_seguro(id_tipo_seg);

ALTER TABLE Documento_Poliza
    ADD CONSTRAINT FK_Documento_Poliza
    FOREIGN KEY (id_poliza)      REFERENCES Poliza(id_poliza);

ALTER TABLE Endoso
    ADD CONSTRAINT FK_Endoso_Poliza
    FOREIGN KEY (id_poliza)      REFERENCES Poliza(id_poliza);

ALTER TABLE Cuotas
    ADD CONSTRAINT FK_Cuotas_Poliza
    FOREIGN KEY (id_poliza)      REFERENCES Poliza(id_poliza);

ALTER TABLE Pagos
    ADD CONSTRAINT FK_Pagos_Cuotas
    FOREIGN KEY (id_cuota)       REFERENCES Cuotas(id_cuota);

-- ============================================================
--  ÍNDICES
-- ============================================================

-- Poliza
CREATE INDEX idx_poliza_empresa       ON Poliza(id_empresa);
CREATE INDEX idx_poliza_aseguradora   ON Poliza(id_aseguradora);
CREATE INDEX idx_poliza_tipo_seg      ON Poliza(id_tipo_seg);
CREATE INDEX idx_poliza_vehiculo      ON Poliza(id_vehiculo);

-- Cuotas / Pagos / Endoso
CREATE INDEX idx_cuotas_poliza        ON Cuotas(id_poliza);
CREATE INDEX idx_cuotas_f_venc        ON Cuotas(f_venc);
CREATE INDEX idx_pagos_cuota          ON Pagos(id_cuota);
CREATE INDEX idx_endoso_poliza        ON Endoso(id_poliza);

-- Siniestro
CREATE INDEX idx_siniestro_poliza     ON Siniestro(id_poliza);
CREATE INDEX idx_siniestro_vehiculo   ON Siniestro(id_vehiculo);
CREATE INDEX idx_siniestro_contenedor ON Siniestro(id_contenedor);
CREATE INDEX idx_siniestro_tipo       ON Siniestro(id_tipo_siniestro);
CREATE INDEX idx_siniestro_conductor  ON Siniestro(id_conductor);

-- Siniestro_Detalle
CREATE INDEX idx_sindet_siniestro     ON Siniestro_Detalle(id_siniestro);
CREATE INDEX idx_sindet_fecha         ON Siniestro_Detalle(fecha);

-- Contenedor / Vehiculo
CREATE INDEX idx_contenedor_ciudad    ON Contenedor(id_ciudad);
CREATE INDEX idx_vehiculo_ciudad      ON Vehiculo(id_ciudad);
CREATE INDEX idx_vehiculo_conductor   ON Vehiculo(id_conductor);

-- Documento_Poliza
CREATE INDEX idx_doc_poliza           ON Documento_Poliza(id_poliza);

-- ============================================================
--  FUNCIONES
--  Deben crearse ANTES que las vistas que las referencian
-- ============================================================

DELIMITER //

-- Función 1: calcula los días de vigencia entre dos fechas
CREATE FUNCTION fx_dias_poliza(fecha_inicio DATE, fecha_fin DATE)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN DATEDIFF(fecha_fin, fecha_inicio);
END;
//

-- Función 2: retorna el saldo pendiente de una póliza
--            calculado como suma de cuotas menos suma de pagos
CREATE FUNCTION fx_saldo_pendiente(p_id_poliza INT)
RETURNS DECIMAL(15,2)
DETERMINISTIC
BEGIN
    DECLARE saldo DECIMAL(15,2);
    SELECT
        IFNULL(SUM(c.importe), 0) - IFNULL(SUM(pg.importe), 0)
    INTO saldo
    FROM Cuotas c
    LEFT JOIN Pagos pg ON c.id_cuota = pg.id_cuota
    WHERE c.id_poliza = p_id_poliza;
    RETURN saldo;
END;
//

-- Función 3: retorna el estado de vigencia de una póliza
--            en base a su fecha de vencimiento
CREATE FUNCTION fx_vigencia_poliza(fecha_fin DATE)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    DECLARE dias_restantes INT;
    SET dias_restantes = DATEDIFF(fecha_fin, CURDATE());
    RETURN CASE
        WHEN dias_restantes < 0   THEN 'VENCIDA'
        WHEN dias_restantes <= 30 THEN 'POR VENCER'
        ELSE                           'VIGENTE'
    END;
END;
//

-- Función 4: retorna el monto total de siniestros de una póliza
CREATE FUNCTION fx_monto_siniestros(p_id_poliza INT)
RETURNS DECIMAL(15,2)
DETERMINISTIC
BEGIN
    DECLARE monto DECIMAL(15,2);
    SELECT IFNULL(SUM(monto_estimado), 0)
    INTO   monto
    FROM   Siniestro
    WHERE  id_poliza = p_id_poliza;
    RETURN monto;
END;
//

DELIMITER ;

-- ============================================================
--  VISTAS
-- ============================================================

-- Vista 1: pólizas actualmente vigentes
CREATE VIEW vw_polizas_vigentes AS
SELECT
    p.nro_poliza,
    p.f_inicio,
    p.f_fin,
    a.nombre       AS aseguradora,
    ts.descripcion AS tipo_seguro,
    fx_vigencia_poliza(p.f_fin) AS vigencia
FROM Poliza p
INNER JOIN Aseguradora    a  ON p.id_aseguradora = a.id_aseguradora
INNER JOIN Tipo_de_seguro ts ON p.id_tipo_seg    = ts.id_tipo_seg
WHERE p.f_fin >= CURDATE();

-- Vista 2: saldo pendiente por póliza (base: cuotas vs pagos)
CREATE VIEW vw_saldo_polizas AS
SELECT
    p.id_poliza,
    p.nro_poliza,
    IFNULL(SUM(c.importe), 0)                               AS total_cuotas,
    IFNULL(SUM(pg.importe), 0)                              AS total_pagado,
    IFNULL(SUM(c.importe), 0) - IFNULL(SUM(pg.importe), 0) AS saldo_pendiente
FROM Poliza p
LEFT JOIN Cuotas c  ON p.id_poliza = c.id_poliza
LEFT JOIN Pagos  pg ON c.id_cuota  = pg.id_cuota
GROUP BY p.id_poliza, p.nro_poliza;

-- Vista 3: cuotas del mes en curso
CREATE VIEW vw_pago_mensual AS
SELECT
    p.nro_poliza,
    ts.descripcion AS tipo_seguro,
    c.id_cuota,
    c.f_venc,
    c.importe
FROM Cuotas c
INNER JOIN Poliza         p  ON c.id_poliza  = p.id_poliza
INNER JOIN Tipo_de_seguro ts ON p.id_tipo_seg = ts.id_tipo_seg
WHERE MONTH(c.f_venc) = MONTH(CURDATE())
  AND YEAR(c.f_venc)  = YEAR(CURDATE());

-- Vista 4: estado de pago de cada cuota
CREATE VIEW vw_estado_cuotas AS
SELECT
    c.id_cuota,
    c.id_poliza,
    p.nro_poliza,
    c.importe                              AS importe_cuota,
    IFNULL(SUM(pg.importe), 0)             AS total_pagado,
    c.importe - IFNULL(SUM(pg.importe), 0) AS saldo_cuota,
    CASE
        WHEN IFNULL(SUM(pg.importe), 0) = 0         THEN 'IMPAGA'
        WHEN IFNULL(SUM(pg.importe), 0) < c.importe THEN 'PARCIAL'
        ELSE                                              'PAGADA'
    END AS estado,
    c.f_venc
FROM Cuotas c
INNER JOIN Poliza p  ON c.id_poliza = p.id_poliza
LEFT  JOIN Pagos  pg ON c.id_cuota  = pg.id_cuota
GROUP BY c.id_cuota, c.id_poliza, p.nro_poliza, c.importe, c.f_venc;

-- Vista 5: resumen de siniestros por póliza
CREATE VIEW vw_siniestros_por_poliza AS
SELECT
    p.nro_poliza,
    ts.descripcion                          AS tipo_seguro,
    COUNT(s.id_siniestro)                   AS cantidad_siniestros,
    IFNULL(SUM(s.monto_estimado), 0)        AS monto_total,
    SUM(CASE WHEN s.estado = 'ABIERTO'    THEN 1 ELSE 0 END) AS abiertos,
    SUM(CASE WHEN s.estado = 'EN PROCESO' THEN 1 ELSE 0 END) AS en_proceso,
    SUM(CASE WHEN s.estado = 'CERRADO'    THEN 1 ELSE 0 END) AS cerrados
FROM Poliza p
INNER JOIN Tipo_de_seguro ts ON p.id_tipo_seg = ts.id_tipo_seg
LEFT  JOIN Siniestro s       ON p.id_poliza   = s.id_poliza
GROUP BY p.nro_poliza, ts.descripcion;

-- Vista 6: detalle completo de siniestros con todas sus relaciones
CREATE VIEW vw_detalle_siniestros AS
SELECT
    s.id_siniestro,
    s.fecha,
    s.descripcion,
    s.monto_estimado,
    s.estado,
    p.nro_poliza,
    tsi.descripcion  AS tipo_siniestro,
    v.patente        AS vehiculo_patente,
    v.tipo           AS vehiculo_tipo,
    CONCAT(c.nombre, ' ', c.apellido) AS conductor,
    con.codigo       AS contenedor_codigo,
    ci_v.nombre      AS ciudad_vehiculo,
    ci_c.nombre      AS ciudad_contenedor
FROM Siniestro s
INNER JOIN Poliza         p    ON s.id_poliza         = p.id_poliza
LEFT  JOIN Tipo_Siniestro tsi  ON s.id_tipo_siniestro = tsi.id_tipo_siniestro
LEFT  JOIN Vehiculo       v    ON s.id_vehiculo        = v.id_vehiculo
LEFT  JOIN Conductor      c    ON s.id_conductor       = c.id_conductor
LEFT  JOIN Contenedor     con  ON s.id_contenedor      = con.id_contenedor
LEFT  JOIN Ciudad         ci_v ON v.id_ciudad          = ci_v.id_ciudad
LEFT  JOIN Ciudad         ci_c ON con.id_ciudad        = ci_c.id_ciudad;

-- ============================================================
--  STORED PROCEDURES
-- ============================================================

DELIMITER //

-- SP 1: registra una nueva póliza con validaciones previas
CREATE PROCEDURE sp_nueva_poliza(
    IN p_id_poliza      INT,
    IN p_nro_poliza     VARCHAR(200),
    IN p_f_inicio       DATE,
    IN p_f_fin          DATE,
    IN p_importe        DECIMAL(15,2),
    IN p_id_empresa     INT,
    IN p_id_aseguradora INT,
    IN p_id_tipo_seg    INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Empresa WHERE id_empresa = p_id_empresa) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: la empresa indicada no existe.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Aseguradora WHERE id_aseguradora = p_id_aseguradora) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: la aseguradora indicada no existe.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM Tipo_de_seguro WHERE id_tipo_seg = p_id_tipo_seg) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: el tipo de seguro indicado no existe.';
    END IF;

    IF p_f_fin <= p_f_inicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: la fecha de fin debe ser posterior a la fecha de inicio.';
    END IF;

    IF p_importe <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: el importe debe ser mayor a cero.';
    END IF;

    -- El estado lo asigna automáticamente el trigger BEFORE INSERT
    INSERT INTO Poliza (
        id_poliza, nro_poliza, f_inicio, f_fin, estado,
        importe, id_empresa, id_aseguradora, id_tipo_seg
    )
    VALUES (
        p_id_poliza, p_nro_poliza, p_f_inicio, p_f_fin, '',
        p_importe, p_id_empresa, p_id_aseguradora, p_id_tipo_seg
    );
END;
//

-- SP 2: elimina una póliza y todos sus registros dependientes en cascada
CREATE PROCEDURE sp_eliminar_poliza(IN p_id_poliza INT)
BEGIN
    DELETE pg
    FROM Pagos pg
    INNER JOIN Cuotas c ON pg.id_cuota = c.id_cuota
    WHERE c.id_poliza = p_id_poliza;

    DELETE FROM Cuotas           WHERE id_poliza = p_id_poliza;
    DELETE FROM Endoso           WHERE id_poliza = p_id_poliza;
    DELETE FROM Documento_Poliza WHERE id_poliza = p_id_poliza;

    -- Primero eliminar detalles de siniestros, luego los siniestros
    DELETE sd
    FROM Siniestro_Detalle sd
    INNER JOIN Siniestro s ON sd.id_siniestro = s.id_siniestro
    WHERE s.id_poliza = p_id_poliza;

    DELETE FROM Siniestro WHERE id_poliza = p_id_poliza;
    DELETE FROM Poliza    WHERE id_poliza = p_id_poliza;
END;
//

-- SP 3: registra un nuevo siniestro con validaciones previas
CREATE PROCEDURE sp_nuevo_siniestro(
    IN p_id_siniestro      INT,
    IN p_fecha             DATE,
    IN p_descripcion       VARCHAR(255),
    IN p_monto_estimado    DECIMAL(15,2),
    IN p_id_poliza         INT,
    IN p_id_vehiculo       INT,
    IN p_id_contenedor     INT,
    IN p_id_tipo_siniestro INT,
    IN p_id_conductor      INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Poliza WHERE id_poliza = p_id_poliza) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: la póliza indicada no existe.';
    END IF;

    IF p_id_vehiculo IS NOT NULL AND
       NOT EXISTS (SELECT 1 FROM Vehiculo WHERE id_vehiculo = p_id_vehiculo) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: el vehículo indicado no existe.';
    END IF;

    IF p_id_contenedor IS NOT NULL AND
       NOT EXISTS (SELECT 1 FROM Contenedor WHERE id_contenedor = p_id_contenedor) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: el contenedor indicado no existe.';
    END IF;

    INSERT INTO Siniestro (
        id_siniestro, fecha, descripcion, monto_estimado,
        estado, id_poliza, id_vehiculo, id_contenedor,
        id_tipo_siniestro, id_conductor
    )
    VALUES (
        p_id_siniestro, p_fecha, p_descripcion, p_monto_estimado,
        'ABIERTO', p_id_poliza, p_id_vehiculo, p_id_contenedor,
        p_id_tipo_siniestro, p_id_conductor
    );
END;
//

DELIMITER ;

-- ============================================================
--  TRIGGERS
-- ============================================================

DELIMITER //

-- Trigger 1: asigna el estado correcto al insertar una póliza
CREATE TRIGGER trg_estado_poliza_insert
BEFORE INSERT ON Poliza
FOR EACH ROW
BEGIN
    IF NEW.f_fin >= CURDATE() THEN
        SET NEW.estado = 'VIGENTE';
    ELSE
        SET NEW.estado = 'VENCIDA';
    END IF;
END;
//

-- Trigger 2: actualiza el estado al modificar fechas de una póliza
CREATE TRIGGER trg_estado_poliza_update
BEFORE UPDATE ON Poliza
FOR EACH ROW
BEGIN
    IF NEW.f_fin >= CURDATE() THEN
        SET NEW.estado = 'VIGENTE';
    ELSE
        SET NEW.estado = 'VENCIDA';
    END IF;
END;
//

-- Trigger 3: impide que un pago supere el importe de la cuota
CREATE TRIGGER trg_validar_pago
BEFORE INSERT ON Pagos
FOR EACH ROW
BEGIN
    DECLARE total_pagado  DECIMAL(15,2);
    DECLARE importe_cuota DECIMAL(15,2);

    SELECT IFNULL(SUM(importe), 0)
    INTO   total_pagado
    FROM   Pagos
    WHERE  id_cuota = NEW.id_cuota;

    SELECT importe
    INTO   importe_cuota
    FROM   Cuotas
    WHERE  id_cuota = NEW.id_cuota;

    IF (total_pagado + NEW.importe) > importe_cuota THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: el pago supera el importe de la cuota.';
    END IF;
END;
//

-- Trigger 4: impide cerrar un siniestro sin monto estimado cargado
CREATE TRIGGER trg_validar_cierre_siniestro
BEFORE UPDATE ON Siniestro
FOR EACH ROW
BEGIN
    IF NEW.estado = 'CERRADO' AND
       (NEW.monto_estimado IS NULL OR NEW.monto_estimado <= 0) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: no se puede cerrar un siniestro sin monto estimado.';
    END IF;
END;
//

DELIMITER ;
