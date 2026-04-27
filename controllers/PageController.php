<?php
require_once 'config/Auth.php';

class PageController {
    private $auth;
    private $db;
    
    public function __construct() {
        $this->auth = new Auth();
        $this->db = Database::getInstance()->getConnection();
    }
    
    public function home() {
        // Get stats for homepage
        $stats = [];
        try {
            $stmt = $this->db->query("SELECT COUNT(*) as total_parts FROM parts WHERE is_available = 1");
            $stats['parts'] = $stmt->fetch();
            
            $stmt = $this->db->query("SELECT COUNT(*) as total_tickets FROM maintenance_tickets");
            $stats['tickets'] = $stmt->fetch();
        } catch(Exception $e) {
            $stats = ['parts' => ['total_parts' => 0], 'tickets' => ['total_tickets' => 0]];
        }
        
        $showAnimation = !isset($_COOKIE['animation_shown']);
        $this->render('home', [
            'title' => 'Home',
            'showAnimation' => $showAnimation,
            'stats' => $stats
        ]);
    }
    
    public function about() {
        $this->render('about', ['title' => 'About Us']);
    }
    
    public function services() {
        $services = [
            ['id' => 'maintenance', 'name' => 'Aircraft Maintenance Coordination', 'icon' => '🔧', 'description' => '24/7 maintenance tracking and coordination', 'slug' => 'aircraft-maintenance-coordination'],
            ['id' => 'marketplace', 'name' => 'Spare Parts Marketplace', 'icon' => '🛒', 'description' => 'Global sourcing for certified parts', 'slug' => 'spare-parts-marketplace'],
            ['id' => 'compliance', 'name' => 'Aviation Compliance Consulting', 'icon' => '📋', 'description' => 'Stay compliant with international regulations', 'slug' => 'aviation-compliance-regulatory-consulting'],
            ['id' => 'acquisition', 'name' => 'Aircraft Acquisition & Leasing', 'icon' => '✈️', 'description' => 'Expert guidance through purchase and leasing', 'slug' => 'aircraft-acquisition-leasing-support'],
            ['id' => 'advisory', 'name' => 'Strategic Aviation Advisory', 'icon' => '📊', 'description' => 'High-level strategic planning', 'slug' => 'strategic-aviation-advisory']
        ];
        $this->render('services', ['title' => 'Services', 'services' => $services]);
    }
    
    public function serviceDetail($slug) {
        $services = [
            'aircraft-maintenance-coordination' => [
                'title' => 'Aircraft Maintenance Coordination',
                'icon' => 'fa-tools',
                'overview' => 'Our comprehensive maintenance coordination system ensures your fleet remains airworthy with minimal downtime.',
                'features' => [
                    '24/7 ticket-based maintenance requests',
                    'Real-time status tracking',
                    'Certified engineer network',
                    'Digital documentation and reporting',
                    'Compliance with FAA/EASA regulations'
                ],
                'workflow' => ['Submit Issue', 'Admin Review', 'Engineer Assignment', 'Maintenance Execution', 'Report & Validation', 'Feedback & Close'],
                'benefits' => [
                    'Reduced aircraft downtime by up to 40%',
                    'Complete transparency throughout process',
                    'Centralized maintenance history',
                    'Cost optimization through competitive bidding'
                ]
            ],
            'spare-parts-marketplace' => [
                'title' => 'Spare Parts Marketplace',
                'icon' => 'fa-shopping-cart',
                'overview' => 'Access a global network of certified aviation parts suppliers with our intelligent marketplace.',
                'features' => [
                    'Search by part number or ATA chapter',
                    'Real-time availability checking',
                    'RFQ management system',
                    'Supplier verification and ratings',
                    'Delivery tracking'
                ],
                'workflow' => ['Search Parts', 'Check Availability', 'Submit RFQ', 'Admin Validation', 'Supplier Confirmation', 'Delivery Tracking'],
                'benefits' => [
                    'Access to 5000+ certified parts',
                    'Competitive pricing through multiple quotes',
                    'Reduced procurement time',
                    'Guaranteed authenticity and certification'
                ]
            ],
            'aviation-compliance-regulatory-consulting' => [
                'title' => 'Aviation Compliance & Regulatory Consulting',
                'icon' => 'fa-gavel',
                'overview' => 'Navigate complex aviation regulations with our expert compliance consulting services.',
                'features' => [
                    'Regulatory gap analysis',
                    'SMS implementation',
                    'Audit preparation',
                    'Training programs',
                    'Continuous monitoring'
                ],
                'workflow' => ['Initial Assessment', 'Gap Analysis', 'Implementation Plan', 'Training', 'Audit Preparation', 'Continuous Monitoring'],
                'benefits' => [
                    'Avoid regulatory penalties',
                    'Streamlined certification process',
                    'Enhanced safety culture',
                    'International compliance coverage'
                ]
            ],
            'aircraft-acquisition-leasing-support' => [
                'title' => 'Aircraft Acquisition & Leasing Support',
                'icon' => 'fa-plane',
                'overview' => 'Expert guidance through every step of aircraft acquisition and leasing transactions.',
                'features' => [
                    'Market research and analysis',
                    'Technical evaluation',
                    'Financial modeling',
                    'Negotiation support',
                    'Legal documentation review'
                ],
                'workflow' => ['Needs Assessment', 'Market Search', 'Technical Evaluation', 'Financial Analysis', 'Negotiation Support', 'Transaction Closing'],
                'benefits' => [
                    'Save 5-15% on acquisition costs',
                    'Avoid common pitfalls',
                    'Access to off-market opportunities',
                    'End-to-end transaction management'
                ]
            ],
            'strategic-aviation-advisory' => [
                'title' => 'Strategic Aviation Advisory',
                'icon' => 'fa-chart-line',
                'overview' => 'Strategic consulting for aviation businesses looking to optimize operations and drive growth.',
                'features' => [
                    'Fleet optimization',
                    'Route profitability analysis',
                    'Operational efficiency review',
                    'Growth strategy development',
                    'M&A advisory'
                ],
                'workflow' => ['Discovery', 'Analysis', 'Strategy Development', 'Implementation Roadmap', 'Performance Monitoring', 'Ongoing Advisory'],
                'benefits' => [
                    'Data-driven decision making',
                    'Improved operational efficiency',
                    'Enhanced profitability',
                    'Sustainable growth strategies'
                ]
            ]
        ];
        
        $service = $services[$slug] ?? null;
        if (!$service) {
            $this->show404();
            return;
        }
        
        $this->render('service-detail', [
            'title' => $service['title'],
            'service' => $service,
            'slug' => $slug
        ]);
    }
    
    public function marketplace() {
        // Fetch parts from database
        $parts = [];
        try {
            $stmt = $this->db->query("
                SELECT p.*, s.name as supplier_name 
                FROM parts p 
                LEFT JOIN suppliers s ON p.supplier_id = s.id 
                WHERE p.is_available = 1 
                ORDER BY p.created_at DESC 
                LIMIT 12
            ");
            $parts = $stmt->fetchAll();
        } catch(Exception $e) {
            $parts = [];
        }
        
        $this->render('marketplace', [
            'title' => 'Spare Parts Marketplace',
            'parts' => $parts
        ]);
    }
    
    public function compliance() {
        $this->render('compliance', ['title' => 'Compliance Consulting']);
    }
    
    public function acquisition() {
        $this->render('acquisition', ['title' => 'Aircraft Acquisition']);
    }
    
    public function partners() {
        // Fetch partners from database
        $partners = [];
        try {
            $stmt = $this->db->query("
                SELECT * FROM suppliers WHERE is_partner = 1 ORDER BY rating DESC
            ");
            $partners = $stmt->fetchAll();
        } catch(Exception $e) {
            $partners = [];
        }
        
        $this->render('partners', [
            'title' => 'Our Partners',
            'partners' => $partners
        ]);
    }
    
    public function gallery() {
        $galleryImages = [
            ['url' => 'https://images.unsplash.com/photo-1540962351504-03099e0a754b', 'title' => 'Aircraft Maintenance Facility', 'category' => 'Facility'],
            ['url' => 'https://images.unsplash.com/photo-1436491865332-7a61a109cc05', 'title' => 'Parts Warehouse', 'category' => 'Inventory'],
            ['url' => 'https://images.unsplash.com/photo-1542296332-2e4473faf563', 'title' => 'Engineering Team', 'category' => 'Team'],
            ['url' => 'https://images.unsplash.com/photo-1569154941061-e231b4725ef3', 'title' => 'Control Center', 'category' => 'Operations'],
            ['url' => 'https://images.unsplash.com/photo-1556388158-158ea5ccacbd', 'title' => 'Aircraft Delivery', 'category' => 'Service'],
            ['url' => 'https://images.unsplash.com/photo-1540962351504-03099e0a754b', 'title' => 'Aviation Summit', 'category' => 'Events']
        ];
        
        $this->render('gallery', [
            'title' => 'Gallery',
            'galleryImages' => $galleryImages
        ]);
    }
    
    public function testimonials() {
        $testimonials = [
            ['name' => 'Michael Chen', 'company' => 'Asia Pacific Airlines', 'text' => 'The maintenance coordination system saved us 30% on downtime. Exceptional service!', 'rating' => 5, 'image' => 'https://randomuser.me/api/portraits/men/1.jpg'],
            ['name' => 'Sarah Johnson', 'company' => 'Executive Jet Charter', 'text' => 'Best aviation platform we have ever used. The parts marketplace is revolutionary.', 'rating' => 5, 'image' => 'https://randomuser.me/api/portraits/women/2.jpg'],
            ['name' => 'Robert Williams', 'company' => 'Global Logistics Group', 'text' => 'Professional, efficient, and reliable. Highly recommended for any aviation operation.', 'rating' => 5, 'image' => 'https://randomuser.me/api/portraits/men/3.jpg'],
            ['name' => 'Emma Davis', 'company' => 'Private Aviation Services', 'text' => 'The advisory team provided invaluable guidance for our fleet expansion.', 'rating' => 5, 'image' => 'https://randomuser.me/api/portraits/women/4.jpg'],
            ['name' => 'James Wilson', 'company' => 'Cargo Wings International', 'text' => 'Outstanding support and technical expertise. A true partner in aviation.', 'rating' => 5, 'image' => 'https://randomuser.me/api/portraits/men/5.jpg'],
            ['name' => 'Dr. Patricia Lee', 'company' => 'AeroMed Evac', 'text' => 'The compliance team helped us achieve EASA certification smoothly.', 'rating' => 5, 'image' => 'https://randomuser.me/api/portraits/women/6.jpg']
        ];
        
        $this->render('testimonials', [
            'title' => 'Client Testimonials',
            'testimonials' => $testimonials
        ]);
    }
    
    public function contact() {
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $name = $_POST['name'] ?? '';
            $email = $_POST['email'] ?? '';
            $subject = $_POST['subject'] ?? '';
            $message = $_POST['message'] ?? '';
            
            // Here you would send email or save to database
            $_SESSION['contact_success'] = 'Thank you for contacting us. We will respond within 24 hours.';
            header('Location: /elitesphere/contact');
            exit;
        }
        
        $this->render('contact', ['title' => 'Contact Us']);
    }
    
    public function login() {
        if ($this->auth->isLoggedIn()) {
            $this->auth->redirectBasedOnRole();
            return;
        }
        $this->render('login', ['title' => 'Login']);
    }
    
    public function register() {
        if ($this->auth->isLoggedIn()) {
            $this->auth->redirectBasedOnRole();
            return;
        }
        $this->render('register', ['title' => 'Register']);
    }
    
    public function show404() {
        http_response_code(404);
        $this->render('404', ['title' => 'Page Not Found']);
    }
    
    private function render($view, $data = []) {
        extract($data);
        require_once 'views/layouts/header.php';
        require_once "views/pages/{$view}.php";
        require_once 'views/layouts/footer.php';
    }
}
?>