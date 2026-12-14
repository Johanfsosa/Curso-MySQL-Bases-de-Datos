-- =====================================================================
-- 09 - FUNCIONES UDF (2, definidas por el alumno, no de MySQL)
-- Proyecto: recarga_ev | Autor: Johan Francisco
-- =====================================================================
-- UDF 1: fn_puntos_por_1000_bev(id_provincia)
--   Devuelve el indicador KPI1 del proyecto: puntos de carga por cada
--   1.000 BEV en esa provincia. NULL si la provincia no tiene parque BEV.
--   Se usa en consultas y en vistas, para no repetir la formula.

-- UDF 2: fn_categoria_potencia(potencia_kw)
--   Devuelve la categoria de negocio de un punto segun su potencia,
--   la misma que usa la 1a presentacion:
--   Lenta <=7.4 | Semi-rapida <=22 | Rapida <=60 |
--   Ultrarrapida <=200 | Mega >200
--   Es DETERMINISTIC: mismo input, mismo output, no toca tablas.
-- =====================================================================
USE recarga_ev;

DROP FUNCTION IF EXISTS fn_puntos_por_1000_bev;

DELIMITER $$

-- ---------- UDF 1 ----------

CREATE FUNCTION fn_puntos_por_1000_bev(p_id_provincia TINYINT UNSIGNED)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_bev INT UNSIGNED;
  DECLARE v_puntos INT UNSIGNED;

  SELECT parque_ev INTO v_bev FROM provincias WHERE id_provincia = p_id_provincia;
  IF v_bev IS NULL OR v_bev = 0 THEN RETURN NULL; END IF;

  SELECT COUNT(pc.id_punto) INTO v_puntos
  FROM estaciones e JOIN puntos_carga pc ON pc.id_estacion = e.id_estacion
  WHERE e.id_provincia = p_id_provincia;

  RETURN ROUND(v_puntos * 1000.0 / v_bev, 2);
END;

DELIMITER ;

-- ---------- UDF 2 ----------
DROP FUNCTION IF EXISTS fn_categoria_potencia;

DELIMITER $$

CREATE FUNCTION fn_categoria_potencia(p_potencia DECIMAL(8,2))
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
  IF p_potencia IS NULL OR p_potencia <= 0 THEN RETURN 'Sin dato'; END IF;
  IF p_potencia <= 7.4 THEN RETURN 'Lenta'; END IF;
  IF p_potencia <= 22 THEN RETURN 'Semi-rapida'; END IF;
  IF p_potencia <= 60 THEN RETURN 'Rapida'; END IF;
  IF p_potencia <= 200 THEN RETURN 'Ultrarrapida'; END IF;
  RETURN 'Mega';
END;

DELIMITER ;

-- ---------- VERIFICACION ----------

SELECT id_provincia, nombre, parque_ev,
       fn_puntos_por_1000_bev(id_provincia) AS puntos_por_1000_bev
FROM provincias WHERE id_provincia IN (8, 28, 42);

SELECT fn_categoria_potencia(7.4) AS p1, fn_categoria_potencia(22) AS p2,
       fn_categoria_potencia(50) AS p3, fn_categoria_potencia(150) AS p4,
       fn_categoria_potencia(350) AS p5;

-- Lenta | Semi-rapida | Rapida | Ultrarrapida | Mega
-- UDF 2: cuantos puntos hay por categoria
SELECT fn_categoria_potencia(potencia_kw) AS categoria, COUNT(*) AS num_puntos
FROM puntos_carga GROUP BY categoria ORDER BY num_puntos DESC;
