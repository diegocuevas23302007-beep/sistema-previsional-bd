<?php
// Demostracion de conexion cliente-servidor (PHP PDO + MariaDB)
// Colocar en: C:\xampp\htdocs\sistema_previsional\conexion_api.php
// Probar en navegador: http://localhost/sistema_previsional/conexion_api.php

header('Content-Type: application/json; charset=utf-8');

$host = '127.0.0.1';
$db   = 'sistema_previsional';
$user = 'api_prev';
$pass = 'ApiPrev2026!';
$dsn  = "mysql:host=$host;dbname=$db;charset=utf8mb4";

$opciones = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false,
];

try {
    $pdo = new PDO($dsn, $user, $pass, $opciones);

    $accion = $_GET['accion'] ?? 'estado';

    if ($accion === 'resumen') {
        $stmt = $pdo->query("SELECT * FROM v_resumen_cuentas");
        echo json_encode([
            'estado' => 'ok',
            'datos'  => $stmt->fetchAll()
        ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);

    } elseif ($accion === 'cartola') {
        $rut = isset($_GET['rut']) ? (int)$_GET['rut'] : 18000111;
        $stmt = $pdo->prepare("CALL sp_cartola_afiliado(:rut)");
        $stmt->execute([':rut' => $rut]);
        $datos = $stmt->fetchAll();
        $stmt->closeCursor();

        echo json_encode([
            'estado' => 'ok',
            'rut'    => $rut,
            'datos'  => $datos
        ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);

    } elseif ($accion === 'abono' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        $input = json_decode(file_get_contents('php://input'), true);
        $idCuenta = (int)($input['id_cuenta'] ?? 1);
        $periodo  = $input['periodo'] ?? '2026-04';
        $monto    = (float)($input['monto'] ?? 85000.50);

        $stmt = $pdo->prepare("CALL sp_registrar_movimiento(:cuenta, :periodo, 'ABONO', :monto)");
        $stmt->execute([
            ':cuenta'  => $idCuenta,
            ':periodo' => $periodo,
            ':monto'   => $monto
        ]);

        echo json_encode([
            'estado'  => 'ok',
            'mensaje' => 'Movimiento registrado correctamente'
        ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);

    } else {
        $version = $pdo->query("SELECT VERSION() AS version")->fetch();
        echo json_encode([
            'estado'     => 'conectado',
            'servidor'   => $host,
            'base_datos' => $db,
            'usuario'    => $user,
            'motor'      => $version['version'],
            'rutas'      => [
                'GET ?accion=resumen',
                'GET ?accion=cartola&rut=18000111',
                'POST ?accion=abono (JSON: id_cuenta, periodo, monto)'
            ]
        ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    }

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'estado'  => 'error',
        'detalle' => $e->getMessage()
    ], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
}