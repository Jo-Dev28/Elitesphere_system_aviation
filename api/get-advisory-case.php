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
    SELECT ac.*, 
           CONCAT(u.first_name, ' ', u.last_name) as client_name,
           u.email as client_email
    FROM advisory_cases ac
    JOIN clients c ON ac.client_id = c.id
    JOIN users u ON c.user_id = u.id
    WHERE ac.id = ?
");
$stmt->execute([$id]);
echo json_encode($stmt->fetch());
?>