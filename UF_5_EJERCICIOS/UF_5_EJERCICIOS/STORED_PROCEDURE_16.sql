-- Ejercicio 16. Stored Procedures

/*
Utilizando la Base de Datos nomina:

Ejercicio 1. Stored Procedure: sp_empleados_departamento

Crear un Stored Procedure al cual se le envíe como parámetro de entrada el
pk_departamento y que devuelva los empleados que trabajan en el mismo:

o Campos a devolver: pk_empleado, nombre_completo, fk_departamento, nombre departamento

o Si el departamento no existe, que devuelva el mensaje: 'El departamento no existe'

o Si no hay empleados en el departamento, que devuelva el mensaje: 'El departamento no tiene empleados'*/

USE nomina;

DROP PROCEDURE IF EXISTS nomina.sp_empleados_departamento;

DELIMITER %%

CREATE PROCEDURE `nomina`.`sp_empleados_departamento`(IN in_pk_departamento INT)
SQL SECURITY DEFINER
NOT DETERMINISTIC
BEGIN

  -- CASO 1

  IF NOT EXISTS(
    SELECT * FROM departamento WHERE pk_departamento = in_pk_departamento
    )THEN
    SELECT 'El departamento no existe' AS mensaje;

  -- CASO 2
  ELSEIF NOT EXISTS(
    SELECT * FROM empleado WHERE fk_departamento = in_pk_departamento
    )THEN
    SELECT 'El departamento no tiene empleados' AS mensaje;
  ELSE  
    SELECT
        e.pk_empleado,
        CONCAT_WS(' ',e.nombre,e.apellido) AS nombre_completo,
        e.fk_departamento,
        d.departamento
      FROM
        empleado e
      INNER JOIN
        departamento d
      ON
        d.pk_departamento = e.fk_departamento
      WHERE
        e.fk_departamento = in_pk_departamento;
  END IF;
END;
DELIMITER ;

-- Prueba 1: Departamento que sí existe
CALL sp_empleados_departamento(1);

-- Prueba 2: Departamento que NO existe -> mensaje
CALL sp_empleados_departamento(999);


-- Utilizando la Base de Datos jardinería:


-- Ejercicio 2: Clasificación del nivel de stock de un producto (IF / ELSEIF / ELSE)

/*
Crea un Stored Procedure al cual denominarás sp_clasificar_stock_producto que reciba
como parámetro de entrada codigo_producto y devuelva mediante un parámetro de salida
estado_stock el nivel de inventario del producto:

o Si cantidad_en_stock es menor o igual a 0: 'Sin stock'.
o Si cantidad_en_stock está entre 1 y 15 (ambos inclusive): 'Stock bajo'.
o Si cantidad_en_stock es mayor que 15: 'Stock disponible'.
o Si el código de producto no existe en la tabla producto: 'Producto no encontrado'. */

USE jardineria;

DROP PROCEDURE IF EXISTS sp_clasificar_stock_producto;

DELIMITER $$

CREATE PROCEDURE sp_clasificar_stock_producto(
    IN p_pk_producto VARCHAR(15),
    OUT p_estado_stock VARCHAR(50)
)
BEGIN

    -- CASO 1: No existe
    IF NOT EXISTS (
        SELECT 1 FROM producto WHERE pk_producto = p_pk_producto
    ) THEN
        SET p_estado_stock = 'Producto no encontrado';

    -- CASO 2: Sin stock
    ELSEIF (SELECT cantidad_en_stock FROM producto WHERE pk_producto = p_pk_producto) <= 0 THEN
        SET p_estado_stock = 'Sin stock';

    -- CASO 3: Stock bajo (entre 1 y 15, ambos incluidos)
    ELSEIF (SELECT cantidad_en_stock FROM producto WHERE pk_producto = p_pk_producto) BETWEEN 1 AND 15 THEN
        SET p_estado_stock = 'Stock bajo';

    -- CASO 4: Stock disponible (más de 15)
    ELSE
        SET p_estado_stock = 'Stock disponible';

    END IF;

END;

DELIMITER ;


SELECT pk_producto, nombre, cantidad_en_stock
FROM producto
ORDER BY cantidad_en_stock
LIMIT 10;

-- Prueba 1: OR-214 tiene 0 -> tiene que salir 'Sin stock'
CALL sp_clasificar_stock_producto('OR-214', @estado);
SELECT @estado AS estado_stock;

-- Prueba 2: OR-233 tiene 1 -> tiene que salir 'Stock bajo'
CALL sp_clasificar_stock_producto('OR-233', @estado);
SELECT @estado AS estado_stock;

-- Prueba 3: FR-13 tiene 15 -> tiene que salir 'Stock bajo' (porque el 15 está incluido)
CALL sp_clasificar_stock_producto('FR-13', @estado);
SELECT @estado AS estado_stock;

-- Prueba 4: Un producto que NO existe -> 'Producto no encontrado'
CALL sp_clasificar_stock_producto('XX-999', @estado);
SELECT @estado AS estado_stock;

-- Ejercicio 3: Categorización del volumen de pagos de un cliente (CASE)

/*
Crea un Stored Procedure al cual llamarás sp_evaluar_cliente_pagos que reciba el
parámetro codigo_cliente y muestre un mensaje (SELECT) con el nombre del cliente, el
total acumulado pagado en la tabla pago (usando 0 si no tiene pagos registrados) y su
categoría según el importe total acumulado:

o Menor de 1000: 'Cliente inicial'
o De 1000 a 10000 (inclusive): 'Cliente habitual'
o Mayor de 10000: 'Cliente VIP'

Utiliza una estructura CASE para asignar la categoría.*/

USE jardineria;

DROP PROCEDURE IF EXISTS sp_evaluar_cliente_pagos;

DELIMITER $$

CREATE PROCEDURE sp_evaluar_cliente_pagos(IN p_pk_cliente INT)
BEGIN

    -- Variables para guardar el nombre, el total y la categoría
    DECLARE v_nombre VARCHAR(100);
    DECLARE v_total DECIMAL(15,2);
    DECLARE v_categoria VARCHAR(50);

    -- Paso 1: Buscar el nombre y el total pagado por ESE cliente
    -- LEFT JOIN para que si no tiene pagos, salga 0 y no NULL
    -- COALESCE para cambiar el NULL por 0
    SELECT
        c.nombre_cliente,
        COALESCE(SUM(p.total), 0) INTO v_nombre, v_total
    FROM cliente c
    LEFT JOIN pago p ON p.fk_cliente = c.pk_cliente
    WHERE c.pk_cliente = p_pk_cliente
    GROUP BY c.nombre_cliente;

    -- Si el cliente no existe, v_nombre queda en NULL
    IF v_nombre IS NULL THEN

        SELECT 'Cliente no encontrado' AS mensaje;

    ELSE

        -- Paso 2: CASE para poner la categoría según el total
        -- Este es el CASE con condiciones, sin nada después del CASE
        CASE
            WHEN v_total < 1000 THEN
                SET v_categoria = 'Cliente inicial';
            WHEN v_total BETWEEN 1000 AND 10000 THEN
                SET v_categoria = 'Cliente habitual';
            ELSE
                SET v_categoria = 'Cliente VIP';
        END CASE;

        -- Paso 3: Mostrar el resultado
        SELECT
            v_nombre AS nombre_cliente,
            v_total AS total_pagado,
            v_categoria AS categoria;

    END IF;

END;

DELIMITER ;


SELECT
    c.pk_cliente,
    c.nombre_cliente,
    COALESCE(SUM(p.total), 0) AS total_pagado
FROM cliente c
LEFT JOIN pago p ON p.fk_cliente = c.pk_cliente
GROUP BY c.pk_cliente, c.nombre_cliente
ORDER BY total_pagado DESC
LIMIT 10;

USE jardineria;

-- Prueba 1: Un cliente que sí existe
CALL sp_evaluar_cliente_pagos(4);

-- Prueba 2: Otro cliente que sí existe
CALL sp_evaluar_cliente_pagos(28);

-- Prueba 3: Un cliente que NO existe
CALL sp_evaluar_cliente_pagos(321);


-- Ejercicio 4: Generación de calendario y detección de fechas sin pedidos

/*
(REPEAT, tabla permanente y TEMPORARY TABLE)

Crea un Stored Procedure llamado sp_generar_fechas_sin_pedidos que reciba como
parámetro de entrada anio y realice las siguientes acciones:

1. Crear una tabla permanente de calendario llamada calendario_fechas con una
columna fecha tipo DATE como clave primaria (PRIMARY KEY). Esta tabla debe conservar
las fechas de distintos años que se vayan cargando en ejecuciones sucesivas.

2. Comprobación de pedidos: Verificar si existen registros en la tabla pedido
correspondientes al año anio: (YEAR(fecha_pedido) = anio).

3. Rellenar el año haciendo uso de un bucle REPEAT: Si hay pedidos en ese año, inserta
todas las fechas desde el 1 de enero hasta el 31 de diciembre del anio recibido, usando
un bucle REPEAT ... UNTIL ... END REPEAT. Evita duplicados si el año ya estaba
cargado previamente en calendario_fechas. Para ello puedes usar la sentencia INSERT
IGNORE.

4. Tabla temporal de resultado: Si hubo pedidos en anio, crea o reemplaza una tabla
temporal llamada fechas_sin_pedidos que almacene todas las fechas (campo fecha) de
ese año en las que no haya habido pedidos, junto con una columna dia_semana que indique
el día de la semana en minúsculas (lunes, martes, miércoles, jueves, viernes,
sábado, domingo), ordenada por fecha.

5. Si no hubo pedidos en anio, muestra un mensaje indicándolo. */
USE jardineria;

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos;

DELIMITER $$

CREATE PROCEDURE sp_generar_fechas_sin_pedidos(IN p_anio INT)
BEGIN

    -- Variables para el bucle
    DECLARE v_fecha DATE;
    DECLARE v_hay_pedidos INT;

    -- BLOQUE 1: Crear la tabla permanente si no existe
 
    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE PRIMARY KEY
    );

    -- BLOQUE 2: ¿Hay pedidos en ese año?

    SELECT COUNT(*) INTO v_hay_pedidos
    FROM pedido
    WHERE YEAR(fecha_pedido) = p_anio;

    -- BLOQUE 3: Si NO hay pedidos, mensaje

    IF v_hay_pedidos = 0 THEN

        SELECT CONCAT('No hubo pedidos en el año ', p_anio) AS mensaje;

    ELSE

        -- BLOQUE 4: Si SÍ hay pedidos, rellenar el año con REPEAT

        SET v_fecha = CONCAT(p_anio, '-01-01'); -- Empezamos el 1 de enero

        REPEAT
            -- INSERT IGNORE: Si la fecha ya estaba, la ignora, no da error
            INSERT IGNORE INTO calendario_fechas (fecha) VALUES (v_fecha);

            -- Pasamos al día siguiente
            SET v_fecha = DATE_ADD(v_fecha, INTERVAL 1 DAY);

        -- Repetimos HASTA que la fecha sea 1 de enero del año siguiente
        UNTIL YEAR(v_fecha) != p_anio END REPEAT;

        -- BLOQUE 5: Crear la tabla temporal con las fechas SIN pedidos

        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        CREATE TEMPORARY TABLE fechas_sin_pedidos AS
        SELECT
            c.fecha AS fecha,
            -- DAYNAME da Monday, Tuesday... lo pasamos a español en minúsculas
            CASE DAYOFWEEK(c.fecha)
                WHEN 2 THEN 'lunes'
                WHEN 3 THEN 'martes'
                WHEN 4 THEN 'miércoles'
                WHEN 5 THEN 'jueves'
                WHEN 6 THEN 'viernes'
                WHEN 7 THEN 'sábado'
                WHEN 1 THEN 'domingo'
            END AS dia_semana
        FROM calendario_fechas c
        -- LEFT JOIN: Nos quedamos solo con las fechas que NO tienen pedido
        LEFT JOIN pedido p ON p.fecha_pedido = c.fecha
        WHERE YEAR(c.fecha) = p_anio
          AND p.fecha_pedido IS NULL
        ORDER BY c.fecha;

        -- Mostrar el resultado
        SELECT * FROM fechas_sin_pedidos;

    END IF;

END;

DELIMITER ;


-- Compruebo en que fechas existen pedidos, para poder realizar la llamada
SELECT DISTINCT YEAR(fecha_pedido) AS anios_con_pedidos FROM pedido ORDER BY anios_con_pedidos;

CALL sp_generar_fechas_sin_pedidos(2008);

-- Verificacion que no se ha realizado pedidos en fechas no registradas
CALL sp_generar_fechas_sin_pedidos(2026);


-- Ejercicio 5: Generación de calendario con bucle WHILE

/*
Rehacer el procedimiento del ejercicio anterior usando un bucle WHILE ... DO ... END
WHILE en lugar de REPEAT, manteniendo exactamente el resto de la lógica (comprobación de
pedidos del año, tabla permanente calendario_fechas sin duplicados, tabla temporal
fechas_sin_pedidos con los campos fecha y dia_semana y mensaje si no hay pedidos).
Nombra el procedimiento sp_generar_fechas_sin_pedidos_while.*/

USE jardineria;

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos_while;

DELIMITER $$

CREATE PROCEDURE sp_generar_fechas_sin_pedidos_while(IN p_anio INT)
BEGIN

    DECLARE v_fecha DATE;
    DECLARE v_hay_pedidos INT;

    -- BLOQUE 1:
    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE PRIMARY KEY
    );

    -- BLOQUE 2:
    SELECT COUNT(*) INTO v_hay_pedidos
    FROM pedido
    WHERE YEAR(fecha_pedido) = p_anio;

    -- BLOQUE 3: 
    IF v_hay_pedidos = 0 THEN

        SELECT CONCAT('No hubo pedidos en el año ', p_anio) AS mensaje;

    ELSE

        -- BLOQUE 4: Cambiamos a la funcion WHILE
        SET v_fecha = CONCAT(p_anio, '-01-01'); -- Empezamos el 1 de enero

        WHILE YEAR(v_fecha) = p_anio DO

            INSERT IGNORE INTO calendario_fechas (fecha) VALUES (v_fecha);

            SET v_fecha = DATE_ADD(v_fecha, INTERVAL 1 DAY);

        END WHILE;

        -- BLOQUE 5: Tabla temporal
        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        CREATE TEMPORARY TABLE fechas_sin_pedidos AS
        SELECT
            c.fecha AS fecha,
            CASE DAYOFWEEK(c.fecha)
                WHEN 2 THEN 'lunes'
                WHEN 3 THEN 'martes'
                WHEN 4 THEN 'miércoles'
                WHEN 5 THEN 'jueves'
                WHEN 6 THEN 'viernes'
                WHEN 7 THEN 'sábado'
                WHEN 1 THEN 'domingo'
            END AS dia_semana
        FROM calendario_fechas c
        LEFT JOIN pedido p ON p.fecha_pedido = c.fecha
        WHERE YEAR(c.fecha) = p_anio
          AND p.fecha_pedido IS NULL
        ORDER BY c.fecha;

        SELECT * FROM fechas_sin_pedidos;

    END IF;

END;

DELIMITER ;

-- Prueba 1: Año que SÍ tiene pedidos, con WHILE
CALL sp_generar_fechas_sin_pedidos_while(2007);

-- Prueba 2: Año que NO tiene pedidos, con WHILE
CALL sp_generar_fechas_sin_pedidos_while(1999);

-- Prueba 3: Sin duplicados
SELECT COUNT(*) AS total_fechas_2008
FROM calendario_fechas
WHERE YEAR(fecha) = 2008;


-- Ejercicio 6: Generación de calendario con bucle LOOP

/*
Rehacer el procedimiento del ejercicio anterior usando un bucle LOOP (con etiqueta y sentencia
LEAVE para salir al superar el 31 de diciembre) en lugar de REPEAT, manteniendo el resto de la
lógica y la salida esperada. Nombra el procedimiento sp_generar_fechas_sin_pedidos_loop.*/

USE jardineria;

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos_loop;

DELIMITER $$

CREATE PROCEDURE sp_generar_fechas_sin_pedidos_loop(IN p_anio INT)
BEGIN

    DECLARE v_fecha DATE;
    DECLARE v_hay_pedidos INT;

    -- BLOQUE 1: 
    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE PRIMARY KEY
    );

    -- BLOQUE 2: 
    SELECT COUNT(*) INTO v_hay_pedidos
    FROM pedido
    WHERE YEAR(fecha_pedido) = p_anio;

    -- BLOQUE 3: 
    
        IF v_hay_pedidos = 0 THEN

        SELECT CONCAT('No hubo pedidos en el año ', p_anio) AS mensaje;

    ELSE

        -- BLOQUE 4: Bucle LOOP
        SET v_fecha = CONCAT(p_anio, '-01-01'); -- Empezamos el 1 de enero

        bucle_fechas: LOOP

            -- Si ya superamos el 31 de diciembre, salimos
            IF YEAR(v_fecha) != p_anio THEN
                LEAVE bucle_fechas;
            END IF;

            INSERT IGNORE INTO calendario_fechas (fecha) VALUES (v_fecha);

            SET v_fecha = DATE_ADD(v_fecha, INTERVAL 1 DAY);

        END LOOP bucle_fechas;

        -- BLOQUE 5:
        DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

        CREATE TEMPORARY TABLE fechas_sin_pedidos AS
        SELECT
            c.fecha AS fecha,
            CASE DAYOFWEEK(c.fecha)
                WHEN 2 THEN 'lunes'
                WHEN 3 THEN 'martes'
                WHEN 4 THEN 'miércoles'
                WHEN 5 THEN 'jueves'
                WHEN 6 THEN 'viernes'
                WHEN 7 THEN 'sábado'
                WHEN 1 THEN 'domingo'
            END AS dia_semana
        FROM calendario_fechas c
        LEFT JOIN pedido p ON p.fecha_pedido = c.fecha
        WHERE YEAR(c.fecha) = p_anio
          AND p.fecha_pedido IS NULL
        ORDER BY c.fecha;

        SELECT * FROM fechas_sin_pedidos;

    END IF;

END;

DELIMITER ;

-- Prueba 1: Año que SÍ tiene pedidos, con LOOP
CALL sp_generar_fechas_sin_pedidos_loop(2009);

-- Prueba 2: Año que NO tiene pedidos, con LOOP
CALL sp_generar_fechas_sin_pedidos_loop(1999);

-- Prueba 3: Sin duplicados
SELECT COUNT(*) AS total_fechas_2008
FROM calendario_fechas
WHERE YEAR(fecha) = 2008;