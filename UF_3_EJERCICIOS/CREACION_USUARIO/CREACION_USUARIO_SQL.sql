-- 1. Crear el usuario administrador
CREATE USER 'johan'@'localhost' IDENTIFIED BY 'Barcelona.17';

-- 2. Otorgarle absolutamente todos los permisos (rol de root)
GRANT ALL PRIVILEGES ON *.* TO 'johan'@'localhost' WITH GRANT OPTION;

-- 3. Aplicar los cambios en el sistema
FLUSH PRIVILEGES;

