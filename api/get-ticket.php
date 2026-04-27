<?php
error_reporting(0);
ini_set('display_errors', 0);
header('Content-Type: application/json');

try {
    require_once __DIR__ . '/../config/database.php';
    
    session_start();
    
    if (!isset($_SESSION['user_id'])) {
        echo json_encode(['error' => 'Unauthorized']);
        exit;
    }
    
    $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;
    
    if ($id <= 0) {
        echo json_encode(['error' => 'Invalid ticket ID']);
        exit;
    }
    
    $stmt = $pdo->prepare("
        SELECT t.*, 
               CONCAT(uc.first_name, ' ', uc.last_name) as client_name,
               a.registration, a.model,
               a.manufacturer
        FROM maintenance_tickets t
        LEFT JOIN aircraft a ON t.aircraft_id = a.id
        LEFT JOIN clients c ON t.client_id = c.id
        LEFT JOIN users uc ON c.user_id = uc.id
        WHERE t.id = ?
    ");
    $stmt->execute([$id]);
    $ticket = $stmt->fetch();
    
    if ($ticket) {
        echo json_encode($ticket);
    } else {
        echo json_encode(['error' => 'Ticket not found']);
    }
} catch (Exception $e) {
    echo json_encode(['error' => 'Server error: ' . $e->getMessage()]);
}
?>