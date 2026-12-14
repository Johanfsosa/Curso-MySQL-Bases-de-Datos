USE jardineria;

DROP PROCEDURE IF EXISTS sp_insertar_pago_simple;

DELIMITER $$

CREATE PROCEDURE sp_insertar_pago_simple(
    IN p_codigo_cliente INT,
    IN p_forma_pago VARCHAR(40),
    IN p_id_transaccion VARCHAR(50),
    IN p_fecha_pago DATE,
    IN p_total DECIMAL(15,2)
)
BEGIN

    -- RED DE SEGURIDAD: Si pasa cualquier error, ROLLBACK + mensaje
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Error al insertar el pago. Se ha hecho ROLLBACK.' AS mensaje;
    END;

    -- PRIMERA COMPROBACIÓN: ¿El importe es mayor que 0?

    IF p_total <= 0 THEN

        SELECT 'El importe debe ser mayor que 0.' AS mensaje;

    ELSE

        -- SEGUNDA PARTE: El importe es bueno, empezamos el borrador
        START TRANSACTION;

        -- Intentamos meter el pago
        INSERT INTO pago (id_transaccion, fecha_pago, forma_pago, total, fk_cliente)
        VALUES (p_id_transaccion, p_fecha_pago, p_forma_pago, p_total, p_codigo_cliente);

        COMMIT;

        SELECT 'Pago insertado correctamente.' AS mensaje;

    END IF;

END;

DELIMITER ;

-- Pruebas: 
CALL sp_insertar_pago_simple(1, 'PayPal', 'TEST-1', '2026-12-01', -10);

CALL sp_insertar_pago_simple(309, 'PayPal', 'TEST-2', '2026-12-01', 150.00);

CALL sp_insertar_pago_simple(1, 'PayPal', 'TEST-OK-1', '2026-12-01', 150.00);

/*

----------------------------------------------------
----------------------------------------------------

                   RECORDAR

-----------------------------------------------------
-----------------------------------------------------

Sin transacción (AUTO-COMMIT ON):
  UPDATE -> Guardado enseguida, sin vuelta atrás

Con transacción:
  START TRANSACTION -> Empiezo el borrador
    UPDATE / INSERT -> Solo lo veo yo, en borrador
  COMMIT -> Guardo el borrador de verdad
  O
  ROLLBACK -> Borro el borrador, vuelvo a como estaba

Con HANDLER:
  Si pasa un error en medio -> ROLLBACK automático + mensaje bonito */