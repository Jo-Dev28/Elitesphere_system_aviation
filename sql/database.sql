-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Apr 22, 2026 at 10:55 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `elitesphere_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `advisory_cases`
--

CREATE TABLE `advisory_cases` (
  `id` int(11) NOT NULL,
  `case_number` varchar(50) DEFAULT NULL,
  `client_id` int(11) NOT NULL,
  `investor_type` enum('non_aviator','aviator','institutional') NOT NULL,
  `interested_in` varchar(255) DEFAULT NULL,
  `budget_min` decimal(15,2) DEFAULT NULL,
  `budget_max` decimal(15,2) DEFAULT NULL,
  `case_status` enum('education_phase','profile_created','report_generated','advisory_session','feasibility_study','acquisition_strategy','transaction_support','completed','cancelled') DEFAULT 'education_phase',
  `report_file` varchar(255) DEFAULT NULL,
  `advisory_notes` text DEFAULT NULL,
  `assigned_admin_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `advisory_cases`
--

INSERT INTO `advisory_cases` (`id`, `case_number`, `client_id`, `investor_type`, `interested_in`, `budget_min`, `budget_max`, `case_status`, `report_file`, `advisory_notes`, `assigned_admin_id`, `created_at`, `updated_at`) VALUES
(1, 'ADV-202604-81232', 1, 'aviator', 'Gulfstream G700 Acquisition', 65000000.00, 75000000.00, 'education_phase', NULL, NULL, NULL, '2026-04-20 11:27:27', '2026-04-20 11:27:27'),
(2, 'ADV-202604-82488', 2, 'aviator', 'Aircraft Leasing', 2000.00, 2500.00, 'education_phase', NULL, 'wwwwaaa', NULL, '2026-04-20 19:03:31', '2026-04-20 19:03:31'),
(3, 'ADV-202604-41374', 2, 'institutional', 'Investment Analysis', 10000.00, 12000.00, 'education_phase', NULL, 'rerefdfet', NULL, '2026-04-20 19:04:13', '2026-04-20 19:04:13');

--
-- Triggers `advisory_cases`
--
DELIMITER $$
CREATE TRIGGER `generate_case_number` BEFORE INSERT ON `advisory_cases` FOR EACH ROW BEGIN
    DECLARE new_number VARCHAR(50);
    SET new_number = CONCAT('ADV-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(RAND() * 100000), 5, '0'));
    
    WHILE EXISTS (SELECT 1 FROM advisory_cases WHERE case_number = new_number) DO
        SET new_number = CONCAT('ADV-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(RAND() * 100000), 5, '0'));
    END WHILE;
    
    SET NEW.case_number = new_number;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `aircraft`
--

CREATE TABLE `aircraft` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `registration` varchar(50) NOT NULL,
  `manufacturer` varchar(100) DEFAULT NULL,
  `model` varchar(100) DEFAULT NULL,
  `serial_number` varchar(100) DEFAULT NULL,
  `year_manufactured` int(11) DEFAULT NULL,
  `total_hours` decimal(10,2) DEFAULT 0.00,
  `last_maintenance` date DEFAULT NULL,
  `aircraft_status` enum('operational','maintenance','grounded') DEFAULT 'operational',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `aircraft`
--

INSERT INTO `aircraft` (`id`, `client_id`, `registration`, `manufacturer`, `model`, `serial_number`, `year_manufactured`, `total_hours`, `last_maintenance`, `aircraft_status`, `created_at`) VALUES
(1, 1, 'N123ES', 'Bombardier', 'Global 6000', 'BA-1234', 2019, 2450.50, NULL, 'operational', '2026-04-20 11:27:27'),
(2, 1, 'N456ES', 'Gulfstream', 'G650ER', 'G-5678', 2020, 1875.30, NULL, 'operational', '2026-04-20 11:27:27'),
(3, 2, 'N12345@', 'Bombardia', 'Global 5999', '223423212', 5, 600.00, NULL, 'operational', '2026-04-20 18:21:11'),
(5, 2, 'N123456S', 'Bombardia', 'Global 60000', '3342213423', 2000, 60.00, NULL, 'operational', '2026-04-20 18:31:19');

-- --------------------------------------------------------

--
-- Table structure for table `aircraft_acquisitions`
--

CREATE TABLE `aircraft_acquisitions` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `aircraft_type` varchar(50) DEFAULT NULL,
  `manufacturer` varchar(100) DEFAULT NULL,
  `model` varchar(100) DEFAULT NULL,
  `year_min` int(11) DEFAULT NULL,
  `year_max` int(11) DEFAULT NULL,
  `budget_min` decimal(15,2) DEFAULT NULL,
  `budget_max` decimal(15,2) DEFAULT NULL,
  `acquisition_type` enum('purchase','lease','finance') DEFAULT 'purchase',
  `status` enum('pending','in_progress','completed','cancelled') DEFAULT 'pending',
  `priority` enum('high','medium','low') DEFAULT 'medium',
  `requirements` text DEFAULT NULL,
  `assigned_admin_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `aircraft_listings`
--

CREATE TABLE `aircraft_listings` (
  `id` int(11) NOT NULL,
  `registration` varchar(50) NOT NULL,
  `manufacturer` varchar(100) DEFAULT NULL,
  `model` varchar(100) DEFAULT NULL,
  `year` int(11) DEFAULT NULL,
  `total_hours` decimal(10,2) DEFAULT NULL,
  `price` decimal(15,2) DEFAULT NULL,
  `status` enum('available','pending','sold') DEFAULT 'available',
  `description` text DEFAULT NULL,
  `images` varchar(500) DEFAULT NULL,
  `seller_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `announcements`
--

CREATE TABLE `announcements` (
  `id` int(11) NOT NULL,
  `course_id` int(11) DEFAULT NULL,
  `lecturer_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` text NOT NULL,
  `is_global` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `assignments`
--

CREATE TABLE `assignments` (
  `id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `lecturer_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `due_date` date DEFAULT NULL,
  `max_score` int(11) DEFAULT 100,
  `attachment` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `assignments`
--

INSERT INTO `assignments` (`id`, `course_id`, `lecturer_id`, `title`, `description`, `due_date`, `max_score`, `attachment`, `created_at`) VALUES
(1, 1, 7, 'CAT1', 'This is our first Assignment', '2026-04-30', 30, 'public/uploads/assignments/1776746155_THEMANIFESTATIONOFTHESONOFGOD.pdf', '2026-04-21 04:35:55'),
(2, 2, 7, 'CAT2', 'You have to do this', '2026-04-28', 50, 'public/uploads/assignments/1776746322_INTRODUCTION.docx', '2026-04-21 04:38:42'),
(3, 2, 7, 'XXXXX', 'GGGGGG', '2026-04-30', 100, 'public/uploads/assignments/1776746560_THEMANIFESTATIONOFTHESONOFGOD.pdf', '2026-04-21 04:42:40');

-- --------------------------------------------------------

--
-- Table structure for table `assignment_submissions`
--

CREATE TABLE `assignment_submissions` (
  `id` int(11) NOT NULL,
  `assignment_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `submission_text` text DEFAULT NULL,
  `attachment` varchar(500) DEFAULT NULL,
  `submitted_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `score` int(11) DEFAULT NULL,
  `feedback` text DEFAULT NULL,
  `graded_by` int(11) DEFAULT NULL,
  `graded_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `assignment_submissions`
--

INSERT INTO `assignment_submissions` (`id`, `assignment_id`, `student_id`, `submission_text`, `attachment`, `submitted_at`, `score`, `feedback`, `graded_by`, `graded_at`) VALUES
(1, 1, 6, 'here is my assignment', 'public/uploads/assignments/1776747704_6_JSE_Strategie_Media_Contenu2.docx', '2026-04-21 05:01:44', 25, 'that good marks', 7, '2026-04-22 08:29:49'),
(2, 2, 4, 'dfgedre', 'public/uploads/assignments/1776748510_4_INTRODUCTION.docx', '2026-04-21 05:15:10', 45, 'wwww', 7, '2026-04-22 08:41:42');

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `entity_type` varchar(50) DEFAULT NULL,
  `entity_id` int(11) DEFAULT NULL,
  `old_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`old_data`)),
  `new_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`new_data`)),
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `user_id`, `action`, `entity_type`, `entity_id`, `old_data`, `new_data`, `ip_address`, `user_agent`, `created_at`) VALUES
(1, 1, 'system_initialization', 'database', NULL, NULL, NULL, '127.0.0.1', NULL, '2026-04-20 11:27:28');

-- --------------------------------------------------------

--
-- Table structure for table `clients`
--

CREATE TABLE `clients` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `client_type` enum('operator','investor','both') DEFAULT 'operator',
  `address` text DEFAULT NULL,
  `tax_id` varchar(100) DEFAULT NULL,
  `credit_limit` decimal(15,2) DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `clients`
--

INSERT INTO `clients` (`id`, `user_id`, `client_type`, `address`, `tax_id`, `credit_limit`) VALUES
(1, 2, 'operator', '123 Aviation Boulevard, Miami, FL 33126', 'TAX-987654321', 0.00),
(2, 4, 'operator', 'ddd', NULL, 0.00);

-- --------------------------------------------------------

--
-- Stand-in structure for view `client_dashboard_stats`
-- (See below for the actual view)
--
CREATE TABLE `client_dashboard_stats` (
`client_id` int(11)
,`first_name` varchar(100)
,`last_name` varchar(100)
,`total_tickets` bigint(21)
,`active_tickets` decimal(22,0)
,`total_rfqs` bigint(21)
,`active_advisory_cases` bigint(21)
);

-- --------------------------------------------------------

--
-- Table structure for table `compliance_certificates`
--

CREATE TABLE `compliance_certificates` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `certificate_type` varchar(100) DEFAULT NULL,
  `certificate_number` varchar(100) DEFAULT NULL,
  `issue_date` date DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `status` enum('pending','approved','rejected') DEFAULT 'pending',
  `approved_by` int(11) DEFAULT NULL,
  `approved_date` timestamp NULL DEFAULT NULL,
  `rejection_reason` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `compliance_certificates`
--

INSERT INTO `compliance_certificates` (`id`, `client_id`, `certificate_type`, `certificate_number`, `issue_date`, `expiry_date`, `file_path`, `status`, `approved_by`, `approved_date`, `rejection_reason`, `created_at`) VALUES
(1, 2, 'FAA Part 145', '1111', '2026-04-20', '2027-07-20', 'public/uploads/certificates/1776702082_THE MANIFESTATION OF THE SON OF GOD.pdf', 'pending', NULL, NULL, NULL, '2026-04-20 16:21:22');

-- --------------------------------------------------------

--
-- Table structure for table `compliance_regulations`
--

CREATE TABLE `compliance_regulations` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `authority` varchar(100) DEFAULT NULL,
  `category` varchar(50) DEFAULT NULL,
  `effective_date` date DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `compliance_regulations`
--

INSERT INTO `compliance_regulations` (`id`, `title`, `description`, `authority`, `category`, `effective_date`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Final Creaft', 'Has done', 'aaaaa', 'FAA', '2026-04-20', 'active', '2026-04-20 16:20:14', '2026-04-20 16:20:14');

-- --------------------------------------------------------

--
-- Table structure for table `courses`
--

CREATE TABLE `courses` (
  `id` int(11) NOT NULL,
  `course_code` varchar(20) NOT NULL,
  `course_name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `lecturer_id` int(11) DEFAULT NULL,
  `assigned_by` int(11) DEFAULT NULL,
  `assigned_by_admin` int(11) DEFAULT NULL,
  `assigned_at` timestamp NULL DEFAULT NULL,
  `category` enum('aviation','engineering','business','regulatory','general') DEFAULT 'aviation',
  `level` enum('beginner','intermediate','advanced') DEFAULT 'beginner',
  `duration_hours` int(11) DEFAULT 0,
  `start_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `enrollment_deadline` date DEFAULT NULL,
  `max_students` int(11) DEFAULT 50,
  `thumbnail` varchar(500) DEFAULT NULL,
  `status` enum('draft','published','archived') DEFAULT 'draft',
  `created_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `price` decimal(10,2) DEFAULT 499.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `courses`
--

INSERT INTO `courses` (`id`, `course_code`, `course_name`, `description`, `lecturer_id`, `assigned_by`, `assigned_by_admin`, `assigned_at`, `category`, `level`, `duration_hours`, `start_date`, `end_date`, `enrollment_deadline`, `max_students`, `thumbnail`, `status`, `created_by`, `created_at`, `updated_at`, `price`) VALUES
(1, 'AV101', 'Introduction to Aviation', 'Learn the fundamentals of aviation, including history, basic principles, and industry overview.', 7, NULL, NULL, NULL, 'aviation', 'beginner', 20, NULL, NULL, NULL, 50, NULL, 'published', NULL, '2026-04-21 02:38:26', '2026-04-21 04:13:04', 499.00),
(2, 'AV201', 'Aircraft Systems', 'Comprehensive study of aircraft systems including electrical, hydraulic, and pneumatic systems.', 7, NULL, NULL, NULL, 'aviation', 'intermediate', 30, NULL, NULL, NULL, 50, NULL, 'published', NULL, '2026-04-21 02:38:26', '2026-04-21 04:13:14', 499.00),
(3, 'ENG101', 'Aircraft Engine Maintenance', 'Basic principles of aircraft engine maintenance and troubleshooting.', 5, NULL, NULL, NULL, 'engineering', 'beginner', 25, NULL, NULL, NULL, 50, NULL, 'published', NULL, '2026-04-21 02:38:26', '2026-04-21 02:38:26', 499.00),
(4, 'AV003', 'Aviation', 'this is an aviation lesson', 7, NULL, NULL, NULL, 'aviation', 'beginner', 400, NULL, NULL, NULL, 50, NULL, 'draft', NULL, '2026-04-21 03:42:22', '2026-04-21 03:42:22', 499.00),
(5, 'AV00776', 'wwww', 'fffffffffddd', NULL, NULL, NULL, NULL, 'business', 'advanced', 3999, '2026-04-14', '2026-05-07', NULL, 50, NULL, 'draft', 8, '2026-04-21 05:47:11', '2026-04-21 05:47:11', 499.00);

-- --------------------------------------------------------

--
-- Table structure for table `course_assignments_history`
--

CREATE TABLE `course_assignments_history` (
  `id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `lecturer_id` int(11) NOT NULL,
  `assigned_by` int(11) NOT NULL,
  `assigned_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `notes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `course_completions`
--

CREATE TABLE `course_completions` (
  `id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `completed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `certificate_issued` tinyint(1) DEFAULT 0,
  `certificate_path` varchar(500) DEFAULT NULL,
  `score_percentage` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `course_enrollments`
--

CREATE TABLE `course_enrollments` (
  `id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `enrolled_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `progress` int(11) DEFAULT 0,
  `completed_at` timestamp NULL DEFAULT NULL,
  `status` enum('active','dropped','completed') DEFAULT 'active',
  `payment_status` enum('pending','processing','paid','failed','refunded') DEFAULT 'pending',
  `admin_approved` tinyint(1) DEFAULT 0,
  `approved_by` int(11) DEFAULT NULL,
  `approved_at` timestamp NULL DEFAULT NULL,
  `payment_method` varchar(50) DEFAULT NULL,
  `payment_amount` decimal(10,2) DEFAULT NULL,
  `payment_reference` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `course_enrollments`
--

INSERT INTO `course_enrollments` (`id`, `student_id`, `course_id`, `enrolled_at`, `progress`, `completed_at`, `status`, `payment_status`, `admin_approved`, `approved_by`, `approved_at`, `payment_method`, `payment_amount`, `payment_reference`) VALUES
(7, 6, 2, '2026-04-21 05:55:50', 0, NULL, '', 'pending', 1, 8, '2026-04-21 05:56:41', NULL, NULL, NULL),
(8, 6, 3, '2026-04-21 05:57:14', 0, NULL, '', 'pending', 0, NULL, NULL, NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `course_issues`
--

CREATE TABLE `course_issues` (
  `id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `reported_by` int(11) NOT NULL,
  `issue_type` enum('technical','content','lecturer','access','other') DEFAULT 'other',
  `title` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `priority` enum('low','medium','high','urgent') DEFAULT 'medium',
  `status` enum('open','investigating','resolved','closed') DEFAULT 'open',
  `resolved_by` int(11) DEFAULT NULL,
  `resolution_notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `resolved_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `documents`
--

CREATE TABLE `documents` (
  `id` int(11) NOT NULL,
  `document_number` varchar(50) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `file_path` varchar(500) NOT NULL,
  `file_type` varchar(50) DEFAULT NULL,
  `file_size` int(11) DEFAULT NULL,
  `related_entity_type` enum('ticket','part_request','advisory_case','user') DEFAULT NULL,
  `related_entity_id` int(11) NOT NULL,
  `uploaded_by` int(11) NOT NULL,
  `doc_status` enum('pending','approved','rejected') DEFAULT 'pending',
  `approved_by` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `documents`
--

INSERT INTO `documents` (`id`, `document_number`, `title`, `file_path`, `file_type`, `file_size`, `related_entity_type`, `related_entity_id`, `uploaded_by`, `doc_status`, `approved_by`, `created_at`) VALUES
(1, 'DOC-202604-91587', 'Certificate', 'public/uploads/documents/1776711624_THEMANIFESTATIONOFTHESONOFGOD.pdf', 'application/pdf', 769967, 'ticket', 0, 4, 'pending', NULL, '2026-04-20 19:00:24'),
(2, 'DOC-202604-00610', 'pay', 'public/uploads/tickets/1776738049_INTRODUCTIONAutoRecovered.docx', 'application/vnd.openxmlformats-officedocument.word', 140944, 'ticket', 2, 1, 'approved', NULL, '2026-04-21 02:20:49');

--
-- Triggers `documents`
--
DELIMITER $$
CREATE TRIGGER `generate_document_number` BEFORE INSERT ON `documents` FOR EACH ROW BEGIN
    DECLARE new_number VARCHAR(50);
    SET new_number = CONCAT('DOC-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(RAND() * 100000), 5, '0'));
    
    WHILE EXISTS (SELECT 1 FROM documents WHERE document_number = new_number) DO
        SET new_number = CONCAT('DOC-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(RAND() * 100000), 5, '0'));
    END WHILE;
    
    SET NEW.document_number = new_number;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `engineers`
--

CREATE TABLE `engineers` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `specialization` varchar(200) DEFAULT NULL,
  `certifications` text DEFAULT NULL,
  `hourly_rate` decimal(10,2) DEFAULT NULL,
  `is_available` tinyint(1) DEFAULT 1,
  `rating` decimal(3,2) DEFAULT 5.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `engineers`
--

INSERT INTO `engineers` (`id`, `user_id`, `specialization`, `certifications`, `hourly_rate`, `is_available`, `rating`) VALUES
(1, 3, 'General Engineer', 'FAA A&P License, EASA B1.1', 185.00, 1, 5.00);

-- --------------------------------------------------------

--
-- Stand-in structure for view `engineer_dashboard_stats`
-- (See below for the actual view)
--
CREATE TABLE `engineer_dashboard_stats` (
`engineer_id` int(11)
,`first_name` varchar(100)
,`last_name` varchar(100)
,`total_assigned` bigint(21)
,`in_progress` decimal(22,0)
,`rating` decimal(3,2)
,`is_available` tinyint(1)
);

-- --------------------------------------------------------

--
-- Table structure for table `forum_replies`
--

CREATE TABLE `forum_replies` (
  `id` int(11) NOT NULL,
  `topic_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `content` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `forum_topics`
--

CREATE TABLE `forum_topics` (
  `id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` text NOT NULL,
  `is_pinned` tinyint(1) DEFAULT 0,
  `is_locked` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `forum_topics`
--

INSERT INTO `forum_topics` (`id`, `course_id`, `user_id`, `title`, `content`, `is_pinned`, `is_locked`, `created_at`, `updated_at`) VALUES
(1, 3, 6, 'HHHH', 'EERERER', 0, 0, '2026-04-21 04:50:07', '2026-04-21 04:50:07');

-- --------------------------------------------------------

--
-- Table structure for table `lecturer_assignments`
--

CREATE TABLE `lecturer_assignments` (
  `id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `lecturer_id` int(11) NOT NULL,
  `assigned_by` int(11) NOT NULL,
  `assigned_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `is_active` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `lecture_notes`
--

CREATE TABLE `lecture_notes` (
  `id` int(11) NOT NULL,
  `lecturer_id` int(11) NOT NULL,
  `course_id` int(11) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `content` longtext DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `file_type` varchar(50) DEFAULT NULL,
  `is_published` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `lecture_notes`
--

INSERT INTO `lecture_notes` (`id`, `lecturer_id`, `course_id`, `title`, `content`, `file_path`, `file_type`, `is_published`, `created_at`, `updated_at`) VALUES
(1, 7, 4, 'INTRODUCTION TO AVIATION NOTES', 'This is the notes for intro to aviation ', 'public/uploads/notes/1776743892_THEMANIFESTATIONOFTHESONOFGOD.pdf', 'application/pdf', 1, '2026-04-21 03:58:12', '2026-04-21 03:58:12');

-- --------------------------------------------------------

--
-- Table structure for table `lessons`
--

CREATE TABLE `lessons` (
  `id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `lesson_number` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` longtext DEFAULT NULL,
  `video_url` varchar(500) DEFAULT NULL,
  `video_type` enum('upload','youtube','vimeo') DEFAULT 'youtube',
  `duration_minutes` int(11) DEFAULT 0,
  `attachments` text DEFAULT NULL,
  `is_free_preview` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `lesson_progress`
--

CREATE TABLE `lesson_progress` (
  `id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `lesson_id` int(11) NOT NULL,
  `is_completed` tinyint(1) DEFAULT 0,
  `completed_at` timestamp NULL DEFAULT NULL,
  `last_watched` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `maintenance_tickets`
--

CREATE TABLE `maintenance_tickets` (
  `id` int(11) NOT NULL,
  `ticket_number` varchar(50) DEFAULT NULL,
  `aircraft_id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `engineer_id` int(11) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `ata_chapter` varchar(10) DEFAULT NULL,
  `priority` enum('low','medium','high','critical') DEFAULT 'medium',
  `ticket_status` enum('open','under_review','assigned','in_progress','report_submitted','completed','closed') DEFAULT 'open',
  `estimated_hours` decimal(8,2) DEFAULT NULL,
  `actual_hours` decimal(8,2) DEFAULT NULL,
  `report_file` varchar(255) DEFAULT NULL,
  `client_feedback` text DEFAULT NULL,
  `client_rating` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `completed_at` timestamp NULL DEFAULT NULL,
  `closed_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `maintenance_tickets`
--

INSERT INTO `maintenance_tickets` (`id`, `ticket_number`, `aircraft_id`, `client_id`, `engineer_id`, `title`, `description`, `ata_chapter`, `priority`, `ticket_status`, `estimated_hours`, `actual_hours`, `report_file`, `client_feedback`, `client_rating`, `created_at`, `updated_at`, `completed_at`, `closed_at`) VALUES
(1, 'TKT-202604-8460', 1, 1, 1, 'Left Engine Vibration at Cruise', 'Crew reported abnormal vibration on left engine during cruise at FL410.', '71-00', 'high', 'assigned', NULL, NULL, NULL, NULL, NULL, '2026-04-20 11:27:27', '2026-04-21 01:22:22', NULL, NULL),
(2, 'TKT-202604-6310', 3, 2, 1, 'Engine', 'Finixing Engine', '32-00', 'medium', 'closed', 5.00, 8.50, 'public/uploads/reports/1776734873_JSE_Strategie_Media_Contenu.pdf', 'very good', 5, '2026-04-20 18:49:08', '2026-04-21 01:52:23', NULL, '2026-04-21 01:52:23'),
(3, 'TKT-202604-2819', 2, 1, 1, 'Engine Issues', 'It is not giving much power', '32-00', 'low', 'report_submitted', NULL, 6.00, 'public/uploads/reports/1776733811_THEMANIFESTATIONOFTHESONOFGOD.pdf', NULL, NULL, '2026-04-21 01:01:38', '2026-04-21 01:10:11', NULL, NULL);

--
-- Triggers `maintenance_tickets`
--
DELIMITER $$
CREATE TRIGGER `generate_ticket_number` BEFORE INSERT ON `maintenance_tickets` FOR EACH ROW BEGIN
    DECLARE new_number VARCHAR(50);
    SET new_number = CONCAT('TKT-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(RAND() * 10000), 4, '0'));
    
    -- Ensure uniqueness (simple retry logic)
    WHILE EXISTS (SELECT 1 FROM maintenance_tickets WHERE ticket_number = new_number) DO
        SET new_number = CONCAT('TKT-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(RAND() * 10000), 4, '0'));
    END WHILE;
    
    SET NEW.ticket_number = new_number;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

CREATE TABLE `messages` (
  `id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `receiver_id` int(11) NOT NULL,
  `subject` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `messages`
--

INSERT INTO `messages` (`id`, `sender_id`, `receiver_id`, `subject`, `message`, `is_read`, `created_at`) VALUES
(1, 4, 5, 'Question about assignment', 'Hello Professor, I have a question about the aircraft systems assignment. Can you please clarify?', 0, '2026-04-21 03:51:43'),
(2, 5, 4, 'RE: Question about assignment', 'Sure! The assignment requires you to explain three main hydraulic components. Let me know if you need more help.', 1, '2026-04-21 03:51:43'),
(3, 4, 5, 'Follow-up question', 'Thank you for the clarification. I will work on it and submit by Friday.', 0, '2026-04-21 03:51:43'),
(4, 6, 7, 'Assignment issue', 'Goodmorning sir when are we suppost to submit the assignment', 0, '2026-04-21 03:54:00'),
(5, 4, 7, 'ewewrer', 'dfsdgthfhy', 0, '2026-04-21 05:15:57');

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `notification_type` enum('info','success','warning','error') DEFAULT 'info',
  `is_read` tinyint(1) DEFAULT 0,
  `related_url` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `title`, `message`, `notification_type`, `is_read`, `related_url`, `created_at`) VALUES
(1, 1, 'Welcome to ELITESPHERE', 'Thank you for joining the premier aviation solutions platform.', 'success', 0, NULL, '2026-04-20 11:27:27'),
(2, 2, 'Complete Your Profile', 'Please add your aircraft details to get started.', 'info', 0, NULL, '2026-04-20 11:27:27'),
(3, 3, 'Profile Complete', 'Your engineer profile has been set up successfully.', 'success', 0, NULL, '2026-04-20 11:27:27');

-- --------------------------------------------------------

--
-- Table structure for table `parts`
--

CREATE TABLE `parts` (
  `id` int(11) NOT NULL,
  `part_number` varchar(100) NOT NULL,
  `part_name` varchar(255) NOT NULL,
  `ata_chapter` varchar(10) DEFAULT NULL,
  `part_condition` enum('new','overhauled','serviceable','repairable') DEFAULT 'new',
  `certification` varchar(100) DEFAULT NULL,
  `serial_number` varchar(100) DEFAULT NULL,
  `quantity` int(11) DEFAULT 1,
  `price` decimal(12,2) DEFAULT NULL,
  `location` enum('internal_warehouse','partner_network','global_sourcing') DEFAULT 'internal_warehouse',
  `supplier_id` int(11) DEFAULT NULL,
  `is_available` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `parts`
--

INSERT INTO `parts` (`id`, `part_number`, `part_name`, `ata_chapter`, `part_condition`, `certification`, `serial_number`, `quantity`, `price`, `location`, `supplier_id`, `is_available`, `created_at`) VALUES
(1, 'P/N-12345', 'Main Landing Gear Actuator', '32-00', 'serviceable', 'FAA-PMA', NULL, 3, 12500.00, 'internal_warehouse', 0, 1, '2026-04-20 11:27:27'),
(2, 'P/N-67890', 'APU Starter Generator', '49-00', 'overhauled', 'EASA Form 1', NULL, 2, 8750.00, 'partner_network', NULL, 1, '2026-04-20 11:27:27'),
(3, 'P/N-11111', 'Engine Fuel Nozzle', '73-00', 'serviceable', 'FAA 8130-3', NULL, 15, 450.00, 'internal_warehouse', NULL, 1, '2026-04-20 11:27:27'),
(4, 'P/N-22222', 'Cockpit Display Unit', '31-00', 'new', 'OEM', NULL, 1, 28500.00, 'global_sourcing', NULL, 1, '2026-04-20 11:27:27'),
(5, 'P/N-33333', 'Hydraulic Filter Assembly', '29-00', 'new', 'FAA-PMA', NULL, 50, 89.50, 'internal_warehouse', NULL, 1, '2026-04-20 11:27:27');

-- --------------------------------------------------------

--
-- Table structure for table `part_requests`
--

CREATE TABLE `part_requests` (
  `id` int(11) NOT NULL,
  `request_number` varchar(50) DEFAULT NULL,
  `client_id` int(11) NOT NULL,
  `part_id` int(11) DEFAULT NULL,
  `part_number_requested` varchar(100) DEFAULT NULL,
  `quantity` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `request_status` enum('pending','validated','confirmed','shipped','delivered','cancelled') DEFAULT 'pending',
  `admin_notes` text DEFAULT NULL,
  `supplier_confirmation` text DEFAULT NULL,
  `tracking_number` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `part_requests`
--

INSERT INTO `part_requests` (`id`, `request_number`, `client_id`, `part_id`, `part_number_requested`, `quantity`, `description`, `request_status`, `admin_notes`, `supplier_confirmation`, `tracking_number`, `created_at`, `updated_at`) VALUES
(1, 'RFQ-202604-87007', 1, NULL, 'P/N-12345', 2, 'Need two actuators for scheduled landing gear overhaul', 'validated', '', NULL, NULL, '2026-04-20 11:27:27', '2026-04-20 15:43:51'),
(2, 'RFQ-202604-22490', 2, NULL, 'P/N-12345', 2, 'wwwwwwwwrrrrrrrrrrdfff', 'validated', 'it is okay', NULL, '123432432', '2026-04-20 19:09:32', '2026-04-20 19:12:26');

--
-- Triggers `part_requests`
--
DELIMITER $$
CREATE TRIGGER `generate_request_number` BEFORE INSERT ON `part_requests` FOR EACH ROW BEGIN
    DECLARE new_number VARCHAR(50);
    SET new_number = CONCAT('RFQ-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(RAND() * 100000), 5, '0'));
    
    WHILE EXISTS (SELECT 1 FROM part_requests WHERE request_number = new_number) DO
        SET new_number = CONCAT('RFQ-', DATE_FORMAT(NOW(), '%Y%m'), '-', LPAD(FLOOR(RAND() * 100000), 5, '0'));
    END WHILE;
    
    SET NEW.request_number = new_number;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `payment_proofs`
--

CREATE TABLE `payment_proofs` (
  `id` int(11) NOT NULL,
  `enrollment_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `payment_method` varchar(50) DEFAULT NULL,
  `amount` decimal(10,2) DEFAULT NULL,
  `reference_number` varchar(100) DEFAULT NULL,
  `proof_image` varchar(500) DEFAULT NULL,
  `bank_name` varchar(100) DEFAULT NULL,
  `account_name` varchar(200) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `status` enum('pending','verified','rejected') DEFAULT 'pending',
  `verified_by` int(11) DEFAULT NULL,
  `verified_at` timestamp NULL DEFAULT NULL,
  `rejection_reason` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payment_settings`
--

CREATE TABLE `payment_settings` (
  `id` int(11) NOT NULL,
  `bank_name` varchar(100) DEFAULT NULL,
  `account_number` varchar(50) DEFAULT NULL,
  `account_name` varchar(200) DEFAULT NULL,
  `swift_code` varchar(20) DEFAULT NULL,
  `upi_id` varchar(100) DEFAULT NULL,
  `instructions` text DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payment_settings`
--

INSERT INTO `payment_settings` (`id`, `bank_name`, `account_number`, `account_name`, `swift_code`, `upi_id`, `instructions`, `updated_at`) VALUES
(1, 'ELITESPHERE Aviation Bank', '1234567890', 'ELITESPHERE AVIATION SOLUTIONS', 'ELITUS33', NULL, 'Please send the payment and upload proof. Course access will be granted after verification.', '2026-04-21 04:20:29');

-- --------------------------------------------------------

--
-- Table structure for table `private_lessons`
--

CREATE TABLE `private_lessons` (
  `id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `lecturer_id` int(11) NOT NULL,
  `course_id` int(11) DEFAULT NULL,
  `admin_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `scheduled_date` date DEFAULT NULL,
  `scheduled_time` time DEFAULT NULL,
  `duration_minutes` int(11) DEFAULT 60,
  `status` enum('scheduled','in_progress','completed','cancelled') DEFAULT 'scheduled',
  `meeting_link` varchar(500) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `private_lessons`
--

INSERT INTO `private_lessons` (`id`, `student_id`, `lecturer_id`, `course_id`, `admin_id`, `title`, `description`, `scheduled_date`, `scheduled_time`, `duration_minutes`, `status`, `meeting_link`, `notes`, `created_at`) VALUES
(1, 6, 7, NULL, 1, 'INTRODUCTION TO AVIATION ', 'I need a private lesson sir ', '2026-04-29', '10:44:00', 60, 'scheduled', 'https://atlascloud-eu.psionline.com/phoenix/', NULL, '2026-04-21 03:45:42');

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`, `description`, `created_at`) VALUES
(1, 'admin', 'Full system control - The Control Tower', '2026-04-20 11:27:20'),
(2, 'client', 'Aviation operators requesting services', '2026-04-20 11:27:20'),
(3, 'engineer', 'Maintenance engineers executing tickets', '2026-04-20 11:27:20'),
(4, 'student', 'Online learning student', '2026-04-21 02:32:12'),
(5, 'lecturer', 'Course instructor and content creator', '2026-04-21 02:32:12'),
(6, 'school_admin', 'School Administrator - Manages courses, lecturers, students, payments', '2026-04-21 05:26:21');

-- --------------------------------------------------------

--
-- Table structure for table `student_breaks`
--

CREATE TABLE `student_breaks` (
  `id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `course_id` int(11) DEFAULT NULL,
  `approved_by` int(11) DEFAULT NULL,
  `approved_by_lecturer` int(11) DEFAULT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `reason` text DEFAULT NULL,
  `status` enum('pending','approved','rejected','expired') DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `approved_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `student_breaks`
--

INSERT INTO `student_breaks` (`id`, `student_id`, `course_id`, `approved_by`, `approved_by_lecturer`, `start_date`, `end_date`, `reason`, `status`, `created_at`, `approved_at`) VALUES
(3, 6, 3, NULL, NULL, '2026-04-22', '2026-04-29', 'I  ma not feeling well', 'pending', '2026-04-21 05:07:23', NULL),
(4, 4, 2, NULL, 7, '2026-04-22', '2026-04-30', 'i am sick\r\n', 'approved', '2026-04-21 05:19:00', '2026-04-21 05:19:30');

-- --------------------------------------------------------

--
-- Table structure for table `student_reports`
--

CREATE TABLE `student_reports` (
  `id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `reporter_id` int(11) NOT NULL,
  `report_type` enum('technical','academic','harassment','other') DEFAULT 'other',
  `title` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `status` enum('pending','reviewing','resolved','rejected') DEFAULT 'pending',
  `admin_response` text DEFAULT NULL,
  `resolved_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `student_reports`
--

INSERT INTO `student_reports` (`id`, `student_id`, `reporter_id`, `report_type`, `title`, `description`, `status`, `admin_response`, `resolved_at`, `created_at`) VALUES
(1, 6, 6, 'technical', 'Result', 'I can see the result', 'pending', NULL, NULL, '2026-04-21 03:54:40');

-- --------------------------------------------------------

--
-- Table structure for table `suppliers`
--

CREATE TABLE `suppliers` (
  `id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `contact_person` varchar(100) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `is_partner` tinyint(1) DEFAULT 0,
  `rating` decimal(3,2) DEFAULT 5.00,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `suppliers`
--

INSERT INTO `suppliers` (`id`, `name`, `contact_person`, `email`, `phone`, `address`, `is_partner`, `rating`, `created_at`) VALUES
(1, 'AeroParts Global', 'Michael Rodriguez', 'michael@aeroparts.com', '+1-888-555-1000', '2000 Aerospace Pkwy, Atlanta, GA', 1, 4.80, '2026-04-20 11:27:27'),
(2, 'Aviation Supply Co', 'Jennifer Walsh', 'jennifer@avsupply.com', '+1-888-555-2000', '1500 Cargo Drive, Chicago, IL', 1, 4.90, '2026-04-20 11:27:27'),
(3, 'Global Air Spares', 'David Kim', 'david@globalair.com', '+44-20-5555-3000', 'Unit 7, Heathrow Industrial Estate, London', 0, 4.70, '2026-04-20 11:27:27');

-- --------------------------------------------------------

--
-- Table structure for table `system_settings`
--

CREATE TABLE `system_settings` (
  `id` int(11) NOT NULL,
  `setting_key` varchar(100) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `setting_type` enum('text','number','boolean','json') DEFAULT 'text',
  `description` text DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `system_settings`
--

INSERT INTO `system_settings` (`id`, `setting_key`, `setting_value`, `setting_type`, `description`, `updated_at`) VALUES
(1, 'site_name', 'ELITESPHERE AVIATION SOLUTIONS', 'text', 'Company name', '2026-04-20 11:27:25'),
(2, 'maintenance_rate_hourly', '150.00', 'number', 'Hourly maintenance rate', '2026-04-20 11:27:25'),
(3, 'animation_duration', '3000', 'number', 'Hero animation duration in ms', '2026-04-20 11:27:25'),
(4, 'smtp_host', 'smtp.gmail.com', 'text', 'SMTP server host', '2026-04-20 16:19:01'),
(5, 'smtp_port', '587', 'text', 'SMTP server port', '2026-04-20 16:19:01'),
(6, 'smtp_user', 'notifications@elitesphere.aero', 'text', 'SMTP username', '2026-04-20 16:19:01'),
(7, 'smtp_pass', '', 'text', 'SMTP password', '2026-04-20 16:19:01'),
(8, 'session_timeout', '60', 'number', 'Session timeout in minutes', '2026-04-20 16:19:01'),
(9, 'max_login_attempts', '5', 'number', 'Maximum login attempts before lockout', '2026-04-20 16:19:01');

-- --------------------------------------------------------

--
-- Table structure for table `ticket_updates`
--

CREATE TABLE `ticket_updates` (
  `id` int(11) NOT NULL,
  `ticket_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `message` text NOT NULL,
  `attachment` varchar(255) DEFAULT NULL,
  `is_internal` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ticket_updates`
--

INSERT INTO `ticket_updates` (`id`, `ticket_id`, `user_id`, `message`, `attachment`, `is_internal`, `created_at`) VALUES
(1, 1, 2, 'This issue occurred during our last two flights. Please investigate urgently.', NULL, 0, '2026-04-20 11:27:27'),
(2, 2, 4, 'Scheduled maintenance request. Preferred date: 2026-04-29 - 12:00', NULL, 0, '2026-04-20 18:49:09'),
(3, 2, 1, 'Will work on it', NULL, 1, '2026-04-20 18:51:47'),
(4, 3, 2, 'Ticket created by client', NULL, 0, '2026-04-21 01:01:39'),
(5, 3, 2, 'When are the engineers going to be available for the reappear of theengine', NULL, 0, '2026-04-21 01:03:20'),
(6, 3, 1, 'you ready for this?', NULL, 1, '2026-04-21 01:05:18'),
(7, 3, 3, 'Ticket status updated to in progress', NULL, 0, '2026-04-21 01:06:59'),
(8, 3, 3, 'Maintenance report submitted by engineer', NULL, 0, '2026-04-21 01:10:11'),
(9, 2, 3, 'Ticket status updated to in progress', NULL, 0, '2026-04-21 01:27:37'),
(10, 2, 3, 'Maintenance report submitted by engineer', NULL, 0, '2026-04-21 01:27:53');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `first_name` varchar(100) DEFAULT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `phone` varchar(50) DEFAULT NULL,
  `company_name` varchar(200) DEFAULT NULL,
  `role_id` int(11) NOT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `last_login` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `email`, `password_hash`, `first_name`, `last_name`, `phone`, `company_name`, `role_id`, `is_active`, `last_login`, `created_at`, `updated_at`) VALUES
(1, 'admin@elitesphere.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Jonathan', 'Tower', NULL, NULL, 1, 1, '2026-04-21 05:45:41', '2026-04-20 11:27:26', '2026-04-21 05:45:41'),
(2, 'client@aviation.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John', 'Operator', '+1-555-0101', 'SkyHigh Airlines', 2, 1, '2026-04-21 01:05:41', '2026-04-20 11:27:26', '2026-04-21 01:05:41'),
(3, 'engineer@tech.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Sarah', 'Chen', '+254 765423657', '', 3, 1, '2026-04-21 02:21:58', '2026-04-20 11:27:27', '2026-04-21 02:21:58'),
(4, 'josbosimwenda@gmail.com', '$2y$10$CrDh5gxD8Nkt6GmU6iHwuOAZTwbSKpR25NIpYhyEl2Zpr/CfeZI06', 'Jonathan', 'Bosimwenda', '0768062600', 'zzz', 4, 1, '2026-04-21 05:19:38', '2026-04-20 13:58:17', '2026-04-21 05:19:38'),
(5, 'elsamuelkabeya@gmail.com', '$2y$10$yJ2HmSdzdCusot4dW0PLZOdQEZQTuvBGgfbqwgbDN2kdX2iy8oNMC', 'samuel', 'kabeya', '0768952583', 'none', 1, 1, '2026-04-21 05:20:17', '2026-04-20 19:48:07', '2026-04-21 05:20:17'),
(6, 'student@elitesphere.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John', 'Learner', '+1-555-0201', 'Aviation Academy', 4, 1, '2026-04-21 05:56:49', '2026-04-21 02:38:26', '2026-04-21 05:56:49'),
(7, 'lecturer@elitesphere.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Prof. James', 'Instructor', '+1-555-0202', 'ELITESPHERE Academy', 5, 1, '2026-04-22 08:51:08', '2026-04-21 02:38:26', '2026-04-22 08:51:08'),
(8, 'schooladmin@elitesphere.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'School', 'Admin', '+1-555-0001', NULL, 6, 1, '2026-04-21 05:56:32', '2026-04-21 05:26:21', '2026-04-21 05:56:32');

-- --------------------------------------------------------

--
-- Table structure for table `video_lectures`
--

CREATE TABLE `video_lectures` (
  `id` int(11) NOT NULL,
  `lecturer_id` int(11) NOT NULL,
  `course_id` int(11) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `video_path` varchar(500) NOT NULL,
  `video_duration` int(11) DEFAULT 0,
  `thumbnail` varchar(500) DEFAULT NULL,
  `views` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `video_lectures`
--

INSERT INTO `video_lectures` (`id`, `lecturer_id`, `course_id`, `title`, `description`, `video_path`, `video_duration`, `thumbnail`, `views`, `created_at`) VALUES
(1, 7, NULL, 'First lesson explaination', 'Watch this', 'public/uploads/videos/1776744210_ADULLAM-MYSECRETPLACE-THEOPHILUSSUNDAY.mp4', 30, NULL, 0, '2026-04-21 04:03:30'),
(2, 7, 2, 'ddddd', '', 'public/uploads/videos/1776752014_ADULLAM-MYSECRETPLACE-THEOPHILUSSUNDAY.mp4', 300, NULL, 0, '2026-04-21 06:13:34');

-- --------------------------------------------------------

--
-- Structure for view `client_dashboard_stats`
--
DROP TABLE IF EXISTS `client_dashboard_stats`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `client_dashboard_stats`  AS SELECT `c`.`id` AS `client_id`, `u`.`first_name` AS `first_name`, `u`.`last_name` AS `last_name`, count(distinct `mt`.`id`) AS `total_tickets`, sum(case when `mt`.`ticket_status` in ('open','under_review','assigned','in_progress') then 1 else 0 end) AS `active_tickets`, count(distinct `pr`.`id`) AS `total_rfqs`, count(distinct `ac`.`id`) AS `active_advisory_cases` FROM ((((`clients` `c` join `users` `u` on(`c`.`user_id` = `u`.`id`)) left join `maintenance_tickets` `mt` on(`mt`.`client_id` = `c`.`id`)) left join `part_requests` `pr` on(`pr`.`client_id` = `c`.`id`)) left join `advisory_cases` `ac` on(`ac`.`client_id` = `c`.`id`)) GROUP BY `c`.`id` ;

-- --------------------------------------------------------

--
-- Structure for view `engineer_dashboard_stats`
--
DROP TABLE IF EXISTS `engineer_dashboard_stats`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `engineer_dashboard_stats`  AS SELECT `e`.`id` AS `engineer_id`, `u`.`first_name` AS `first_name`, `u`.`last_name` AS `last_name`, count(`mt`.`id`) AS `total_assigned`, sum(case when `mt`.`ticket_status` = 'in_progress' then 1 else 0 end) AS `in_progress`, `e`.`rating` AS `rating`, `e`.`is_available` AS `is_available` FROM ((`engineers` `e` join `users` `u` on(`e`.`user_id` = `u`.`id`)) left join `maintenance_tickets` `mt` on(`mt`.`engineer_id` = `e`.`id`)) GROUP BY `e`.`id` ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `advisory_cases`
--
ALTER TABLE `advisory_cases`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `case_number` (`case_number`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `assigned_admin_id` (`assigned_admin_id`),
  ADD KEY `idx_status` (`case_status`);

--
-- Indexes for table `aircraft`
--
ALTER TABLE `aircraft`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_registration` (`registration`),
  ADD KEY `client_id` (`client_id`);

--
-- Indexes for table `aircraft_acquisitions`
--
ALTER TABLE `aircraft_acquisitions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `assigned_admin_id` (`assigned_admin_id`);

--
-- Indexes for table `aircraft_listings`
--
ALTER TABLE `aircraft_listings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `seller_id` (`seller_id`);

--
-- Indexes for table `announcements`
--
ALTER TABLE `announcements`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `lecturer_id` (`lecturer_id`);

--
-- Indexes for table `assignments`
--
ALTER TABLE `assignments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `lecturer_id` (`lecturer_id`);

--
-- Indexes for table `assignment_submissions`
--
ALTER TABLE `assignment_submissions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `assignment_id` (`assignment_id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `graded_by` (`graded_by`);

--
-- Indexes for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_action` (`action`),
  ADD KEY `idx_created` (`created_at`);

--
-- Indexes for table `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `compliance_certificates`
--
ALTER TABLE `compliance_certificates`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `approved_by` (`approved_by`);

--
-- Indexes for table `compliance_regulations`
--
ALTER TABLE `compliance_regulations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `courses`
--
ALTER TABLE `courses`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `course_code` (`course_code`),
  ADD KEY `lecturer_id` (`lecturer_id`),
  ADD KEY `assigned_by_admin` (`assigned_by_admin`),
  ADD KEY `assigned_by` (`assigned_by`);

--
-- Indexes for table `course_assignments_history`
--
ALTER TABLE `course_assignments_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `lecturer_id` (`lecturer_id`),
  ADD KEY `assigned_by` (`assigned_by`);

--
-- Indexes for table `course_completions`
--
ALTER TABLE `course_completions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_completion` (`student_id`,`course_id`),
  ADD KEY `course_id` (`course_id`);

--
-- Indexes for table `course_enrollments`
--
ALTER TABLE `course_enrollments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_enrollment` (`student_id`,`course_id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `approved_by` (`approved_by`);

--
-- Indexes for table `course_issues`
--
ALTER TABLE `course_issues`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `reported_by` (`reported_by`),
  ADD KEY `resolved_by` (`resolved_by`);

--
-- Indexes for table `documents`
--
ALTER TABLE `documents`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `document_number` (`document_number`),
  ADD KEY `uploaded_by` (`uploaded_by`),
  ADD KEY `idx_entity` (`related_entity_type`,`related_entity_id`);

--
-- Indexes for table `engineers`
--
ALTER TABLE `engineers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Indexes for table `forum_replies`
--
ALTER TABLE `forum_replies`
  ADD PRIMARY KEY (`id`),
  ADD KEY `topic_id` (`topic_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `forum_topics`
--
ALTER TABLE `forum_topics`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `lecturer_assignments`
--
ALTER TABLE `lecturer_assignments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `lecturer_id` (`lecturer_id`),
  ADD KEY `assigned_by` (`assigned_by`);

--
-- Indexes for table `lecture_notes`
--
ALTER TABLE `lecture_notes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lecturer_id` (`lecturer_id`),
  ADD KEY `course_id` (`course_id`);

--
-- Indexes for table `lessons`
--
ALTER TABLE `lessons`
  ADD PRIMARY KEY (`id`),
  ADD KEY `course_id` (`course_id`);

--
-- Indexes for table `lesson_progress`
--
ALTER TABLE `lesson_progress`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_progress` (`student_id`,`lesson_id`),
  ADD KEY `lesson_id` (`lesson_id`);

--
-- Indexes for table `maintenance_tickets`
--
ALTER TABLE `maintenance_tickets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ticket_number` (`ticket_number`),
  ADD KEY `aircraft_id` (`aircraft_id`),
  ADD KEY `idx_status` (`ticket_status`),
  ADD KEY `idx_client` (`client_id`),
  ADD KEY `idx_engineer` (`engineer_id`);

--
-- Indexes for table `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sender` (`sender_id`),
  ADD KEY `idx_receiver` (`receiver_id`),
  ADD KEY `idx_read` (`is_read`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_read` (`user_id`,`is_read`);

--
-- Indexes for table `parts`
--
ALTER TABLE `parts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_part_number` (`part_number`),
  ADD KEY `idx_ata` (`ata_chapter`);

--
-- Indexes for table `part_requests`
--
ALTER TABLE `part_requests`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `request_number` (`request_number`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `part_id` (`part_id`),
  ADD KEY `idx_status` (`request_status`);

--
-- Indexes for table `payment_proofs`
--
ALTER TABLE `payment_proofs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `enrollment_id` (`enrollment_id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `verified_by` (`verified_by`);

--
-- Indexes for table `payment_settings`
--
ALTER TABLE `payment_settings`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `private_lessons`
--
ALTER TABLE `private_lessons`
  ADD PRIMARY KEY (`id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `lecturer_id` (`lecturer_id`),
  ADD KEY `admin_id` (`admin_id`),
  ADD KEY `course_id` (`course_id`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `student_breaks`
--
ALTER TABLE `student_breaks`
  ADD PRIMARY KEY (`id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `course_id` (`course_id`),
  ADD KEY `approved_by_lecturer` (`approved_by_lecturer`),
  ADD KEY `student_breaks_ibfk_3` (`approved_by`);

--
-- Indexes for table `student_reports`
--
ALTER TABLE `student_reports`
  ADD PRIMARY KEY (`id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `reporter_id` (`reporter_id`);

--
-- Indexes for table `suppliers`
--
ALTER TABLE `suppliers`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `setting_key` (`setting_key`);

--
-- Indexes for table `ticket_updates`
--
ALTER TABLE `ticket_updates`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `idx_ticket` (`ticket_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_email` (`email`),
  ADD KEY `idx_role` (`role_id`);

--
-- Indexes for table `video_lectures`
--
ALTER TABLE `video_lectures`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lecturer_id` (`lecturer_id`),
  ADD KEY `course_id` (`course_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `advisory_cases`
--
ALTER TABLE `advisory_cases`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `aircraft`
--
ALTER TABLE `aircraft`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `aircraft_acquisitions`
--
ALTER TABLE `aircraft_acquisitions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `aircraft_listings`
--
ALTER TABLE `aircraft_listings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `announcements`
--
ALTER TABLE `announcements`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `assignments`
--
ALTER TABLE `assignments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `assignment_submissions`
--
ALTER TABLE `assignment_submissions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `clients`
--
ALTER TABLE `clients`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `compliance_certificates`
--
ALTER TABLE `compliance_certificates`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `compliance_regulations`
--
ALTER TABLE `compliance_regulations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `courses`
--
ALTER TABLE `courses`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `course_assignments_history`
--
ALTER TABLE `course_assignments_history`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `course_completions`
--
ALTER TABLE `course_completions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `course_enrollments`
--
ALTER TABLE `course_enrollments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `course_issues`
--
ALTER TABLE `course_issues`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `documents`
--
ALTER TABLE `documents`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `engineers`
--
ALTER TABLE `engineers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `forum_replies`
--
ALTER TABLE `forum_replies`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `forum_topics`
--
ALTER TABLE `forum_topics`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `lecturer_assignments`
--
ALTER TABLE `lecturer_assignments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `lecture_notes`
--
ALTER TABLE `lecture_notes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `lessons`
--
ALTER TABLE `lessons`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `lesson_progress`
--
ALTER TABLE `lesson_progress`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `maintenance_tickets`
--
ALTER TABLE `maintenance_tickets`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `parts`
--
ALTER TABLE `parts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `part_requests`
--
ALTER TABLE `part_requests`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `payment_proofs`
--
ALTER TABLE `payment_proofs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `payment_settings`
--
ALTER TABLE `payment_settings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `private_lessons`
--
ALTER TABLE `private_lessons`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `student_breaks`
--
ALTER TABLE `student_breaks`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `student_reports`
--
ALTER TABLE `student_reports`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `suppliers`
--
ALTER TABLE `suppliers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `system_settings`
--
ALTER TABLE `system_settings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `ticket_updates`
--
ALTER TABLE `ticket_updates`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `video_lectures`
--
ALTER TABLE `video_lectures`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `advisory_cases`
--
ALTER TABLE `advisory_cases`
  ADD CONSTRAINT `advisory_cases_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`),
  ADD CONSTRAINT `advisory_cases_ibfk_2` FOREIGN KEY (`assigned_admin_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `aircraft`
--
ALTER TABLE `aircraft`
  ADD CONSTRAINT `aircraft_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`);

--
-- Constraints for table `aircraft_acquisitions`
--
ALTER TABLE `aircraft_acquisitions`
  ADD CONSTRAINT `aircraft_acquisitions_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`),
  ADD CONSTRAINT `aircraft_acquisitions_ibfk_2` FOREIGN KEY (`assigned_admin_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `aircraft_listings`
--
ALTER TABLE `aircraft_listings`
  ADD CONSTRAINT `aircraft_listings_ibfk_1` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `announcements`
--
ALTER TABLE `announcements`
  ADD CONSTRAINT `announcements_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `announcements_ibfk_2` FOREIGN KEY (`lecturer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `assignments`
--
ALTER TABLE `assignments`
  ADD CONSTRAINT `assignments_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `assignments_ibfk_2` FOREIGN KEY (`lecturer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `assignment_submissions`
--
ALTER TABLE `assignment_submissions`
  ADD CONSTRAINT `assignment_submissions_ibfk_1` FOREIGN KEY (`assignment_id`) REFERENCES `assignments` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `assignment_submissions_ibfk_2` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `assignment_submissions_ibfk_3` FOREIGN KEY (`graded_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `clients`
--
ALTER TABLE `clients`
  ADD CONSTRAINT `clients_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `compliance_certificates`
--
ALTER TABLE `compliance_certificates`
  ADD CONSTRAINT `compliance_certificates_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`),
  ADD CONSTRAINT `compliance_certificates_ibfk_2` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `courses`
--
ALTER TABLE `courses`
  ADD CONSTRAINT `courses_ibfk_1` FOREIGN KEY (`lecturer_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `courses_ibfk_2` FOREIGN KEY (`assigned_by_admin`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `courses_ibfk_3` FOREIGN KEY (`assigned_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `course_assignments_history`
--
ALTER TABLE `course_assignments_history`
  ADD CONSTRAINT `course_assignments_history_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_assignments_history_ibfk_2` FOREIGN KEY (`lecturer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_assignments_history_ibfk_3` FOREIGN KEY (`assigned_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `course_completions`
--
ALTER TABLE `course_completions`
  ADD CONSTRAINT `course_completions_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_completions_ibfk_2` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `course_enrollments`
--
ALTER TABLE `course_enrollments`
  ADD CONSTRAINT `course_enrollments_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_enrollments_ibfk_2` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_enrollments_ibfk_3` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `course_issues`
--
ALTER TABLE `course_issues`
  ADD CONSTRAINT `course_issues_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_issues_ibfk_2` FOREIGN KEY (`reported_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `course_issues_ibfk_3` FOREIGN KEY (`resolved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `documents`
--
ALTER TABLE `documents`
  ADD CONSTRAINT `documents_ibfk_1` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`);

--
-- Constraints for table `engineers`
--
ALTER TABLE `engineers`
  ADD CONSTRAINT `engineers_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `forum_replies`
--
ALTER TABLE `forum_replies`
  ADD CONSTRAINT `forum_replies_ibfk_1` FOREIGN KEY (`topic_id`) REFERENCES `forum_topics` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `forum_replies_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `forum_topics`
--
ALTER TABLE `forum_topics`
  ADD CONSTRAINT `forum_topics_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `forum_topics_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `lecturer_assignments`
--
ALTER TABLE `lecturer_assignments`
  ADD CONSTRAINT `lecturer_assignments_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `lecturer_assignments_ibfk_2` FOREIGN KEY (`lecturer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `lecturer_assignments_ibfk_3` FOREIGN KEY (`assigned_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `lecture_notes`
--
ALTER TABLE `lecture_notes`
  ADD CONSTRAINT `lecture_notes_ibfk_1` FOREIGN KEY (`lecturer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `lecture_notes_ibfk_2` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `lessons`
--
ALTER TABLE `lessons`
  ADD CONSTRAINT `lessons_ibfk_1` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `lesson_progress`
--
ALTER TABLE `lesson_progress`
  ADD CONSTRAINT `lesson_progress_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `lesson_progress_ibfk_2` FOREIGN KEY (`lesson_id`) REFERENCES `lessons` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `maintenance_tickets`
--
ALTER TABLE `maintenance_tickets`
  ADD CONSTRAINT `maintenance_tickets_ibfk_1` FOREIGN KEY (`aircraft_id`) REFERENCES `aircraft` (`id`),
  ADD CONSTRAINT `maintenance_tickets_ibfk_2` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`),
  ADD CONSTRAINT `maintenance_tickets_ibfk_3` FOREIGN KEY (`engineer_id`) REFERENCES `engineers` (`id`);

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `part_requests`
--
ALTER TABLE `part_requests`
  ADD CONSTRAINT `part_requests_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`),
  ADD CONSTRAINT `part_requests_ibfk_2` FOREIGN KEY (`part_id`) REFERENCES `parts` (`id`);

--
-- Constraints for table `payment_proofs`
--
ALTER TABLE `payment_proofs`
  ADD CONSTRAINT `payment_proofs_ibfk_1` FOREIGN KEY (`enrollment_id`) REFERENCES `course_enrollments` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `payment_proofs_ibfk_2` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `payment_proofs_ibfk_3` FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `private_lessons`
--
ALTER TABLE `private_lessons`
  ADD CONSTRAINT `private_lessons_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `private_lessons_ibfk_2` FOREIGN KEY (`lecturer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `private_lessons_ibfk_3` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `private_lessons_ibfk_4` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `private_lessons_ibfk_5` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `student_breaks`
--
ALTER TABLE `student_breaks`
  ADD CONSTRAINT `student_breaks_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_breaks_ibfk_2` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_breaks_ibfk_3` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `student_breaks_ibfk_4` FOREIGN KEY (`approved_by_lecturer`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `student_reports`
--
ALTER TABLE `student_reports`
  ADD CONSTRAINT `student_reports_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `student_reports_ibfk_2` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `ticket_updates`
--
ALTER TABLE `ticket_updates`
  ADD CONSTRAINT `ticket_updates_ibfk_1` FOREIGN KEY (`ticket_id`) REFERENCES `maintenance_tickets` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `ticket_updates_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `users_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`);

--
-- Constraints for table `video_lectures`
--
ALTER TABLE `video_lectures`
  ADD CONSTRAINT `video_lectures_ibfk_1` FOREIGN KEY (`lecturer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `video_lectures_ibfk_2` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
