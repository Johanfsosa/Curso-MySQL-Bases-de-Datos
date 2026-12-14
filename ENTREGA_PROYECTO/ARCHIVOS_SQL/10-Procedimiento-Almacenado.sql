-- =====================================================================
-- 10 - PROCEDIMIENTO ALMACENADO (1, con transaccion)
-- Proyecto: recarga_ev | Autor: Johan Francisco
-- =====================================================================
-- sp_registrar_sesion(p_id_punto, p_fecha_inicio, p_fecha_fin, p_kwh,
--                     OUT p_id_sesion, OUT p_coste_total)
-- Que hace: registra UNA sesion de forma segura, en una sola transaccion.
--   1) Comprueba que el punto existe.
--   2) Comprueba fecha_fin > fecha_inicio y kwh > 0.
--   3) NO comprueba NoOperativo aqui: lo hace el trigger trg_sesion_no_operativo.
--      Si el trigger rechaza, el procedimiento hace ROLLBACK y no guarda nada.
--   4) Calcula coste_total = kwh * tarifa_simulada, segun potencia.
--      Tarifa simulada, documentada, la misma que en 06:
--      <=7.4 -> 0.35 | <=22 -> 0.39 | <=60 -> 0.45 | <=200 -> 0.60 | resto -> 0.67
--      NO es el precio real del punto (sin pago declarado). Es la tarifa
--      simulada del proyecto para poder calcular coste.
--   5) Inserta y devuelve id_sesion y coste_total.
-- Por que procedimiento y no INSERT suelto: asi nadie puede insertar
-- una sesion saltandose las reglas, y si algo falla no queda medio guardado.
-- =====================================================================
USE recarga_ev;

DROP PROCEDURE IF EXISTS sp_registrar_sesion;

DELIMITER $$

CREATE PROCEDURE sp_registrar_sesion(
  IN p_id_punto INT UNSIGNED,
  IN p_fecha_inicio DATETIME,
  IN p_fecha_fin DATETIME,
  IN p_kwh DECIMAL(7,2),
  OUT p_id_sesion BIGINT UNSIGNED,
  OUT p_coste_total DECIMAL(8,2)
)
BEGIN
  DECLARE v_potencia DECIMAL(8,2);
  DECLARE v_tarifa DECIMAL(4,2);

  -- Si cualquier error (incluido el SIGNAL del trigger), deshacer todo
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET p_id_sesion = NULL;
    SET p_coste_total = NULL;
    RESIGNAL;
  END;

  START TRANSACTION;

  -- 1) El punto tiene que existir
  SELECT potencia_kw INTO v_potencia FROM puntos_carga WHERE id_punto = p_id_punto;
  IF v_potencia IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El punto no existe.';
  END IF;

  -- 2) Reglas basicas (ademas de los CHECK de la tabla)
  IF p_fecha_fin <= p_fecha_inicio THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'fecha_fin tiene que ser mayor que fecha_inicio.';
  END IF;
  IF p_kwh <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'kwh tiene que ser mayor que 0.';
  END IF;

  -- 3) Tarifa simulada segun potencia
  SET v_tarifa = CASE
    WHEN v_potencia <= 7.4 THEN 0.35
    WHEN v_potencia <= 22 THEN 0.39
    WHEN v_potencia <= 60 THEN 0.45
    WHEN v_potencia <= 200 THEN 0.60
    ELSE 0.67 END;
  SET p_coste_total = ROUND(p_kwh * v_tarifa, 2);

  -- 4) INSERT: aqui salta el trigger trg_sesion_no_operativo si el punto
  --    estaba NoOperativo. Si salta, el handler hace ROLLBACK.
  INSERT INTO sesiones_carga (id_punto, fecha_inicio, fecha_fin, kwh, coste_total)
  VALUES (p_id_punto, p_fecha_inicio, p_fecha_fin, p_kwh, p_coste_total);
  SET p_id_sesion = LAST_INSERT_ID();

  COMMIT;
END;

DELIMITER ;

-- ---------- VERIFICACION ----------

SELECT ROUTINE_NAME, ROUTINE_TYPE FROM information_schema.routines
WHERE ROUTINE_SCHEMA = 'recarga_ev' AND ROUTINE_NAME = 'sp_registrar_sesion';
-- Esperas: 1 fila, PROCEDURE
