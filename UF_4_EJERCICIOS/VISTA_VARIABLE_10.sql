USE jardineria;

-- Usando la Base de Datos jardineria:

/* 1. Crea una vista llamada pedidos_no_entregados que muestre para cada uno de
      los pedidos de la Base de Datos de jardinería, el código del pedido, la fecha del
      pedido, el nombre completo del cliente que lo realizó y su estado para aquellos
      pedidos que no hayan sido entregados. Ordenala por estado.*/

      SELECT
           *
        FROM
           pedido;

      CREATE OR REPLACE VIEW
        pedidos_no_entregados 
      AS
        SELECT
            p.pk_pedido,
            p.fecha_pedido,
            p.estado,
            c.nombre_cliente
        FROM
            pedido p
        INNER JOIN
            cliente c
        ON
           c.pk_cliente = p.fk_cliente
        WHERE
            p.estado != 'Entregado'
        ORDER BY
            p.estado ASC;

SELECT 
    *
  FROM
    pedidos_no_entregados;


/* 2. Crea una vista que se llame listado_pagos_clientes que muestre un listado
      donde aparezcan todos los clientes y los pagos que ha realizado cada uno de
      ellos. La vista deberá tener las siguientes columnas: nombre y apellidos del cliente
      concatenados, teléfono, ciudad, pais, fecha_pago, total del pago e id de la
      transacción.*/


CREATE OR REPLACE VIEW
    listado_pagos_clientes 
AS
    SELECT
        c.pk_cliente,
        c.nombre_cliente,
        c.telefono,
        c.ciudad,
        c.pais,
        pa.id_transaccion,
        pa.fecha_pago,
        pa.total
      FROM
        cliente c
      INNER JOIN
        pago pa
      ON
        pa.fk_cliente = c.pk_cliente;

SELECT
    *
  FROM
    listado_pagos_clientes;


/* 3. Crea una vista que se llame listado_pedidos_clientes que muestre un listado
      donde aparezcan todos los clientes y los pedidos que ha realizado cada uno de
      ellos. La vista deberá tener las siguientes columnas: código del cliente, nombre y
      apellidos del cliente concatendados, teléfono, ciudad, pais, código del pedido,
      fecha del pedido, fecha esperada y fecha de entrega.*/


CREATE OR REPLACE VIEW
    listado_pedidos_clientes
AS
    SELECT
        c.pk_cliente,
        c.nombre_cliente,
        c.telefono,
        c.ciudad,
        c.pais,
        pe.pk_pedido,
        pe.fecha_pedido,
        pe.fecha_esperada,
        pe.fecha_entrega
      FROM
        cliente c
      INNER JOIN
        pedido pe
      ON
        pe.fk_cliente = c.pk_cliente;

SELECT
    *
  FROM
    listado_pedidos_clientes;


/* 4. Crea una variable de sesión denominada @ciudad. Utiliza la vista que ha creado
      en el punto 2, para crear una consulta que muestre el listado de los clientes de la
      ciudad de Madrid que han realizado pagos.*/

CREATE OR REPLACE VIEW
    listado_pagos_clientes 
AS
    SELECT
        c.pk_cliente,
        c.nombre_cliente,
        c.telefono,
        c.ciudad,
        c.pais,
        pa.id_transaccion,
        pa.fecha_pago,
        pa.total
      FROM
        cliente c
      INNER JOIN
        pago pa
      ON
        pa.fk_cliente = c.pk_cliente; 

        SET @ciudad = 'Madrid';

    SELECT 
        pk_cliente,
        nombre_cliente,
        telefono,
        ciudad,
        pais,
        id_transaccion,
        fecha_pago,
        total
      FROM
         listado_pagos_clientes
      WHERE
         ciudad = @ciudad;
      

-- 5. Cambia el valor de la variable @ciudad a Miami y repite la operación anterior.

SET @ciudad = 'Miami';

SELECT 
        pk_cliente,
        nombre_cliente,
        telefono,
        ciudad,
        pais,
        id_transaccion,
        fecha_pago,
        total
      FROM
         listado_pagos_clientes
      WHERE
         ciudad = @ciudad;

/*6. Crea ocho vistas basadas en las consultas realizadas en el Ejercicio 9 (Consultas
     Multitabla), cuatro de ellas con los ejercicios que hayas considerado más difíciles
     de la Base de Datos de nómina y cuatro con los ejercicios que hayas considerado
     más difíciles de la Base de Datos de jardinería.*/


-- JARDINERIA

-- 3. Muestra el nombre de los clientes que no hayan realizado pagos junto con el nombre de sus representantes de ventas.

SELECT
    c.nombre_cliente,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS Representante_de_Ventas,
    p.total
  FROM
    cliente c
  INNER JOIN
    empleado e
  ON
    c.fk_representante_ventas = e.pk_empleado
  LEFT JOIN
    pago p
  ON
    p.fk_cliente = c.pk_cliente
 WHERE
    p.total IS NULL;

-- VIEW

CREATE OR REPLACE VIEW
    pagos_no_realizados_clientes
AS
    SELECT
        c.nombre_cliente,
        CONCAT_WS(' ',nombre,apellido1,apellido2) AS Representante_de_Ventas,
        p.total
      FROM
        cliente c
      INNER JOIN
        empleado e
      ON
        c.fk_representante_ventas = e.pk_empleado
      LEFT JOIN
        pago p
      ON
        p.fk_cliente = c.pk_cliente
     WHERE
        p.total IS NULL;


/* 5. Devuelve el nombre de los clientes que no hayan hecho pagos y el nombre de sus
      representantes junto con la ciudad de la oficina a la que pertenece el
      representante.*/

SELECT
    c.nombre_cliente,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS Representante_de_Ventas,
    o.ciudad,
    p.total
  FROM
    cliente c
  INNER JOIN
    empleado e
  ON
    c.fk_representante_ventas = e.pk_empleado
  INNER JOIN
    oficina o
  ON
    e.fk_oficina = o.pk_oficina
  LEFT JOIN
    pago p
  ON
    C.pk_cliente = p.fk_cliente
  WHERE
    p.total IS NULL;

-- VIEW


CREATE OR REPLACE VIEW
    cliente_deuda
AS
    SELECT
        c.nombre_cliente,
        CONCAT_WS(' ',nombre,apellido1,apellido2) AS Representante_de_Ventas,
        o.ciudad,
        p.total
      FROM
        cliente c
      INNER JOIN
        empleado e
      ON
        c.fk_representante_ventas = e.pk_empleado
      INNER JOIN
        oficina o
      ON
        e.fk_oficina = o.pk_oficina
      LEFT JOIN
        pago p
      ON
        C.pk_cliente = p.fk_cliente
      WHERE
        p.total IS NULL;


-- 6. Lista la dirección de las oficinas que tengan clientes en Fuenlabrada.

SELECT
    o.pk_oficina,
    o.codigo_postal,
    o.region,
    o.ciudad,
    o.linea_direccion1,
    o.linea_direccion2,
    c.pk_cliente,
    c.nombre_cliente,
    c.ciudad
  FROM
    oficina o
  LEFT JOIN
    empleado e
  ON
   e.fk_oficina = o.pk_oficina
  RIGHT JOIN
    cliente c
  ON
    c.fk_representante_ventas = e.pk_empleado
  WHERE
    c.ciudad = 'Fuenlabrada';

-- VIEW

CREATE OR REPLACE VIEW
    clientes_fuenlabrada
AS
    SELECT
        o.pk_oficina,
        o.codigo_postal,
        o.region,
        o.ciudad,
        o.linea_direccion1,
        o.linea_direccion2,
        c.pk_cliente,
        c.nombre_cliente,
        c.ciudad
      FROM
        oficina o
      LEFT JOIN
        empleado e
      ON
       e.fk_oficina = o.pk_oficina
      RIGHT JOIN
        cliente c
      ON
        c.fk_representante_ventas = e.pk_empleado
      WHERE
        c.ciudad = 'Fuenlabrada';


/* 4. Devuelve el nombre de los clientes que han hecho pagos y el nombre de sus
   representantes junto con la ciudad de la oficina a la que pertenece el
   representante. */


SELECT
    c.nombre_cliente,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS Representante_de_Ventas,
    o.ciudad,
    p.total
  FROM
    cliente c
  INNER JOIN
    empleado e
  ON
    c.fk_representante_ventas = e.pk_empleado
  INNER JOIN
    oficina o
  ON
    o.pk_oficina = e.fk_oficina
  INNER JOIN
    pago p
  ON
    p.fk_cliente = c.pk_cliente 
 WHERE
    p.total > 0
 ORDER BY
   p.total ASC; 

-- VIEW

CREATE OR REPLACE VIEW
    clientes_al_dia
AS
    SELECT
    c.nombre_cliente,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS Representante_de_Ventas,
    o.ciudad,
    p.total
  FROM
    cliente c
  INNER JOIN
    empleado e
  ON
    c.fk_representante_ventas = e.pk_empleado
  INNER JOIN
    oficina o
  ON
    o.pk_oficina = e.fk_oficina
  INNER JOIN
    pago p
  ON
    p.fk_cliente = c.pk_cliente 
 WHERE
    p.total > 0
 ORDER BY
   p.total ASC; 


-- NOMINA

USE nomina;

/* 14 Lista todos cargos registrados que existen en la base de datos, junto con el
   nombre y apellido del empleado, la edad y estado civil que tiene cada empleado.
  El listado deberá mostrar también aquellos cargos que no tienen empleados
  asociados.*/

  SELECT
      c.cargo,
      CONCAT_WS(' ',nombre,apellido) AS nombre_empleado,
      TIMESTAMPDIFF(YEAR, fecha_nacimiento,CURDATE()) AS edad,
      e.estado_civil
    FROM
      cargo c
    LEFT JOIN
      empleado e
    ON
      c.pk_cargo = e.fk_cargo
    ORDER BY
      TIMESTAMPDIFF(YEAR, fecha_nacimiento,CURDATE()) ASC;

-- VIEW

CREATE OR REPLACE VIEW
    empleado_sin_cargo
AS
     SELECT
      c.cargo,
      CONCAT_WS(' ',nombre,apellido) AS nombre_empleado,
      TIMESTAMPDIFF(YEAR, fecha_nacimiento,CURDATE()) AS edad,
      e.estado_civil
    FROM
      cargo c
    LEFT JOIN
      empleado e
    ON
      c.pk_cargo = e.fk_cargo
    ORDER BY
      TIMESTAMPDIFF(YEAR, fecha_nacimiento,CURDATE()) ASC;
 
SELECT * FROM empleado_sin_cargo;

/* 11. Lista el nombre y apellido del empleado, el nombre del cargo y del departamento
       de aquellas personas que tienen más de 20 años en la empresa. Ordena el
       resultado en primer lugar por el departamento (en orden ascendente) y en
       segundo lugar por el tiempo trabajado (en orden descendente)*/


SELECT
    CONCAT_WS(' ',nombre,apellido) AS nombre_empleado,
    e.fecha_contrato,
    c.cargo,
    d.departamento,
    TIMESTAMPDIFF(YEAR,fecha_contrato, CURDATE()) AS antiguedad
  FROM
    empleado e
  JOIN
    departamento d
  ON
    e.fk_departamento = d.pk_departamento
  JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  WHERE
    TIMESTAMPDIFF(YEAR,fecha_contrato, CURDATE())> 20
  ORDER BY
    departamento ASC, 
    antiguedad DESC;

-- VIEW

CREATE OR REPLACE VIEW
    empleados_muy_antiguos
AS
    SELECT
    CONCAT_WS(' ',nombre,apellido) AS nombre_empleado,
    e.fecha_contrato,
    c.cargo,
    d.departamento,
    TIMESTAMPDIFF(YEAR,fecha_contrato, CURDATE()) AS antiguedad
  FROM
    empleado e
  JOIN
    departamento d
  ON
    e.fk_departamento = d.pk_departamento
  JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  WHERE
    TIMESTAMPDIFF(YEAR,fecha_contrato, CURDATE())> 20
  ORDER BY
    departamento ASC, 
    antiguedad DESC;

/* 8. Lista el nombre y apellido del empleado, el nombre del cargo y el del
      departamento de los empleados solteros sin hijos*/

SELECT
    e.nombre,
    e.apellido,
    d.departamento,
    e.estado_civil,
    e.hijos,
    c.cargo
  FROM
    departamento d   
  JOIN
    empleado e 
  ON
    d.pk_departamento = e.fk_departamento
  JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  where
    estado_civil = 'Soltero' AND hijos = 0;

-- VIEW

CREATE OR REPLACE VIEW
    empleados_solteros_sin_hijos
AS
    
SELECT
    e.nombre,
    e.apellido,
    d.departamento,
    e.estado_civil,
    e.hijos,
    c.cargo
  FROM
    departamento d   
  JOIN
    empleado e 
  ON
    d.pk_departamento = e.fk_departamento
  JOIN
    cargo c
  ON
    e.fk_cargo = c.pk_cargo
  where
    estado_civil = 'Soltero' AND hijos = 0;

-- 5. Indica el nombre, apellido y nombre del cargo del empleado más joven

SELECT
    e.pk_empleado,
    e.apellido,
    e.nombre,
    d.departamento
  FROM
    empleado e
  JOIN
    departamento d
  ON
    e.fk_departamento = d.pk_departamento
  WHERE
    fecha_nacimiento = (SELECT MAX(fecha_nacimiento)FROM empleado);

-- VIEW

CREATE OR REPLACE VIEW
    empleado_rango_edad
AS
    SELECT
    e.pk_empleado,
    e.apellido,
    e.nombre,
    d.departamento
  FROM
    empleado e
  JOIN
    departamento d
  ON
    e.fk_departamento = d.pk_departamento
  WHERE
    fecha_nacimiento = (SELECT MAX(fecha_nacimiento)FROM empleado);

-- 7. Elimina la vista listado_pedidos_clientes de la Base de Datos jardineria.

DROP VIEW listado_pedidos_clientes;


/* 8. Crea una nueva tabla con el resultado de la vista que te haya resultado más
      sencilla del Ejercicio 9 (Consultas Multitabla).*/

-- 1. Lista el nombre y apellido de los empleados, su sueldo y el nombre del departamento donde trabaja.

USE nomina;

SELECT
    apellido,
    nombre,
    sueldo
  FROM
    empleado e
JOIN
   cargo c
ON 
  e.fk_cargo = c.pk_cargo;


-- VIEW

CREATE OR REPLACE VIEW
    datos_empleados_basicos
AS
    SELECT
        apellido,
        nombre,
        sueldo
      FROM
        empleado e
    JOIN
       cargo c
    ON 
      e.fk_cargo = c.pk_cargo;

SELECT
    *
  FROM
    datos_empleados_basicos;
