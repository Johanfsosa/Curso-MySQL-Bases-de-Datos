USE nomina;

SELECT
    *
  FROM
    cargo;

SELECT
    *
  FROM
    departamento;

SELECT
    *
  FROM
    empleado;

SHOW CREATE TABLE empleado;


CREATE TRIGGER
    aumento_sueldo
  BEFORE INSERT ON
    empleado
  FOR EACH ROW
    SET NEW.sueldo = NEW.sueldo * 1.10;

INSERT INTO empleado (nombre,apellido, sexo, fecha_nacimiento,estado_civil,hijos,fk_cargo,fk_departamento,fecha_contrato,sueldo,num_sso) 
VALUES 
('Johan','Francisco','Hombre','1985-09-22','Soltero',0,8,2,'2026-12-03',80000,'NULL');


SELECT
    *
  FROM
    empleado;

DROP TABLE IF EXISTS registro_empleado;

-- CREACION DE UNA TABLA DE REGISTRO 

CREATE TABLE registro_empleado (
    id_registro INT PRIMARY KEY AUTO_INCREMENT,
    nombre_empleado VARCHAR(50) NOT NULL,
    sueldo_inicial DECIMAL(10,2) NOT NULL,
    fecha_entrada DATETIME
);

DROP TRIGGER IF EXISTS registro_nuevo_empleado;

-- CREACION DEL DISPARADOR (TRIGGER)
CREATE TRIGGER
    registro_nuevo_empleado
  AFTER INSERT ON
    empleado
  FOR EACH ROW
    INSERT INTO registro_empleado (
    nombre_empleado,
    sueldo_inicial,
    fecha_entrada
    )
   VALUES (NEW.nombre, NEW.sueldo, NOW());

INSERT INTO empleado (nombre,apellido, sexo, fecha_nacimiento,estado_civil,hijos,fk_cargo,fk_departamento,fecha_contrato,sueldo,num_sso) 
VALUES 
('Mauricio','Sosa','Hombre','1985-09-22','Soltero',0,2,1,'2026-12-02',1200000,NULL);

SELECT * FROM registro_empleado;

SHOW CREATE TRIGGER registro_nuevo_empleado;

USE nomina;

SELECT * FROM empleado
WHERE nombre = 'Mauricio';

-- 1. Borro los 6 de empleado, que se crearon erradamente
DELETE FROM empleado
WHERE pk_empleado IN (69, 70, 71, 72, 73, 74);

-- 2. Borro los 6 del cuaderno
DELETE FROM registro_empleado
WHERE nombre_empleado = 'Mauricio';