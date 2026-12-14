-- VERIFICACION TOTAL - PROYECTO RECARGA EV

USE recarga_ev;

-- 1. REFERENCIA: Comunidades_autonomas y Provincias
SELECT 'comunidades_autonomas' AS tabla, COUNT(*) AS filas FROM comunidades_autonomas
UNION ALL SELECT 'provincias', COUNT(*) FROM provincias;

-- 2. PARQUE EV:
SELECT COUNT(*) AS con_dato FROM provincias WHERE parque_ev IS NOT NULL;
SELECT COUNT(*) AS sin_dato FROM provincias WHERE parque_ev IS NULL;
SELECT SUM(parque_ev) AS total_BEV_Espana_2025 FROM provincias;

-- 3. RIPREE sin pago:
SELECT 'operadores' AS tabla, COUNT(*) AS filas FROM operadores
UNION ALL SELECT 'estaciones', COUNT(*) FROM estaciones
UNION ALL SELECT 'puntos_carga', COUNT(*) FROM puntos_carga;

-- 4. INTEGRIDAD:

SELECT COUNT(*) AS estaciones_sin_provincia_existente FROM estaciones e LEFT JOIN provincias p ON p.id_provincia = e.id_provincia WHERE p.id_provincia IS NULL;
SELECT COUNT(*) AS estaciones_sin_operador_existente FROM estaciones e LEFT JOIN operadores o ON o.id_operador = e.id_operador WHERE o.id_operador IS NULL;
SELECT COUNT(*) AS puntos_sin_estacion_existente FROM puntos_carga pc LEFT JOIN estaciones e ON e.id_estacion = pc.id_estacion WHERE e.id_estacion IS NULL;
SELECT COUNT(*) AS sesiones_sin_punto_existente FROM sesiones_carga s LEFT JOIN puntos_carga pc ON pc.id_punto = s.id_punto WHERE pc.id_punto IS NULL;
-- 4b. TRAZABILIDAD NUEVA: ningun codigo_punto_original vacio, ningun tipo_conector_original vacio
SELECT COUNT(*) AS puntos_sin_codigo_original FROM puntos_carga WHERE codigo_punto_original IS NULL OR codigo_punto_original = '';
SELECT COUNT(*) AS puntos_sin_conector_original FROM puntos_carga WHERE tipo_conector_original IS NULL OR tipo_conector_original = '';
-- 4c. PRECISION: potencia guardada con 2 decimales 
SELECT COUNT(*) AS puntos_potencia_2_decimales FROM puntos_carga WHERE potencia_kw <> ROUND(potencia_kw, 1);
-- 4d. STAGING LIMPIO: 
SELECT COUNT(*) AS tablas_staging_restantes FROM information_schema.tables WHERE table_schema = 'recarga_ev' AND table_name LIKE 'stg_%';

-- 5. MUESTRA (con las columnas REALES de EV.sql)
SELECT codigo_ine, nombre, poblacion_ine, parque_ev FROM provincias ORDER BY codigo_ine LIMIT 5;
SELECT id_operador, nombre_empresa, cif FROM operadores LIMIT 5;
SELECT codigo_estacion, nombre, direccion, latitud, longitud FROM estaciones LIMIT 5;
SELECT codigo_punto, tipo_conector, potencia_kw, estado FROM puntos_carga LIMIT 5;
