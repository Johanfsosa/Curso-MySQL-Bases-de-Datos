-- =====================================================================
-- 13 - VISTAS DE DOCUMENTACION + EVENTO QUE EJECUTA PROCEDIMIENTO
-- Proyecto: recarga_ev | Autor: Johan Francisco
-- =====================================================================
-- ESTE ARCHIVO CUBRE 3 REQUISITOS LITERALES DE LA PROFESORA:
-- 1) Las 3 vistas de documentacion: info_tablas, registros_tablas,
--    estructura_bbdd. Son OBLIGATORIAS segun Requisitos Minimos p.1-2.
--    NO sustituyen a v_resumen_provincia / v_resumen_operador /
--    v_detalle_puntos (esas son de negocio, estan en 07). Estas 3 son
--    de documentacion: describen la propia BD.
-- 2) El evento TIENE que ejecutar un procedimiento (requisito literal:
--    "Evento para que ejecute el Procedimiento Anterior").
--    Por eso se crea sp_snapshot_mensual_estado (mantenimiento, con
--    transaccion) y el evento ev_snapshot_mensual_estado solo hace
--    CALL a ese procedimiento. El 11 antiguo hacia el INSERT directo;
--    este 13 lo sustituye: DROP EVENT + CREATE EVENT con CALL.
-- 3) Rol administrador: la profesora pide "un rol administrador y otro
--    usuario". Se crea rol_administrador y se asigna a un usuario
--    usuario_admin (distinto de johan/root, para no trabajar con root).
--    CONTRASENA DE EJEMPLO: cambiarla antes de entregar, igual que en 12.
-- ORDEN: ejecutar DESPUES de 01-12. Es seguro repetirlo: usa
-- DROP VIEW / DROP PROCEDURE / DROP EVENT IF EXISTS.
-- =====================================================================
USE recarga_ev;

-- =====================================================================
-- PARTE 1: VISTAS DE DOCUMENTACION (exactamente como pide la profesora)
-- =====================================================================

-- ---- 1a) info_tablas: una fila por campo de cada tabla ----
DROP VIEW IF EXISTS info_tablas;
CREATE VIEW info_tablas AS
SELECT
  TABLE_NAME AS Tabla,
  COLUMN_NAME AS Campo,
  DATA_TYPE AS Tipo,
  CHARACTER_MAXIMUM_LENGTH AS Tamano,
  COLUMN_KEY AS Claves,
  COLUMN_COMMENT AS Comentarios_del_campo
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'recarga_ev';

-- ---- 1b) registros_tablas: nombre y numero de registros de cada tabla ----
-- UNION: una consulta por tabla, todas con las mismas 2 columnas.
DROP VIEW IF EXISTS registros_tablas;
CREATE VIEW registros_tablas AS
SELECT 'comunidades_autonomas' AS Tabla, COUNT(*) AS Num_registros FROM comunidades_autonomas
UNION ALL
SELECT 'provincias', COUNT(*) FROM provincias
UNION ALL
SELECT 'operadores', COUNT(*) FROM operadores
UNION ALL
SELECT 'estaciones', COUNT(*) FROM estaciones
UNION ALL
SELECT 'puntos_carga', COUNT(*) FROM puntos_carga
UNION ALL
SELECT 'sesiones_carga', COUNT(*) FROM sesiones_carga
UNION ALL
SELECT 'historico_estado_punto', COUNT(*) FROM historico_estado_punto;

-- ---- 1c) estructura_bbdd: todos los objetos de la BD en una vista ----
-- UNION de 3 bloques: tablas, triggers, rutinas (funciones + procedimientos).
DROP VIEW IF EXISTS estructura_bbdd;
CREATE VIEW estructura_bbdd AS
SELECT TABLE_NAME AS Objeto, TABLE_TYPE AS Tipo
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'recarga_ev'
UNION ALL
SELECT TRIGGER_NAME, 'TRIGGER'
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'recarga_ev'
UNION ALL
SELECT ROUTINE_NAME, ROUTINE_TYPE
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'recarga_ev';

-- =====================================================================
-- PARTE 2: PROCEDIMIENTO DE MANTENIMIENTO + EVENTO QUE LO EJECUTA
-- =====================================================================
-- sp_snapshot_mensual_estado: crea 1 foto mensual del estado de cada
-- punto en historico_estado_punto. NO inventa estados: copia el estado
-- real que haya en ese momento. INSERT IGNORE + UNIQUE(id_punto,
-- fecha_check): si ya hay foto de ese mes, no duplica.
-- Transaccion: si algo falla, ROLLBACK y no deja media foto guardada.

DROP PROCEDURE IF EXISTS sp_snapshot_mensual_estado;

DELIMITER $$

CREATE PROCEDURE sp_snapshot_mensual_estado()
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;

  INSERT IGNORE INTO historico_estado_punto (id_punto, fecha_check, estado, fuente)
  SELECT id_punto, DATE_FORMAT(NOW(), '%Y-%m-01 08:00:00'), estado, 'RIPREE'
  FROM puntos_carga;

  COMMIT;
END;
DELIMITER ;
-- El evento SOLO llama al procedimiento. No tiene logica dentro.
-- Asi se cumple el requisito literal: "Evento que ejecuta el Procedimiento".

DROP EVENT IF EXISTS ev_snapshot_mensual_estado;

DELIMITER $$

CREATE EVENT ev_snapshot_mensual_estado
ON SCHEDULE EVERY 1 MONTH
STARTS DATE_FORMAT(DATE_ADD(CURDATE(), INTERVAL 1 MONTH), '%Y-%m-01 08:00:00')
ON COMPLETION PRESERVE
ENABLE
DO CALL sp_snapshot_mensual_estado()

DELIMITER ;

-- =====================================================================
-- PARTE 3: ROL ADMINISTRADOR + USUARIO ADMIN (sin usar root)
-- =====================================================================
CREATE ROLE IF NOT EXISTS rol_administrador;
GRANT ALL PRIVILEGES ON recarga_ev.* TO rol_administrador;
CREATE USER IF NOT EXISTS 'usuario_admin'@'localhost' IDENTIFIED BY 'Admin_2026!';
GRANT rol_administrador TO 'usuario_admin'@'localhost';
SET DEFAULT ROLE ALL TO 'usuario_admin'@'localhost';
FLUSH PRIVILEGES;

-- =====================================================================
-- VERIFICACION (no cambia datos)
-- =====================================================================
SELECT * FROM info_tablas LIMIT 5;
-- Esperas: 5 filas, con Tabla / Campo / Tipo / Tamano / Claves / Comentarios
SELECT * FROM registros_tablas ORDER BY Tabla;
-- Esperas: 7 filas. Ej: puntos_carga 36752, estaciones 10402, operadores 97
SELECT * FROM estructura_bbdd ORDER BY Tipo, Objeto;
-- Esperas: tablas + 2 triggers + 3 funciones/procedimientos (2 UDF + 2 procedimientos)
SELECT EVENT_NAME, STATUS FROM information_schema.events
WHERE EVENT_SCHEMA = 'recarga_ev' AND EVENT_NAME = 'ev_snapshot_mensual_estado';
-- Esperas: 1 fila, ENABLE
SELECT ROUTINE_NAME, ROUTINE_TYPE FROM information_schema.routines
WHERE ROUTINE_SCHEMA = 'recarga_ev' AND ROUTINE_NAME = 'sp_snapshot_mensual_estado';
-- Esperas: 1 fila, PROCEDURE
SHOW GRANTS FOR 'usuario_admin'@'localhost';
-- Esperas: GRANT rol_administrador
