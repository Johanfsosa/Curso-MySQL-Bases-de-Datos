-- Ejercicio 14. Windows Functions

USE jardineria;

/*
Ejercicio 1: Promedio por partición sin colapsar filas (PARTITION BY)
Muestra de la tabla pago las columnas id_transaccion, fk_cliente, fecha_pago y total,
junto con una columna adicional llamada promedio_cliente que calcule el importe medio de
pago de ese mismo cliente, manteniendo todas las filas originales.*/


SELECT
    id_transaccion,
    fk_cliente,
    fecha_pago,
    total,
    AVG(total) OVER (PARTITION BY fk_cliente) AS promedio_cliente
  FROM
    pago;


/*
Ejercicio 2: Acumulado secuencial usando ROWS
Sobre la tabla pago, muestra id_transaccion, fk_cliente, fecha_pago, total y una
columna adicional denominada acumulado_rows con el total acumulado de pagos por
cliente, ordenando cada partición por fecha_pago y desempatando por id_transaccion.
Utiliza un marco físico (ROWS) desde el inicio de la partición hasta la fila actual.*/


SELECT
    id_transaccion,
    fk_cliente,
    fecha_pago,
    total,
    SUM(total) 
        OVER(
            PARTITION BY fk_cliente
            ORDER BY fecha_pago,id_transaccion 
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            )
        AS acumulado_rows
  FROM
    pago;


/*
Ejercicio 3: Efecto de RANGE ante empates en el orden


Calcula el mismo acumulado por cliente del ejercicio anterior (columna acumulado_range),
pero ordenando cada partición únicamente por fecha_pago y utilizando un marco lógico
(RANGE) desde el inicio de la partición hasta la fila actual.
Observa qué ocurre cuando un mismo cliente realiza dos pagos en la misma fecha y
explica por qué difiere del resultado obtenido en el Ejercicio 2.*/


SELECT
    id_transaccion,
    fk_cliente,
    fecha_pago,
    total,
    SUM(total) 
        OVER(
            PARTITION BY fk_cliente
            ORDER BY fecha_pago 
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            )
        AS acumulado_range
  FROM
    pago;
  
/* Cuando un cliente realiza varias transacciones el mismo dia, la funcion RANGE
   muestra la suma acumulada total y lo indica en cada fila de ese mismo cliente.
   No hace una distincion por el id_transaccion sino hace una agrupacion por filas
   que tienen el mismo valor (fecha_pago), que es comandada por la instruccion ORDER BY.



/*
Ejercicio 4: Promedio móvil global con ROWS


Sobre la tabla pago, muestra id_transaccion, codigo_cliente, fecha_pago, total y una
columna promedio_movil_3 que calcule el promedio móvil global del importe (total)
considerando la fila actual y las 2 filas anteriores, según el orden fecha_pago e
id_transaccion. Ordena el resultado final por esos mismos campos.*/


SELECT
    id_transaccion,
    fk_cliente,
    fecha_pago,
    total,
    AVG(total) 
        OVER(
            ORDER BY fecha_pago,id_transaccion 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            )
        AS promedio_movil_3
  FROM
    pago
  ORDER BY
    fecha_pago,
    id_transaccion;



/*
Ejercicio 5: Suma deslizante por grupo (N PRECEDING)


Haz una vista, denominada view_producto_gama, que muestre todos los productos de la
tabla producto junto con el nombre de su gama desde la tabla gama.
A partir de esta vista (view_producto_gama), muestra pk_producto, nombre, gama, precio_venta
y una columna suma_3_gama con la suma del precio_venta de la fila actual y de las 2 filas
anteriores dentro de su misma gama, ordenadas de menor a mayor por precio_venta y
desempatando por el pk_producto.*/



CREATE OR REPLACE VIEW
    view_producto_gama AS
  SELECT
    pr.pk_producto,
    pr.nombre,
    g.gama,
    pr.precio_venta
  FROM
    producto pr
  INNER JOIN
    gama_producto g
  ON
    pr.fk_gama = g.pk_gama;


SELECT
    pk_producto,
    nombre,
    gama,
    precio_venta,
    SUM(precio_venta) 
        OVER (
            PARTITION BY 
                gama
            ORDER BY
                precio_venta,
                pk_producto
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS suma_3_gama
      FROM
        view_producto_gama
      ORDER BY
        gama,
        precio_venta,
        pk_producto;


SELECT
    *
  FROM
    view_producto_gama;


/*
Ejercicio 6: Ranking dentro de una partición


Sobre la vista view_producto_gama, del ejercicio anterior, muestra: pk_producto, nombre,
gama, precio_venta y una columna ranking_precio_gama que asigne una posición de ranking
sin saltos en caso de empate dentro de cada gama, ordenando los productos de mayor a
menor precio_venta.*/


SELECT
    pk_producto,
    nombre,
    gama,
    precio_venta,
    DENSE_RANK() 
        OVER (
           PARTITION BY
                gama
           ORDER BY
                precio_venta DESC
        ) AS ranking_precio_gama 
      FROM
        view_producto_gama
      ORDER BY
    gama,
    precio_venta DESC,
    pk_producto;         