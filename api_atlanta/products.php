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

$conn = getConnection();

$result = $conn->query("SELECT * FROM products ORDER BY name ASC");

$products = [];
while ($row = $result->fetch_assoc()) {
    $row['price'] = (int)$row['price'];
    $row['stock'] = (int)$row['stock'];
    $row['views'] = (int)$row['views'];
    $row['id'] = (int)$row['id'];
    $products[] = $row;
}

echo json_encode([
    'success' => true,
    'products' => $products
]);

$conn->close();
?>