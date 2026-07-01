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

$userId = $input['user_id'] ?? 0;
$address = $input['address'] ?? '';
$city = $input['city'] ?? '';
$province = $input['province'] ?? '';
$postalCode = $input['postal_code'] ?? '';
$phone = $input['phone'] ?? '';
$shippingCost = $input['shipping_cost'] ?? 0;
$paymentMethod = $input['payment_method'] ?? 'Transfer';
$estimatedTime = $input['estimated_time'] ?? '';
$courier = $input['courier'] ?? '';
$courierService = $input['courier_service'] ?? '';
$items = $input['items'] ?? [];

if (empty($userId) || empty($address) || empty($city) || empty($phone) || empty($items)) {
    echo json_encode(['success' => false, 'error' => 'Data tidak lengkap']);
    exit;
}

$conn = getConnection();

$orderNumber = 'ORD-' . date('Ymd') . '-' . strtoupper(substr(uniqid(), -6));
$orderDate = date('Y-m-d H:i:s');

$subtotal = 0;
foreach ($items as $item) {
    $subtotal += $item['price'] * $item['quantity'];
}
$total = $subtotal + $shippingCost;

$conn->begin_transaction();

try {
    $stmt = $conn->prepare("INSERT INTO orders (order_number, user_id, order_date, address, city, province, postal_code, phone, subtotal, shipping_cost, total, payment_method, estimated_time, status, courier, courier_service) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'belum dibayar', ?, ?)");
    $stmt->bind_param("sissssssiiissss",
        $orderNumber,
        $userId,
        $orderDate,
        $address,
        $city,
        $province,
        $postalCode,
        $phone,
        $subtotal,
        $shippingCost,
        $total,
        $paymentMethod,
        $estimatedTime,
        $courier,
        $courierService
    );
    $stmt->execute();
    $orderId = $conn->insert_id;
    $stmt->close();

    $stmtItem = $conn->prepare("INSERT INTO order_items (order_id, product_id, product_name, price, quantity, image_url) VALUES (?, ?, ?, ?, ?, ?)");

    foreach ($items as $item) {
        $stmtItem->bind_param("iisdis",
            $orderId,
            $item['product_id'],
            $item['product_name'],
            $item['price'],
            $item['quantity'],
            $item['image_url']
        );
        $stmtItem->execute();

        $stmtStock = $conn->prepare("UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?");
        $stmtStock->bind_param("iii", $item['quantity'], $item['product_id'], $item['quantity']);
        $stmtStock->execute();

        if ($stmtStock->affected_rows === 0) {
            throw new Exception("Stok produk {$item['product_name']} tidak mencukupi");
        }
        $stmtStock->close();
    }

    $stmtItem->close();
    $conn->commit();

    echo json_encode([
        'success' => true,
        'order_id' => $orderId,
        'order_number' => $orderNumber,
        'message' => 'Pesanan berhasil dibuat'
    ]);

} catch (Exception $e) {
    $conn->rollback();
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}

$conn->close();
?>