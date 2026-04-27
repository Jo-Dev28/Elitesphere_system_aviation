<?php
class Part {
    private $db;
    
    public function __construct() {
        $this->db = Database::getInstance()->getConnection();
    }
    
    public function search($keyword, $ataChapter = null) {
        $sql = "
            SELECT p.*, s.name as supplier_name
            FROM parts p
            LEFT JOIN suppliers s ON p.supplier_id = s.id
            WHERE p.is_available = 1
            AND (p.part_number LIKE ? OR p.part_name LIKE ?)
        ";
        $params = ["%$keyword%", "%$keyword%"];
        
        if ($ataChapter) {
            $sql .= " AND p.ata_chapter = ?";
            $params[] = $ataChapter;
        }
        
        $sql .= " ORDER BY p.price ASC";
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute($params);
        return $stmt->fetchAll();
    }
    
    public function getAll() {
        $stmt = $this->db->prepare("
            SELECT p.*, s.name as supplier_name
            FROM parts p
            LEFT JOIN suppliers s ON p.supplier_id = s.id
            ORDER BY p.created_at DESC
        ");
        $stmt->execute();
        return $stmt->fetchAll();
    }
    
    public function createRequest($data) {
        $stmt = $this->db->prepare("
            INSERT INTO part_requests (client_id, part_id, part_number_requested, quantity, description)
            VALUES (?, ?, ?, ?, ?)
        ");
        return $stmt->execute([
            $data['client_id'],
            $data['part_id'] ?? null,
            $data['part_number'],
            $data['quantity'],
            $data['description'] ?? null
        ]);
    }
    
    public function getClientRequests($clientUserId) {
        $stmt = $this->db->prepare("
            SELECT pr.*, p.part_name, p.part_number as actual_part_number
            FROM part_requests pr
            LEFT JOIN parts p ON pr.part_id = p.id
            JOIN clients c ON pr.client_id = c.id
            WHERE c.user_id = ?
            ORDER BY pr.created_at DESC
        ");
        $stmt->execute([$clientUserId]);
        return $stmt->fetchAll();
    }
    
    public function getAllRequests() {
        $stmt = $this->db->prepare("
            SELECT pr.*, 
                   CONCAT(u.first_name, ' ', u.last_name) as client_name,
                   p.part_name, p.part_number as actual_part_number
            FROM part_requests pr
            JOIN clients c ON pr.client_id = c.id
            JOIN users u ON c.user_id = u.id
            LEFT JOIN parts p ON pr.part_id = p.id
            ORDER BY pr.created_at DESC
        ");
        $stmt->execute();
        return $stmt->fetchAll();
    }
    
    public function updateRequestStatus($requestId, $status, $notes = null) {
        $stmt = $this->db->prepare("
            UPDATE part_requests 
            SET request_status = ?, admin_notes = ?, updated_at = NOW()
            WHERE id = ?
        ");
        return $stmt->execute([$status, $notes, $requestId]);
    }
    
    public function addPart($data) {
        $stmt = $this->db->prepare("
            INSERT INTO parts (part_number, part_name, ata_chapter, part_condition, certification, quantity, price, location, supplier_id)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ");
        return $stmt->execute([
            $data['part_number'],
            $data['part_name'],
            $data['ata_chapter'],
            $data['part_condition'],
            $data['certification'],
            $data['quantity'],
            $data['price'],
            $data['location'],
            $data['supplier_id'] ?? null
        ]);
    }
    
    public function updatePart($id, $data) {
        $stmt = $this->db->prepare("
            UPDATE parts 
            SET quantity = ?, price = ?, is_available = ?, updated_at = NOW()
            WHERE id = ?
        ");
        return $stmt->execute([$data['quantity'], $data['price'], $data['is_available'], $id]);
    }
}
?>