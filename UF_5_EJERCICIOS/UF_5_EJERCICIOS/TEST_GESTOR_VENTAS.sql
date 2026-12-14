-- PAGO

USE jardineria;

START TRANSACTION;

UPDATE pago
SET forma_pago = forma_pago
ORDER BY id_transaccion
LIMIT 1;

-- Deshacemos la prueba
ROLLBACK;

-- PEDIDO

USE jardineria;

START TRANSACTION;

UPDATE pedido
SET estado = estado
ORDER BY pk_pedido
LIMIT 1;

ROLLBACK;

-- CLIENTE

USE jardineria;

-- Intento cambiar un dato en cliente
-- Pongo el mismo valor para no cambiar nada de verdad
UPDATE cliente
SET nombre_cliente = nombre_cliente
WHERE codigo_cliente = 1;

-- Se comprueba que no tiene los permisos respectivos