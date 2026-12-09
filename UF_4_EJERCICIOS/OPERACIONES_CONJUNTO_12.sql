USE jardineria;

/* 1. Crea la siguiente consulta de UNION con la tabla de cliente, empleado y oficina.
   La consulta deberá tener los siguientes campos: inicial, id, contacto, tipo, teléfono.
    El campo inicial será la inicial del apellido
    El campo id será el pk del cliente/empleado. Usa la función LPAD() para rellenar con ceros a la izquierda
    El campo contacto será la concatenación del nombre + el (los) apellidos
    El campo tipo será un valor literal que indique el tipo de contacto “cliente” o “empleado”.
    El campo teléfono viene de la tabla cliente u oficina según el origen de datos 
     Guarda la consulta como una vista, con el nombre vista_contactos.*/

SELECT 
    LEFT(apellido_contacto,1) AS inicial,
    LPAD(pk_cliente,4,'0') AS id,
    CONCAT_WS(' ',nombre_contacto,apellido_contacto) AS contacto, 
    'empleado' AS tipo,
    telefono AS telefono
  FROM
    cliente  
UNION ALL 
SELECT
    LEFT(CONCAT_WS(' ',apellido1,apellido2),1) AS inicial,
    LPAD(pk_empleado,4,'0') AS id,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS contacto,
    'cliente' AS tipo,
    o.telefono AS telefono
  FROM
    empleado e
  INNER JOIN
    oficina o
  ON
    e.fk_oficina = o.pk_oficina;

CREATE OR REPLACE VIEW
    vistas_contactos AS
SELECT 
    LEFT(apellido_contacto,1) AS inicial,
    LPAD(pk_cliente,4,'0') AS id,
    CONCAT_WS(' ',nombre_contacto,apellido_contacto) AS contacto, 
    'empleado' AS tipo,
    telefono AS telefono
  FROM
    cliente  
UNION ALL 
SELECT
    LEFT(CONCAT_WS(' ',apellido1,apellido2),1) AS inicial,
    LPAD(pk_empleado,4,'0') AS id,
    CONCAT_WS(' ',nombre,apellido1,apellido2) AS contacto,
    'cliente' AS tipo,
    o.telefono AS telefono
  FROM
    empleado e
  INNER JOIN
    oficina o
  ON
    e.fk_oficina = o.pk_oficina;

SELECT 
    *
  FROM
    vistas_contactos;
  
/*
2. Usando el campo fk_cliente y una de las consultas de operaciones de conjunto (UNION,
INTERCEPT, EXCEPT), genera una lista de códigos de clientes que hayan hecho pedidos que
estén entregados y no tengan pagos. Guarda esta consulta como una vista con el
nombre clientes_morosos.*/

CREATE OR REPLACE VIEW
    clientes_morosos AS
SELECT
    fk_cliente
  FROM
    pedido
  WHERE
    estado = 'Entregado'
EXCEPT
SELECT
    fk_cliente
  FROM
    pago;

SELECT
    *
  FROM
    clientes_morosos;

/*
3. Usa la vista clientes_morosos junto con un INNER JOIN para mostrar los datos de los
clientes sin pagos.*/

SELECT
    c.pk_cliente,
    c.nombre_cliente,
    c.nombre_contacto,
    c.apellido_contacto,
    c.telefono,
    c.fax,
    c.linea_direccion1,
    c.linea_direccion2,
    c.ciudad,
    c.region,
    c.pais,
    c.codigo_postal
  FROM
    cliente c
  INNER JOIN
    clientes_morosos cm
  ON
    cm.fk_cliente = c.pk_cliente;

/*
4. Repite los puntos 2 y 3 para tener la lista de clientes con pagos. Al generar la lista de
clientes que hayan pagado (equivalente al punto 3) indica la fecha del pago y el importe. */

CREATE OR REPLACE VIEW
    clientes_al_dia AS
SELECT
    fk_cliente
  FROM
    pedido
  WHERE
    estado = 'Entregado'
INTERSECT -- El analizador sintáctico que usa Workbench para subrayar en rojo es antiguo y no conoce esta palabra, así que la marca como error aunque el servidor la ACEPTA.
SELECT
    fk_cliente
  FROM
    pago;

SELECT
    *
  FROM
    clientes_al_dia;

SELECT
    c.pk_cliente,
    c.nombre_cliente,
    c.nombre_contacto,
    c.apellido_contacto,
    c.telefono,
    c.fax,
    c.linea_direccion1,
    c.linea_direccion2,
    c.ciudad,
    c.region,
    c.pais,
    c.codigo_postal,
    pa.fecha_pago,
    pa.total
  FROM
    cliente c
  INNER JOIN
    clientes_al_dia cd
  ON
    cd.fk_cliente = c.pk_cliente
  INNER JOIN
   pago pa
  ON
   cd.fk_cliente = pa.fk_cliente;






