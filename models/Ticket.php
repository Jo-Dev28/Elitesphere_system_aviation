<?php
class Ticket {
    private $db;
    
    public function __construct() {
        $this->db = Database::getInstance()->getConnection();
    }
    
    public function create($data) {
        $stmt = $this->db->prepare("
            INSERT INTO maintenance_tickets (client_id, aircraft_id, title, description, ata_chapter, priority, ticket_status)
            VALUES (?, ?, ?, ?, ?, ?, 'open')
        ");
        
        $stmt->execute([
            $data['client_id'],
            $data['aircraft_id'],
            $data['title'],
            $data['description'],
            $data['ata_chapter'] ?? null,
            $data['priority'] ?? 'medium'
        ]);
        
        return $this->db->lastInsertId();
    }
    
    public function getById($id) {
        $stmt = $this->db->prepare("
            SELECT t.*, 
                   a.registration, a.manufacturer, a.model,
                   c.user_id as client_user_id,
                   CONCAT(uc.first_name, ' ', uc.last_name) as client_name,
                   CONCAT(ue.first_name, ' ', ue.last_name) as engineer_name
            FROM maintenance_tickets t
            LEFT JOIN aircraft a ON t.aircraft_id = a.id
            LEFT JOIN clients c ON t.client_id = c.id
            LEFT JOIN users uc ON c.user_id = uc.id
            LEFT JOIN engineers e ON t.engineer_id = e.id
            LEFT JOIN users ue ON e.user_id = ue.id
            WHERE t.id = ?
        ");
        $stmt->execute([$id]);
        return $stmt->fetch();
    }
    
    public function getClientTickets($clientUserId, $limit = null) {
        $sql = "
            SELECT t.*, a.registration, a.model
            FROM maintenance_tickets t
            JOIN clients c ON t.client_id = c.id
            JOIN aircraft a ON t.aircraft_id = a.id
            WHERE c.user_id = ?
            ORDER BY t.created_at DESC
        ";
        if ($limit) $sql .= " LIMIT " . intval($limit);
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute([$clientUserId]);
        return $stmt->fetchAll();
    }
    
    public function getEngineerTickets($engineerUserId) {
        $stmt = $this->db->prepare("
            SELECT t.*, a.registration, a.model,
                   CONCAT(uc.first_name, ' ', uc.last_name) as client_name
            FROM maintenance_tickets t
            JOIN engineers e ON t.engineer_id = e.id
            JOIN aircraft a ON t.aircraft_id = a.id
            JOIN clients c ON t.client_id = c.id
            JOIN users uc ON c.user_id = uc.id
            WHERE e.user_id = ?
            ORDER BY t.created_at DESC
        ");
        $stmt->execute([$engineerUserId]);
        return $stmt->fetchAll();
    }
    
    public function getAllTickets($filters = []) {
        $sql = "
            SELECT t.*, a.registration, a.model,
                   CONCAT(uc.first_name, ' ', uc.last_name) as client_name,
                   CONCAT(ue.first_name, ' ', ue.last_name) as engineer_name
            FROM maintenance_tickets t
            LEFT JOIN aircraft a ON t.aircraft_id = a.id
            LEFT JOIN clients c ON t.client_id = c.id
            LEFT JOIN users uc ON c.user_id = uc.id
            LEFT JOIN engineers e ON t.engineer_id = e.id
            LEFT JOIN users ue ON e.user_id = ue.id
            WHERE 1=1
        ";
        $params = [];
        
        if (!empty($filters['status'])) {
            $sql .= " AND t.ticket_status = ?";
            $params[] = $filters['status'];
        }
        if (!empty($filters['priority'])) {
            $sql .= " AND t.priority = ?";
            $params[] = $filters['priority'];
        }
        
        $sql .= " ORDER BY t.created_at DESC";
        
        $stmt = $this->db->prepare($sql);
        $stmt->execute($params);
        return $stmt->fetchAll();
    }
    
    public function updateStatus($ticketId, $status) {
        $stmt = $this->db->prepare("
            UPDATE maintenance_tickets 
            SET ticket_status = ?, updated_at = NOW()
            WHERE id = ?
        ");
        return $stmt->execute([$status, $ticketId]);
    }
    
    public function assignEngineer($ticketId, $engineerId) {
        $stmt = $this->db->prepare("
            UPDATE maintenance_tickets 
            SET engineer_id = ?, ticket_status = 'assigned', updated_at = NOW()
            WHERE id = ?
        ");
        return $stmt->execute([$engineerId, $ticketId]);
    }
    
    public function addUpdate($data) {
        $stmt = $this->db->prepare("
            INSERT INTO ticket_updates (ticket_id, user_id, message, is_internal)
            VALUES (?, ?, ?, ?)
        ");
        return $stmt->execute([
            $data['ticket_id'],
            $data['user_id'],
            $data['message'],
            $data['is_internal'] ?? false
        ]);
    }
    
    public function getUpdates($ticketId) {
        $stmt = $this->db->prepare("
            SELECT tu.*, CONCAT(u.first_name, ' ', u.last_name) as user_name, u.role_id
            FROM ticket_updates tu
            JOIN users u ON tu.user_id = u.id
            WHERE tu.ticket_id = ?
            ORDER BY tu.created_at ASC
        ");
        $stmt->execute([$ticketId]);
        return $stmt->fetchAll();
    }
    
    public function submitReport($ticketId, $data) {
        $stmt = $this->db->prepare("
            UPDATE maintenance_tickets 
            SET report_file = ?, actual_hours = ?, ticket_status = 'report_submitted', updated_at = NOW()
            WHERE id = ?
        ");
        return $stmt->execute([$data['report'], $data['actual_hours'], $ticketId]);
    }
    
    public function getClientStats($clientUserId) {
        $stmt = $this->db->prepare("
            SELECT 
                COUNT(*) as total,
                SUM(CASE WHEN ticket_status IN ('open', 'under_review', 'assigned', 'in_progress') THEN 1 ELSE 0 END) as active,
                SUM(CASE WHEN ticket_status = 'completed' THEN 1 ELSE 0 END) as completed,
                SUM(CASE WHEN ticket_status = 'closed' THEN 1 ELSE 0 END) as closed
            FROM maintenance_tickets t
            JOIN clients c ON t.client_id = c.id
            WHERE c.user_id = ?
        ");
        $stmt->execute([$clientUserId]);
        return $stmt->fetch();
    }
    
    public function getEngineerStats($engineerUserId) {
        $stmt = $this->db->prepare("
            SELECT 
                COUNT(*) as total,
                SUM(CASE WHEN ticket_status = 'in_progress' THEN 1 ELSE 0 END) as in_progress,
                SUM(CASE WHEN ticket_status = 'completed' THEN 1 ELSE 0 END) as completed,
                AVG(client_rating) as avg_rating
            FROM maintenance_tickets t
            JOIN engineers e ON t.engineer_id = e.id
            WHERE e.user_id = ?
        ");
        $stmt->execute([$engineerUserId]);
        return $stmt->fetch();
    }
    
    public function getAvailableEngineers() {
        $stmt = $this->db->prepare("
            SELECT e.*, CONCAT(u.first_name, ' ', u.last_name) as name
            FROM engineers e
            JOIN users u ON e.user_id = u.id
            WHERE e.is_available = 1
            ORDER BY e.rating DESC
        ");
        $stmt->execute();
        return $stmt->fetchAll();
    }
}
?>