<?php
class Auth {
    private $db;
    
    public function __construct() {
        $this->db = Database::getInstance()->getConnection();
        if (session_status() === PHP_SESSION_NONE) {
            session_start();
        }
    }
    
    public function login($email, $password) {
        $stmt = $this->db->prepare("
            SELECT u.*, r.name as role_name 
            FROM users u 
            JOIN roles r ON u.role_id = r.id 
            WHERE u.email = ? AND u.is_active = 1
        ");
        $stmt->execute([$email]);
        $user = $stmt->fetch();
        
        if ($user && password_verify($password, $user['password_hash'])) {
            $_SESSION['user_id'] = $user['id'];
            $_SESSION['user_email'] = $user['email'];
            $_SESSION['user_name'] = $user['first_name'] . ' ' . $user['last_name'];
            $_SESSION['role'] = $user['role_name'];
            $_SESSION['user_data'] = $user;
            
            // Update last login
            $update = $this->db->prepare("UPDATE users SET last_login = NOW() WHERE id = ?");
            $update->execute([$user['id']]);
            
            // Log audit
            $this->auditLog($user['id'], 'login', 'user', $user['id']);
            
            return ['success' => true, 'role' => $user['role_name'], 'user' => $user];
        }
        
        return ['success' => false, 'message' => 'Invalid email or password'];
    }
    
    public function logout() {
        if (isset($_SESSION['user_id'])) {
            $this->auditLog($_SESSION['user_id'], 'logout', 'user', $_SESSION['user_id']);
        }
        $_SESSION = array();
        session_destroy();
        return true;
    }
    
    public function isLoggedIn() {
        return isset($_SESSION['user_id']);
    }
    
    public function getCurrentUser() {
        if (!$this->isLoggedIn()) return null;
        return $_SESSION['user_data'] ?? null;
    }
    
    public function getRole() {
        return $_SESSION['role'] ?? null;
    }
    
    public function hasRole($roles) {
        if (!is_array($roles)) $roles = [$roles];
        return isset($_SESSION['role']) && in_array($_SESSION['role'], $roles);
    }
    
    public function requireRole($roles) {
        if (!$this->isLoggedIn()) {
            header('Location: ../../views/pages/login.php');
            exit;
        }
        
        if (!$this->hasRole($roles)) {
            header('Location: /elitesphere/unauthorized');
            exit;
        }
    }
    
    public function redirectBasedOnRole() {
        $role = $this->getRole();
        
        switch($role) {
            case 'admin':
                header('Location: ../../views/admin/dashboard');
                break;
            case 'engineer':
                header('Location: ../../views/engineer/dashboard');
                break;
            case 'client':
                header('Location: ../../views/client/dashboard');
                break;
            default:
                header('Location: ../../views/pages/login.php');
        }
        exit;
    }
    
    public function registerClient($data) {
        $this->db->beginTransaction();
        
        try {
            // Check if email exists
            $check = $this->db->prepare("SELECT id FROM users WHERE email = ?");
            $check->execute([$data['email']]);
            if ($check->fetch()) {
                return ['success' => false, 'message' => 'Email already registered'];
            }
            
            // Create user
            $hashedPassword = password_hash($data['password'], PASSWORD_DEFAULT);
            $stmt = $this->db->prepare("
                INSERT INTO users (email, password_hash, first_name, last_name, phone, company_name, role_id)
                VALUES (?, ?, ?, ?, ?, ?, 2)
            ");
            $stmt->execute([
                $data['email'], 
                $hashedPassword, 
                $data['first_name'],
                $data['last_name'], 
                $data['phone'] ?? null, 
                $data['company_name'] ?? null
            ]);
            
            $userId = $this->db->lastInsertId();
            
            // Create client profile
            $stmt2 = $this->db->prepare("
                INSERT INTO clients (user_id, client_type, address)
                VALUES (?, ?, ?)
            ");
            $stmt2->execute([$userId, $data['client_type'] ?? 'operator', $data['address'] ?? null]);
            
            $this->db->commit();
            
            // Auto-login
            return $this->login($data['email'], $data['password']);
            
        } catch (Exception $e) {
            $this->db->rollBack();
            return ['success' => false, 'message' => 'Registration failed: ' . $e->getMessage()];
        }
    }
    
    private function auditLog($userId, $action, $entityType, $entityId, $oldData = null, $newData = null) {
        $stmt = $this->db->prepare("
            INSERT INTO audit_logs (user_id, action, entity_type, entity_id, old_data, new_data, ip_address, user_agent)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ");
        
        $ip = $_SERVER['REMOTE_ADDR'] ?? null;
        $ua = $_SERVER['HTTP_USER_AGENT'] ?? null;
        
        $stmt->execute([
            $userId, $action, $entityType, $entityId,
            $oldData ? json_encode($oldData) : null,
            $newData ? json_encode($newData) : null,
            $ip, $ua
        ]);
    }
    
    public function createNotification($userId, $title, $message, $type = 'info', $relatedUrl = null) {
        $stmt = $this->db->prepare("
            INSERT INTO notifications (user_id, title, message, notification_type, related_url)
            VALUES (?, ?, ?, ?, ?)
        ");
        return $stmt->execute([$userId, $title, $message, $type, $relatedUrl]);
    }
}
?>