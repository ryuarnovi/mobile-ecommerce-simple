<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

$apiKey = env('RAJAONGKIR_API_KEY');
$baseUrl = env('RAJAONGKIR_BASE_URL');

if (empty($apiKey) || $apiKey === 'your_rajaongkir_api_key_here') {
    echo json_encode(['success' => false, 'error' => 'RAJAONGKIR_API_KEY belum diisi di .env']);
    exit;
}
if (empty($baseUrl)) {
    echo json_encode(['success' => false, 'error' => 'RAJAONGKIR_BASE_URL belum diisi di .env']);
    exit;
}

$url = "$baseUrl/province";

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $url);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, 1);
curl_setopt($ch, CURLOPT_TIMEOUT, 15);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    "key: $apiKey"
]);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$curlError = curl_error($ch);
@curl_close($ch);

if ($response === false || $httpCode !== 200) {
    $mockProvinces = [
        ["province_id" => "1", "province" => "Bali"],
        ["province_id" => "5", "province" => "DI Yogyakarta"],
        ["province_id" => "6", "province" => "DKI Jakarta"],
        ["province_id" => "9", "province" => "Jawa Barat"],
        ["province_id" => "10", "province" => "Jawa Tengah"],
        ["province_id" => "11", "province" => "Jawa Timur"]
    ];
    echo json_encode([
        'success' => true,
        'data' => $mockProvinces,
        'note' => 'Offline Mock Fallback'
    ]);
    exit;
}

$data = json_decode($response, true);
if (isset($data['rajaongkir']['status']['code']) && $data['rajaongkir']['status']['code'] === 200) {
    echo json_encode([
        'success' => true,
        'data' => $data['rajaongkir']['results']
    ]);
} else {
    $mockProvinces = [
        ["province_id" => "1", "province" => "Bali"],
        ["province_id" => "5", "province" => "DI Yogyakarta"],
        ["province_id" => "6", "province" => "DKI Jakarta"],
        ["province_id" => "9", "province" => "Jawa Barat"],
        ["province_id" => "10", "province" => "Jawa Tengah"],
        ["province_id" => "11", "province" => "Jawa Timur"]
    ];
    echo json_encode([
        'success' => true,
        'data' => $mockProvinces,
        'note' => 'Offline Mock Fallback (API Response Error)'
    ]);
}
?>