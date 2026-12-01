-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 17-11-2026 a las 14:58:32
-- Versión del servidor: 10.11.16-MariaDB
-- Versión de PHP: 8.5.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `sistema_previsional`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cartola_afiliado` (IN `p_rut` INT)   BEGIN
    SELECT 
        CONCAT(a.rut_afiliado, '-', a.dv_rut) AS rut,
        CONCAT(a.nombres, ' ', a.apellido_paterno, ' ', a.apellido_materno) AS afiliado,
        c.numero_cuenta,
        af.nombre_afp,
        m.tipo_fondo,
        c.saldo_cuotas_acumuladas,
        mv.id_movimiento,
        mv.fecha_transaccion,
        mv.periodo_remuneracional,
        mv.tipo_movimiento,
        mv.monto_pesos,
        mv.cantidad_cuotas
    FROM `movimientos` mv
    JOIN `cuentas_capitalizacion` c ON mv.id_cuenta = c.id_cuenta
    JOIN `afiliados` a ON c.rut_afiliado = a.rut_afiliado
    JOIN `afps` af ON c.id_afp = af.id_afp
    JOIN `multifondos` m ON c.id_multifondo = m.id_multifondo
    WHERE a.rut_afiliado = p_rut
    ORDER BY mv.fecha_transaccion DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registrar_movimiento` (IN `p_id_cuenta` BIGINT, IN `p_periodo` VARCHAR(7), IN `p_tipo` VARCHAR(15), IN `p_monto` DECIMAL(14,2))   BEGIN
    DECLARE v_afp INT;
    DECLARE v_fondo INT;
    DECLARE v_id_valor BIGINT;
    DECLARE v_valor_cuota DECIMAL(12,4);
    DECLARE v_cuotas DECIMAL(18,6);

    SELECT id_afp, id_multifondo INTO v_afp, v_fondo
    FROM `cuentas_capitalizacion`
    WHERE id_cuenta = p_id_cuenta;

    IF v_afp IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cuenta no encontrada';
    END IF;

    SELECT id_valor_cuota, valor_cuota_pesos INTO v_id_valor, v_valor_cuota
    FROM `historico_valor_cuota`
    WHERE id_afp = v_afp AND id_multifondo = v_fondo
    ORDER BY fecha_valorizacion DESC, id_valor_cuota DESC
    LIMIT 1;

    SET v_cuotas = ROUND(p_monto / v_valor_cuota, 6);

    INSERT INTO `movimientos` (
        id_cuenta, id_valor_cuota, periodo_remuneracional,
        tipo_movimiento, monto_pesos, cantidad_cuotas
    ) VALUES (
        p_id_cuenta, v_id_valor, p_periodo,
        UPPER(p_tipo), p_monto, v_cuotas
    );
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `afiliados`
--

CREATE TABLE `afiliados` (
  `rut_afiliado` int(11) NOT NULL,
  `dv_rut` varchar(1) NOT NULL,
  `nombres` varchar(60) NOT NULL,
  `apellido_paterno` varchar(40) NOT NULL,
  `apellido_materno` varchar(40) NOT NULL,
  `fecha_nacimiento` date NOT NULL,
  `genero` varchar(1) NOT NULL,
  `correo_electronico` varchar(100) DEFAULT NULL,
  `direccion` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `afiliados`
--

INSERT INTO `afiliados` (`rut_afiliado`, `dv_rut`, `nombres`, `apellido_paterno`, `apellido_materno`, `fecha_nacimiento`, `genero`, `correo_electronico`, `direccion`) VALUES
(18000111, '1', 'Carlos', 'Hernandez', 'Lopez', '1995-04-12', 'M', 'carlos@email.com', 'Santiago'),
(19000222, '2', 'Maria', 'Gonzalez', 'Perez', '1990-08-20', 'F', 'maria@email.com', 'Valparaiso'),
(20000333, '3', 'Juan', 'Rodriguez', 'Diaz', '1988-02-15', 'M', 'juan@email.com', 'Concepcion'),
(21000444, '4', 'Ana', 'Martinez', 'Torres', '1998-11-05', 'F', 'ana@email.com', 'Temuco'),
(22000555, '5', 'Pedro', 'Sanchez', 'Ramirez', '1992-06-30', 'M', 'pedro@email.com', 'Santiago');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `afps`
--

CREATE TABLE `afps` (
  `id_afp` int(11) NOT NULL,
  `rut_afp` int(11) NOT NULL,
  `dv_afp` varchar(1) NOT NULL,
  `nombre_afp` varchar(50) NOT NULL,
  `porcentaje_comision` decimal(4,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `afps`
--

INSERT INTO `afps` (`id_afp`, `rut_afp`, `dv_afp`, `nombre_afp`, `porcentaje_comision`) VALUES
(1, 76000001, 'K', 'AFP Modelo', 0.58),
(2, 76000002, '1', 'AFP Habitat', 1.27),
(3, 76000003, '2', 'AFP Capital', 1.44);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `cuentas_capitalizacion`
--

CREATE TABLE `cuentas_capitalizacion` (
  `id_cuenta` bigint(20) NOT NULL,
  `rut_afiliado` int(11) NOT NULL,
  `id_afp` int(11) NOT NULL,
  `id_multifondo` int(11) NOT NULL,
  `numero_cuenta` varchar(30) NOT NULL,
  `tipo_cuenta` varchar(15) NOT NULL,
  `fecha_apertura` date NOT NULL,
  `saldo_cuotas_acumuladas` decimal(18,6) NOT NULL DEFAULT 0.000000
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `cuentas_capitalizacion`
--

INSERT INTO `cuentas_capitalizacion` (`id_cuenta`, `rut_afiliado`, `id_afp`, `id_multifondo`, `numero_cuenta`, `tipo_cuenta`, `fecha_apertura`, `saldo_cuotas_acumuladas`) VALUES
(1, 18000111, 1, 1, 'CTA001', 'OBLIGATORIA', '2024-01-10', 101.000000),
(2, 19000222, 1, 2, 'CTA002', 'OBLIGATORIA', '2024-02-15', 150.000000),
(3, 20000333, 1, 3, 'CTA003', 'CUENTA_2', '2024-03-20', 200.000000),
(4, 21000444, 1, 4, 'CTA004', 'APV', '2024-04-25', 250.000000),
(5, 22000555, 1, 5, 'CTA005', 'OBLIGATORIA', '2024-05-30', 300.000000);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `historico_valor_cuota`
--

CREATE TABLE `historico_valor_cuota` (
  `id_valor_cuota` bigint(20) NOT NULL,
  `id_afp` int(11) NOT NULL,
  `id_multifondo` int(11) NOT NULL,
  `fecha_valorizacion` date NOT NULL,
  `valor_cuota_pesos` decimal(12,4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `historico_valor_cuota`
--

INSERT INTO `historico_valor_cuota` (`id_valor_cuota`, `id_afp`, `id_multifondo`, `fecha_valorizacion`, `valor_cuota_pesos`) VALUES
(1, 1, 1, '2026-01-10', 85000.5000),
(2, 1, 2, '2026-01-10', 78000.2500),
(3, 1, 3, '2026-01-10', 72000.7500),
(4, 1, 4, '2026-01-10', 68000.3000),
(5, 1, 5, '2026-01-10', 65000.1000);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimientos`
--

CREATE TABLE `movimientos` (
  `id_movimiento` bigint(20) NOT NULL,
  `id_cuenta` bigint(20) NOT NULL,
  `id_valor_cuota` bigint(20) NOT NULL,
  `fecha_transaccion` timestamp NOT NULL DEFAULT current_timestamp(),
  `periodo_remuneracional` varchar(7) NOT NULL,
  `tipo_movimiento` varchar(15) NOT NULL,
  `monto_pesos` decimal(14,2) NOT NULL,
  `cantidad_cuotas` decimal(18,6) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `movimientos`
--

INSERT INTO `movimientos` (`id_movimiento`, `id_cuenta`, `id_valor_cuota`, `fecha_transaccion`, `periodo_remuneracional`, `tipo_movimiento`, `monto_pesos`, `cantidad_cuotas`) VALUES
(1, 1, 1, '2026-01-10 16:00:00', '2026-01', 'ABONO', 850000.00, 10.000000),
(2, 2, 2, '2026-01-10 17:00:00', '2026-01', 'ABONO', 780000.00, 10.000000),
(3, 3, 3, '2026-01-10 18:00:00', '2026-01', 'ABONO', 720000.00, 10.000000),
(4, 4, 4, '2026-01-10 19:00:00', '2026-01', 'ABONO', 680000.00, 10.000000),
(5, 5, 5, '2026-01-10 20:00:00', '2026-01', 'ABONO', 650000.00, 10.000000),
(6, 1, 1, '2026-02-10 16:00:00', '2026-02', 'RETIRO', 170000.00, 2.000000),
(7, 2, 2, '2026-02-10 17:00:00', '2026-02', 'ABONO', 390000.00, 5.000000),
(8, 3, 3, '2026-02-10 18:00:00', '2026-02', 'TRASPASO', 144000.00, 2.000000),
(9, 1, 1, '2026-11-17 13:51:13', '2026-03', 'ABONO', 85000.50, 1.000000);

--
-- Disparadores `movimientos`
--
DELIMITER $$
CREATE TRIGGER `tr_actualizar_saldo` AFTER INSERT ON `movimientos` FOR EACH ROW BEGIN
    IF UPPER(NEW.tipo_movimiento) = 'ABONO' THEN
        UPDATE `cuentas_capitalizacion`
        SET saldo_cuotas_acumuladas = saldo_cuotas_acumuladas + NEW.cantidad_cuotas
        WHERE id_cuenta = NEW.id_cuenta;
    ELSEIF UPPER(NEW.tipo_movimiento) IN ('RETIRO', 'TRASPASO') THEN
        UPDATE `cuentas_capitalizacion`
        SET saldo_cuotas_acumuladas = saldo_cuotas_acumuladas - NEW.cantidad_cuotas
        WHERE id_cuenta = NEW.id_cuenta;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `tr_validar_movimiento` BEFORE INSERT ON `movimientos` FOR EACH ROW BEGIN
    DECLARE v_saldo DECIMAL(18,6);

    IF NEW.monto_pesos <= 0 OR NEW.cantidad_cuotas <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El monto y las cuotas deben ser mayores a 0';
    END IF;

    IF UPPER(NEW.tipo_movimiento) IN ('RETIRO', 'TRASPASO') THEN
        SELECT saldo_cuotas_acumuladas INTO v_saldo
        FROM `cuentas_capitalizacion`
        WHERE id_cuenta = NEW.id_cuenta;

        IF v_saldo < NEW.cantidad_cuotas THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente en la cuenta';
        END IF;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `multifondos`
--

CREATE TABLE `multifondos` (
  `id_multifondo` int(11) NOT NULL,
  `tipo_fondo` varchar(1) NOT NULL,
  `nivel_riesgo` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `multifondos`
--

INSERT INTO `multifondos` (`id_multifondo`, `tipo_fondo`, `nivel_riesgo`) VALUES
(1, 'A', 'Muy alto'),
(2, 'B', 'Alto'),
(3, 'C', 'Intermedio'),
(4, 'D', 'Conservador'),
(5, 'E', 'Muy conservador');

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_detalle_movimientos`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_detalle_movimientos` (
`id_movimiento` bigint(20)
,`fecha_transaccion` timestamp
,`periodo_remuneracional` varchar(7)
,`numero_cuenta` varchar(30)
,`rut` varchar(13)
,`afiliado` varchar(101)
,`nombre_afp` varchar(50)
,`tipo_fondo` varchar(1)
,`tipo_movimiento` varchar(15)
,`monto_pesos` decimal(14,2)
,`cantidad_cuotas` decimal(18,6)
);

-- --------------------------------------------------------

--
-- Estructura Stand-in para la vista `v_resumen_cuentas`
-- (Véase abajo para la vista actual)
--
CREATE TABLE `v_resumen_cuentas` (
`rut` varchar(13)
,`nombre_completo` varchar(142)
,`numero_cuenta` varchar(30)
,`tipo_cuenta` varchar(15)
,`nombre_afp` varchar(50)
,`tipo_fondo` varchar(1)
,`nivel_riesgo` varchar(20)
,`saldo_cuotas_acumuladas` decimal(18,6)
,`valor_cuota_pesos` decimal(12,4)
,`saldo_pesos` decimal(23,2)
);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `afiliados`
--
ALTER TABLE `afiliados`
  ADD PRIMARY KEY (`rut_afiliado`),
  ADD KEY `idx_afiliado_apellidos` (`apellido_paterno`,`apellido_materno`);

--
-- Indices de la tabla `afps`
--
ALTER TABLE `afps`
  ADD PRIMARY KEY (`id_afp`);

--
-- Indices de la tabla `cuentas_capitalizacion`
--
ALTER TABLE `cuentas_capitalizacion`
  ADD PRIMARY KEY (`id_cuenta`),
  ADD UNIQUE KEY `numero_cuenta` (`numero_cuenta`),
  ADD KEY `fk_cuenta_afiliado` (`rut_afiliado`),
  ADD KEY `fk_cuenta_afp` (`id_afp`),
  ADD KEY `fk_cuenta_multifondo` (`id_multifondo`);

--
-- Indices de la tabla `historico_valor_cuota`
--
ALTER TABLE `historico_valor_cuota`
  ADD PRIMARY KEY (`id_valor_cuota`),
  ADD UNIQUE KEY `id_afp` (`id_afp`,`id_multifondo`,`fecha_valorizacion`),
  ADD KEY `fk_valor_multifondo` (`id_multifondo`);

--
-- Indices de la tabla `movimientos`
--
ALTER TABLE `movimientos`
  ADD PRIMARY KEY (`id_movimiento`),
  ADD KEY `fk_movimiento_cuenta` (`id_cuenta`),
  ADD KEY `fk_movimiento_valor` (`id_valor_cuota`),
  ADD KEY `idx_mov_periodo_tipo` (`periodo_remuneracional`,`tipo_movimiento`),
  ADD KEY `idx_mov_fecha` (`fecha_transaccion`);

--
-- Indices de la tabla `multifondos`
--
ALTER TABLE `multifondos`
  ADD PRIMARY KEY (`id_multifondo`),
  ADD UNIQUE KEY `tipo_fondo` (`tipo_fondo`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `afps`
--
ALTER TABLE `afps`
  MODIFY `id_afp` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `cuentas_capitalizacion`
--
ALTER TABLE `cuentas_capitalizacion`
  MODIFY `id_cuenta` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `historico_valor_cuota`
--
ALTER TABLE `historico_valor_cuota`
  MODIFY `id_valor_cuota` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `movimientos`
--
ALTER TABLE `movimientos`
  MODIFY `id_movimiento` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `multifondos`
--
ALTER TABLE `multifondos`
  MODIFY `id_multifondo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_detalle_movimientos`
--
DROP TABLE IF EXISTS `v_detalle_movimientos`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_detalle_movimientos`  AS SELECT `mv`.`id_movimiento` AS `id_movimiento`, `mv`.`fecha_transaccion` AS `fecha_transaccion`, `mv`.`periodo_remuneracional` AS `periodo_remuneracional`, `c`.`numero_cuenta` AS `numero_cuenta`, concat(`a`.`rut_afiliado`,'-',`a`.`dv_rut`) AS `rut`, concat(`a`.`nombres`,' ',`a`.`apellido_paterno`) AS `afiliado`, `af`.`nombre_afp` AS `nombre_afp`, `m`.`tipo_fondo` AS `tipo_fondo`, `mv`.`tipo_movimiento` AS `tipo_movimiento`, `mv`.`monto_pesos` AS `monto_pesos`, `mv`.`cantidad_cuotas` AS `cantidad_cuotas` FROM ((((`movimientos` `mv` join `cuentas_capitalizacion` `c` on(`mv`.`id_cuenta` = `c`.`id_cuenta`)) join `afiliados` `a` on(`c`.`rut_afiliado` = `a`.`rut_afiliado`)) join `afps` `af` on(`c`.`id_afp` = `af`.`id_afp`)) join `multifondos` `m` on(`c`.`id_multifondo` = `m`.`id_multifondo`)) ;

-- --------------------------------------------------------

--
-- Estructura para la vista `v_resumen_cuentas`
--
DROP TABLE IF EXISTS `v_resumen_cuentas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_resumen_cuentas`  AS SELECT concat(`a`.`rut_afiliado`,'-',`a`.`dv_rut`) AS `rut`, concat(`a`.`nombres`,' ',`a`.`apellido_paterno`,' ',`a`.`apellido_materno`) AS `nombre_completo`, `c`.`numero_cuenta` AS `numero_cuenta`, `c`.`tipo_cuenta` AS `tipo_cuenta`, `af`.`nombre_afp` AS `nombre_afp`, `m`.`tipo_fondo` AS `tipo_fondo`, `m`.`nivel_riesgo` AS `nivel_riesgo`, `c`.`saldo_cuotas_acumuladas` AS `saldo_cuotas_acumuladas`, `h`.`valor_cuota_pesos` AS `valor_cuota_pesos`, round(`c`.`saldo_cuotas_acumuladas` * `h`.`valor_cuota_pesos`,2) AS `saldo_pesos` FROM ((((`cuentas_capitalizacion` `c` join `afiliados` `a` on(`c`.`rut_afiliado` = `a`.`rut_afiliado`)) join `afps` `af` on(`c`.`id_afp` = `af`.`id_afp`)) join `multifondos` `m` on(`c`.`id_multifondo` = `m`.`id_multifondo`)) left join `historico_valor_cuota` `h` on(`h`.`id_valor_cuota` = (select `h2`.`id_valor_cuota` from `historico_valor_cuota` `h2` where `h2`.`id_afp` = `c`.`id_afp` and `h2`.`id_multifondo` = `c`.`id_multifondo` order by `h2`.`fecha_valorizacion` desc,`h2`.`id_valor_cuota` desc limit 1))) ;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `cuentas_capitalizacion`
--
ALTER TABLE `cuentas_capitalizacion`
  ADD CONSTRAINT `fk_cuenta_afiliado` FOREIGN KEY (`rut_afiliado`) REFERENCES `afiliados` (`rut_afiliado`),
  ADD CONSTRAINT `fk_cuenta_afp` FOREIGN KEY (`id_afp`) REFERENCES `afps` (`id_afp`),
  ADD CONSTRAINT `fk_cuenta_multifondo` FOREIGN KEY (`id_multifondo`) REFERENCES `multifondos` (`id_multifondo`);

--
-- Filtros para la tabla `historico_valor_cuota`
--
ALTER TABLE `historico_valor_cuota`
  ADD CONSTRAINT `fk_valor_afp` FOREIGN KEY (`id_afp`) REFERENCES `afps` (`id_afp`),
  ADD CONSTRAINT `fk_valor_multifondo` FOREIGN KEY (`id_multifondo`) REFERENCES `multifondos` (`id_multifondo`);

--
-- Filtros para la tabla `movimientos`
--
ALTER TABLE `movimientos`
  ADD CONSTRAINT `fk_movimiento_cuenta` FOREIGN KEY (`id_cuenta`) REFERENCES `cuentas_capitalizacion` (`id_cuenta`),
  ADD CONSTRAINT `fk_movimiento_valor` FOREIGN KEY (`id_valor_cuota`) REFERENCES `historico_valor_cuota` (`id_valor_cuota`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
