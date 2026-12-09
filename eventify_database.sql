-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jun 17, 2026 at 01:46 PM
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
-- Database: `eventify_database`
--

CREATE DATABASE IF NOT EXISTS `eventify_database` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `eventify_database`;

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `event_id` int(11) NOT NULL,
  `ticket_type_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `total_price` decimal(12,2) NOT NULL,
  `payment_method` varchar(50) NOT NULL,
  `payment_code` varchar(64) DEFAULT NULL,
  `payment_status` varchar(20) DEFAULT 'pending',
  `booked_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `bookings`
--

INSERT INTO `bookings` (`id`, `user_id`, `event_id`, `ticket_type_id`, `quantity`, `total_price`, `payment_method`, `payment_code`, `payment_status`, `booked_at`) VALUES
(1, 2, 1, 1, 2, 300000.00, 'e_wallet', 'EW-0001A1B2', 'paid', '2026-06-17 08:16:46'),
(2, 2, 2, 4, 1, 200000.00, 'bank_transfer', '88080000000002', 'paid', '2026-06-17 08:16:46'),
(3, 3, 1, 2, 1, 350000.00, 'credit_card', 'CC-0003C3D4', 'paid', '2026-06-17 08:16:46'),
(4, 3, 3, 7, 3, 75000.00, 'e_wallet', 'EW-0004E5F6', 'paid', '2026-06-17 08:16:46'),
(5, 4, 1, 2, 1, 350000.00, 'e_wallet', 'EW-0005G7H8', 'paid', '2026-06-17 08:37:52'),
(6, 4, 3, 7, 1, 25000.00, 'bank_transfer', '88080000000006', 'paid', '2026-06-17 08:38:39'),
(7, 5, 3, 7, 2, 50000.00, 'e_wallet', 'EW-0007I9J0', 'paid', '2026-06-17 10:52:24');

-- --------------------------------------------------------

--
-- Table structure for table `events`
--

CREATE TABLE `events` (
  `id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `date` date NOT NULL,
  `time` varchar(50) NOT NULL,
  `location` varchar(255) NOT NULL,
  `capacity` int(11) NOT NULL,
  `category` varchar(100) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `events`
--

INSERT INTO `events` (`id`, `title`, `description`, `date`, `time`, `location`, `capacity`, `category`, `image_url`, `created_by`) VALUES
(1, 'Java Music Festival 2025', 'Festival musik terbesar di Jawa Barat yang menampilkan artis-artis ternama lokal dan internasional. Nikmati pengalaman musik yang tak terlupakan bersama ribuan penonton.', '2025-08-15', '16:00', 'Stadion Si Jalak Harupat, Bandung', 5000, 'Music', 'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=800', 1),
(2, 'Tech Summit Indonesia 2025', 'Konferensi teknologi terbesar di Indonesia. Bergabunglah dengan para inovator, developer, dan entrepreneur untuk membahas tren teknologi masa depan.', '2025-09-05', '09:00', 'Jakarta Convention Center, Jakarta', 2000, 'Technology', 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800', 1),
(3, 'Bandung Food Festival', 'Pameran kuliner terlengkap se-Jawa Barat. Lebih dari 200 tenant makanan dan minuman dari seluruh Indonesia hadir di sini.', '2025-09-20', '10:00', 'Lapangan Gasibu, Bandung', 10000, 'Food', 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800', 1),
(4, 'Workshop UI/UX Design Intensive', 'Workshop intensif 2 hari belajar UI/UX Design dari praktisi industri. Cocok untuk pemula maupun yang ingin meningkatkan skill desain.', '2025-10-10', '08:00', 'Coworking Space KICKNOW, Bandung', 100, 'Education', 'https://images.unsplash.com/photo-1561070791-2526d30994b5?w=800', 1),
(5, 'Badminton Open Tournament 2025', 'Turnamen bulu tangkis terbuka untuk umum. Kategori tunggal putra, tunggal putri, dan ganda campuran. Hadiah total Rp 50 juta.', '2025-10-25', '07:00', 'GOR Arcamanik, Bandung', 500, 'Sport', 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=800', 1),
(6, 'Pameran Seni Kontemporer Nusantara', 'Pameran karya seni kontemporer dari 50 seniman terpilih se-Indonesia. Menampilkan lukisan, instalasi, fotografi, dan seni digital.', '2025-11-08', '10:00', 'Galeri Nasional, Jakarta', 1000, 'Art', 'https://images.unsplash.com/photo-1536924940846-227afb31e2a5?w=800', 1),
(7, 'IKAN', 'w', '2026-06-25', '18:31', 'ngawi', 100, 'Music', '', 1);

-- --------------------------------------------------------

--
-- Table structure for table `tickets`
--

CREATE TABLE `tickets` (
  `id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `ticket_code` varchar(50) NOT NULL,
  `status` varchar(20) DEFAULT 'active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tickets`
--

INSERT INTO `tickets` (`id`, `booking_id`, `ticket_code`, `status`) VALUES
(1, 1, 'EVT-A1B2-C3D4', 'active'),
(2, 1, 'EVT-E5F6-G7H8', 'active'),
(3, 2, 'EVT-I9J0-K1L2', 'active'),
(4, 3, 'EVT-M3N4-O5P6', 'active'),
(5, 4, 'EVT-Q7R8-S9T0', 'active'),
(6, 4, 'EVT-U1V2-W3X4', 'active'),
(7, 4, 'EVT-Y5Z6-A7B8', 'active'),
(8, 5, 'EVT-016A-4BBB', 'active'),
(9, 6, 'EVT-17CC-C9D7', 'active'),
(10, 7, 'EVT-7090-66FC', 'active'),
(11, 7, 'EVT-BB21-563D', 'active');

-- --------------------------------------------------------

--
-- Table structure for table `ticket_types`
--

CREATE TABLE `ticket_types` (
  `id` int(11) NOT NULL,
  `event_id` int(11) NOT NULL,
  `type_name` varchar(100) NOT NULL,
  `price` decimal(12,2) NOT NULL,
  `quota` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ticket_types`
--

INSERT INTO `ticket_types` (`id`, `event_id`, `type_name`, `price`, `quota`) VALUES
(1, 1, 'Regular', 150000.00, 3000),
(2, 1, 'VIP', 350000.00, 500),
(3, 1, 'VVIP', 750000.00, 100),
(4, 2, 'General', 200000.00, 1500),
(5, 2, 'Premium', 500000.00, 400),
(6, 2, 'All Access', 900000.00, 100),
(7, 3, 'Tiket Masuk', 25000.00, 10000),
(8, 4, 'Early Bird', 299000.00, 30),
(9, 4, 'Regular', 450000.00, 70),
(10, 5, 'Peserta Tunggal', 150000.00, 200),
(11, 5, 'Peserta Ganda Campuran', 250000.00, 150),
(12, 5, 'Penonton', 50000.00, 150),
(13, 6, 'Umum', 50000.00, 800),
(14, 6, 'Pelajar', 25000.00, 200),
(15, 7, 'VIP', 808987987.00, 1111111111);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(20) DEFAULT 'participant'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `phone`, `password`, `role`) VALUES
(1, 'System Admin', 'admin@eventify.com', NULL, '0192023a7bbd73250516f069df18b500', 'admin'),
(2, 'Budi Santoso', 'budi@mail.com', '081234567890', '6ad14ba9986e3615423dfca256d04e3f', 'participant'),
(3, 'Sari Dewi', 'sari@mail.com', '081298765432', '6ad14ba9986e3615423dfca256d04e3f', 'participant'),
(4, 'zal', 'zal@gmail.com', NULL, 'ac827ab0b3ec592377b814c45eee47d2', 'participant'),
(5, 'Farid', 'aodmksmks@gmail.com', NULL, '078563f337ec6d6fedf131ddc857db19', 'participant');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `payment_code` (`payment_code`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `event_id` (`event_id`),
  ADD KEY `ticket_type_id` (`ticket_type_id`);

--
-- Indexes for table `events`
--
ALTER TABLE `events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `created_by` (`created_by`);

--
-- Indexes for table `tickets`
--
ALTER TABLE `tickets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ticket_code` (`ticket_code`),
  ADD KEY `booking_id` (`booking_id`);

--
-- Indexes for table `ticket_types`
--
ALTER TABLE `ticket_types`
  ADD PRIMARY KEY (`id`),
  ADD KEY `event_id` (`event_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `events`
--
ALTER TABLE `events`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `tickets`
--
ALTER TABLE `tickets`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `ticket_types`
--
ALTER TABLE `ticket_types`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `bookings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bookings_ibfk_2` FOREIGN KEY (`event_id`) REFERENCES `events` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bookings_ibfk_3` FOREIGN KEY (`ticket_type_id`) REFERENCES `ticket_types` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `events`
--
ALTER TABLE `events`
  ADD CONSTRAINT `events_ibfk_1` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `tickets`
--
ALTER TABLE `tickets`
  ADD CONSTRAINT `tickets_ibfk_1` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `ticket_types`
--
ALTER TABLE `ticket_types`
  ADD CONSTRAINT `ticket_types_ibfk_1` FOREIGN KEY (`event_id`) REFERENCES `events` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
