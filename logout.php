<?php
session_start();

// Check if this is a GET request (coming from logout link) or POST
if ($_SERVER['REQUEST_METHOD'] === 'POST' || !isset($_GET['confirm'])) {
    // Clear all session variables
    $_SESSION = array();
    
    // Destroy the session cookie
    if (isset($_COOKIE[session_name()])) {
        setcookie(session_name(), '', time()-3600, '/');
    }
    
    // Destroy the session
    session_destroy();
    
    // Show logout success message
    ?>
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Logged Out - ELITESPHERE</title>
        <script src="https://cdn.tailwindcss.com"></script>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
        <style>
            body {
                background: linear-gradient(135deg, #0a1928 0%, #0d2840 50%, #0a1928 100%);
            }
            .glass-card {
                background: rgba(255, 255, 255, 0.05);
                backdrop-filter: blur(10px);
                border: 1px solid rgba(255, 255, 255, 0.1);
            }
        </style>
    </head>
    <body class="min-h-screen flex items-center justify-center py-20 px-6">
        <div class="max-w-md w-full text-center">
            <div class="glass-card rounded-xl p-8">
                <div class="mb-6">
                    <div class="w-20 h-20 bg-green-500/20 rounded-full flex items-center justify-center mx-auto">
                        <i class="fas fa-check-circle text-5xl text-green-400"></i>
                    </div>
                </div>
                <h2 class="text-2xl font-bold text-white mb-2">Logged Out Successfully</h2>
                <p class="text-gray-400 mb-6">You have been securely logged out of your account.</p>
                <a href="/elitesphere/views/pages/login.php" class="inline-block px-6 py-3 bg-blue-600 text-white rounded-lg hover:bg-blue-700 transition">
                    <i class="fas fa-sign-in-alt mr-2"></i>Login Again
                </a>
                <a href="/elitesphere/views/pages/home.php" class="inline-block px-6 py-3 ml-3 border border-gray-600 text-gray-300 rounded-lg hover:bg-gray-800 transition">
                    <i class="fas fa-home mr-2"></i>Home
                </a>
            </div>
        </div>
    </body>
    </html>
    <?php
    exit;
} else {
    // Show confirmation page before logging out
    ?>
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Logout - ELITESPHERE</title>
        <script src="https://cdn.tailwindcss.com"></script>
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
        <style>
            body {
                background: linear-gradient(135deg, #0a1928 0%, #0d2840 50%, #0a1928 100%);
            }
            .glass-card {
                background: rgba(255, 255, 255, 0.05);
                backdrop-filter: blur(10px);
                border: 1px solid rgba(255, 255, 255, 0.1);
            }
        </style>
    </head>
    <body class="min-h-screen flex items-center justify-center py-20 px-6">
        <div class="max-w-md w-full text-center">
            <div class="glass-card rounded-xl p-8">
                <div class="mb-6">
                    <div class="w-20 h-20 bg-yellow-500/20 rounded-full flex items-center justify-center mx-auto">
                        <i class="fas fa-sign-out-alt text-5xl text-yellow-400"></i>
                    </div>
                </div>
                <h2 class="text-2xl font-bold text-white mb-2">Confirm Logout</h2>
                <p class="text-gray-400 mb-6">Are you sure you want to logout from your account?</p>
                <div class="flex justify-center space-x-3">
                    <a href="?confirm=yes" class="px-6 py-3 bg-red-600 text-white rounded-lg hover:bg-red-700 transition">
                        <i class="fas fa-sign-out-alt mr-2"></i>Yes, Logout
                    </a>
                    <a href="javascript:history.back()" class="px-6 py-3 border border-gray-600 text-gray-300 rounded-lg hover:bg-gray-800 transition">
                        <i class="fas fa-times mr-2"></i>Cancel
                    </a>
                </div>
            </div>
        </div>
    </body>
    </html>
    <?php
    exit;
}
?>