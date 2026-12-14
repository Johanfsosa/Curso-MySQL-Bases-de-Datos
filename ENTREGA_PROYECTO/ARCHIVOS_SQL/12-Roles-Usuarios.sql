-- =====================================================================
-- 12 - ROLES Y USUARIOS (2 roles + 2 usuarios)
-- Proyecto: recarga_ev | Autor: Johan Francisco
-- =====================================================================

-- ROL 1: rol_consulta -> solo LEER. Para quien consulta informes.
--   SELECT en las 3 vistas + SELECT en tablas de referencia y datos.
--   NO puede INSERT, UPDATE, DELETE, ni CREATE, ni DROP.

-- ROL 2: rol_operador_carga -> registrar sesiones e historico.
--   SELECT en todo + INSERT en sesiones_carga e historico_estado_punto
--   + EXECUTE del procedimiento sp_registrar_sesion.
--   NO puede tocar operadores/estaciones/puntos, ni borrar nada.

-- USUARIOS: usuario_consulta (rol_consulta) y usuario_operador (rol_operador_carga).
-- CONTRASENAS: 
--   usuario_consulta  -> Consulta_2026!
--   usuario_operador  -> Operador_2026!
--   No las dejes asi si la BD va a estar accesible fuera de tu PC.

-- =====================================================================
USE recarga_ev;

-- ---------- ROLES ----------
CREATE ROLE IF NOT EXISTS rol_consulta;
CREATE ROLE IF NOT EXISTS rol_operador_carga;

-- Rol consulta: solo lectura
GRANT SELECT ON recarga_ev.v_resumen_provincia TO rol_consulta;
GRANT SELECT ON recarga_ev.v_resumen_operador TO rol_consulta;
GRANT SELECT ON recarga_ev.v_detalle_puntos TO rol_consulta;
GRANT SELECT ON recarga_ev.comunidades_autonomas TO rol_consulta;
GRANT SELECT ON recarga_ev.provincias TO rol_consulta;
GRANT SELECT ON recarga_ev.operadores TO rol_consulta;
GRANT SELECT ON recarga_ev.estaciones TO rol_consulta;
GRANT SELECT ON recarga_ev.puntos_carga TO rol_consulta;
GRANT SELECT ON recarga_ev.sesiones_carga TO rol_consulta;
GRANT SELECT ON recarga_ev.historico_estado_punto TO rol_consulta;

-- Rol operador: leer todo + insertar solo sesiones e historico + ejecutar procedimiento
GRANT SELECT ON recarga_ev.* TO rol_operador_carga;
GRANT INSERT ON recarga_ev.sesiones_carga TO rol_operador_carga;
GRANT INSERT ON recarga_ev.historico_estado_punto TO rol_operador_carga;
GRANT EXECUTE ON PROCEDURE recarga_ev.sp_registrar_sesion TO rol_operador_carga;

-- ---------- USUARIOS ----------
CREATE USER IF NOT EXISTS 'usuario_consulta'@'localhost' IDENTIFIED BY 'Consulta_2026!';
CREATE USER IF NOT EXISTS 'usuario_operador'@'localhost' IDENTIFIED BY 'Operador_2026!';
GRANT rol_consulta TO 'usuario_consulta'@'localhost';
GRANT rol_operador_carga TO 'usuario_operador'@'localhost';
SET DEFAULT ROLE ALL TO 'usuario_consulta'@'localhost';
SET DEFAULT ROLE ALL TO 'usuario_operador'@'localhost';
FLUSH PRIVILEGES;

-- ---------- VERIFICACION ----------
SELECT USER, HOST FROM mysql.user WHERE USER IN ('usuario_consulta', 'usuario_operador');

SELECT ROLE_NAME FROM information_schema.applicable_roles WHERE GRANTEE LIKE '%usuario_consulta%';

SELECT ROLE_NAME FROM information_schema.applicable_roles WHERE GRANTEE LIKE '%usuario_operador%';

SHOW GRANTS FOR 'usuario_consulta'@'localhost';
SHOW GRANTS FOR 'usuario_operador'@'localhost';
-- Comprueba que consulta NO tiene INSERT/DELETE y operador SI tiene INSERT en sesiones/historico
