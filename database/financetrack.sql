-- ============================================================================
-- FinanceTrack Database Schema & Initial Seeds
-- Database: financetrack_db
-- Compatibility: MySQL 5.7+ / MySQL 8.0+ / MariaDB 10.3+
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `financetrack_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `financetrack_db`;

-- ----------------------------------------------------------------------------
-- Table: users
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(191) NOT NULL UNIQUE,
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('user', 'admin') NOT NULL DEFAULT 'user',
  `avatar` VARCHAR(10) NOT NULL DEFAULT 'FP',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: categories
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `categories` (
  `id` VARCHAR(50) PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `type` ENUM('expense', 'income') NOT NULL,
  `icon` VARCHAR(50) NOT NULL,
  `color` VARCHAR(20) NOT NULL DEFAULT '#0284c7',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: payment_methods
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `payment_methods` (
  `id` VARCHAR(50) PRIMARY KEY,
  `name` VARCHAR(100) NOT NULL,
  `type` ENUM('cash', 'ewallet', 'bank', 'other') NOT NULL DEFAULT 'other',
  `icon` VARCHAR(50) NOT NULL DEFAULT 'account_balance_wallet',
  `color` VARCHAR(20) NOT NULL DEFAULT '#0284c7',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: transactions
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `transactions` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL,
  `category_id` VARCHAR(50) NOT NULL,
  `type` ENUM('expense', 'income') NOT NULL,
  `amount` DECIMAL(15, 2) NOT NULL,
  `transaction_date` DATE NOT NULL,
  `transaction_time` TIME NOT NULL DEFAULT '12:00:00',
  `description` VARCHAR(255) NOT NULL,
  `payment_method` VARCHAR(50) NOT NULL,
  `receipt_path` VARCHAR(255) NULL,
  `notes` TEXT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX `idx_tx_user_date` (`user_id`, `transaction_date`),
  INDEX `idx_tx_user_type` (`user_id`, `type`),
  CONSTRAINT `fk_tx_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_tx_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: budgets
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `budgets` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL,
  `category_id` VARCHAR(50) NOT NULL,
  `amount` DECIMAL(15, 2) NOT NULL,
  `period_month` TINYINT NOT NULL,
  `period_year` SMALLINT NOT NULL,
  `notes` VARCHAR(255) NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_user_cat_period` (`user_id`, `category_id`, `period_month`, `period_year`),
  CONSTRAINT `fk_budget_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_budget_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- SEED DATA
-- ============================================================================

-- 1. Demo User (email: demo@financetrack.test / password: Demo123!)
INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `role`, `avatar`)
VALUES (1, 'Fikri Juana', 'demo@financetrack.test', '$2y$10$qtyNunthLTHr0PG0scgSVOe5p2TVlJBvv75WIcCev1pYaMYySpgcy', 'user', 'FJ')
ON DUPLICATE KEY UPDATE `password_hash` = VALUES(`password_hash`), `name` = VALUES(`name`), `avatar` = VALUES(`avatar`);

-- 2. Master Categories
INSERT INTO `categories` (`id`, `name`, `type`, `icon`, `color`) VALUES
('pemasukan-saku', 'Uang Saku Orang Tua', 'income', 'payments', '#10b981'),
('pemasukan-freelance', 'Honor Tambahan Mahasiswa', 'income', 'work', '#0284c7'),
('pemasukan-beasiswa', 'Beasiswa', 'income', 'school', '#8b5cf6'),
('tabungan', 'Tarik Tabungan', 'income', 'savings', '#059669'),
('makanan', 'Makanan & Minuman', 'expense', 'restaurant', '#0284c7'),
('transportasi', 'Transportasi & Bensin', 'expense', 'two_wheeler', '#0ea5e9'),
('internet', 'Paket Data & Internet', 'expense', 'wifi', '#0284c7'),
('listrik', 'Token Listrik Kos', 'expense', 'bolt', '#f59e0b'),
('kuliah', 'Kuliah & Buku', 'expense', 'menu_book', '#8b5cf6'),
('kopi', 'Kopi & Belajar', 'expense', 'coffee', '#0ea5e9'),
('alat-tulis', 'Alat Tulis & Fotokopi', 'expense', 'edit_note', '#8b5cf6'),
('hiburan', 'Hiburan & Streaming', 'expense', 'movie', '#ec4899')
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `type` = VALUES(`type`), `icon` = VALUES(`icon`), `color` = VALUES(`color`);

-- 3. Payment Methods
INSERT INTO `payment_methods` (`id`, `name`, `type`, `icon`, `color`) VALUES
('cash', 'Kas Tunai', 'cash', 'payments', '#10b981'),
('tabungan', 'Rekening Bank BCA', 'bank', 'account_balance', '#0284c7'),
('gopay', 'GoPay', 'ewallet', 'account_balance_wallet', '#0ea5e9'),
('dana', 'DANA', 'ewallet', 'account_balance_wallet', '#0284c7'),
('ovo', 'OVO', 'ewallet', 'account_balance_wallet', '#8b5cf6')
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `type` = VALUES(`type`), `icon` = VALUES(`icon`), `color` = VALUES(`color`);

-- 4. Initial Budgets for Demo User (Okt - Des 2026)
INSERT INTO `budgets` (`user_id`, `category_id`, `amount`, `period_month`, `period_year`, `notes`) VALUES
(1, 'makanan', 480000.00, 12, 2026, 'Makan warteg dan ramesan kos'),
(1, 'listrik', 100000.00, 12, 2026, 'Token listrik kosan'),
(1, 'kuliah', 90000.00, 12, 2026, 'Fotokopi modul dan tugas'),
(1, 'transportasi', 100000.00, 12, 2026, 'Bensin motor hemat'),
(1, 'internet', 60000.00, 12, 2026, 'Paket kuota mahasiswa'),
(1, 'kopi', 30000.00, 12, 2026, 'Kopi nugas warkop'),
(1, 'hiburan', 30000.00, 12, 2026, 'Cemilan santai bulanan'),
(1, 'makanan', 500000.00, 11, 2026, 'Makan warteg dan ramesan'),
(1, 'listrik', 100000.00, 11, 2026, 'Token listrik kosan'),
(1, 'kuliah', 110000.00, 11, 2026, 'Kebutuhan awal semester'),
(1, 'transportasi', 100000.00, 11, 2026, 'Bensin motor kampus'),
(1, 'internet', 60000.00, 11, 2026, 'Paket data bulanan'),
(1, 'kopi', 30000.00, 11, 2026, 'Kopi nugas warkop'),
(1, 'hiburan', 30000.00, 11, 2026, 'Hiburan hemat'),
(1, 'makanan', 480000.00, 10, 2026, 'Makan sehari hari'),
(1, 'listrik', 100000.00, 10, 2026, 'Token listrik kos'),
(1, 'transportasi', 100000.00, 10, 2026, 'Bensin motor'),
(1, 'internet', 60000.00, 10, 2026, 'Kuota belajar')
ON DUPLICATE KEY UPDATE `amount` = VALUES(`amount`), `notes` = VALUES(`notes`);

-- 5. Initial Transactions for Demo User (Jul - Des 2026)
INSERT INTO `transactions` (`id`, `user_id`, `category_id`, `type`, `amount`, `transaction_date`, `transaction_time`, `description`, `payment_method`, `notes`) VALUES
(1, 1, 'pemasukan-saku', 'income', 1100000.00, '2026-12-01', '08:30:00', 'Uang saku bulanan', 'tabungan', 'Transfer orang tua'),
(2, 1, 'listrik', 'expense', 50000.00, '2026-12-02', '10:15:00', 'Token listrik', 'dana', 'Token kos'),
(3, 1, 'makanan', 'expense', 12000.00, '2026-12-02', '12:30:00', 'Makan warteg', 'cash', 'Sayur dan telur'),
(4, 1, 'makanan', 'expense', 10000.00, '2026-12-02', '19:15:00', 'Nasi telur kos', 'cash', 'Makan malam'),
(5, 1, 'internet', 'expense', 55000.00, '2026-12-03', '11:00:00', 'Paket internet', 'gopay', 'Kuota mahasiswa'),
(6, 1, 'transportasi', 'expense', 20000.00, '2026-12-03', '16:00:00', 'Bensin motor', 'cash', 'Pertalite'),
(7, 1, 'makanan', 'expense', 10000.00, '2026-12-03', '07:45:00', 'Nasi uduk', 'cash', 'Sarapan'),
(8, 1, 'kuliah', 'expense', 25000.00, '2026-12-04', '09:20:00', 'Fotokopi materi', 'cash', 'Slide kuliah'),
(9, 1, 'makanan', 'expense', 12000.00, '2026-12-04', '12:40:00', 'Ramesan kantin', 'cash', 'Kantin kampus'),
(10, 1, 'makanan', 'expense', 13000.00, '2026-12-04', '18:50:00', 'Nasi goreng', 'cash', 'Depan kos'),
(11, 1, 'makanan', 'expense', 9000.00, '2026-12-05', '07:30:00', 'Lontong sayur', 'cash', 'Sarapan'),
(12, 1, 'makanan', 'expense', 12000.00, '2026-12-05', '13:00:00', 'Soto kantin', 'gopay', 'Kantin teknik'),
(13, 1, 'makanan', 'expense', 11000.00, '2026-12-06', '12:15:00', 'Makan warteg', 'cash', 'Tahu tempe sayur'),
(14, 1, 'makanan', 'expense', 12000.00, '2026-12-06', '19:00:00', 'Penyetan tempe', 'cash', 'Makan malam'),
(15, 1, 'makanan', 'expense', 5000.00, '2026-12-07', '08:00:00', 'Air galon', 'cash', 'Isi ulang'),
(16, 1, 'kopi', 'expense', 6000.00, '2026-12-07', '20:00:00', 'Kopi warkop', 'cash', 'Nugas'),
(17, 1, 'kuliah', 'expense', 20000.00, '2026-12-08', '14:10:00', 'Buku catatan', 'cash', 'Buku tulis'),
(18, 1, 'makanan', 'expense', 13000.00, '2026-12-08', '12:30:00', 'Ayam geprek', 'gopay', 'Kantin'),
(19, 1, 'transportasi', 'expense', 25000.00, '2026-12-09', '08:00:00', 'Bensin motor', 'cash', 'Pertalite'),
(20, 1, 'makanan', 'expense', 10000.00, '2026-12-09', '19:15:00', 'Mie dok dok', 'cash', 'Warmindo'),
(21, 1, 'pemasukan-freelance', 'income', 100000.00, '2026-12-10', '15:00:00', 'Honor asisten lab', 'gopay', 'Jaga lab'),
(22, 1, 'makanan', 'expense', 12000.00, '2026-12-10', '13:00:00', 'Soto kantin', 'gopay', 'Kantin'),
(23, 1, 'hiburan', 'expense', 15000.00, '2026-12-11', '17:30:00', 'Cemilan santai', 'dana', 'Beli cemilan kos'),
(24, 1, 'makanan', 'expense', 12000.00, '2026-12-11', '12:30:00', 'Makan warteg', 'cash', 'Makan siang'),
(25, 1, 'makanan', 'expense', 13000.00, '2026-12-12', '18:45:00', 'Nasi goreng', 'cash', 'Makan malam'),
(26, 1, 'kopi', 'expense', 5000.00, '2026-12-12', '21:00:00', 'Es teh warkop', 'cash', 'Warkop'),
(27, 1, 'kuliah', 'expense', 60000.00, '2026-12-13', '10:45:00', 'Cetak laporan', 'gopay', 'Jilid laporan akhir modul'),
(28, 1, 'makanan', 'expense', 10000.00, '2026-12-13', '12:30:00', 'Nasi pecel', 'cash', 'Kantin'),
(29, 1, 'makanan', 'expense', 13000.00, '2026-12-14', '12:15:00', 'Ayam geprek', 'ovo', 'Kantin'),
(30, 1, 'makanan', 'expense', 8000.00, '2026-12-14', '19:00:00', 'Nasi telur kos', 'cash', 'Masak sendiri kos'),
(31, 1, 'pemasukan-saku', 'income', 1100000.00, '2026-11-01', '09:00:00', 'Uang saku bulanan', 'tabungan', 'Transfer saku'),
(32, 1, 'listrik', 'expense', 100000.00, '2026-11-02', '10:30:00', 'Token listrik', 'dana', 'Token kos'),
(33, 1, 'internet', 'expense', 60000.00, '2026-11-03', '11:15:00', 'Paket internet', 'gopay', 'Kuota'),
(34, 1, 'transportasi', 'expense', 25000.00, '2026-11-04', '08:00:00', 'Bensin motor', 'cash', 'Pertalite'),
(35, 1, 'kuliah', 'expense', 65000.00, '2026-11-05', '13:00:00', 'Buku catatan', 'cash', 'Buku dan pulpen'),
(36, 1, 'makanan', 'expense', 210000.00, '2026-11-07', '19:00:00', 'Makan warteg', 'cash', 'Makan minggu satu'),
(37, 1, 'transportasi', 'expense', 25000.00, '2026-11-11', '08:30:00', 'Bensin motor', 'cash', 'Bensin'),
(38, 1, 'pemasukan-freelance', 'income', 100000.00, '2026-11-15', '14:00:00', 'Honor asisten lab', 'gopay', 'Honor jaga lab'),
(39, 1, 'kuliah', 'expense', 35000.00, '2026-11-16', '11:00:00', 'Fotokopi materi', 'cash', 'Materi tugas'),
(40, 1, 'makanan', 'expense', 205000.00, '2026-11-17', '19:30:00', 'Soto kantin', 'gopay', 'Makan minggu dua'),
(41, 1, 'kopi', 'expense', 25000.00, '2026-11-20', '20:30:00', 'Kopi warkop', 'cash', 'Warkop'),
(42, 1, 'transportasi', 'expense', 45000.00, '2026-11-22', '15:00:00', 'Ganti oli motor', 'cash', 'Oli mesin motor'),
(43, 1, 'hiburan', 'expense', 25000.00, '2026-11-24', '19:00:00', 'Cemilan santai', 'dana', 'Jajan hemat'),
(44, 1, 'makanan', 'expense', 180000.00, '2026-11-26', '18:00:00', 'Mie dok dok', 'cash', 'Makan minggu tiga'),
(45, 1, 'makanan', 'expense', 125000.00, '2026-11-30', '19:00:00', 'Nasi goreng', 'cash', 'Makan akhir bulan'),
(46, 1, 'pemasukan-saku', 'income', 1150000.00, '2026-10-01', '09:00:00', 'Uang saku bulanan', 'tabungan', 'Transfer awal semester'),
(47, 1, 'listrik', 'expense', 100000.00, '2026-10-02', '11:00:00', 'Token listrik', 'dana', 'Token kos'),
(48, 1, 'internet', 'expense', 60000.00, '2026-10-03', '10:00:00', 'Paket internet', 'gopay', 'Kuota'),
(49, 1, 'kuliah', 'expense', 85000.00, '2026-10-06', '14:00:00', 'Buku catatan', 'cash', 'Buku awal kuliah'),
(50, 1, 'transportasi', 'expense', 85000.00, '2026-10-10', '08:30:00', 'Bensin motor', 'cash', 'Bensin sebulan'),
(51, 1, 'makanan', 'expense', 455000.00, '2026-10-15', '12:00:00', 'Makan warteg', 'cash', 'Makan sehari hari'),
(52, 1, 'kopi', 'expense', 25000.00, '2026-10-20', '20:00:00', 'Kopi warkop', 'cash', 'Warkop'),
(53, 1, 'hiburan', 'expense', 25000.00, '2026-10-25', '19:00:00', 'Cemilan santai', 'dana', 'Jajan hemat'),
(54, 1, 'kuliah', 'expense', 30000.00, '2026-10-28', '10:00:00', 'Fotokopi materi', 'cash', 'Materi kuliah'),
(55, 1, 'makanan', 'expense', 230000.00, '2026-10-30', '18:00:00', 'Mie dok dok', 'cash', 'Warmindo'),
(56, 1, 'pemasukan-saku', 'income', 600000.00, '2026-09-01', '09:00:00', 'Uang saku libur', 'tabungan', 'Saku liburan'),
(57, 1, 'listrik', 'expense', 50000.00, '2026-09-02', '10:00:00', 'Token listrik', 'dana', 'Token kos'),
(58, 1, 'internet', 'expense', 50000.00, '2026-09-04', '11:00:00', 'Paket internet', 'gopay', 'Kuota'),
(59, 1, 'transportasi', 'expense', 45000.00, '2026-09-08', '08:00:00', 'Bensin motor', 'cash', 'Bensin'),
(60, 1, 'makanan', 'expense', 310000.00, '2026-09-15', '12:00:00', 'Makan warteg', 'cash', 'Makan hemat'),
(61, 1, 'kopi', 'expense', 20000.00, '2026-09-20', '20:00:00', 'Kopi warkop', 'cash', 'Warkop'),
(62, 1, 'hiburan', 'expense', 20000.00, '2026-09-24', '19:00:00', 'Cemilan santai', 'dana', 'Cemilan'),
(63, 1, 'makanan', 'expense', 80000.00, '2026-09-30', '18:00:00', 'Mie dok dok', 'cash', 'Warmindo'),
(64, 1, 'pemasukan-saku', 'income', 1100000.00, '2026-08-01', '08:30:00', 'Uang saku bulanan', 'tabungan', 'Transfer saku'),
(65, 1, 'listrik', 'expense', 100000.00, '2026-08-02', '10:00:00', 'Token listrik', 'dana', 'Token'),
(66, 1, 'internet', 'expense', 60000.00, '2026-08-03', '11:00:00', 'Paket internet', 'gopay', 'Kuota'),
(67, 1, 'kuliah', 'expense', 65000.00, '2026-08-06', '13:00:00', 'Fotokopi materi', 'cash', 'Materi ujian'),
(68, 1, 'transportasi', 'expense', 75000.00, '2026-08-10', '08:00:00', 'Bensin motor', 'cash', 'Bensin'),
(69, 1, 'makanan', 'expense', 450000.00, '2026-08-15', '12:00:00', 'Makan warteg', 'cash', 'Makan sehari hari'),
(70, 1, 'kopi', 'expense', 25000.00, '2026-08-20', '20:00:00', 'Kopi warkop', 'cash', 'Warkop'),
(71, 1, 'hiburan', 'expense', 25000.00, '2026-08-25', '19:00:00', 'Cemilan santai', 'dana', 'Jajan'),
(72, 1, 'makanan', 'expense', 250000.00, '2026-08-29', '18:00:00', 'Mie dok dok', 'cash', 'Warmindo'),
(73, 1, 'pemasukan-saku', 'income', 1100000.00, '2026-07-01', '08:30:00', 'Uang saku bulanan', 'tabungan', 'Transfer saku'),
(74, 1, 'listrik', 'expense', 100000.00, '2026-07-02', '10:00:00', 'Token listrik', 'dana', 'Token'),
(75, 1, 'internet', 'expense', 60000.00, '2026-07-03', '11:00:00', 'Paket internet', 'gopay', 'Kuota'),
(76, 1, 'kuliah', 'expense', 60000.00, '2026-07-05', '13:00:00', 'Fotokopi materi', 'cash', 'Materi kuliah'),
(77, 1, 'transportasi', 'expense', 75000.00, '2026-07-08', '08:00:00', 'Bensin motor', 'cash', 'Bensin'),
(78, 1, 'makanan', 'expense', 460000.00, '2026-07-15', '12:00:00', 'Makan warteg', 'cash', 'Makan warteg'),
(79, 1, 'kopi', 'expense', 25000.00, '2026-07-20', '20:00:00', 'Kopi warkop', 'cash', 'Warkop'),
(80, 1, 'hiburan', 'expense', 20000.00, '2026-07-24', '19:00:00', 'Cemilan santai', 'dana', 'Jajan'),
(81, 1, 'makanan', 'expense', 240000.00, '2026-07-30', '18:00:00', 'Mie dok dok', 'cash', 'Warmindo')
ON DUPLICATE KEY UPDATE `description` = VALUES(`description`), `amount` = VALUES(`amount`), `transaction_date` = VALUES(`transaction_date`);

