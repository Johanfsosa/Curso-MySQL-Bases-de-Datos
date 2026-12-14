-- DATOS DE REFERENCIA - COMUNIDADES (19) Y PROVINCIAS (52)
-- id explicito = orden INE (01 Alava ... 52 Melilla). Se inserta explicito para que codigo_ine, id y orden coincidan.
-- Poblacion: INE, Padron oficial a 1 de enero de 2025 (BOE-A-2025-25362, Real Decreto 1117/2025). anio_poblacion = 2025

USE recarga_ev;
SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM provincias;
DELETE FROM comunidades_autonomas;
ALTER TABLE provincias AUTO_INCREMENT = 1;
ALTER TABLE comunidades_autonomas AUTO_INCREMENT = 1;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------- COMUNIDADES_AUTONOMAS (19) ----------
INSERT INTO comunidades_autonomas (id_comunidad, codigo, nombre) VALUES
(1, 'AN', 'Andalucía'),
(2, 'AR', 'Aragón'),
(3, 'AS', 'Asturias, Principado de'),
(4, 'IB', 'Balears, Illes'),
(5, 'CN', 'Canarias'),
(6, 'CB', 'Cantabria'),
(7, 'CL', 'Castilla y León'),
(8, 'CM', 'Castilla-La Mancha'),
(9, 'CT', 'Cataluña'),
(10, 'VC', 'Comunitat Valenciana'),
(11, 'EX', 'Extremadura'),
(12, 'GA', 'Galicia'),
(13, 'MD', 'Madrid, Comunidad de'),
(14, 'MC', 'Murcia, Región de'),
(15, 'NA', 'Navarra, Comunidad Foral de'),
(16, 'PV', 'País Vasco'),
(17, 'RI', 'Rioja, La'),
(18, 'CE', 'Ceuta'),
(19, 'ML', 'Melilla');

-- ---------- PROVINCIAS (52) ----------
INSERT INTO provincias (id_provincia, codigo_ine, nombre, id_comunidad, poblacion_ine, anio_poblacion, parque_ev, anio_parque_ev) VALUES
(1, '01', 'Álava', 16, 342161, 2025, NULL, NULL),
(2, '02', 'Albacete', 8, 390406, 2025, NULL, NULL),
(3, '03', 'Alicante', 10, 2030037, 2025, NULL, NULL),
(4, '04', 'Almería', 1, 773577, 2025, NULL, NULL),
(5, '05', 'Ávila', 7, 159887, 2025, NULL, NULL),
(6, '06', 'Badajoz', 11, 663886, 2025, NULL, NULL),
(7, '07', 'Balears, Illes', 4, 1237480, 2025, NULL, NULL),
(8, '08', 'Barcelona', 9, 5983325, 2025, NULL, NULL),
(9, '09', 'Burgos', 7, 361556, 2025, NULL, NULL),
(10, '10', 'Cáceres', 11, 387752, 2025, NULL, NULL),
(11, '11', 'Cádiz', 1, 1257041, 2025, NULL, NULL),
(12, '12', 'Castellón', 10, 627173, 2025, NULL, NULL),
(13, '13', 'Ciudad Real', 8, 494407, 2025, NULL, NULL),
(14, '14', 'Córdoba', 1, 772153, 2025, NULL, NULL),
(15, '15', 'Coruña, A', 12, 1135612, 2025, NULL, NULL),
(16, '16', 'Cuenca', 8, 198216, 2025, NULL, NULL),
(17, '17', 'Girona', 9, 832026, 2025, NULL, NULL),
(18, '18', 'Granada', 1, 942618, 2025, NULL, NULL),
(19, '19', 'Guadalajara', 8, 285390, 2025, NULL, NULL),
(20, '20', 'Gipuzkoa', 16, 733365, 2025, NULL, NULL),
(21, '21', 'Huelva', 1, 535703, 2025, NULL, NULL),
(22, '22', 'Huesca', 2, 230624, 2025, NULL, NULL),
(23, '23', 'Jaén', 1, 617604, 2025, NULL, NULL),
(24, '24', 'León', 7, 446771, 2025, NULL, NULL),
(25, '25', 'Lleida', 9, 456106, 2025, NULL, NULL),
(26, '26', 'Rioja, La', 17, 327286, 2025, NULL, NULL),
(27, '27', 'Lugo', 12, 325759, 2025, NULL, NULL),
(28, '28', 'Madrid', 13, 7137031, 2025, NULL, NULL),
(29, '29', 'Málaga', 1, 1791092, 2025, NULL, NULL),
(30, '30', 'Murcia', 14, 1589138, 2025, NULL, NULL),
(31, '31', 'Navarra', 15, 683500, 2025, NULL, NULL),
(32, '32', 'Ourense', 12, 305573, 2025, NULL, NULL),
(33, '33', 'Asturias', 3, 1013529, 2025, NULL, NULL),
(34, '34', 'Palencia', 7, 158687, 2025, NULL, NULL),
(35, '35', 'Palmas, Las', 5, 1167555, 2025, NULL, NULL),
(36, '36', 'Pontevedra', 12, 946225, 2025, NULL, NULL),
(37, '37', 'Salamanca', 7, 328779, 2025, NULL, NULL),
(38, '38', 'Santa Cruz de Tenerife', 5, 1082421, 2025, NULL, NULL),
(39, '39', 'Cantabria', 6, 593964, 2025, NULL, NULL),
(40, '40', 'Segovia', 7, 158470, 2025, NULL, NULL),
(41, '41', 'Sevilla', 1, 1976624, 2025, NULL, NULL),
(42, '42', 'Soria', 7, 90234, 2025, NULL, NULL),
(43, '43', 'Tarragona', 9, 874808, 2025, NULL, NULL),
(44, '44', 'Teruel', 2, 136197, 2025, NULL, NULL),
(45, '45', 'Toledo', 8, 750815, 2025, NULL, NULL),
(46, '46', 'Valencia', 10, 2758633, 2025, NULL, NULL),
(47, '47', 'Valladolid', 7, 528841, 2025, NULL, NULL),
(48, '48', 'Bizkaia', 16, 1166816, 2025, NULL, NULL),
(49, '49', 'Zamora', 7, 165275, 2025, NULL, NULL),
(50, '50', 'Zaragoza', 2, 991991, 2025, NULL, NULL),
(51, '51', 'Ceuta', 18, 83595, 2025, NULL, NULL),
(52, '52', 'Melilla', 19, 86780, 2025, NULL, NULL);

-- ---------- VERIFICACION ----------
SELECT 'comunidades_autonomas' AS tabla, COUNT(*) AS filas FROM comunidades_autonomas
UNION ALL SELECT 'provincias', COUNT(*) FROM provincias;

SELECT * FROM comunidades_autonomas ORDER BY id_comunidad;

SELECT codigo_ine, nombre, poblacion_ine, anio_poblacion FROM provincias ORDER BY id_provincia;
