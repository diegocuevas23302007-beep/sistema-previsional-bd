USE `sistema_previsional`;

-- --------------------------------------------------------
-- Semana 13: Pruebas Integrales, Integridad Referencial y Estres
-- --------------------------------------------------------

-- 1. Validacion de integridad referencial y consistencia actual

SELECT COUNT(*) AS cuentas_sin_referencia
FROM `cuentas_capitalizacion` c
LEFT JOIN `afiliados` a ON c.rut_afiliado = a.rut_afiliado
LEFT JOIN `afps` af ON c.id_afp = af.id_afp
LEFT JOIN `multifondos` m ON c.id_multifondo = m.id_multifondo
WHERE a.rut_afiliado IS NULL OR af.id_afp IS NULL OR m.id_multifondo IS NULL;

SELECT COUNT(*) AS movimientos_sin_referencia
FROM `movimientos` mv
LEFT JOIN `cuentas_capitalizacion` c ON mv.id_cuenta = c.id_cuenta
LEFT JOIN `historico_valor_cuota` h ON mv.id_valor_cuota = h.id_valor_cuota
WHERE c.id_cuenta IS NULL OR h.id_valor_cuota IS NULL;

-- 2. Pruebas negativas de integridad y reglas de negocio
-- (Descomentar una por una en phpMyAdmin para comprobar el bloqueo del motor)

-- Caso A: Error de llave foranea (FK) al insertar cuenta para RUT inexistente (Error #1452)
-- INSERT INTO `cuentas_capitalizacion` (id_cuenta, rut_afiliado, id_afp, id_multifondo, numero_cuenta, tipo_cuenta, fecha_apertura)
-- VALUES (99, 99999999, 1, 1, 'CTA999', 'OBLIGATORIA', '2026-03-01');

-- Caso B: Error de integridad referencial al intentar eliminar afiliado con cuentas activas (Error #1451)
-- DELETE FROM `afiliados` WHERE rut_afiliado = 18000111;

-- Caso C: Bloqueo por trigger ante retiro superior al saldo de cuotas (SQLSTATE 45000)
-- CALL `sp_registrar_movimiento`(1, '2026-04', 'RETIRO', 50000000.00);

-- Caso D: Bloqueo por trigger ante monto negativo o cero (SQLSTATE 45000)
-- CALL `sp_registrar_movimiento`(1, '2026-04', 'ABONO', -1000.00);

-- 3. Prueba de estres (insercion masiva controlada y medicion de tiempo)

DROP PROCEDURE IF EXISTS `sp_prueba_estres`;

DELIMITER //

CREATE PROCEDURE `sp_prueba_estres`(IN p_registros INT)
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_cuenta BIGINT;
    DECLARE v_inicio DATETIME(6);
    DECLARE v_fin DATETIME(6);

    SET v_inicio = NOW(6);

    START TRANSACTION;
    WHILE i <= p_registros DO
        SET v_cuenta = ((i - 1) MOD 5) + 1;
        CALL `sp_registrar_movimiento`(v_cuenta, '2026-04', 'ABONO', 10000.00);
        SET i = i + 1;
    END WHILE;
    COMMIT;

    SET v_fin = NOW(6);

    SELECT 
        p_registros AS registros_insertados,
        v_inicio AS inicio,
        v_fin AS termino,
        ROUND(TIMESTAMPDIFF(MICROSECOND, v_inicio, v_fin) / 1000, 2) AS duracion_ms;
END //

DELIMITER ;

-- Ejecutar carga de 500 movimientos concurrentes en lote
CALL `sp_prueba_estres`(500);

-- 4. Auditoria post-estres: verificar cuadre de saldos en cuentas_capitalizacion
SELECT 
    c.id_cuenta,
    c.numero_cuenta,
    COUNT(mv.id_movimiento) AS total_movimientos,
    c.saldo_cuotas_acumuladas AS saldo_registrado
FROM `cuentas_capitalizacion` c
LEFT JOIN `movimientos` mv ON c.id_cuenta = mv.id_cuenta
GROUP BY c.id_cuenta, c.numero_cuenta, c.saldo_cuotas_acumuladas
ORDER BY c.id_cuenta;