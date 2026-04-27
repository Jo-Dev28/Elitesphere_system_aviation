<?php
class TicketController {
    private $auth;
    private $ticketModel;
    
    public function __construct() {
        $this->auth = new Auth();
        $this->ticketModel = new Ticket();
    }
    
    public function clientDashboard() {
        $this->auth->requireRole('client');
        $user = $this->auth->getCurrentUser();
        
        $stats = $this->ticketModel->getClientStats($user['id']);
        $tickets = $this->ticketModel->getClientTickets($user['id'], 10);
        
        $this->renderClient('dashboard', [
            'title' => 'Client Dashboard',
            'stats' => $stats,
            'tickets' => $tickets,
            'user' => $user
        ]);
    }
    
    public function createTicket() {
        $this->auth->requireRole('client');
        
        // Get user's aircraft
        $db = Database::getInstance()->getConnection();
        $stmt = $db->prepare("
            SELECT a.* FROM aircraft a
            JOIN clients c ON a.client_id = c.id
            WHERE c.user_id = ?
        ");
        $stmt->execute([$this->auth->getCurrentUser()['id']]);
        $aircraft = $stmt->fetchAll();
        
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $user = $this->auth->getCurrentUser();
            
            // Get client id
            $stmt = $db->prepare("SELECT id FROM clients WHERE user_id = ?");
            $stmt->execute([$user['id']]);
            $client = $stmt->fetch();
            
            $ticketId = $this->ticketModel->create([
                'client_id' => $client['id'],
                'aircraft_id' => $_POST['aircraft_id'],
                'title' => $_POST['title'],
                'description' => $_POST['description'],
                'ata_chapter' => $_POST['ata_chapter'] ?? null,
                'priority' => $_POST['priority'] ?? 'medium'
            ]);
            
            // Notify admin
            $this->auth->createNotification(1, 'New Maintenance Ticket', "Ticket #{$ticketId} has been created and requires review", 'warning', "/admin/tickets/{$ticketId}");
            
            $_SESSION['success'] = 'Ticket created successfully. An admin will review it shortly.';
            header("Location: /elitesphere/client/tickets/{$ticketId}");
            exit;
        }
        
        $this->renderClient('create-ticket', [
            'title' => 'Create Maintenance Ticket',
            'aircraft' => $aircraft
        ]);
    }
    
    public function viewTicket($id) {
        $this->auth->requireRole(['client', 'engineer', 'admin']);
        $ticket = $this->ticketModel->getById($id);
        
        if (!$ticket) {
            $this->show404();
            return;
        }
        
        $updates = $this->ticketModel->getUpdates($id);
        $role = $this->auth->getRole();
        
        if ($role === 'client') {
            $this->renderClient('ticket-detail', ['title' => 'Ticket Details', 'ticket' => $ticket, 'updates' => $updates]);
        } elseif ($role === 'engineer') {
            $this->renderEngineer('ticket-detail', ['title' => 'Ticket Details', 'ticket' => $ticket, 'updates' => $updates]);
        } else {
            $this->renderAdmin('ticket-detail', ['title' => 'Ticket Details', 'ticket' => $ticket, 'updates' => $updates]);
        }
    }
    
    public function addUpdate($id) {
        $this->auth->requireRole(['client', 'engineer', 'admin']);
        
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $user = $this->auth->getCurrentUser();
            
            $this->ticketModel->addUpdate([
                'ticket_id' => $id,
                'user_id' => $user['id'],
                'message' => $_POST['message'],
                'is_internal' => isset($_POST['is_internal']) && $this->auth->hasRole('admin')
            ]);
            
            // Get ticket for notification
            $ticket = $this->ticketModel->getById($id);
            
            // Notify relevant parties
            if ($this->auth->hasRole('client')) {
                $this->auth->createNotification(1, 'Client Update', "Client added an update to ticket #{$id}", 'info', "/admin/tickets/{$id}");
                if ($ticket['engineer_id']) {
                    $stmt = Database::getInstance()->getConnection()->prepare("SELECT user_id FROM engineers WHERE id = ?");
                    $stmt->execute([$ticket['engineer_id']]);
                    $eng = $stmt->fetch();
                    if ($eng) {
                        $this->auth->createNotification($eng['user_id'], 'Ticket Update', "New update on ticket #{$id}", 'info', "/engineer/tickets/{$id}");
                    }
                }
            }
            
            $_SESSION['success'] = 'Update added successfully.';
            header("Location: /elitesphere/" . ($this->auth->getRole() === 'client' ? 'client' : ($this->auth->getRole() === 'engineer' ? 'engineer' : 'admin')) . "/tickets/{$id}");
            exit;
        }
    }
    
    public function engineerDashboard() {
        $this->auth->requireRole('engineer');
        $user = $this->auth->getCurrentUser();
        
        $tickets = $this->ticketModel->getEngineerTickets($user['id']);
        $stats = $this->ticketModel->getEngineerStats($user['id']);
        
        $this->renderEngineer('dashboard', [
            'title' => 'Engineer Dashboard',
            'tickets' => $tickets,
            'stats' => $stats,
            'user' => $user
        ]);
    }
    
    public function submitReport($id) {
        $this->auth->requireRole('engineer');
        $ticket = $this->ticketModel->getById($id);
        
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $reportFile = null;
            if (isset($_FILES['report']) && $_FILES['report']['error'] === UPLOAD_ERR_OK) {
                $uploadDir = 'public/uploads/reports/';
                if (!is_dir($uploadDir)) mkdir($uploadDir, 0777, true);
                $reportFile = $uploadDir . uniqid() . '_' . basename($_FILES['report']['name']);
                move_uploaded_file($_FILES['report']['tmp_name'], $reportFile);
            }
            
            $this->ticketModel->submitReport($id, [
                'report' => $reportFile,
                'actual_hours' => $_POST['actual_hours']
            ]);
            
            // Notify client and admin
            $ticket = $this->ticketModel->getById($id);
            $stmt = Database::getInstance()->getConnection()->prepare("SELECT user_id FROM clients WHERE id = ?");
            $stmt->execute([$ticket['client_id']]);
            $client = $stmt->fetch();
            
            $this->auth->createNotification($client['user_id'], 'Maintenance Report Ready', "Engineer has submitted the report for ticket #{$id}", 'success', "/client/tickets/{$id}");
            $this->auth->createNotification(1, 'Report Submitted', "Engineer submitted report for ticket #{$id}", 'info', "/admin/tickets/{$id}");
            
            $_SESSION['success'] = 'Report submitted successfully. Waiting for admin validation.';
            header('Location: /elitesphere/engineer/dashboard');
            exit;
        }
        
        $this->renderEngineer('submit-report', ['title' => 'Submit Report', 'ticket' => $ticket]);
    }
    
    private function renderClient($view, $data = []) {
        extract($data);
        require_once 'views/layouts/header.php';
        require_once "views/client/{$view}.php";
        require_once 'views/layouts/footer.php';
    }
    
    private function renderEngineer($view, $data = []) {
        extract($data);
        require_once 'views/layouts/header.php';
        require_once "views/engineer/{$view}.php";
        require_once 'views/layouts/footer.php';
    }
    
    private function renderAdmin($view, $data = []) {
        extract($data);
        require_once 'views/layouts/header.php';
        require_once "views/admin/{$view}.php";
        require_once 'views/layouts/footer.php';
    }
    
    private function show404() {
        http_response_code(404);
        require_once 'views/layouts/header.php';
        require_once 'views/pages/404.php';
        require_once 'views/layouts/footer.php';
    }
}
?>