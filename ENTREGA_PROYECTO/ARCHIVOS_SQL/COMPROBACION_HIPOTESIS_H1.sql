USE recarga_ev;

SELECT pr.nombre AS provincia, pr.parque_ev AS bev, COUNT(pc.id_punto) AS num_puntos,
       ROUND(COUNT(pc.id_punto) * 1000.0 / NULLIF(pr.parque_ev,0), 2) AS puntos_por_1000_bev
FROM provincias pr
LEFT JOIN estaciones e ON e.id_provincia = pr.id_provincia
LEFT JOIN puntos_carga pc ON pc.id_estacion = e.id_estacion
GROUP BY pr.id_provincia, pr.nombre, pr.parque_ev;

SELECT provincia, bev_2025, num_puntos, puntos_por_1000_bev
FROM v_resumen_provincia
WHERE provincia IN ('Madrid','Barcelona','Sevilla','Soria')
ORDER BY puntos_por_1000_bev DESC;