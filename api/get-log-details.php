<?php
header('Content-Type: application/json');
require_once '../config/database.php';
session_start();

if (!isset($_SESSION['user_id']) || $_SESSION['role'] != 'admin') {
    echo json_encode(['error' => 'Unauthorized']);
    exit;
}

$id = $_GET['id'] ?? 0;
$stmt = $pdo->prepare("SELECT old_data, new_data FROM audit_logs WHERE id = ?");
$stmt->execute([$id]);
$data = $stmt->fetch();
echo json_encode([
    'old_data' => json_decode($data['old_data'] ?? '{}', true),
    'new_data' => json_decode($data['new_data'] ?? '{}', true)
]);
?>