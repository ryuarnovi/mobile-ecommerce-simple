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
$oldPassword = $input['old_password'] ?? '';
$newPassword = $input['new_password'] ?? '';

if (empty($userId) || empty($oldPassword) || empty($newPassword)) {
    echo json_encode(['success' => false, 'error' => 'Data tidak lengkap']);
    exit;
}

if (strlen($newPassword) < 6) {
    echo json_encode(['success' => false, 'error' => 'Password baru minimal 6 karakter']);
    exit;
}

$conn = getConnection();

$stmt = $conn->prepare("SELECT password FROM users WHERE id = ?");
$stmt->bind_param("i", $userId);
$stmt->execute();
$result = $stmt->get_result();

if ($row = $result->fetch_assoc()) {
    if (!password_verify($oldPassword, $row['password'])) {
        echo json_encode(['success' => false, 'error' => 'Password lama salah']);
        $stmt->close();
        $conn->close();
        exit;
    }
} else {
    echo json_encode(['success' => false, 'error' => 'User tidak ditemukan']);
    $stmt->close();
    $conn->close();
    exit;
}
$stmt->close();

$hashedPassword = password_hash($newPassword, PASSWORD_DEFAULT);
$stmt = $conn->prepare("UPDATE users SET password = ? WHERE id = ?");
$stmt->bind_param("si", $hashedPassword, $userId);
$stmt->execute();

if ($stmt->affected_rows > 0) {
    echo json_encode(['success' => true, 'message' => 'Password berhasil diubah']);
} else {
    echo json_encode(['success' => false, 'error' => 'Gagal mengubah password']);
}

$stmt->close();
$conn->close();
?>