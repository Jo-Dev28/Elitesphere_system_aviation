<?php
require_once '../config/Auth.php';

class AuthController {
    private $auth;
    
    public function __construct() {
        $this->auth = new Auth();
    }
    
    public function processLogin() {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            header('Location: /elitesphere/login');
            exit;
        }
        
        $email = $_POST['email'] ?? '';
        $password = $_POST['password'] ?? '';
        
        $result = $this->auth->login($email, $password);
        
        if ($result['success']) {
            $this->auth->redirectBasedOnRole();
        } else {
            $_SESSION['login_error'] = $result['message'];
            header('Location: /elitesphere/login');
        }
        exit;
    }
    
    public function processRegister() {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            header('Location: /elitesphere/register');
            exit;
        }
        
        // Validate password match
        if ($_POST['password'] !== $_POST['confirm_password']) {
            $_SESSION['register_error'] = 'Passwords do not match';
            header('Location: /elitesphere/register');
            exit;
        }
        
        $result = $this->auth->registerClient($_POST);
        
        if ($result['success']) {
            $_SESSION['register_success'] = 'Registration successful! Welcome aboard.';
            $this->auth->redirectBasedOnRole();
        } else {
            $_SESSION['register_error'] = $result['message'];
            header('Location: /elitesphere/register');
        }
        exit;
    }
    
    public function logout() {
        $this->auth->logout();
        header('Location: /elitesphere/');
        exit;
    }
}
?>