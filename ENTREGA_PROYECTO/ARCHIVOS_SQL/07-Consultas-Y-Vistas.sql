-- =====================================================================
-- PASO 03 - 10 CONSULTAS + 3 VISTAS
-- Proyecto: recarga_ev | Autor: Johan Francisco
-- =====================================================================

USE recarga_ev;

-- 1) CONSULTA SIMPLE: top 10 provincias con mas BEV

SELECT codigo_ine, nombre, parque_ev AS bev_2025
FROM provincias
WHERE parque_ev IS NOT NULL
ORDER BY parque_ev DESC
LIMIT 10;

-- 2) CONSULTA SIMPLE CON FILTRO: puntos con potencia alta
-- Muestra los 20 puntos mas potentes, con su estado.
SELECT codigo_punto, tipo_conector, potencia_kw, estado
FROM puntos_carga
WHERE potencia_kw >= 100
ORDER BY potencia_kw DESC
LIMIT 20;

-- 3) INNER JOIN: estaciones con su provincia y su operador
-- Une 3 tablas: estaciones + provincias + operadores.
SELECT e.codigo_estacion, e.nombre AS estacion,
       pr.nombre AS provincia, o.nombre_empresa AS operador
FROM estaciones e
INNER JOIN provincias pr ON pr.id_provincia = e.id_provincia
INNER JOIN operadores o ON o.id_operador = e.id_operador
ORDER BY pr.nombre, e.nombre
LIMIT 20;

-- 4) LEFT JOIN: operadores con y sin estaciones
-- LEFT JOIN sirve para ver tambien los operadores que NO tienen estaciones.
-- Funcion: COUNT() y COALESCE() para que el 0 salga como 0 y no como NULL.
SELECT o.nombre_empresa AS operador,
       COUNT(e.id_estacion) AS num_estaciones,
       COALESCE(AVG(pc.potencia_kw), 0) AS potencia_media_kw_coalesce
FROM operadores o
LEFT JOIN estaciones e ON e.id_operador = o.id_operador
LEFT JOIN puntos_carga pc ON pc.id_estacion = e.id_estacion
GROUP BY o.id_operador, o.nombre_empresa
ORDER BY num_estaciones DESC
LIMIT 20;

-- 5) AGREGADO POR PROVINCIA: puntos, BEV y puntos por cada 1000 BEV
-- Funciones: COUNT(), SUM(), ROUND(), COALESCE().
-- Este es el indicador clave del proyecto: cuantos puntos hay por cada 1000 BEV.
SELECT pr.nombre AS provincia,
       pr.parque_ev AS bev,
       COUNT(pc.id_punto) AS num_puntos,
       ROUND(COUNT(pc.id_punto) * 1000.0 / NULLIF(pr.parque_ev, 0), 2) AS puntos_por_1000_bev
FROM provincias pr
LEFT JOIN estaciones e ON e.id_provincia = pr.id_provincia
LEFT JOIN puntos_carga pc ON pc.id_estacion = e.id_estacion
GROUP BY pr.id_provincia, pr.nombre, pr.parque_ev
HAVING num_puntos > 0
ORDER BY puntos_por_1000_bev DESC
LIMIT 15;

-- 6) AGREGADO POR CONECTOR: cuantos puntos y potencia media por tipo
-- Funciones: COUNT(), AVG(), ROUND().
SELECT tipo_conector,
       COUNT(*) AS num_puntos,
       ROUND(AVG(potencia_kw), 1) AS potencia_media_kw
FROM puntos_carga
GROUP BY tipo_conector
ORDER BY num_puntos DESC;

-- 7) SUBCONSULTA / CTE: provincias por encima de la media de BEV
-- CTE (WITH): primero calcula la media, luego filtra con ella.
-- Funcion: AVG().
WITH media_bev AS (
    SELECT AVG(parque_ev) AS media FROM provincias WHERE parque_ev IS NOT NULL
)
SELECT pr.nombre AS provincia, pr.parque_ev AS bev,
       media_bev.media AS media_espana
FROM provincias pr
CROSS JOIN media_bev
WHERE pr.parque_ev > media_bev.media
ORDER BY pr.parque_ev DESC;

-- 8) SUBCONSULTA: puntos de la provincia con mas BEV (Madrid)

SELECT pc.codigo_punto, pc.tipo_conector, pc.potencia_kw, pc.estado
FROM puntos_carga pc
INNER JOIN estaciones e ON e.id_estacion = pc.id_estacion
WHERE e.id_provincia = (
    SELECT id_provincia FROM provincias
    ORDER BY parque_ev DESC LIMIT 1
)
ORDER BY pc.potencia_kw DESC
LIMIT 20;

-- 9) WINDOW FUNCTION: ranking de provincias por BEV dentro de cada comunidad
-- Funcion: RANK() OVER (PARTITION BY ... ORDER BY ...).
-- Sin Window Function habria que hacer una subconsulta por comunidad.
SELECT ca.nombre AS comunidad, pr.nombre AS provincia, pr.parque_ev AS bev,
       RANK() OVER (PARTITION BY pr.id_comunidad ORDER BY pr.parque_ev DESC) AS ranking_en_comunidad
FROM provincias pr
INNER JOIN comunidades_autonomas ca ON ca.id_comunidad = pr.id_comunidad
WHERE pr.parque_ev IS NOT NULL
ORDER BY ca.nombre, ranking_en_comunidad;

-- 10) SESIONES: resumen por mes + energia total + sesion media
-- Funciones: YEAR(), MONTH(), DATE_FORMAT(), COUNT(), SUM(), AVG(), ROUND(), CONCAT().

SELECT mes, num_sesiones, kwh_total, kwh_media_por_sesion,
       CONCAT(num_sesiones, ' sesiones en ', mes) AS resumen
FROM (
    SELECT DATE_FORMAT(fecha_inicio, '%Y-%m') AS mes,
           COUNT(*) AS num_sesiones,
           ROUND(SUM(kwh), 2) AS kwh_total,
           ROUND(AVG(kwh), 2) AS kwh_media_por_sesion
    FROM sesiones_carga
    GROUP BY DATE_FORMAT(fecha_inicio, '%Y-%m')
) AS resumen_mensual
ORDER BY mes;

-- =====================================================================
-- VISTAS (3)
-- =====================================================================

-- VISTA 1: resumen por provincia (la vista principal del proyecto)
DROP VIEW IF EXISTS v_resumen_provincia;
CREATE VIEW v_resumen_provincia AS
SELECT pr.codigo_ine, pr.nombre AS provincia, ca.nombre AS comunidad,
       pr.poblacion_ine, pr.parque_ev AS bev_2025,
       COUNT(DISTINCT e.id_estacion) AS num_estaciones,
       COUNT(pc.id_punto) AS num_puntos,
       ROUND(COUNT(pc.id_punto) * 1000.0 / NULLIF(pr.parque_ev, 0), 2) AS puntos_por_1000_bev
FROM provincias pr
INNER JOIN comunidades_autonomas ca ON ca.id_comunidad = pr.id_comunidad
LEFT JOIN estaciones e ON e.id_provincia = pr.id_provincia
LEFT JOIN puntos_carga pc ON pc.id_estacion = e.id_estacion
GROUP BY pr.id_provincia, pr.codigo_ine, pr.nombre, ca.nombre,
         pr.poblacion_ine, pr.parque_ev;

-- VISTA 2: resumen por operador
DROP VIEW IF EXISTS v_resumen_operador;
CREATE VIEW v_resumen_operador AS
SELECT o.nombre_empresa AS operador,
       COUNT(DISTINCT e.id_estacion) AS num_estaciones,
       COUNT(pc.id_punto) AS num_puntos,
       ROUND(AVG(pc.potencia_kw), 1) AS potencia_media_kw
FROM operadores o
LEFT JOIN estaciones e ON e.id_operador = o.id_operador
LEFT JOIN puntos_carga pc ON pc.id_estacion = e.id_estacion
GROUP BY o.id_operador, o.nombre_empresa;

-- VISTA 3: detalle de puntos, lista para consultar y para el lector
DROP VIEW IF EXISTS v_detalle_puntos;
CREATE VIEW v_detalle_puntos AS
SELECT pc.codigo_punto, pc.tipo_conector, pc.potencia_kw, pc.estado,
       e.nombre AS estacion, pr.nombre AS provincia, o.nombre_empresa AS operador
FROM puntos_carga pc
INNER JOIN estaciones e ON e.id_estacion = pc.id_estacion
INNER JOIN provincias pr ON pr.id_provincia = e.id_provincia
INNER JOIN operadores o ON o.id_operador = e.id_operador;

-- VERIFICACION: usamos las vistas como si fueran tablas
SELECT * FROM v_resumen_provincia ORDER BY puntos_por_1000_bev DESC LIMIT 10;
SELECT * FROM v_resumen_operador ORDER BY num_puntos DESC LIMIT 10;
SELECT * FROM v_detalle_puntos ORDER BY potencia_kw DESC LIMIT 10;
SELECT COUNT(*) AS filas_v_resumen_provincia FROM v_resumen_provincia;
SELECT COUNT(*) AS filas_v_resumen_operador FROM v_resumen_operador;
