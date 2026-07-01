<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

require_once 'config.php';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'error' => 'Method not allowed']);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

$origin = $input['origin'] ?? '501';
$destination = $input['destination'] ?? '';
$weight = $input['weight'] ?? 1000;
$courier = $input['courier'] ?? 'jne';

if (empty($destination)) {
    echo json_encode(['success' => false, 'error' => 'Destination required']);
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

$url = "$baseUrl/cost";

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $url);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, 1);
curl_setopt($ch, CURLOPT_TIMEOUT, 15);
curl_setopt($ch, CURLOPT_POST, 1);
curl_setopt($ch, CURLOPT_POSTFIELDS, "origin=$origin&destination=$destination&weight=$weight&courier=$courier");
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    "key: $apiKey"
]);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$curlError = curl_error($ch);
@curl_close($ch);

if ($response === false || $httpCode !== 200) {
    $mockCost = [
        [
            "code" => "jne",
            "name" => "Jalur Nugraha Ekakurir (JNE)",
            "costs" => [
                [
                    "service" => "REG",
                    "description" => "Layanan Reguler",
                    "cost" => [
                        [
                            "value" => 15000,
                            "etd" => "2-3 HARI",
                            "note" => ""
                        ]
                    ]
                ],
                [
                    "service" => "OKE",
                    "description" => "Ongkos Kirim Ekonomis",
                    "cost" => [
                        [
                            "value" => 12000,
                            "etd" => "4-5 HARI",
                            "note" => ""
                        ]
                    ]
                ]
            ]
        ],
        [
            "code" => "tiki",
            "name" => "Titipan Kilat (TIKI)",
            "costs" => [
                [
                    "service" => "REG",
                    "description" => "Regular Service",
                    "cost" => [
                        [
                            "value" => 14000,
                            "etd" => "3 HARI",
                            "note" => ""
                        ]
                    ]
                ]
            ]
        ],
        [
            "code" => "pos",
            "name" => "POS Indonesia (POS)",
            "costs" => [
                [
                    "service" => "Pos Reguler",
                    "description" => "Pos Reguler",
                    "cost" => [
                        [
                            "value" => 11000,
                            "etd" => "3-4 HARI",
                            "note" => ""
                        ]
                    ]
                ]
            ]
        ]
    ];
    $filteredCost = [];
    foreach ($mockCost as $c) {
        if ($c['code'] === strtolower($courier)) {
            $filteredCost[] = $c;
        }
    }
    if (empty($filteredCost)) {
        $filteredCost = $mockCost;
    }
    echo json_encode([
        'success' => true,
        'data' => $filteredCost,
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
    $mockCost = [
        [
            "code" => "jne",
            "name" => "Jalur Nugraha Ekakurir (JNE)",
            "costs" => [
                [
                    "service" => "REG",
                    "description" => "Layanan Reguler",
                    "cost" => [
                        [
                            "value" => 15000,
                            "etd" => "2-3 HARI",
                            "note" => ""
                        ]
                    ]
                ],
                [
                    "service" => "OKE",
                    "description" => "Ongkos Kirim Ekonomis",
                    "cost" => [
                        [
                            "value" => 12000,
                            "etd" => "4-5 HARI",
                            "note" => ""
                        ]
                    ]
                ]
            ]
        ],
        [
            "code" => "tiki",
            "name" => "Titipan Kilat (TIKI)",
            "costs" => [
                [
                    "service" => "REG",
                    "description" => "Regular Service",
                    "cost" => [
                        [
                            "value" => 14000,
                            "etd" => "3 HARI",
                            "note" => ""
                        ]
                    ]
                ]
            ]
        ],
        [
            "code" => "pos",
            "name" => "POS Indonesia (POS)",
            "costs" => [
                [
                    "service" => "Pos Reguler",
                    "description" => "Pos Reguler",
                    "cost" => [
                        [
                            "value" => 11000,
                            "etd" => "3-4 HARI",
                            "note" => ""
                        ]
                    ]
                ]
            ]
        ]
    ];
    $filteredCost = [];
    foreach ($mockCost as $c) {
        if ($c['code'] === strtolower($courier)) {
            $filteredCost[] = $c;
        }
    }
    if (empty($filteredCost)) {
        $filteredCost = $mockCost;
    }
    echo json_encode([
        'success' => true,
        'data' => $filteredCost,
        'note' => 'Offline Mock Fallback (API Response Error)'
    ]);
}
?>