-- =====================================================================

-- PROYECTO: Red de carga y estaciones de vehículos eléctricos en España

-- Autor: Johan Francisco

-- =====================================================================

DROP DATABASE IF EXISTS recarga_ev;
CREATE DATABASE recarga_ev
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE recarga_ev;

-- ---------------------------------------------------------------------
-- 1. COMUNIDADES_AUTONOMAS
-- ---------------------------------------------------------------------

CREATE TABLE comunidades_autonomas (
  id_comunidad  TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Clave primaria autogenerada',
  codigo        CHAR(2)      NOT NULL COMMENT 'Código ISO 3166-2:ES (CT, MD, AN...)',
  nombre        VARCHAR(60)  NOT NULL COMMENT 'Nombre oficial de la comunidad o ciudad autónoma',
  PRIMARY KEY (id_comunidad),
  CONSTRAINT uq_comunidad_codigo UNIQUE (codigo),
  CONSTRAINT uq_comunidad_nombre UNIQUE (nombre)
) ENGINE=InnoDB COMMENT='Comunidades y ciudades autónomas';

-- ---------------------------------------------------------------------
-- 2. PROVINCIAS
-- ---------------------------------------------------------------------

CREATE TABLE provincias (
  id_provincia     TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Clave primaria autogenerada',
  codigo_ine       CHAR(2)       NOT NULL COMMENT 'Código INE de la provincia (01-52)',
  nombre           VARCHAR(60)   NOT NULL COMMENT 'Nombre de la provincia',
  id_comunidad     TINYINT UNSIGNED NOT NULL COMMENT 'FK a comunidades_autonomas',
  poblacion_ine    INT UNSIGNED  NOT NULL COMMENT 'Población empadronada (INE)',
  anio_poblacion   YEAR          NOT NULL COMMENT 'Año de referencia de la población',
  parque_ev        INT UNSIGNED  NULL     COMMENT 'Parque de vehículos eléctricos (pendiente de fuente)',
  anio_parque_ev   YEAR          NULL     COMMENT 'Año de referencia del parque EV',
  PRIMARY KEY (id_provincia),
  CONSTRAINT uq_provincia_codigo UNIQUE (codigo_ine),
  CONSTRAINT uq_provincia_nombre UNIQUE (nombre),
  CONSTRAINT ck_provincia_poblacion CHECK (poblacion_ine > 0),
  CONSTRAINT ck_provincia_parque CHECK (
      (parque_ev IS NULL AND anio_parque_ev IS NULL)
   OR (parque_ev IS NOT NULL AND anio_parque_ev IS NOT NULL)),
  CONSTRAINT fk_provincia_comunidad FOREIGN KEY (id_comunidad)
      REFERENCES comunidades_autonomas (id_comunidad)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB COMMENT='Provincias con población INE y parque EV';

-- ---------------------------------------------------------------------
-- 3. OPERADORES (CPO = Charge Point Operator)
-- ---------------------------------------------------------------------

CREATE TABLE operadores (
  id_operador       INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Clave primaria autogenerada',
  nombre_empresa    VARCHAR(120) NOT NULL COMMENT 'Nombre canónico del operador (depurado)',
  cif               CHAR(9)      NULL     COMMENT 'CIF/NIF de la empresa, si la fuente lo informa',
  telefono_soporte  VARCHAR(20)  NULL     COMMENT 'Teléfono de soporte, si se conoce',
  PRIMARY KEY (id_operador),
  CONSTRAINT uq_operador_nombre UNIQUE (nombre_empresa),
  CONSTRAINT uq_operador_cif UNIQUE (cif),
  CONSTRAINT ck_operador_cif CHECK (cif IS NULL OR cif REGEXP '^[A-Z0-9]{9}$')
) ENGINE=InnoDB COMMENT='Empresas que gestionan estaciones de carga';

-- ---------------------------------------------------------------------
-- 4. ESTACIONES
-- ---------------------------------------------------------------------
CREATE TABLE estaciones (
  id_estacion        INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Clave primaria autogenerada',
  codigo_estacion    VARCHAR(20)  NOT NULL COMMENT 'Código único RIPREE (COD.INSTALACION)',
  nombre             VARCHAR(150) NOT NULL COMMENT 'Nombre de la estación',
  direccion          VARCHAR(255) NULL     COMMENT 'Dirección postal',
  latitud            DECIMAL(10,7) NOT NULL COMMENT 'Latitud WGS84. DECIMAL(10,7)',
  longitud           DECIMAL(10,7) NOT NULL COMMENT 'Longitud WGS84. DECIMAL(10,7)',
  fecha_inauguracion DATE         NULL     COMMENT 'Fecha de puesta en servicio. RIPREE NO la publica: queda NULL',
  fecha_ultima_modificacion DATETIME NULL COMMENT 'Fecha de ultima modificacion en RIPREE. Es el unico dato temporal real de la estacion. NO usar como inauguracion',
  id_provincia       TINYINT UNSIGNED NOT NULL COMMENT 'FK a provincias',
  id_operador        INT UNSIGNED NOT NULL COMMENT 'FK a operadores',
  PRIMARY KEY (id_estacion),
  CONSTRAINT uq_estacion_codigo UNIQUE (codigo_estacion),
  CONSTRAINT ck_estacion_lat CHECK (latitud BETWEEN 27 AND 44),
  CONSTRAINT ck_estacion_lon CHECK (longitud BETWEEN -19 AND 5),
  CONSTRAINT fk_estacion_provincia FOREIGN KEY (id_provincia)
      REFERENCES provincias (id_provincia)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_estacion_operador FOREIGN KEY (id_operador)
      REFERENCES operadores (id_operador)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  INDEX idx_estacion_provincia (id_provincia),
  INDEX idx_estacion_operador (id_operador)
) ENGINE=InnoDB COMMENT='Ubicaciones físicas de recarga';

-- ---------------------------------------------------------------------
-- 5. PUNTOS_CARGA
-- ---------------------------------------------------------------------

CREATE TABLE puntos_carga (
  id_punto       INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Clave primaria autogenerada',
  codigo_punto   VARCHAR(30)  NOT NULL COMMENT 'Codigo unico en la BD. Si el codigo RIPREE venia duplicado, lleva sufijo -1, -2... (ver 04). NO es el codigo original',
  codigo_punto_original VARCHAR(30) NOT NULL COMMENT 'Codigo RIPREE tal cual, sin sufijo. Trazabilidad: permite volver a la fuente',
  tipo_conector_original VARCHAR(50) NOT NULL COMMENT 'Tipo RIPREE tal cual (ej. DOMESTIC_F, TeslaConnectorEurope). tipo_conector es el ENUM reducido; este campo evita perder informacion',
  id_estacion    INT UNSIGNED NOT NULL COMMENT 'FK a estaciones',
  tipo_conector  ENUM('Type2','CCS','CHAdeMO','Otro') NOT NULL COMMENT 'Tipo de conector',
  potencia_kw    DECIMAL(8,2) NOT NULL COMMENT 'Potencia maxima en kW. DECIMAL(8,2)',
  estado         ENUM('Disponible','Ocupado','Mantenimiento','NoOperativo','Desconocido')
                 NOT NULL DEFAULT 'Desconocido' COMMENT 'Último estado conocido',
  PRIMARY KEY (id_punto),
  CONSTRAINT uq_punto_codigo UNIQUE (codigo_punto),
  CONSTRAINT ck_punto_potencia CHECK (potencia_kw > 0 AND potencia_kw <= 1000), -- DESVIACION 1a PRESENTACION: alli se propuso <=400 kW. La fuente real tiene 25 puntos >400 kW (maximo 1000 kW).
  CONSTRAINT fk_punto_estacion FOREIGN KEY (id_estacion)
      REFERENCES estaciones (id_estacion)
      ON UPDATE CASCADE ON DELETE CASCADE,
  INDEX idx_punto_estacion (id_estacion),
  INDEX idx_punto_estado (estado)
) ENGINE=InnoDB COMMENT='Conectores de cada estación';

-- ---------------------------------------------------------------------
-- 6. SESIONES_CARGA
-- ---------------------------------------------------------------------

CREATE TABLE sesiones_carga (
  id_sesion      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Clave primaria autogenerada',
  id_punto       INT UNSIGNED NOT NULL COMMENT 'FK a puntos_carga',
  fecha_inicio   DATETIME     NOT NULL COMMENT 'Inicio de la sesión',
  fecha_fin      DATETIME     NOT NULL COMMENT 'Fin de la sesión',
  kwh            DECIMAL(7,2) NOT NULL COMMENT 'Energía consumida en kWh',
  coste_total    DECIMAL(8,2) NOT NULL COMMENT 'Coste total en euros',
  PRIMARY KEY (id_sesion),
  CONSTRAINT ck_sesion_fechas CHECK (fecha_fin > fecha_inicio),
  CONSTRAINT ck_sesion_kwh CHECK (kwh > 0),
  CONSTRAINT ck_sesion_coste CHECK (coste_total >= 0),
  CONSTRAINT fk_sesion_punto FOREIGN KEY (id_punto)
      REFERENCES puntos_carga (id_punto)
      ON UPDATE CASCADE ON DELETE CASCADE,
  INDEX idx_sesion_punto_fecha (id_punto, fecha_inicio)
) ENGINE=InnoDB COMMENT='Sesiones de carga (datos simulados: no hay fuente abierta)';

-- ---------------------------------------------------------------------
-- 7. HISTORICO_ESTADO_PUNTO
-- ---------------------------------------------------------------------

CREATE TABLE historico_estado_punto (
  id_historico   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Clave primaria autogenerada',
  id_punto       INT UNSIGNED NOT NULL COMMENT 'FK a puntos_carga',
  fecha_check    DATETIME     NOT NULL COMMENT 'Fecha y hora de la revisión',
  estado         ENUM('Disponible','Ocupado','Mantenimiento','NoOperativo','Desconocido')
                 NOT NULL COMMENT 'Estado observado',
  fuente         ENUM('RIPREE','DGT-NAP','Datos.gob.es','OpenChargeMap','Simulado')
                 NOT NULL COMMENT 'Origen del dato',
  PRIMARY KEY (id_historico),
  CONSTRAINT uq_historico_punto_fecha UNIQUE (id_punto, fecha_check),
  CONSTRAINT fk_historico_punto FOREIGN KEY (id_punto)
      REFERENCES puntos_carga (id_punto)
      ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB COMMENT='Registro temporal del estado de cada punto';

SHOW TABLES;

SELECT * FROM comunidades_autonomas;
SELECT * FROM estaciones;
SELECT * FROM historico_estado_punto;
SELECT * FROM operadores;
SELECT * FROM provincias;
SELECT * FROM puntos_carga;
SELECT * FROM sesiones_carga;