  USE jardineria;

DROP PROCEDURE IF EXISTS jardineria.sp_mayor_limite_credito;

DELIMITER %%

CREATE PROCEDURE `jardineria`.`sp_mayor_limite_credito`(IN lc DECIMAL(10,2))
SQL SECURITY DEFINER
NOT DETERMINISTIC
BEGIN
  
  -- IF: Si lc es NULL o es 0, no hay filtro
    IF lc IS NULL OR lc = 0 THEN

        -- Muestro TODOS los clientes
        SELECT
            pk_cliente,
            nombre_cliente,
            limite_credito
        FROM cliente
        ORDER BY limite_credito DESC;

    -- ELSE: Si lc tiene un número, filtro por ese número
    ELSE

        -- Muestro solo los que superan lc
        SELECT
            pk_cliente,
            nombre_cliente,
            limite_credito
        FROM cliente
        WHERE limite_credito > lc
        ORDER BY limite_credito DESC;
    END IF;

END;

DELIMITER ;

-- Prueba 1: Sin límite -> te muestra TODOS
CALL sp_mayor_limite_credito(NULL);

-- Prueba 2: Con 0 -> te muestra TODOS
CALL sp_mayor_limite_credito(0);

-- Prueba 3: Con 100000 -> solo los de más de 1000000
CALL sp_mayor_limite_credito(100000);

-- Prueba 4: Con 6000000 -> solo los de más de 6000000
CALL sp_mayor_limite_credito(600000);
