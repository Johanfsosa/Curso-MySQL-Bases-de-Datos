-- Ejercicio 20. Eventos

/*
Contexto

Trabajas como administrador/a de bases de datos en una plataforma de comercio electrónico.
Necesitas automatizar tareas de mantenimiento, auditoría y promociones sin depender de
scripts externos.

Preparación del entorno

Ejecuta el script tienda_eventos.sql que encontrarás en la sección de Bases de Datos de
la UF05 para crear la base de datos y las tablas de trabajo:

Ejercicio 1. Comprobación y activación del planificador:
    o Consulta el estado actual de la variable global event_scheduler.
    o Si no está activa, habilítala mediante sentencia SQL para que los eventos puedan
    ejecutarse. */


SHOW VARIABLES LIKE 'event_scheduler';


-- Ejercicio 2. Evento de una sola ejecución (AT y ON COMPLETION PRESERVE):

/*
o Crea un evento llamado activar_oferta_flash que se ejecute una sola vez, exactamente
2 minutos después del momento actual: NOW().

o El evento debe actualizar la tabla productos poniendo en_oferta = TRUE todos los productos
cuyo precio sea superior a 50.00.

o Asegúrate de que el evento no se elimine automáticamente tras ejecutarse. */

USE tienda_eventos;

DROP EVENT IF EXISTS activar_oferta_flash;

CREATE EVENT activar_oferta_flash
    ON SCHEDULE AT NOW() + INTERVAL 2 MINUTE
    ON COMPLETION PRESERVE
    ENABLE
    DO
        UPDATE productos SET en_oferta = TRUE
        WHERE 
            precio > 50.00;

-- Pruebas:
SELECT id, nombre, precio, en_oferta FROM productos WHERE precio > 50.00;

    -- Despues de dos minutos, verificamos la activacion del evento cambiando el estado en_oferta a TRUE
SELECT id, nombre, precio, en_oferta FROM productos WHERE precio > 50.00;


    -- Comprobacion que el evento sigue activo o existiendo
    SHOW EVENTS FROM tienda_eventos;


-- Ejercicio 3. Evento recurrente de limpieza (EVERY e INTERVAL):

/*
o Crea un evento llamado limpiar_auditoria_antigua que se ejecute cada día,
comenzando a partir de mañana a las 02:00:00.

o Su acción será eliminar de la tabla registros_auditoria todos los registros con una
antigüedad superior a 30 días.*/


USE tienda_eventos;

-- DESCRIBE registros_auditoria;

DROP EVENT IF EXISTS limpiar_auditoria_antigua;

CREATE EVENT limpiar_auditoria_antigua
    ON SCHEDULE EVERY 1 DAY
    STARTS TIMESTAMP(DATE_ADD(CURDATE(), INTERVAL 1 DAY), '02:00:00')
    ON COMPLETION PRESERVE
    ENABLE
    DO
         DELETE FROM registros_auditoria
         WHERE fecha_registro < DATE_SUB(CURDATE(), INTERVAL 30 DAY); 

-- Comprobamos que el evento se ha creado
SHOW EVENTS FROM tienda_eventos;

SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    STARTS,
    ENDS
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = 'tienda_eventos';


-- Ejercicio 4. Evento recurrente acotado en el tiempo (STARTS y ENDS):

/*
o Crea un evento llamado depurar_carritos_campana que se ejecute cada 6 horas.

o Debe iniciarse dentro de 1 hora y finalizar exactamente 7 días después de su inicio.

o En cada ejecución, eliminará de la tabla carritos_abandonados aquellos carritos creados
hace más de 7 días.*/

USE tienda_eventos;

-- DESCRIBE carritos_abandonados;

DROP EVENT IF EXISTS depurar_carritos_campana;

CREATE EVENT depurar_carritos_campana
    ON SCHEDULE EVERY 6 HOUR
    STARTS NOW() + INTERVAL 1 HOUR
    ENDS NOW() + INTERVAL 1 HOUR + INTERVAL 7 DAY
    ON COMPLETION PRESERVE
    ENABLE
    DO
        DELETE FROM carritos_abandonados
        WHERE fecha_creacion < DATE_SUB(NOW(), INTERVAL 7 DAY);

-- Comprobamos que se ha creado el evento
SHOW EVENTS FROM tienda_eventos;

SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    STARTS,
    ENDS
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = 'tienda_eventos';

-- Ejercicio 5. Consulta y verificación de metadatos:

/*
o Muestra los eventos de la base de datos tienda_eventos usando SHOW EVENTS.

o Realiza una consulta contra INFORMATION_SCHEMA.EVENTS para obtener el nombre del
evento (EVENT_NAME), su estado (STATUS), el tipo (EVENT_TYPE), su definición
(EVENT_DEFINITION) y las fechas de inicio y fin (STARTS, ENDS) únicamente para la base de
datos tienda_eventos.*/


USE tienda_eventos;

-- 1. Muestra los eventos 
SHOW EVENTS FROM tienda_eventos;

-- 2. Consulta con INFORMATION_SCHEMA.EVENTS
SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    EVENT_DEFINITION,
    STARTS,
    ENDS
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = 'tienda_eventos';


-- Ejercicio 6. Gestión y ciclo de vida:

/*
o Deshabilita temporalmente el evento limpiar_auditoria_antigua sin borrarlo.

o Elimina el evento depurar_carritos_campana (evitando errores si no existiera).*/

-- Ejercicio 6. Gestión y ciclo de vida:

USE tienda_eventos;

-- 1. Deshabilita temporalmente limpiar_auditoria_antigua, SIN borrarlo
ALTER EVENT limpiar_auditoria_antigua DISABLE;

-- 2. Elimina depurar_carritos_campana, sin error si no existiera
DROP EVENT IF EXISTS depurar_carritos_campana;

-- Comprobacion
SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    EVENT_DEFINITION,
    STARTS,
    ENDS
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = 'tienda_eventos';