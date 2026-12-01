-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 12-11-2026 a las 17:30:51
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
) ;

--
-- Volcado de datos para la tabla `historico_valor_cuota`
--

INSERT INTO `historico_valor_cuota` (`id_valor_cuota`, `id_afp`, `id_multifondo`, `fecha_valorizacion`, `valor_cuota_pesos`) VALUES
(1, 1, 1, '2026-01-10', 85000.5000),
(2, 1, 2, '2026-01-10', 78000.2500),
(3, 1, 3, '2026-01-10', 72000.7500),
(4, 1, 4, '2026-01-10', 68000.3000),
(5, 1, 5, '2026-01-10', 65000.1000);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `historico_valor_cuota`
--
ALTER TABLE `historico_valor_cuota`
  ADD PRIMARY KEY (`id_valor_cuota`),
  ADD UNIQUE KEY `id_afp` (`id_afp`,`id_multifondo`,`fecha_valorizacion`),
  ADD KEY `fk_valor_multifondo` (`id_multifondo`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `historico_valor_cuota`
--
ALTER TABLE `historico_valor_cuota`
  MODIFY `id_valor_cuota` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `historico_valor_cuota`
--
ALTER TABLE `historico_valor_cuota`
  ADD CONSTRAINT `fk_valor_afp` FOREIGN KEY (`id_afp`) REFERENCES `afps` (`id_afp`),
  ADD CONSTRAINT `fk_valor_multifondo` FOREIGN KEY (`id_multifondo`) REFERENCES `multifondos` (`id_multifondo`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
