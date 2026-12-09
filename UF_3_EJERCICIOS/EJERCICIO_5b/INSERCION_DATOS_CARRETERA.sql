USE CARRETERA;

-- 1. CARRETERA: 5 carreteras

INSERT INTO CARRETERA 
(CODIGO_CARRETERA, NOMBRE_CARRETERA, NIVEL, TITULARIDAD, ACCESO_CONTROLADO, TIPO_DE_VIA, DOBLE_CALZADA, PREFIJO, COLOR, SENAL, OBSERVACIONES) VALUES
('A-7', 'Autovía del Mediterráneo', 1, 'ESTATAL', TRUE, 'AUTOVIA', TRUE, 'A', 'Azul', 'A-7', 'Tramo costero'),
('AP-7', 'Autopista del Mediterráneo', 1, 'ESTATAL', TRUE, 'AUTOPISTA', TRUE, 'AP', 'Azul', 'AP-7', 'De peaje'),
('N-340', 'Carretera Nacional 340', 2, 'ESTATAL', FALSE, 'CONVENCIONAL', FALSE, 'N', 'Rojo', 'N-340', 'Tramo antiguo'),
('C-25', 'Eix Transversal', 2, 'AUTONOMICA', FALSE, 'MULTICARRIL', FALSE, 'C', 'Naranja', 'C-25', 'Conecta Girona con Lleida'),
('A-2', 'Autovía del Nordeste', 1, 'ESTATAL', TRUE, 'AUTOVIA', TRUE, 'A', 'Azul', 'A-2', 'Madrid - Barcelona');

-- 2. PROVINCIA:
-- El ID es AUTO_INCREMENT, así que no lo pongo, se pone solo: 1, 2, 3, 4, 5, 6
INSERT INTO PROVINCIA (NOMBRE_PROVINCIA) VALUES
('Girona'),
('Barcelona'),
('Tarragona'),
('Lleida'),
('Valencia'),
('Madrid');

-- 3. COMUNIDAD_AUTONOMA:
-- ID también AUTO_INCREMENT: 1, 2, 3
INSERT INTO COMUNIDAD_AUTONOMA (NOMBRE_COMUNIDAD) VALUES
('Catalunya'),
('Comunitat Valenciana'),
('Comunidad de Madrid');

-- 4. COMUNIDAD_AUTONOMA_PROVINCIA:

INSERT INTO COMUNIDAD_AUTONOMA_PROVINCIA 
(ID_COMUNIDAD_AUTONOMA, ID_PROVINCIA) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(2, 5),
(3, 6);

-- 5. TRAMO:
--     KM_FINAL siempre es mayor que KM_INICIAL
INSERT INTO TRAMO 
(CODIGO_TRAMO, VELOCIDAD_LIMITE, TIPO_DE_TERRENO, ENTORNO, KM_INICIAL_TRAMO, KM_FINAL_TRAMO, NUMERO_CARRILES_SENTIDO, CODIGO_CARRETERA, OBSERVACIONES) VALUES
('A-7_T01', 120, 'PLANO', 'EXTRAURBANO', 0.00, 50.00, 2, 'A-7', 'Girona - Figueres'),
('A-7_T02', 100, 'CUESTA SUBIDA', 'EXTRAURBANO', 50.00, 90.00, 2, 'A-7', 'Tramo con pendiente'),
('AP-7_T01', 120, 'PLANO', 'EXTRAURBANO', 0.00, 40.00, 3, 'AP-7', 'Girona - Barcelona'),
('N-340_T01', 90, 'PLANO', 'TRAVESIA', 100.00, 130.00, 1, 'N-340', 'Pasa por pueblo'),
('C-25_T01', 100, 'CUESTA ABAJO', 'EXTRAURBANO', 0.00, 60.00, 1, 'C-25', 'Girona - Vic'),
('A-2_T01', 120, 'PLANO', 'URBANO', 200.00, 230.00, 2, 'A-2', 'Entrada a Madrid');

-- 6. TRAMO_PROVINCIA: 6 filas
-- Los KM tienen que estar dentro del tramo. Ej: A-7_T01 va de 0 a 50, así que su tramo en Girona va de 0 a 50.
INSERT INTO TRAMO_PROVINCIA 
(CODIGO_TRAMO, ID_PROVINCIA, KM_INICIO_PROVINCIA, KM_FIN_PROVINCIA) VALUES
('A-7_T01', 1, 0.00, 50.00),
('A-7_T02', 1, 50.00, 90.00),
('AP-7_T01', 1, 0.00, 25.00),
('AP-7_T01', 2, 25.00, 40.00),
('N-340_T01', 3, 100.00, 130.00),
('C-25_T01', 1, 0.00, 60.00),
('A-2_T01', 6, 200.00, 230.00);

-- 7. CONFLUYE:
-- KM_CONFLUYE tiene que estar dentro del tramo también
INSERT INTO CONFLUYE 
(CODIGO_TRAMO, ID_PROVINCIA, KM_CONFLUYE) VALUES
('A-7_T01', 1, 25.00),
('A-7_T02', 1, 70.00),
('AP-7_T01', 2, 30.00),
('N-340_T01', 3, 115.00),
('C-25_T01', 1, 30.00);

SHOW TABLES;

SELECT * FROM CARRETERA;
SELECT * FROM TRAMO;
SELECT * FROM PROVINCIA;
SELECT * FROM COMUNIDAD_AUTONOMA;
SELECT * FROM COMUNIDAD_AUTONOMA_PROVINCIA;
SELECT * FROM TRAMO_PROVINCIA;
SELECT * FROM CONFLUYE;