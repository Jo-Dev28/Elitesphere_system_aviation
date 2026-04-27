<?php
$routes = [
    // Public pages
    '/?' => ['controller' => 'PageController', 'method' => 'home'],
    '/home' => ['controller' => 'PageController', 'method' => 'home'],
    '/about' => ['controller' => 'PageController', 'method' => 'about'],
    '/services' => ['controller' => 'PageController', 'method' => 'services'],
    '/services/(.+)' => ['controller' => 'PageController', 'method' => 'serviceDetail'],
    '/marketplace' => ['controller' => 'PageController', 'method' => 'marketplace'],
    '/compliance' => ['controller' => 'PageController', 'method' => 'compliance'],
    '/aircraft-acquisition' => ['controller' => 'PageController', 'method' => 'acquisition'],
    '/partners' => ['controller' => 'PageController', 'method' => 'partners'],
    '/gallery' => ['controller' => 'PageController', 'method' => 'gallery'],
    '/testimonials' => ['controller' => 'PageController', 'method' => 'testimonials'],
    '/contact' => ['controller' => 'PageController', 'method' => 'contact'],
    '/login' => ['controller' => 'PageController', 'method' => 'login'],
    '/register' => ['controller' => 'PageController', 'method' => 'register'],
    
    // Auth endpoints
    '/auth/login' => ['controller' => 'AuthController', 'method' => 'processLogin'],
    '/auth/register' => ['controller' => 'AuthController', 'method' => 'processRegister'],
    '/auth/logout' => ['controller' => 'AuthController', 'method' => 'logout'],
    
    // Client routes
    '/client/dashboard' => ['controller' => 'DashboardController', 'method' => 'clientDashboard'],
    '/engineer/dashboard' => ['controller' => 'DashboardController', 'method' => 'engineerDashboard'],
    '/admin/dashboard' => ['controller' => 'DashboardController', 'method' => 'adminDashboard'],
];
?>