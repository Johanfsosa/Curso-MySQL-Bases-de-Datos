USE SISTEMAS_DE_VUELOS;

-- El ID es AUTO_INCREMENT, se pone solo: 1, 2, 3, 4, 5

INSERT INTO PAIS (NOMBRE_PAIS) VALUES
('España'),
('Francia'),
('Reino Unido'),
('Italia'),
('Portugal');

-- TABLA 2: PASAJERO

-- Meto 5 pasajeros. El NIF es CHAR(9), tiene que tener 9 caracteres: 8 números + 1 letra

INSERT INTO PASAJERO (NIF_CIF_PASAJERO, NOMBRE) VALUES
('12345678A', 'Lucía García'),
('87654321B', 'Marco Ruiz'),
('11223344C', 'Ana López'),
('44332211D', 'Pablo Martín'),
('55667788E', 'Carmen Díaz');

-- MIRO COMO HA QUEDADO

SELECT * FROM PAIS;
SELECT * FROM PASAJERO;

-- MODIFICACION 1: UPDATE, QUE SIRVE PARA CAMBIAR UN DATO QUE YA EXISTE
-- Cambio Reino Unido por Inglaterra en PAIS

UPDATE PAIS
  SET NOMBRE_PAIS = 'Inglaterra'
  WHERE NOMBRE_PAIS = 'Reino Unido';

-- MODIFICACION 2: UPDATE EN LA OTRA TABLA
-- Añado el segundo apellido a Lucía en PASAJERO

UPDATE PASAJERO
  SET NOMBRE = 'Lucía García Pérez'
  WHERE NIF_CIF_PASAJERO = '12345678A';

-- MIRO OTRA VEZ COMO HA QUEDADO DESPUES DE LOS CAMBIOS

SELECT * FROM PAIS;
SELECT * FROM PASAJERO;