SELECT USER();
-- Tiene que salir: usuario_consulta@localhost

SELECT * FROM v_resumen_provincia LIMIT 5;


INSERT INTO sesiones_carga (id_punto, fecha_inicio, fecha_fin, kwh, coste_total)
VALUES (1, '2025-03-10 10:00:00', '2025-03-10 11:00:00', 20.00, 9.00);


DELETE FROM sesiones_carga WHERE id_sesion = 1;
-- TIENE que dar ERROR también. Demuestra que NO puede borrar.