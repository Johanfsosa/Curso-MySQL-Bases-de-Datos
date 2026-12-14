-- =====================================================================
-- 08 - TRIGGERS (2)
-- Proyecto: recarga_ev | Autor: Johan Francisco
-- =====================================================================

-- 1) Un punto NoOperativo NO puede registrar sesiones.
--    Se comprueba en 2 sitios: el estado actual en puntos_carga
--    y el ultimo estado en historico_estado_punto en la fecha de la sesion.
--    Si alguno es NoOperativo, el INSERT se rechaza con SIGNAL.

-- 2) El historico manda sobre el estado actual del punto:
--    cuando entra un nuevo registro en historico_estado_punto,
--    puntos_carga.estado se actualiza a ese estado.
--    Asi puntos_carga.estado siempre es "el ultimo estado conocido",
--    no un dato suelto que se puede quedar desactualizado.

-- AVISO: hoy todos los puntos son 'Desconocido' (estatus RIPREE
-- vacio), asi que el trigger 1 hoy casi nunca bloquea. Su valor es
-- preventivo: bloquea en cuanto haya estados reales NoOperativo.
-- =====================================================================
USE recarga_ev;

DROP TRIGGER IF EXISTS trg_sesion_no_operativo;

DELIMITER $$

-- ---------- TRIGGER 1: no sesion si el punto estaba NoOperativo ----------

CREATE TRIGGER trg_sesion_no_operativo
BEFORE INSERT ON sesiones_carga
FOR EACH ROW
BEGIN
  DECLARE v_estado_punto VARCHAR(20);
  DECLARE v_estado_historico VARCHAR(20);

  -- Estado actual del punto
  SELECT estado INTO v_estado_punto
  FROM puntos_carga WHERE id_punto = NEW.id_punto;

  -- Ultimo estado en historico en la fecha de la sesion (o NULL si no hay)
  SELECT estado INTO v_estado_historico
  FROM historico_estado_punto
  WHERE id_punto = NEW.id_punto AND fecha_check <= NEW.fecha_inicio
  ORDER BY fecha_check DESC LIMIT 1;

  IF v_estado_punto = 'NoOperativo' OR v_estado_historico = 'NoOperativo' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'No se puede registrar sesion: el punto estaba NoOperativo en esa fecha.';
  END IF;
END;

DELIMITER ;

-- ---------- TRIGGER 2: historico actualiza el estado del punto ----------

DROP TRIGGER IF EXISTS trg_historico_actualiza_punto;


DELIMITER $$

CREATE TRIGGER trg_historico_actualiza_punto
AFTER INSERT ON historico_estado_punto
FOR EACH ROW
BEGIN
  UPDATE puntos_carga
  SET estado = NEW.estado
  WHERE id_punto = NEW.id_punto;
END;

DELIMITER ;

-- ---------- VERIFICACION (no cambia datos, solo comprueba que existen) ----------
SELECT TRIGGER_NAME, EVENT_MANIPULATION, EVENT_OBJECT_TABLE
FROM information_schema.triggers
WHERE TRIGGER_SCHEMA = 'recarga_ev' ORDER BY TRIGGER_NAME;

/*

USE recarga_ev;

-- 1. Cojo un punto cualquiera para la prueba
SELECT id_punto, codigo_punto, estado 
FROM puntos_carga LIMIT 1;
-- Por ejemplo: 1

-- 2. Lo pongo a NoOperativo a mano (esto es solo para la prueba)
UPDATE puntos_carga SET estado = 'NoOperativo' WHERE id_punto = 1;

-- 3. Intento meter una sesión en ese punto -> TIENE que fallar
INSERT INTO sesiones_carga (id_punto, fecha_inicio, fecha_fin, kwh_consumidos, coste_total)
VALUES (1, '2025-02-10 10:00:00', '2025-02-10 11:00:00', 20.00, 9.00);
-- Espero: ERROR 1644 - No se puede registrar sesion: punto NoOperativo
-- Si deja insertarla, el trigger NO está funcionando.

-- 4. Limpieza: lo dejo como estaba y borro la sesión
DELETE FROM sesiones_carga WHERE id_punto = 1 AND fecha_inicio = '2025-02-10 10:00:00';
UPDATE puntos_carga SET estado = 'Desconocido' WHERE id_punto = 1;

*/
