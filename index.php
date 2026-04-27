<?php
// ============================================
// ELITESPHERE AVIATION SOLUTIONS
// ENTERPRISE PLATFORM - FRONT CONTROLLER
// ============================================

session_start();

// Error reporting (disable in production)
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Define base path
define('BASE_PATH', dirname(__FILE__));
define('BASE_URL', '/elitesphere');

// Autoloader
spl_autoload_register(function ($class) {
    $prefix = '';
    $base_dir = BASE_PATH . '/';
    
    $files = [
        $base_dir . 'controllers/' . $class . '.php',
        $base_dir . 'models/' . $class . '.php',
        $base_dir . 'config/' . $class . '.php'
    ];
    
    foreach ($files as $file) {
        if (file_exists($file)) {
            require_once $file;
            return;
        }
    }
});

// Load configuration
require_once BASE_PATH . '/config/database.php';
require_once BASE_PATH . '/config/routes.php';

// Simple Router
$request = $_SERVER['REQUEST_URI'];
$request = str_replace(BASE_URL, '', $request);
$request = parse_url($request, PHP_URL_PATH);
$request = rtrim($request, '/');
if (empty($request)) $request = '/';

$routeFound = false;

foreach ($routes as $route => $handler) {
    $pattern = '#^' . $route . '$#';
    if (preg_match($pattern, $request, $matches)) {
        $routeFound = true;
        $controllerName = $handler['controller'];
        $method = $handler['method'];
        
        if (file_exists(BASE_PATH . '/controllers/' . $controllerName . '.php')) {
            require_once BASE_PATH . '/controllers/' . $controllerName . '.php';
            $controller = new $controllerName();
            array_shift($matches);
            call_user_func_array([$controller, $method], $matches);
        } else {
            die("Controller not found: " . $controllerName);
        }
        break;
    }
}

if (!$routeFound) {
    require_once BASE_PATH . '/controllers/PageController.php';
    $controller = new PageController();
    $controller->show404();
}
?>