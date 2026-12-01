# Sistema Previsional - Base de Datos (MariaDB / MySQL)

Proyecto de diseño, programación, seguridad y pruebas integrales para la gestión de cuentas de capitalización individual, multifondos y movimientos previsionales.

## Estructura del Repositorio

- `semana10/`: Creación de tablas (`afiliados`, `afps`, `cuentas_capitalizacion`, `historico_valor_cuota`, `movimientos`, `multifondos`) y poblamiento inicial.
- `semana11/`: Vistas (`v_resumen_cuentas`, `v_detalle_movimientos`), triggers de validación y actualización de saldo, procedimientos almacenados (`sp_registrar_movimiento`, `sp_cartola_afiliado`) e índices optimizados.
- `semana12/`: Control de acceso basado en roles (`rol_admin_bd`, `rol_operador_afp`, `rol_auditor`, `rol_api_app`), usuarios locales y conector API en PHP PDO (`conexion_api.php`).
- `semana13/`: Validación de integridad referencial, casos negativos, prueba de estrés (`sp_prueba_estres`) y documentación final.

## Orden de Ejecución en XAMPP / MariaDB

1. Importar `sistema_previsional_integrado_v4.sql` desde phpMyAdmin para crear la base de datos completa con datos, vistas, triggers, procedimientos e índices.
2. Ejecutar `semana12_seguridad_y_respaldo.sql` para habilitar los roles y usuarios del sistema.
3. Colocar `conexion_api.php` en `C:\xampp\htdocs\sistema_previsional\` y probar en `http://localhost/sistema_previsional/conexion_api.php`.
4. Ejecutar `semana13_pruebas_integrales.sql` para correr las validaciones de integridad y carga.
