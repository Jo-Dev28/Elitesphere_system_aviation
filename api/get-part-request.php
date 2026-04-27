<?php
header('Content-Type: application/json');
require_once '../config/database.php';
session_start();

if (!isset($_SESSION['user_id'])) {
    echo json_encode(['error' => 'Unauthorized']);
    exit;
}

$id = $_GET['id'] ?? 0;
$stmt = $pdo->prepare("
    SELECT pr.*, 
           CONCAT(u.first_name, ' ', u.last_name) as client_name
    FROM part_requests pr
    JOIN clients c ON pr.client_id = c.id
    JOIN users u ON c.user_id = u.id
    WHERE pr.id = ?
");
$stmt->execute([$id]);
echo json_encode($stmt->fetch());
?>