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

$productId = $input['product_id'] ?? 0;
$quantity = $input['quantity'] ?? 1;

if (empty($productId)) {
    echo json_encode(['success' => false, 'error' => 'Product ID required']);
    exit;
}

$conn = getConnection();

$stmt = $conn->prepare("SELECT stock FROM products WHERE id = ?");
$stmt->bind_param("i", $productId);
$stmt->execute();
$result = $stmt->get_result();

if ($row = $result->fetch_assoc()) {
    $available = $row['stock'] >= $quantity;
    echo json_encode([
        'success' => true,
        'available' => $available,
        'stock' => $row['stock'],
        'requested' => $quantity
    ]);
} else {
    echo json_encode(['success' => false, 'error' => 'Produk tidak ditemukan']);
}

$stmt->close();
$conn->close();
?>