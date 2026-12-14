-- =====================================================================
-- PASO 02 / FASE 3 - SESIONES_CARGA + HISTORICO_ESTADO_PUNTO
-- Proyecto: recarga_ev | Autor: Johan Francisco
-- =====================================================================
-- RESPUESTA A LA PREGUNTA CLAVE, LEER ANTES DE EJECUTAR:
-- - Las sesiones NO se pueden descargar de ninguna fuente abierta.
--   RIPREE, DGT, Datos.gob.es, DGT-NAP y Open Charge Map publican
--   ESTACIONES y PUNTOS (donde cargar), pero NO publican SESIONES
--   (quien cargo, cuantos kWh, cuanto duro, cuanto costo).
--   Las sesiones son datos operativos/privados de cada operador (CPO),
--   no son datos abiertos. Por eso la tabla sesiones_carga ya dice en su
--   comentario: "datos simulados: no hay fuente abierta".

--   1) HISTORICO: NO simulado, DERIVADO de tus datos reales.
--      1 fila por punto real, con su estado real de puntos_carga,
--      fecha fija 2025-01-01 y fuente = 'RIPREE'.
--      LIMITACION HONESTA: es UNA sola foto (1 snapshot), NO una serie temporal.
--      Como en 04 todos los puntos quedan estado='Desconocido' (estatus RIPREE vacio),
--      el historico tambien es todo 'Desconocido'. Con ESTOS datos NO se puede medir
--      H2 (% NoOperativo por operador/provincia) ni % tiempo NoOperativo.
--      Para eso haria falta una 2a descarga RIPREE con estatus real, que hoy no existe.
--      NO inventar estados distintos para fingir una serie.
--   2) SESIONES: SIMULADO, pero COHERENTE con tus datos reales:
--      solo puntos que EXISTEN en puntos_carga, solo 100 puntos de
--      muestra x 5 sesiones = 500 sesiones, fechas en FEBRERO DE 2025 (2025-02-01 a 2025-02-28),

-- =====================================================================
USE recarga_ev;

-- Limpieza previa, para poder re-ejecutar sin duplicar
SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM sesiones_carga;
DELETE FROM historico_estado_punto;
ALTER TABLE sesiones_carga AUTO_INCREMENT = 1;
ALTER TABLE historico_estado_punto AUTO_INCREMENT = 1;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------
-- 1) HISTORICO_ESTADO_PUNTO:
-- ---------------------------------------------------------------------
INSERT INTO historico_estado_punto (id_punto, fecha_check, estado, fuente)
SELECT id_punto, '2025-01-01 08:00:00', estado, 'RIPREE'
FROM puntos_carga;

-- ---------------------------------------------------------------------
-- 2) SESIONES_CARGA: 100 puntos x 5 sesiones = 500 sesiones simuladas
-- CORRECCION del error ck_sesion_fechas:

-- - kWh = potencia_kw * (minutos/60) * factor 0.6-0.9, redondeado a 2 decimales.
--   Ejemplo: punto 50 kW, 60 min, factor 0.8 -> 40.00 kWh.
-- - fecha_fin = fecha_inicio + duracion, cumple CHECK fecha_fin > fecha_inicio.
-- - coste_total = kWh * tarifa_simulada, segun potencia (ver CASE abajo).
--   Se documenta como tarifa simulada, no como precio real del punto.
-- ---------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS tmp_sesiones_calc;
CREATE TEMPORARY TABLE tmp_sesiones_calc AS
WITH RECURSIVE nums(n) AS (
    SELECT 0 UNION ALL SELECT n + 1 FROM nums WHERE n < 4
),
puntos_muestra AS (
    SELECT id_punto, potencia_kw
    FROM puntos_carga
    ORDER BY RAND()
    LIMIT 100 -- AVISO: RAND() sin semilla = muestra NO reproducible. Cada ejecucion da otros 100 puntos.
    -- Se acepta porque es muestra simulada, pero los conteos (500) si son reproducibles.
)
SELECT
    pm.id_punto AS id_punto,
    pm.potencia_kw AS potencia_kw,
    TIMESTAMP(
        DATE_ADD('2025-02-01', INTERVAL FLOOR(RAND() * 28) DAY),
        MAKETIME(6 + FLOOR(RAND() * 16), FLOOR(RAND() * 60), 0)
    ) AS fecha_inicio,
    30 + FLOOR(RAND() * 91) AS minutos,
    0.6 + RAND() * 0.3 AS factor,
    -- TARIFA SIMULADA por kWh, segun potencia del punto.
    -- Referencia: tarifas publicas Iberdrola | bp pulse en Espana.
    -- No es el precio real de cada punto (sin pago declarado), es la
    -- tarifa simulada que usa este proyecto para calcular coste_total.
    CASE
        WHEN pm.potencia_kw <= 7.4 THEN 0.35
        WHEN pm.potencia_kw <= 22 THEN 0.39
        WHEN pm.potencia_kw <= 60 THEN 0.45
        WHEN pm.potencia_kw <= 200 THEN 0.60
        ELSE 0.67
    END AS tarifa_eur_kwh
FROM puntos_muestra pm
CROSS JOIN nums;

INSERT INTO sesiones_carga (id_punto, fecha_inicio, fecha_fin, kwh, coste_total)
SELECT
    id_punto,
    fecha_inicio,
    DATE_ADD(fecha_inicio, INTERVAL minutos MINUTE) AS fecha_fin,
    ROUND(potencia_kw * (minutos / 60) * factor, 2) AS kwh,
    ROUND(ROUND(potencia_kw * (minutos / 60) * factor, 2) * tarifa_eur_kwh, 2) AS coste_total
FROM tmp_sesiones_calc;

DROP TEMPORARY TABLE IF EXISTS tmp_sesiones_calc;


-- ---------------------------------------------------------------------
-- VERIFICACION DEL PASO 02
-- Esperado: historico 36752, sesiones 500, sesiones con coste > 0 = 500,
-- sesiones con coste = 0 = 0 (ya no hay sesiones gratis, el precio se simula),
-- sesiones con kWh <= 0 = 0, sesiones con fin <= inicio = 0.
-- ---------------------------------------------------------------------


SELECT 'historico_estado_punto' AS tabla, COUNT(*) AS filas FROM historico_estado_punto
UNION ALL SELECT 'sesiones_carga', COUNT(*) FROM sesiones_carga;
SELECT COUNT(*) AS sesiones_coste_mayor_0 FROM sesiones_carga WHERE coste_total > 0;
SELECT COUNT(*) AS sesiones_coste_igual_0 FROM sesiones_carga WHERE coste_total = 0;
SELECT COUNT(*) AS sesiones_kwh_invalido FROM sesiones_carga WHERE kwh <= 0;
SELECT COUNT(*) AS sesiones_fechas_invalidas FROM sesiones_carga WHERE fecha_fin <= fecha_inicio;
SELECT COUNT(*) AS sesiones_sin_punto_real FROM sesiones_carga s
LEFT JOIN puntos_carga p ON p.id_punto = s.id_punto WHERE p.id_punto IS NULL;
SELECT id_punto, fecha_inicio, fecha_fin, kwh, coste_total FROM sesiones_carga ORDER BY fecha_inicio LIMIT 10;
SELECT MIN(fecha_inicio) AS primera_sesion, MAX(fecha_inicio) AS ultima_sesion FROM sesiones_carga; 
SELECT COUNT(DISTINCT id_punto) AS puntos_con_sesiones FROM sesiones_carga; 
