-- Ejercicio 19. Gestión de Usuarios

/*
Utilizando la Base de Datos jardinería:
Crea dos usuarios en MySQL 8.x para trabajar sobre la base de datos jardineria:


1. Usuario lector (lector_jardineria):

    o Debe poder conectarse desde localhost.
    o Solo debe tener permiso de lectura (SELECT) sobre todas las tablas de la base de datos jardineria.
    o No debe poder modificar datos ni estructura.*/

CREATE USER IF NOT EXISTS 'lector_jardineria'@'localhost'
IDENTIFIED BY '0000';

GRANT SELECT ON jardineria.* TO 'lector_jardineria'@'localhost';

FLUSH PRIVILEGES;

SHOW GRANTS FOR 'lector_jardineria'@'localhost';

/*

2. Usuario gestor de pedidos y pagos (gestor_ventas_jardineria):

    o Debe poder conectarse desde localhost.
    o Debe poder consultar (SELECT) todas las tablas de jardineria.
    o Solo debe poder insertar y actualizar (INSERT, UPDATE) registros en las tablas pedido y pago (sin permiso de borrado DELETE ni permisos administrativos o de esquema).

*/

CREATE USER IF NOT EXISTS 'gestor_ventas_jardineria'@'localhost'
IDENTIFIED BY '1111';

GRANT SELECT ON jardineria.* TO 'gestor_ventas_jardineria'@'localhost';
GRANT INSERT, UPDATE ON jardineria.pedido TO 'gestor_ventas_jardineria'@'localhost';
GRANT INSERT, UPDATE ON jardineria.pago TO 'gestor_ventas_jardineria'@'localhost';

FLUSH PRIVILEGES;

SHOW GRANTS FOR 'gestor_ventas_jardineria'@'localhost';


/*
3. Verificación

    o Comprueba los permisos asignados a ambos usuarios.
*/

SHOW GRANTS FOR 'lector_jardineria'@'localhost';
SHOW GRANTS FOR 'gestor_ventas_jardineria'@'localhost';

/*
4. Conexión

    o Crea el botón de conexión desde Workbench a ambos usuarios.*/

