CREATE DATABASE IF NOT EXISTS tienda;

USE tienda;

DROP TABLE IF EXISTS producto;
DROP TABLE IF EXISTS fabricante;

-- TABLA PADRE: FABRICANTE
CREATE TABLE fabricante (
    id_fabricante INT PRIMARY KEY AUTO_INCREMENT, -- Se pone solo: 1, 2, 3...
    nombre_fabricante VARCHAR(100) NOT NULL UNIQUE -- No se puede repetir el nombre
);

-- TABLA HIJA: PRODUCTO
CREATE TABLE producto (
    id_producto INT PRIMARY KEY AUTO_INCREMENT, -- Se pone solo: 1, 2, 3...
    nombre_producto VARCHAR(50) NOT NULL UNIQUE, -- No se puede repetir el nombre del producto
    precio DECIMAL(10,2) NOT NULL, -- Con decimales, para 86.99, 120.00...
    id_fabricante INT NOT NULL, -- Clave foránea, SIN UNIQUE (un fabricante puede tener muchos productos)
    FOREIGN KEY (id_fabricante) REFERENCES fabricante (id_fabricante)
);

-- TRIGGER: Para pasar el nombre del fabricante a mayúsculas
DROP TRIGGER IF EXISTS modificador_nombre;

CREATE TRIGGER 
    modificador_nombre
  BEFORE INSERT ON 
    fabricante
  FOR EACH ROW
    SET NEW.nombre_fabricante = UPPER(NEW.nombre_fabricante);

-- INSERTANDO DATOS EN LA TABLE fabricante
INSERT INTO fabricante (nombre_fabricante) VALUES
('Asus'),
('Lenovo'),
('Hewlett-Packard'),
('Samsung'),
('Seagate'),
('Crucial'),
('Gigabyte'),
('Huawei'),
('Xiaomi');

SELECT 
    *
  FROM
    fabricante;

-- PROBANDO EL TRIGGER con un valor nuevo
INSERT INTO fabricante (nombre_fabricante) VALUES 
('johan'); 

SELECT 
    *
  FROM
    fabricante;
 
-- INSERTAMOS DATOS EN LA TABLA producto
INSERT INTO producto (nombre_producto, precio, id_fabricante) VALUES
('Disco duro SATA3 1TB', 86.99, 5),
('Memoria RAM DDR4 8GB', 120.00, 6),
('Disco SSD 1 TB', 150.99, 4),
('GeForce GTX 1050Ti', 185.00, 7),
('GeForce GTX 1080 Xtreme', 755.00, 6),
('Monitor 24 LED Full HD', 202.00, 1),
('Monitor 27 LED Full HD', 245.91, 1),
('Portátil Yoga 520', 559.00, 2),
('Portátil Ideapad 320', 444.00, 2),
('Impresora HP Deskjet 3720', 59.99, 3),
('Impresora HP Laserjet Pro M26nw', 180.00, 3);

UPDATE producto
SET id_fabricante = 10
WHERE id_producto = 11;

/*
SHOW CREATE TABLE producto;
SHOW CREATE TABLE fabricante;*/


/*
4. Los fabricantes ASUS, LENOVO y SAMSUNG han subido los precios en un 15% mientras
que el resto de fabricantes, lo han subido en un 20%. Utilizando UPDATE, actualiza el
precio de sus productos. Pista: utilizar la cláusula IN (revisar diapositivas de CRUD) */

-- 15%
UPDATE 
    producto
SET
    precio = precio * 1.15
WHERE
    id_fabricante IN (1,2,4);

-- 20%

UPDATE 
    producto
SET
    precio = precio * 1.20
WHERE
    id_fabricante NOT IN (1,2,4);
   

SELECT * FROM fabricante;
SELECT * FROM producto;