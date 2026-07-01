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

$provinceId = $_GET['province_id'] ?? '';

if (empty($provinceId)) {
    echo json_encode(['success' => false, 'error' => 'Province ID required']);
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

$url = "$baseUrl/city?province=$provinceId";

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
    $mockCities = [
        "1" => [
            ["city_id" => "17", "province_id" => "1", "province" => "Bali", "type" => "Kota", "city_name" => "Denpasar", "postal_code" => "80111"]
        ],
        "5" => [
            ["city_id" => "501", "province_id" => "5", "province" => "DI Yogyakarta", "type" => "Kota", "city_name" => "Yogyakarta", "postal_code" => "55000"]
        ],
        "6" => [
            ["city_id" => "152", "province_id" => "6", "province" => "DKI Jakarta", "type" => "Kota", "city_name" => "Jakarta Pusat", "postal_code" => "10110"],
            ["city_id" => "153", "province_id" => "6", "province" => "DKI Jakarta", "type" => "Kota", "city_name" => "Jakarta Selatan", "postal_code" => "12110"]
        ],
        "9" => [
            ["city_id" => "23", "province_id" => "9", "province" => "Jawa Barat", "type" => "Kota", "city_name" => "Bandung", "postal_code" => "40111"]
        ],
        "10" => [
            ["city_id" => "399", "province_id" => "10", "province" => "Jawa Tengah", "type" => "Kota", "city_name" => "Semarang", "postal_code" => "50135"],
            ["city_id" => "445", "province_id" => "10", "province" => "Jawa Tengah", "type" => "Kota", "city_name" => "Surakarta", "postal_code" => "57111"]
        ],
        "11" => [
            ["city_id" => "444", "province_id" => "11", "province" => "Jawa Timur", "type" => "Kota", "city_name" => "Surabaya", "postal_code" => "60111"]
        ]
    ];
    $cities = $mockCities[$provinceId] ?? [];
    echo json_encode([
        'success' => true,
        'data' => $cities,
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
    $mockCities = [
        "1" => [
            ["city_id" => "17", "province_id" => "1", "province" => "Bali", "type" => "Kota", "city_name" => "Denpasar", "postal_code" => "80111"]
        ],
        "5" => [
            ["city_id" => "501", "province_id" => "5", "province" => "DI Yogyakarta", "type" => "Kota", "city_name" => "Yogyakarta", "postal_code" => "55000"]
        ],
        "6" => [
            ["city_id" => "152", "province_id" => "6", "province" => "DKI Jakarta", "type" => "Kota", "city_name" => "Jakarta Pusat", "postal_code" => "10110"],
            ["city_id" => "153", "province_id" => "6", "province" => "DKI Jakarta", "type" => "Kota", "city_name" => "Jakarta Selatan", "postal_code" => "12110"]
        ],
        "9" => [
            ["city_id" => "23", "province_id" => "9", "province" => "Jawa Barat", "type" => "Kota", "city_name" => "Bandung", "postal_code" => "40111"]
        ],
        "10" => [
            ["city_id" => "399", "province_id" => "10", "province" => "Jawa Tengah", "type" => "Kota", "city_name" => "Semarang", "postal_code" => "50135"],
            ["city_id" => "445", "province_id" => "10", "province" => "Jawa Tengah", "type" => "Kota", "city_name" => "Surakarta", "postal_code" => "57111"]
        ],
        "11" => [
            ["city_id" => "444", "province_id" => "11", "province" => "Jawa Timur", "type" => "Kota", "city_name" => "Surabaya", "postal_code" => "60111"]
        ]
    ];
    $cities = $mockCities[$provinceId] ?? [];
    echo json_encode([
        'success' => true,
        'data' => $cities,
        'note' => 'Offline Mock Fallback (API Response Error)'
    ]);
}
?>