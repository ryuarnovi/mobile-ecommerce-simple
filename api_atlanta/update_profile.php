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
$fullName = $input['full_name'] ?? '';
$address = $input['address'] ?? '';
$city = $input['city'] ?? '';
$province = $input['province'] ?? '';
$phone = $input['phone'] ?? '';
$postalCode = $input['postal_code'] ?? '';

if (empty($userId) || empty($fullName)) {
    echo json_encode(['success' => false, 'error' => 'Data tidak lengkap']);
    exit;
}

$conn = getConnection();

$stmt = $conn->prepare("UPDATE users SET full_name = ?, address = ?, city = ?, province = ?, phone = ?, postal_code = ? WHERE id = ?");
$stmt->bind_param("ssssssi", $fullName, $address, $city, $province, $phone, $postalCode, $userId);

if ($stmt->execute()) {
    echo json_encode(['success' => true, 'message' => 'Profil berhasil diupdate']);
} else {
    echo json_encode(['success' => false, 'error' => 'Gagal update profil']);
}

$stmt->close();
$conn->close();
?>