-- =====================================================================
-- 11 - EVENTO (1)
-- Proyecto: recarga_ev | Autor: Johan Francisco
-- =====================================================================
-- JUSTIFICACION (la profesora pide justificarlo en el SQL):
-- El proyecto necesita una SERIE TEMPORAL de estados para poder medir
-- H2 (% tiempo NoOperativo por operador/provincia) en el futuro.
-- Hoy historico_estado_punto solo tiene 1 foto (2025-01-01), porque solo
-- hay 1 descarga RIPREE. Con 1 foto no se puede medir fiabilidad.
-- Este evento crea 1 foto mensual automatica: el dia 1 de cada mes a las
-- 08:00 copia el estado actual de cada punto en historico_estado_punto.
-- NO inventa estados: copia el estado real que haya en ese momento.
-- Si un mes el estado sigue siendo 'Desconocido', queda 'Desconocido',
-- que es lo honesto. Con el tiempo, cuando RIPREE traiga estatus real,
-- la serie servira para H2 sin trabajo manual.
-- Por que evento y no hacerlo a mano: si depende de acordarte, no se hace.
-- El evento lo hace solo, cada mes, siempre el dia 1.
-- REQUISITO: el planificador de eventos tiene que estar activo.
-- En Workbench, en una pestana nueva, ejecuta UNA vez:
--   SET GLOBAL event_scheduler = ON;
--   (Necesitas permisos de administrador. Si no te deja, dilo y lo vemos.)
-- NOTA: al crear el evento, MySQL NO ejecuta el pasado. La primera foto
-- mensual sera el proximo dia 1. No esperes filas nuevas hoy.
-- =====================================================================
USE recarga_ev;

DROP EVENT IF EXISTS ev_snapshot_mensual_estado;

DELIMITER $$

CREATE EVENT ev_snapshot_mensual_estado
ON SCHEDULE EVERY 1 MONTH
STARTS DATE_FORMAT(DATE_ADD(CURDATE(), INTERVAL 1 MONTH), '%Y-%m-01 08:00:00')
ON COMPLETION PRESERVE
ENABLE
DO
  INSERT IGNORE INTO historico_estado_punto (id_punto, fecha_check, estado, fuente)
  SELECT id_punto, DATE_FORMAT(NOW(), '%Y-%m-01 08:00:00'), estado, 'RIPREE'
  FROM puntos_carga;
-- INSERT IGNORE: si ese mes ya hay foto (porque se ejecuto 2 veces),
-- no duplica, porque (id_punto, fecha_check) es UNIQUE.

DELIMITER ;

-- ---------- VERIFICACION ----------
SELECT EVENT_NAME, EVENT_DEFINITION LIKE '%historico%' AS inserta_en_historico,
       STATUS AS estado_evento, LAST_EXECUTED AS ultima_ejecucion
FROM information_schema.events
WHERE EVENT_SCHEMA = 'recarga_ev' AND EVENT_NAME = 'ev_snapshot_mensual_estado';
-- Esperas: 1 fila, estado ENABLE, ultima_ejecucion NULL (aun no ha llegado el dia 1)
SHOW VARIABLES LIKE 'event_scheduler';
-- Esperas: ON. Si sale OFF, ejecuta SET GLOBAL event_scheduler = ON;
