SELECT USER();
-- Tiene que salir: usuario_admin@localhost

SHOW GRANTS FOR 'usuario_admin'@'localhost';
-- Tiene que salir: GRANT rol_administrador

USE recarga_ev;

CREATE ROLE IF NOT EXISTS rol_consulta;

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

CREATE USER IF NOT EXISTS 'usuario_consulta'@'localhost' IDENTIFIED BY 'Consulta_2026!';

GRANT rol_consulta TO 'usuario_consulta'@'localhost';
SET DEFAULT ROLE ALL TO 'usuario_consulta'@'localhost';
FLUSH PRIVILEGES;