-- Ejercicio 17. Stored Procedures

/*
Utilizando la Base de Datos jardinería:


Ejercicio: Cálculo de bonificación escalonada por empleado
(CURSOR + NOT FOUND handler)

Crea un procedimiento almacenado llamado sp_calcular_bonificaciones_empleados que
recorra mediante un cursor los empleados que atienden clientes con pagos registrados y
calcule una bonificación escalonada según el importe total cobrado de sus clientes asignados:

1. Tabla de destino: Crea (si no existe) una tabla permanente llamada
bonificacion_empleados con las columnas:
    o codigo_empleado INT PRIMARY KEY
    o nombre_completo VARCHAR(160)
    o total_cobrado DECIMAL(15,2)
    o porcentaje_bono DECIMAL(5,2)
    o importe_bono DECIMAL(15,2)

Vacía la tabla antes de cada ejecución para reflejar los datos vigentes.

2. Cursor: Declara un cursor que obtenga, por cada empleado con pagos asociados a sus
clientes (empleado → cliente → pago), su pk_empleado, su nombre_completo y la suma
total cobrada (COALESCE(SUM(p.total), 0)).


3. Manejador de fin de cursor: Declara una variable de control (v_fin INT DEFAULT 0) y un
DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1; para salir limpiamente del
bucle LOOP cuando no haya más filas.


4. Reglas de bonificación (condicionales dentro del bucle):
    o Si total_cobrado es mayor que 50000: porcentaje_bono = 5.00 (5 %).
    o Si total_cobrado está entre 20000 y 50000 (inclusive): porcentaje_bono = 3.00 (3%).
    o Si total_cobrado es menor que 20000: porcentaje_bono = 1.00 (1%).
    o Calcula importe_bono = ROUND(total_cobrado * (porcentaje_bono / 100), 2)
    e inserta el registro en la tabla bonificacion_empleados. */

/*
--------------------------------------------------------------------------
--------------------------------------------------------------------------

                  PROCEDIMIENTO GENERAL DE UN CURSOR

---------------------------------------------------------------------------
---------------------------------------------------------------------------


1. DECLAREs (variables)
2. DECLARE CURSOR (el SELECT)
3. DECLARE HANDLER (el aviso de fin)
4. CREATE + TRUNCATE (preparar la tabla de destino)
5. OPEN (abrir el cursor)
6. LOOP + FETCH (recorrer fila a fila)
7. CLOSE (cerrar el cursor)


-----------------------------------------------------------------------------
-----------------------------------------------------------------------------
*/

USE jardineria;

DROP PROCEDURE IF EXISTS sp_calcular_bonificaciones_empleados;

DELIMITER $$

CREATE PROCEDURE sp_calcular_bonificaciones_empleados()
BEGIN

    -- PIEZA 1: DECLARE
    DECLARE v_codigo INT;
    DECLARE v_nombre VARCHAR(160);
    DECLARE v_total DECIMAL(15,2);
    DECLARE v_porcentaje DECIMAL(5,2);
    DECLARE v_importe DECIMAL(15,2);
    DECLARE v_fin INT DEFAULT 0;

    -- PIEZA 2: Cursor
    DECLARE cur_empleados CURSOR FOR
        SELECT
            e.pk_empleado,
            CONCAT_WS(' ', e.nombre, e.apellido1, e.apellido2) AS nombre_completo,
            COALESCE(SUM(p.total), 0) AS total_cobrado
        FROM empleado e
        JOIN cliente c ON c.fk_representante_ventas = e.pk_empleado
        JOIN pago p ON p.fk_cliente = c.pk_cliente
        GROUP BY e.pk_empleado, e.nombre
        ORDER BY total_cobrado DESC;

    -- PIEZA 3: Handler
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

    -- PIEZA 4: Crear y vaciar la tabla de destino
    CREATE TABLE IF NOT EXISTS bonificacion_empleados (
        codigo_empleado INT PRIMARY KEY,
        nombre_completo VARCHAR(160),
        total_cobrado DECIMAL(15,2),
        porcentaje_bono DECIMAL(5,2),
        importe_bono DECIMAL(15,2)
    );

    TRUNCATE TABLE bonificacion_empleados;

    -- PIEZA 5: Abrir
    OPEN cur_empleados;

    -- PIEZA 6: Bucle
    bucle_empleados: LOOP

        FETCH cur_empleados INTO v_codigo, v_nombre, v_total;

        IF v_fin = 1 THEN
            LEAVE bucle_empleados;
        END IF;

        IF v_total > 50000 THEN
            SET v_porcentaje = 5.00;
        ELSEIF v_total BETWEEN 20000 AND 50000 THEN
            SET v_porcentaje = 3.00;
        ELSE
            SET v_porcentaje = 1.00;
        END IF;

        SET v_importe = ROUND(v_total * (v_porcentaje / 100), 2);

        INSERT INTO bonificacion_empleados
            (codigo_empleado, nombre_completo, total_cobrado, porcentaje_bono, importe_bono)
        VALUES
            (v_codigo, v_nombre, v_total, v_porcentaje, v_importe);

    END LOOP bucle_empleados;

    -- PIEZA 7: Cerrar
    CLOSE cur_empleados;

    SELECT * FROM bonificacion_empleados ORDER BY total_cobrado DESC;

END;

DELIMITER ;

-- Prueba
CALL sp_calcular_bonificaciones_empleados();
