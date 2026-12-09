USE nomina;

-- 1. Calcula el número total de empleados que hay en la tabla empleado.

SELECT
    COUNT(*) AS total_empleados
  FROM  
    empleado;

-- 2. Calcula el número total de departamentos que hay en la tabla departamento.

SELECT
    COUNT(*) AS total_departamentos
  FROM
    departamento;


-- 3. Calcula la media de sueldo de todos los empleados.

SELECT
    AVG(sueldo) AS media_sueldo_empleado
  FROM
    empleado;

-- 4. Indica quién es el empleado más joven.

SELECT
    CONCAT_WS(' ', nombre, apellido) AS nombre_empleado,
    fecha_nacimiento
FROM
    empleado
WHERE
    fecha_nacimiento = (SELECT MAX(fecha_nacimiento) FROM empleado);


-- 5. Indica quién es el empleado menos joven.

SELECT
    CONCAT_WS(' ', nombre, apellido) AS nombre_empleado,
    fecha_nacimiento
FROM
    empleado
WHERE
    fecha_nacimiento = (SELECT MIN(fecha_nacimiento) FROM empleado);


-- 6. Calcula el número total de empleados por estado civil.

SELECT
    COUNT(*) AS total_empleados,
    estado_civil
  FROM
    empleado
  GROUP BY
    estado_civil;


-- 7. Muestra el número de empleados que han ingresado cada año a la empresa

SELECT
    COUNT(*) AS total_empleado_anual,
    YEAR(fecha_contrato) AS total_anual
  FROM
    empleado
  GROUP BY
    YEAR(fecha_contrato)
  ORDER BY
    total_anual ASC;

-- 8. Lista el nombre y el precio del producto más caro.

USE jardineria;

SELECT
    *
  FROM
    producto;

SELECT
    nombre,
    precio_venta AS producto_mas_caro
  FROM
    producto
  WHERE
    precio_venta = (SELECT MAX(precio_venta) FROM producto);

-- 9. Calcula la suma de los salarios de los empleados por departamento.

USE nomina;

SELECT
    SUM(sueldo) AS total_suma_salario,
    d.departamento
  FROM
    empleado e
  INNER JOIN
    departamento d
  ON
    e.fk_departamento = d.pk_departamento
  GROUP BY
    d.departamento
  ORDER BY
    total_suma_salario DESC;

-- 10.Calcula la suma de los salarios de los empleados por sexo.


SELECT
    SUM(sueldo) AS total_suma_salario,
    sexo
  FROM
    empleado 
  GROUP BY
    sexo
  ORDER BY
    total_suma_salario DESC;

-- 11. Calcula el número de empleados que son Asistentes.

USE nomina;

SELECT
    *
  FROM
    cargo;

SELECT
    COUNT(*) AS total_empleados,
    c.cargo
  FROM
    empleado e
  INNER JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  WHERE
    c.cargo = 'Asistente'
  GROUP BY
    c.cargo;

-- 12. Calcula la media de hijos de los empleados por sexo y estado civil

SELECT
    ROUND(AVG(hijos), 2) AS media_hijos_empleados,
    sexo,
    estado_civil
  FROM
    empleado
  GROUP BY
    sexo, estado_civil
  ORDER BY
    sexo ASC,
    estado_civil ASC;
  
-- 13.Calcula el sueldo más bajo de los Analistas.

SELECT
    *
  FROM
    empleado;

SELECT
    MIN(sueldo) AS salario_mas_bajo,
    c.cargo
  FROM
    empleado e
  INNER JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  GROUP BY
    c.cargo
  HAVING
    c.cargo = 'Analista';
  

  -- Ejercicio hecho por IA. (Analizarlo) 
/*
  SELECT
    c.cargo,
    CONCAT_WS(' ', e.nombre, e.apellido) AS empleado_salario_bajo,
    e.sueldo AS salario_mas_bajo
FROM empleado e
INNER JOIN cargo c ON e.fk_cargo = c.pk_cargo
WHERE (e.fk_cargo, e.sueldo) IN (
    SELECT fk_cargo, MIN(sueldo)
    FROM empleado
    GROUP BY fk_cargo
    HAVING fk_cargo
);
*/
  

-- 14.Calcula el sueldo más alto de los Analistas.

SELECT
    MAX(sueldo) AS sueldo_mas_alto,
    c.cargo
  FROM
    empleado e
  INNER JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  GROUP BY
    c.cargo
  HAVING
    c.cargo = 'Analista';

-- Intentando hacer el ejercicio sabiendo quien es la persona

USE nomina;

SELECT
    *
  FROM
    empleado;

SELECT
    *
  FROM
    cargo;

SELECT
    CONCAT_WS(' ',nombre,apellido) AS empleado_sueldo,
    sueldo AS sueldo_mas_alto,
    c.cargo
  FROM
    empleado e
  INNER JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  WHERE                             -- Subconsulta para determinar la persona
     (e.fk_cargo, e.sueldo) IN (    -- Este WHERE pertenece a la consulta de afuera (aguas arriba)
      SELECT fk_cargo, MAX(sueldo)  -- SELECT de una subconsulta (No es necesario identificar la tabla especifica con e./c.)
      FROM 
        empleado
      GROUP BY
        fk_cargo
     )
     AND c.cargo ='Analista';       -- Especificamos la otra condicion para obtener lo deseado 
                                    -- 1. WHERE (Primera condicion)
                                    -- 2. AND   (Segunda condicion) 
     

-- 15. Muestra el sueldo máximo, sueldo mínimo, sueldo promedio y el número total de empleados por cargo.


SELECT
    IF(
       GROUPING(c.cargo), 'TOTAL', c.cargo
       ) AS cargo,
    MAX(sueldo) AS sueldo_maximo,
    MIN(sueldo) AS sueldo_minimo,
    AVG(sueldo) AS sueldo_promedio,
    COUNT(*) AS total_empleados
  FROM
    empleado e
  INNER JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  GROUP BY
    c.cargo
  WITH ROLLUP
  ORDER BY
    GROUPING(c.cargo),c.cargo; 


/* 16. Muestra el sueldo máximo, sueldo mínimo, sueldo promedio y el número total de empleados por departamento,
    ordenando de forma descendente por el sueldo promedio.*/

SELECT
    IF(
       GROUPING(c.cargo), 'TOTAL', c.cargo
       ) AS cargo,
    MAX(sueldo) AS sueldo_maximo,
    MIN(sueldo) AS sueldo_minimo,
    AVG(sueldo) AS sueldo_promedio,
    COUNT(*) AS total_empleados
     FROM
    empleado e
  INNER JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  GROUP BY
    c.cargo
  WITH ROLLUP
  ORDER BY
    GROUPING(c.cargo) ASC,  -- [GROUPING(x),xxxx;] = GROUPING(Orden alfabetico + final TOTAL), indico que por cual atributo o campo ordenar
    AVG(sueldo) DESC;

-- 17. Muestra la edad máxima, edad mínima, edad promedio y el número total de empleados de los departamentos que tienen una edad promedio superior a los 45 años.


SELECT  
    TIMESTAMPDIFF(YEAR, MAX(fecha_nacimiento),CURDATE()) AS edad_minimo,
    TIMESTAMPDIFF(YEAR, MIN(fecha_nacimiento),CURDATE()) AS edad_maxima,
    ROUND(AVG(TIMESTAMPDIFF(YEAR,fecha_nacimiento,CURDATE())),2) AS edad_promedio,
    COUNT(*) AS total_empleados,
    d.departamento
  FROM
    empleado e
  INNER JOIN
    departamento d
 ON
    e.fk_departamento = d.pk_departamento
 GROUP BY
    d.departamento
 HAVING
    edad_promedio > 45
 ORDER BY
     edad_promedio ASC;
    

-- 18.Calcula el número de empleados que tienen un sueldo mayor o igual a 1800€.

SELECT
    COUNT(*) AS total_empleado
  FROM
    empleado
  WHERE
    (sueldo/12) >= 1800;

 
-- 19. Calcula el número de empleados que tienen una edad menor o igual a 28 años.

SELECT
    COUNT(*) AS total_empleado
  FROM
    empleado
  WHERE
    TIMESTAMPDIFF(YEAR,fecha_nacimiento,CURDATE()) <= 28;


-- 20.Lista los nombres de los departamentos cuyos empleados tienen una edad promedio mayor o igual a 35 años.

SELECT
    d.departamento,
    ROUND(AVG(TIMESTAMPDIFF(YEAR,fecha_nacimiento,CURDATE())),2) AS edad_promedio_35
  FROM
    departamento d
  INNER JOIN
    empleado e
  ON
    d.pk_departamento = e.fk_departamento
  GROUP BY
    d.departamento
  HAVING
    edad_promedio_35 >= 35;

-- 21. Devuelve un listado con los nombres de los cargos que tienen 5 o más empleados.

SELECT
    c.cargo,
    COUNT(*) AS cantidad_de_empleados
  FROM
    cargo c
  INNER JOIN
    empleado e
  ON
    c.pk_cargo = e.fk_cargo
  GROUP BY
    c.cargo
  HAVING
    cantidad_de_empleados >= 5;


-- 22.Devuelve un listado con los nombres de los departamentos donde el promedio de edad sea superior 40 años.

SELECT
    d.departamento,
    ROUND(AVG(TIMESTAMPDIFF(YEAR,fecha_nacimiento,CURDATE())),2) AS edad_promedio_40
  FROM
    departamento d
  INNER JOIN
    empleado e
  ON
    d.pk_departamento = e.fk_departamento
  GROUP BY
    d.departamento
  HAVING
    edad_promedio_40 > 40;


/* 23.Muestra el número total de empleados que tiene cada departamento.
   El listado también debe incluir los departamentos que no tienen ningún
   empleado. El resultado mostrará dos columnas, una con el nombre del
   departamento y otra con el número de empleados que tiene. Ordena el
   resultado descendentemente por el número de empleados.*/

SELECT
    COUNT(e.pk_empleado) AS total_empleados,
    d.departamento
  FROM
    departamento d
  LEFT JOIN
    empleado e
  ON
    d.pk_departamento = e.fk_departamento
  GROUP BY
    d.departamento
  ORDER BY
    total_empleados DESC;


-- 24.Explica las diferencias entre las cláusulas WHERE y HAVING, y cuándo utilizar cada una de ellas.

-- La clausula WHERE filtra una o varias filas pero antes de realizar una agrupacion
-- La clausula HAVING filtra una o varias filas despues de haber realizado una agrupacion

-- Ambas las usamos para especificar o crear condiciones en nuestra consulta, para obtener un dato objetivo. 
-- La diferencia esta en la secuencia de ejecucion de dicha instruccion. Una antes de group y la otra despues de realizar el group.