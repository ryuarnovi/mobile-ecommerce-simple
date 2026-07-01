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

$orderId = $input['order_id'] ?? 0;
$base64Image = $input['payment_proof'] ?? '';

if (empty($orderId) || empty($base64Image)) {
    echo json_encode(['success' => false, 'error' => 'Data tidak lengkap']);
    exit;
}

$uploadDir = 'uploads/payments/';
if (!file_exists($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

$imageData = base64_decode($base64Image);
if ($imageData === false) {
    echo json_encode(['success' => false, 'error' => 'Gambar tidak valid']);
    exit;
}

$fileName = 'payment_' . $orderId . '_' . time() . '.jpg';
$filePath = $uploadDir . $fileName;

if (file_put_contents($filePath, $imageData) === false) {
    echo json_encode(['success' => false, 'error' => 'Gagal menyimpan gambar']);
    exit;
}

$conn = getConnection();

$stmt = $conn->prepare("UPDATE orders SET payment_proof = ?, status = 'diproses' WHERE id = ?");
$stmt->bind_param("si", $filePath, $orderId);
$stmt->execute();

if ($stmt->affected_rows > 0) {
    echo json_encode([
        'success' => true,
        'message' => 'Bukti pembayaran berhasil diupload'
    ]);
} else {
    echo json_encode(['success' => false, 'error' => 'Order tidak ditemukan']);
}

$stmt->close();
$conn->close();
?>