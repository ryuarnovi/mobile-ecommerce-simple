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

$userId = $_GET['user_id'] ?? 0;

if (empty($userId)) {
    echo json_encode(['success' => false, 'error' => 'User ID required']);
    exit;
}

$conn = getConnection();

$stmt = $conn->prepare("SELECT id, username, email, full_name, address, city, province, phone, postal_code FROM users WHERE id = ?");
$stmt->bind_param("i", $userId);
$stmt->execute();
$result = $stmt->get_result();

if ($profile = $result->fetch_assoc()) {
    echo json_encode([
        'success' => true,
        'profile' => $profile
    ]);
} else {
    echo json_encode(['success' => false, 'error' => 'User tidak ditemukan']);
}

$stmt->close();
$conn->close();
?>