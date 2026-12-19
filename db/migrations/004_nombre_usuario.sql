-- V7.2: nombre de usuario opcional para el inicio de sesión del personal. Cambio aditivo e idempotente; no modifica datos existentes.
-- Aplicar ANTES de desplegar el backend V7.2. Hacer respaldo antes de aplicar.
DELIMITER $$
DROP PROCEDURE IF EXISTS migrate_bookit_v7_2$$
CREATE PROCEDURE migrate_bookit_v7_2()
BEGIN
 IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empleado' AND COLUMN_NAME='nombre_usuario') THEN
  ALTER TABLE empleado ADD COLUMN nombre_usuario VARCHAR(50) NULL DEFAULT NULL AFTER rol;
 END IF;
 IF NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empleado' AND INDEX_NAME='ux_empleado_nombre_usuario') THEN
  ALTER TABLE empleado ADD UNIQUE KEY ux_empleado_nombre_usuario (nombre_usuario);
 END IF;
 IF NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='empleado' AND CONSTRAINT_NAME='ck_empleado_nombre_usuario') THEN
  ALTER TABLE empleado ADD CONSTRAINT ck_empleado_nombre_usuario CHECK (nombre_usuario IS NULL OR REGEXP_LIKE(nombre_usuario, '^[a-z0-9._-]{3,50}$', 'c'));
 END IF;
END$$
CALL migrate_bookit_v7_2()$$
DROP PROCEDURE migrate_bookit_v7_2$$
DELIMITER ;
