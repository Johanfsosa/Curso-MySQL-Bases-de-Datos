USE jardineria;

-- Subconsultas con operadores básicos de comparación


-- 1. Devuelve el nombre del cliente con mayor límite de crédito.

SELECT
    pk_cliente,
    nombre_cliente,
    CONCAT_WS(' ',nombre_contacto,apellido_contacto),
    limite_credito
  FROM
    cliente
  WHERE 
    limite_credito = (
        SELECT MAX(limite_credito)
            FROM 
                cliente
    );


-- 2. Devuelve el nombre del producto que tenga el precio de venta más caro.

SELECT
    pk_producto,
    nombre,
    cantidad_en_stock,
    precio_venta
  FROM
    producto
  WHERE 
    precio_venta = (
       SELECT MAX(precio_venta)
         FROM
            producto
    );    


/*
3. Devuelve el nombre del producto del que se han vendido más unidades. (Tenga en
cuenta que tendrá que calcular cuál es el número total de unidades que se han
vendido de cada producto a partir de los datos de la tabla detalle_pedido)*/


SELECT
    pr.pk_producto,
    pr.nombre,
    pr.precio_venta,
    SUM(dt.cantidad) AS total_unidades
  FROM
    producto pr
  INNER JOIN
    detalle_pedido dt
  ON
    pr.pk_producto = dt.fk_producto
  WHERE
    pr.pk_producto = (
        SELECT
            fk_producto
          FROM
            detalle_pedido
          GROUP BY
            fk_producto
          ORDER BY
            SUM(cantidad) DESC
          LIMIT 1
    )
  GROUP BY
      pr.pk_producto, pr.nombre, pr.precio_venta;

/*
4. Los clientes cuyo límite de crédito sea mayor que los pagos que haya realizado.
(Sin utilizar INNER JOIN).*/

SELECT
    c.pk_cliente,
    c.nombre_cliente,
    c.limite_credito,
    (SELECT COALESCE(SUM(p.total), 0) FROM pago p WHERE p.fk_cliente = c.pk_cliente) AS total_pagado
FROM
    cliente c
WHERE
    c.limite_credito > (
        SELECT COALESCE(SUM(p.total), 0)
        FROM pago p
        WHERE p.fk_cliente = c.pk_cliente
    );


-- 5. Devuelve el producto que más unidades tiene en stock.


SELECT
    pk_producto,
    nombre,
    cantidad_en_stock 
  FROM
     producto 
  WHERE 
    cantidad_en_stock = (
    SELECT
        MAX(cantidad_en_stock)
      FROM
        producto
    );

-- 6. Devuelve el producto que menos unidades tiene en stock.


SELECT
    pk_producto,
    nombre,
    cantidad_en_stock 
  FROM
     producto 
  WHERE 
    cantidad_en_stock = (
    SELECT
        MIN(cantidad_en_stock)
      FROM
        producto
    );

/*
7. Devuelve el nombre, los apellidos y el email de los empleados que están a cargo
de Alberto Soria.*/

SELECT
    CONCAT_WS(' ',e.nombre,e.apellido1,e.apellido2) AS nombre_empleado,
    email
  FROM
    empleado e
  WHERE
    e.fk_jefe = ( 
        SELECT 
            pk_empleado
          FROM 
            empleado
          WHERE 
            CONCAT_WS(' ', nombre, apellido1, apellido2) = 'Alberto Soria Carrasco'
    );

-- Subconsultas con ALL y ANY


-- 8. Devuelve el nombre del cliente con mayor límite de crédito.


SELECT
    pk_cliente,
    CONCAT_WS(' ',nombre_contacto,apellido_contacto),
    limite_credito
  FROM
    cliente
  WHERE
    limite_credito >= ALL (
        SELECT 
            limite_credito
          FROM
            cliente
    );

-- 9. Devuelve el nombre del producto que tenga el precio de venta más caro.


SELECT
    pk_producto,
    nombre,
    precio_venta
  FROM
    producto
  WHERE 
    precio_venta >= ALL (
        SELECT (precio_venta)
          FROM
               producto
);
    

-- 10.Devuelve el producto que menos unidades tiene en stock.



SELECT
    pk_producto,
    nombre,
    cantidad_en_stock
  FROM
    producto
  WHERE 
    cantidad_en_stock <= ALL (
        SELECT (cantidad_en_stock)
          FROM
               producto
);
    

-- Subconsultas con IN y NOT IN

/*
11. Devuelve el nombre, apellido1 y cargo de los empleados que no representen a
ningún cliente.*/


SELECT
    pk_empleado,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS nombre_empleado,
    puesto
  FROM
    empleado
  WHERE 
    pk_empleado NOT IN (
        SELECT
           fk_representante_ventas
        FROM
            cliente
        WHERE
             fk_representante_ventas IS NOT NULL
    );


/*
12. Devuelve un listado que muestre solamente los clientes que no han realizado
ningún pago.*/


SELECT
    pk_cliente,
    nombre_cliente
  FROM
    cliente
  WHERE pk_cliente NOT IN (
        SELECT
            fk_cliente
        FROM    
            pago
        WHERE
            fk_cliente IS NOT NULL
  );



/*
13. Devuelve un listado que muestre solamente los clientes que sí han realizado algún
pago.*/


SELECT
    pk_cliente,
    nombre_cliente
  FROM
    cliente
  WHERE pk_cliente IN (
        SELECT
            fk_cliente
        FROM    
            pago
  );


-- 14.Devuelve un listado de los productos que nunca han aparecido en un pedido.


SELECT
    pk_producto,
    nombre
  FROM
    producto
  WHERE
    pk_producto NOT IN(
        SELECT  
            fk_producto
          FROM
            detalle_pedido
          WHERE
            (fk_producto IS NOT NULL AND fk_pedido IS NOT NULL)
    );


/* 15.Devuelve el nombre, apellidos, puesto y teléfono de la oficina de aquellos
empleados que no sean representante de ventas de ningún cliente.
*/

SELECT
    *
  FROM
    empleado;

SELECT
    e.pk_empleado,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS nombre_empleado,
    e.puesto,
    (SELECT
        o.telefono
      FROM
        oficina o
      WHERE
        o.pk_oficina = e.fk_oficina) AS telefono
  FROM
    empleado e
  WHERE 
    e.pk_empleado NOT IN (
        SELECT
            fk_representante_ventas
          FROM
            cliente
          WHERE
            fk_representante_ventas IS NOT NULL    
        );
  
/*
16. Devuelve las oficinas donde no trabajan ninguno de los empleados que hayan
sido los representantes de ventas de algún cliente que haya realizado la compra
de algún producto de la gama Frutales.*/

SELECT
    *
  FROM
    gama_producto;

SELECT
    pk_oficina
  FROM
    oficina
  WHERE
    pk_oficina NOT IN(
        SELECT 
            fk_oficina
          FROM
            empleado
          WHERE
             pk_empleado IN(
                SELECT 
                    fk_representante_ventas
                  FROM
                    cliente
                  WHERE
                    pk_cliente IN (
                        SELECT
                            fk_cliente
                          FROM
                            pedido
                          WHERE
                            pk_pedido IN (
                                SELECT
                                   fk_pedido
                                 FROM
                                   detalle_pedido
                                 WHERE
                                    fk_producto IN (
                                        SELECT
                                            pk_producto
                                          FROM
                                            producto
                                          WHERE
                                            fk_gama IN(
                                                SELECT
                                                    pk_gama
                                                  FROM
                                                    gama_producto
                                                  WHERE
                                                    pk_gama = 4                                         
                                            )
                                    ) 
                            )
                    )
            )

    );


/*
17. Devuelve un listado con los clientes que han realizado algún pedido pero no han
realizado ningún pago.*/


SELECT
    pk_cliente,
    nombre_cliente
FROM
    cliente
WHERE
    pk_cliente IN (
        SELECT 
            fk_cliente
        FROM 
            pedido
    )
    AND 
        pk_cliente NOT IN (
            SELECT 
                fk_cliente
              FROM 
                pago
        WHERE 
            fk_cliente IS NOT NULL
    );


-- Subconsultas con EXISTS y NOT EXISTS

/*
18.Devuelve un listado que muestre solamente los clientes que no han realizado
ningún pago.*/


SELECT
    c.pk_cliente,
    c.nombre_cliente
  FROM
    cliente c
  WHERE NOT EXISTS (
    SELECT 1
      FROM
        pago pa
      WHERE
        c.pk_cliente = pa.fk_cliente
  );    


/*19. Devuelve un listado que muestre solamente los clientes que sí han realizado algún
pago.*/


SELECT
    c.pk_cliente,
    c.nombre_cliente
  FROM
    cliente c
  WHERE EXISTS (
    SELECT 1
      FROM
        pago pa
      WHERE
        c.pk_cliente = pa.fk_cliente
  );  


-- 20.Devuelve un listado de los productos que nunca han aparecido en un pedido.


SELECT
    pr.pk_producto,
    pr.nombre
  from
    producto pr
  WHERE NOT EXISTS (
         SELECT 1
           FROM
             detalle_pedido dt
           WHERE
             pr.pk_producto = dt.fk_producto           
  );
   

/*
21. Devuelve un listado de los productos que han aparecido en un pedido alguna vez.*/


SELECT
    pr.pk_producto,
    pr.nombre
  from
    producto pr
  WHERE EXISTS (
         SELECT 1
           FROM
             detalle_pedido dt
           WHERE
             pr.pk_producto = dt.fk_producto           
  );
   

   /* Common Table Expressions (WITH)*/


/*
22.Elige dos subconsultas que se encuentren en la cláusula FROM y reescribelas
utilizando la sintaxis moderna (con una CTE)*/


/* 15.Devuelve el nombre, apellidos, puesto y teléfono de la oficina de aquellos
empleados que no sean representante de ventas de ningún cliente.
*/


SELECT
    e.pk_empleado,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS nombre_empleado,
    e.puesto,
    o.telefono
  FROM
    empleado AS e
  INNER JOIN (
    SELECT
        pk_oficina,
        telefono
      FROM
        oficina
  ) AS o
   ON
    o.pk_oficina = e.fk_oficina;

-- CTE

WITH 
    empleado_oficina AS (
        SELECT
            pk_oficina,
            telefono
          FROM
            oficina
    )
 SELECT
    e.pk_empleado,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS nombre_empleado,
    e.puesto,
    o.telefono
  FROM
    empleado AS e
  INNER JOIN 
    empleado_oficina AS o
  ON    
    o.pk_oficina = e.fk_oficina;

/*
16. Devuelve las oficinas donde no trabajan ninguno de los empleados que hayan
sido los representantes de ventas de algún cliente que haya realizado la compra
de algún producto de la gama Frutales.*/

SELECT
    o.pk_oficina
  FROM
    oficina AS o
  WHERE
    o.pk_oficina NOT IN (
        SELECT
            e.fk_oficina
         FROM
            (SELECT
                pk_empleado,
                fk_oficina
              FROM
                empleado
          ) AS e
          INNER JOIN (
            SELECT
                pk_cliente,
                fk_representante_ventas
              FROM
                cliente
          ) AS c
          ON
            e.pk_empleado = c.fk_representante_ventas
          INNER JOIN (
            SELECT
               pk_pedido,
               fk_cliente
             FROM
                pedido
          ) AS pe
          ON
           pe.fk_cliente = c.pk_cliente
          INNER JOIN (
            SELECT
                fk_pedido,
                fk_producto
              FROM
                detalle_pedido
          ) AS dt
          ON
             dt.fk_pedido = pe.pk_pedido
          INNER JOIN (
            SELECT
                pk_producto,
                fk_gama
              FROM
                producto
          ) AS pr
          ON
            dt.fk_producto = pr.pk_producto
          INNER JOIN (
            SELECT
                pk_gama,
                gama
              FROM
                gama_producto
          ) AS ga
          ON
            pr.fk_gama = ga.pk_gama
          WHERE
            ga.pk_gama = 4
            AND e.fk_oficina IS NOT NULL
    );

   -- CTE


  WITH oficina_frutales AS (
        SELECT
            e.fk_oficina
          FROM
            (SELECT
                pk_empleado,
                fk_oficina
              FROM
                empleado
          ) AS e
          INNER JOIN (
            SELECT
                pk_cliente,
                fk_representante_ventas
              FROM
                cliente
          ) AS c
          ON
            e.pk_empleado = c.fk_representante_ventas
          INNER JOIN (
            SELECT
               pk_pedido,
               fk_cliente
             FROM
                pedido
          ) AS pe
          ON
           pe.fk_cliente = c.pk_cliente
          INNER JOIN (
            SELECT
                fk_pedido,
                fk_producto
              FROM
                detalle_pedido
          ) AS dt
          ON
             dt.fk_pedido = pe.pk_pedido
          INNER JOIN (
            SELECT
                pk_producto,
                fk_gama
              FROM
                producto
          ) AS pr
          ON
            dt.fk_producto = pr.pk_producto
          INNER JOIN (
            SELECT
                pk_gama,
                gama
              FROM
                gama_producto
          ) AS ga
          ON
            pr.fk_gama = ga.pk_gama
          WHERE
            ga.pk_gama = 4
            AND e.fk_oficina IS NOT NULL
   )
SELECT
    o.pk_oficina
  FROM
    oficina AS o
  LEFT JOIN
    oficina_frutales AS esf
  ON
    o.pk_oficina = esf.fk_oficina
  WHERE
    esf.fk_oficina IS NULL;