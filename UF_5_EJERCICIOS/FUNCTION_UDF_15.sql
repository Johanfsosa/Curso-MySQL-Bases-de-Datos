-- Ejercicio 15. Funciones y Stored Procedures


-- Usando la Base de Datos nomina:

USE nomina;

/*
Ejercicio 1. Función: fx_nombre_resumido

Crear una función UDF llamada nombre_resumido que reciba como parámetros un nombre
y un apellido y retorne un nombre en formato inicial de nombre + "." + apellido
en mayúsculas. Ejemplo: M. RODRIGUEZ.

Probar la función con una consulta basada en la tabla empleado. La consulta deberá mostrar
el pk_empleado, el nombre resumido (proveniente de la función) además de sus nombres y
apellidos y estar ordenadas por su apellido. */

USE nomina;

DROP FUNCTION IF EXISTS fx_nombre_resumido;

CREATE FUNCTION fx_nombre_resumido(nombre_emp VARCHAR(50), apellido_emp VARCHAR(50))
RETURNS VARCHAR(50)
DETERMINISTIC
READS SQL DATA
RETURN CONCAT(
    UPPER(LEFT(nombre_emp, 1)),
    '. ',
    UPPER(apellido_emp)
);

SELECT
    pk_empleado,
    nombre,
    apellido,
    fx_nombre_resumido(nombre, apellido) AS nombre_resumido
FROM empleado
ORDER BY apellido;


-- Ejercicio 2. Función: fx_bonos_mes

/*

1. Crea una función llamado fx_bonos_mes que reciba como parámetros:
un mes (entre 1 y 12), la fecha de nacimiento, la fecha de contratación y el
sueldo de un empleado:

    o Si el empleado cumple años ese mes, entonces tendrá un bono de 500€
    o Si el empleado cumple años en la empresa ese mes, entonces tendrá un bono
      del 10% de su sueldo.*/


DROP FUNCTION IF EXISTS fx_bonos_mes;

USE nomina;

DROP FUNCTION IF EXISTS fx_bonos_mes;

CREATE FUNCTION fx_bonos_mes(mes INT, fecha_nacimiento DATE, fecha_contrato DATE, sueldo DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
RETURN
    IF(MONTH(fecha_nacimiento) = mes, 500, 0)
    +
    IF(MONTH(fecha_contrato) = mes, sueldo * 0.10, 0);

/*
2. Probar la función creando una consulta basada en la tabla empleado.
La consulta deberá mostrar el código del empleado, su nombre y apellidos
concatenados, el mes actual, el sueldo, la fecha de contratación y la de nacimiento
además del bono a cobrar y estar ordenada por el Bono de forma descendente.*/


SELECT
    pk_empleado,
    nombre,
    apellido,
    fecha_nacimiento,
    fecha_contrato,
    fx_bonos_mes(08, fecha_nacimiento, fecha_contrato, sueldo) AS bono_diciembre
FROM empleado
ORDER BY apellido;

/*
3. Guarda la consulta como una vista llamada vista_bonos_del_mes.*/

CREATE OR REPLACE VIEW
    vista_bonos_del_mes AS
  SELECT
    pk_empleado,
    nombre,
    apellido,
    fecha_nacimiento,
    fecha_contrato,
    fx_bonos_mes(08, fecha_nacimiento, fecha_contrato, sueldo) AS bono_diciembre
FROM empleado
ORDER BY apellido;

SELECT 
    *
  FROM
    vista_bonos_del_mes;


