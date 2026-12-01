USE `sistema_previsional`;

-- --------------------------------------------------------
-- Semana 12: Seguridad, Roles, Privilegios y Respaldo
-- Motor: MariaDB 10.11
-- --------------------------------------------------------

-- 1. Creacion de roles

CREATE ROLE IF NOT EXISTS `rol_admin_bd`;
CREATE ROLE IF NOT EXISTS `rol_operador_afp`;
CREATE ROLE IF NOT EXISTS `rol_auditor`;
CREATE ROLE IF NOT EXISTS `rol_api_app`;

-- 2. Asignacion de privilegios por rol

-- Administrador de BD: control total sobre el esquema
GRANT ALL PRIVILEGES ON `sistema_previsional`.* TO `rol_admin_bd`;

-- Operador AFP: gestion de afiliados, cuentas y registro de movimientos via SP
GRANT SELECT, INSERT, UPDATE ON `sistema_previsional`.`afiliados` TO `rol_operador_afp`;
GRANT SELECT, INSERT, UPDATE ON `sistema_previsional`.`cuentas_capitalizacion` TO `rol_operador_afp`;
GRANT SELECT ON `sistema_previsional`.`afps` TO `rol_operador_afp`;
GRANT SELECT ON `sistema_previsional`.`multifondos` TO `rol_operador_afp`;
GRANT SELECT ON `sistema_previsional`.`historico_valor_cuota` TO `rol_operador_afp`;
GRANT SELECT ON `sistema_previsional`.`movimientos` TO `rol_operador_afp`;
GRANT SELECT ON `sistema_previsional`.`v_resumen_cuentas` TO `rol_operador_afp`;
GRANT SELECT ON `sistema_previsional`.`v_detalle_movimientos` TO `rol_operador_afp`;
GRANT EXECUTE ON PROCEDURE `sistema_previsional`.`sp_registrar_movimiento` TO `rol_operador_afp`;
GRANT EXECUTE ON PROCEDURE `sistema_previsional`.`sp_cartola_afiliado` TO `rol_operador_afp`;

-- Auditor: solo lectura sobre vistas anonimizadas y catalogos (sin acceso directo a PII ni escritura)
GRANT SELECT ON `sistema_previsional`.`v_resumen_cuentas` TO `rol_auditor`;
GRANT SELECT ON `sistema_previsional`.`v_detalle_movimientos` TO `rol_auditor`;
GRANT SELECT ON `sistema_previsional`.`afps` TO `rol_auditor`;
GRANT SELECT ON `sistema_previsional`.`multifondos` TO `rol_auditor`;
GRANT SELECT ON `sistema_previsional`.`historico_valor_cuota` TO `rol_auditor`;

-- Usuario de aplicacion / API: lectura de vistas y ejecucion de procedimientos almacenados
GRANT SELECT ON `sistema_previsional`.`v_resumen_cuentas` TO `rol_api_app`;
GRANT SELECT ON `sistema_previsional`.`v_detalle_movimientos` TO `rol_api_app`;
GRANT SELECT ON `sistema_previsional`.`afps` TO `rol_api_app`;
GRANT SELECT ON `sistema_previsional`.`multifondos` TO `rol_api_app`;
GRANT EXECUTE ON PROCEDURE `sistema_previsional`.`sp_registrar_movimiento` TO `rol_api_app`;
GRANT EXECUTE ON PROCEDURE `sistema_previsional`.`sp_cartola_afiliado` TO `rol_api_app`;

-- 3. Creacion de usuarios y vinculacion de roles

CREATE USER IF NOT EXISTS 'admin_prev'@'localhost' IDENTIFIED BY 'AdminPrev2026!';
CREATE USER IF NOT EXISTS 'operador_prev'@'localhost' IDENTIFIED BY 'OperPrev2026!';
CREATE USER IF NOT EXISTS 'auditor_prev'@'localhost' IDENTIFIED BY 'AuditPrev2026!';
CREATE USER IF NOT EXISTS 'api_prev'@'localhost' IDENTIFIED BY 'ApiPrev2026!';

GRANT `rol_admin_bd` TO 'admin_prev'@'localhost';
GRANT `rol_operador_afp` TO 'operador_prev'@'localhost';
GRANT `rol_auditor` TO 'auditor_prev'@'localhost';
GRANT `rol_api_app` TO 'api_prev'@'localhost';

SET DEFAULT ROLE `rol_admin_bd` FOR 'admin_prev'@'localhost';
SET DEFAULT ROLE `rol_operador_afp` FOR 'operador_prev'@'localhost';
SET DEFAULT ROLE `rol_auditor` FOR 'auditor_prev'@'localhost';
SET DEFAULT ROLE `rol_api_app` FOR 'api_prev'@'localhost';

FLUSH PRIVILEGES;

-- 4. Verificacion de privilegios asignados

SHOW GRANTS FOR `rol_admin_bd`;
SHOW GRANTS FOR `rol_operador_afp`;
SHOW GRANTS FOR `rol_auditor`;
SHOW GRANTS FOR `rol_api_app`;

-- --------------------------------------------------------
-- 5. Politica y comandos de respaldo (mysqldump en XAMPP)
-- --------------------------------------------------------
-- Respaldo semanal completo (estructura, datos, rutinas, triggers y eventos):
-- C:\xampp\mysql\bin\mysqldump.exe -u admin_prev -p --routines --triggers --events --single-transaction sistema_previsional > C:\respaldos\sistema_previsional_full.sql
--
-- Respaldo diario solo de datos:
-- C:\xampp\mysql\bin\mysqldump.exe -u admin_prev -p --no-create-info --single-transaction sistema_previsional > C:\respaldos\sistema_previsional_datos.sql
--
-- Restauracion:
-- C:\xampp\mysql\bin\mysql.exe -u admin_prev -p sistema_previsional < C:\respaldos\sistema_previsional_full.sql