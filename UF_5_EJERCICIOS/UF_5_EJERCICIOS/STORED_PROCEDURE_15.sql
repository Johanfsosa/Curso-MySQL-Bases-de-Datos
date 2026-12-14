-- Utilizando la Base de Datos jardinería:

/*
Ejercicio 3: Stored Procedure sp_mayor_limite_credito(IN lc)


Crea un Stored Procedure que devuelva el nombre de los clientes con un límite de Crédito
superior al argumento lc del Stored Procedure.*/

USE jardineria;

DROP PROCEDURE IF EXISTS jardineria.sp_mayor_limite_credito;

DELIMITER %%

CREATE PROCEDURE `jardineria`.`sp_mayor_limite_credito`(IN lc DECIMAL(10,2))
SQL SECURITY DEFINER
NOT DETERMINISTIC
BEGIN
     -- Devuelve los clientes con limite_credito MAYOR que lc
    SELECT
        pk_cliente,
        nombre_cliente,
        limite_credito
    FROM cliente
    WHERE limite_credito > lc
    ORDER BY limite_credito DESC;
END;
DELIMITER ;


-- Prueba 1: clientes con limite > 10000
CALL sp_mayor_limite_credito(10000);

-- Prueba 2: clientes con limite > 30000
CALL sp_mayor_limite_credito(300000);


