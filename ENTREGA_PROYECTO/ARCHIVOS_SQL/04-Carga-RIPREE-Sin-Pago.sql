-- CARGA RIPREE - SOLO SIN PAGO DECLARADO - PARA LA ESTRUCTURA REAL DE EV.sql
--
-- MAPEOS que hace este script:
--  1. provincias: 'Alicante/Alacant'->'Alicante', 'Araba/Alava'->'Alava',
--     'Castellon/Castello'->'Castellon', 'Valencia/Valencia'->'Valencia'

--  2. operadores: razon_social -> nombre_empresa ; CIF que no cumple ^[A-Z0-9]{9}$ -> NULL

--  3. tipo_conector: IEC_62196_T2->Type2, IEC_62196_T2_COMBO->CCS, CHADEMO->CHAdeMO, resto->Otro

--  4. codigo_punto duplicado (7.216 veces, max 84 por codigo): solo a los duplicados
--     se les anade '-1', '-2'... para cumplir el UNIQUE (ROW_NUMBER() empieza en 1, el primer duplicado es -1). Los unicos quedan tal cual. El codigo original sin sufijo se guarda en codigo_punto_original.

--  5. estado -> 'Desconocido' (estatus en CSV viene 43.109 vacio, no es fiable)

--  6. fecha_inauguracion -> NULL (en CSV solo hay fecha_ultima_modificacion, que NO es inauguracion)

--  7. GRATIS = metodos_pago NO contiene 'PAGO'. No prueba que sea gratis, solo que no declaran metodo de pago.
--
-- Requisito: los 3 CSV en C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/

USE recarga_ev;

-- ---------- STAGING ----------
DROP TABLE IF EXISTS stg_operadores;
CREATE TABLE stg_operadores (
  codigo_operador VARCHAR(20), cif VARCHAR(20), razon_social VARCHAR(200),
  tipo_empresa VARCHAR(50), domicilio VARCHAR(250), pais VARCHAR(50),
  comunidad_autonoma VARCHAR(100), provincia VARCHAR(100), municipio VARCHAR(100),
  codigo_postal VARCHAR(10), web VARCHAR(200)
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/Operadores-Limpio.csv'
INTO TABLE stg_operadores CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 LINES;

DROP TABLE IF EXISTS stg_estaciones;
CREATE TABLE stg_estaciones (
  codigo_instalacion VARCHAR(30), nombre_instalacion VARCHAR(250), direccion VARCHAR(250),
  codigo_postal VARCHAR(10), municipio VARCHAR(100), provincia VARCHAR(100),
  comunidad_autonoma VARCHAR(100), latitud DECIMAL(10,7), longitud DECIMAL(10,7),
  localizacion VARCHAR(100), tipo_horario_apertura VARCHAR(50), horario_apertura TEXT,
  tipos_servicios TEXT, codigo_operador VARCHAR(20),
  nombre_operador_instalaciones VARCHAR(200), fecha_ultima_modificacion DATETIME
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/Estaciones-Limpio.csv'
INTO TABLE stg_estaciones CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 LINES;

DROP TABLE IF EXISTS stg_puntos;
CREATE TABLE stg_puntos (
  codigo_punto TEXT, id_punto_recarga TEXT, id_conector TEXT,
  codigo_instalacion TEXT, tipo_conector TEXT, tipo_carga TEXT,
  formato TEXT, potencia_kw DECIMAL(8,2), 
  voltaje_v DECIMAL(8,2),
  intensidad_a DECIMAL(8,2), accesibilidad TEXT, estatus TEXT,
  metodos_pago TEXT
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.4/Uploads/Puntos-Carga-Limpio.csv'
INTO TABLE stg_puntos CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(codigo_punto, id_punto_recarga, id_conector, codigo_instalacion, tipo_conector, tipo_carga, formato, @potencia_kw, @voltaje_v, @intensidad_a, accesibilidad, estatus, metodos_pago)
SET potencia_kw = NULLIF(@potencia_kw, ''),
    voltaje_v = NULLIF(@voltaje_v, ''),
    intensidad_a = NULLIF(@intensidad_a, '');

SELECT 'stg_operadores' AS tabla, COUNT(*) AS filas FROM stg_operadores
UNION ALL SELECT 'stg_estaciones', COUNT(*) FROM stg_estaciones
UNION ALL SELECT 'stg_puntos', COUNT(*) FROM stg_puntos;


-- ---------- VACIAR ANTES DE INSERTAR ----------
SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM puntos_carga;
DELETE FROM estaciones;
DELETE FROM operadores;
ALTER TABLE puntos_carga AUTO_INCREMENT = 1;
ALTER TABLE estaciones AUTO_INCREMENT = 1;
ALTER TABLE operadores AUTO_INCREMENT = 1;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------- OPERADORES: solo los que tienen >=1 punto sin PAGO ----------
INSERT INTO operadores (nombre_empresa, cif, telefono_soporte)
SELECT DISTINCT
  so.razon_social,
  CASE WHEN so.cif REGEXP '^[A-Z0-9]{9}$' THEN so.cif ELSE NULL END,
  NULL
FROM stg_operadores so
JOIN stg_estaciones se ON se.codigo_operador = so.codigo_operador
JOIN stg_puntos sp ON sp.codigo_instalacion = se.codigo_instalacion
WHERE sp.metodos_pago NOT LIKE '%PAGO%';
SELECT 'operadores (sin pago)' AS tabla, COUNT(*) AS filas FROM operadores;


-- ---------- ESTACIONES: solo las que tienen >=1 punto sin PAGO ----------
INSERT INTO estaciones
  (codigo_estacion, nombre, direccion, latitud, longitud, fecha_inauguracion, fecha_ultima_modificacion, id_provincia, id_operador)
SELECT DISTINCT
  e.codigo_instalacion,
  e.nombre_instalacion,
  e.direccion,
  e.latitud,
  e.longitud,
  NULL, -- fecha_inauguracion: RIPREE no la publica.
  e.fecha_ultima_modificacion,
  p.id_provincia,
  o.id_operador
FROM stg_estaciones e
JOIN stg_operadores so ON so.codigo_operador = e.codigo_operador
JOIN operadores o ON o.nombre_empresa = so.razon_social
JOIN provincias p ON p.nombre = CASE e.provincia
  WHEN 'Alicante/Alacant' THEN 'Alicante'
  WHEN 'Araba/Álava' THEN 'Álava'
  WHEN 'Castellón/Castelló' THEN 'Castellón'
  WHEN 'Valencia/València' THEN 'Valencia'
  ELSE e.provincia END
JOIN stg_puntos sp ON sp.codigo_instalacion = e.codigo_instalacion
WHERE sp.metodos_pago NOT LIKE '%PAGO%';
SELECT 'estaciones (sin pago)' AS tabla, COUNT(*) AS filas FROM estaciones;


-- Estaciones que NO se han insertado por provincia sin coincidencia
SELECT e.provincia, COUNT(*) AS sin_insertar
FROM stg_estaciones e
LEFT JOIN provincias p ON p.nombre = CASE e.provincia
  WHEN 'Alicante/Alacant' THEN 'Alicante'
  WHEN 'Araba/Álava' THEN 'Álava'
  WHEN 'Castellón/Castelló' THEN 'Castellón'
  WHEN 'Valencia/València' THEN 'Valencia'
  ELSE e.provincia END
WHERE p.id_provincia IS NULL
GROUP BY e.provincia;

-- ---------- PUNTOS: solo sin PAGO ----------
-- codigo_punto duplicado: se anade sufijo solo a los duplicados
INSERT INTO puntos_carga (codigo_punto, codigo_punto_original, id_estacion, tipo_conector, tipo_conector_original, potencia_kw, estado)
SELECT
  CASE WHEN COUNT(*) OVER (PARTITION BY s.codigo_punto) > 1
       THEN CONCAT(s.codigo_punto, '-', ROW_NUMBER() OVER (PARTITION BY s.codigo_punto ORDER BY s.id_conector))
       ELSE s.codigo_punto END,
  s.codigo_punto,
  e.id_estacion,
  CASE s.tipo_conector
    WHEN 'IEC_62196_T2' THEN 'Type2'
    WHEN 'IEC_62196_T2_COMBO' THEN 'CCS'
    WHEN 'CHADEMO' THEN 'CHAdeMO'
    ELSE 'Otro' END,
  s.tipo_conector,
  s.potencia_kw,
  'Desconocido'
FROM stg_puntos s
JOIN estaciones e ON e.codigo_estacion = s.codigo_instalacion
WHERE s.metodos_pago NOT LIKE '%PAGO%';
SELECT 'puntos_carga (sin pago)' AS tabla, COUNT(*) AS filas FROM puntos_carga;


-- Borramos el staging para que no quede en la base de DB de entrega.

DROP TABLE IF EXISTS stg_operadores, stg_estaciones, stg_puntos;

-- ---------- VERIFICACION FINAL ----------
SELECT 'operadores' AS tabla, COUNT(*) AS filas FROM operadores
UNION ALL SELECT 'estaciones', COUNT(*) FROM estaciones
UNION ALL SELECT 'puntos_carga', COUNT(*) FROM puntos_carga;

