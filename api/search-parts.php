<?php
header('Content-Type: application/json');
require_once '../config/database.php';

$keyword = $_GET['q'] ?? '';
$ata = $_GET['ata'] ?? '';

$sql = "
    SELECT p.*, s.name as supplier_name
    FROM parts p
    LEFT JOIN suppliers s ON p.supplier_id = s.id
    WHERE p.is_available = 1
    AND (p.part_number LIKE ? OR p.part_name LIKE ?)
";
$params = ["%$keyword%", "%$keyword%"];

if ($ata) {
    $sql .= " AND p.ata_chapter = ?";
    $params[] = $ata;
}

$sql .= " LIMIT 20";
$stmt = $pdo->prepare($sql);
$stmt->execute($params);
echo json_encode($stmt->fetchAll());
?>