-- ========================================================
-- Database: db_tiket_bus (Online Bus Ticketing System)
-- ========================================================

DROP DATABASE IF EXISTS db_tiket_bus;
CREATE DATABASE db_tiket_bus CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE db_tiket_bus;

-- ==========================
-- Table: users (admin/staff)
-- ==========================
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  address TEXT,
  role ENUM('admin','staff') DEFAULT 'staff',
  status ENUM('active','inactive') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ==========================
-- Table: customers
-- ==========================
CREATE TABLE customers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  phone VARCHAR(20),
  address TEXT,
  status ENUM('active','inactive') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ==========================
-- Table: activity_logs
-- ==========================
CREATE TABLE activity_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  action VARCHAR(255),
  ip_address VARCHAR(45),
  user_agent TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- ==========================
-- Table: locations
-- ==========================
CREATE TABLE locations (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  city VARCHAR(100) NOT NULL,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ==========================
-- Table: buses
-- ==========================
CREATE TABLE buses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(20) NOT NULL UNIQUE,
  name VARCHAR(100) NOT NULL,
  class ENUM('ekonomi','vip','executive') NOT NULL,
  capacity INT NOT NULL,
  status ENUM('active','inactive') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ==========================
-- Table: seats
-- ==========================
CREATE TABLE seats (
  id INT AUTO_INCREMENT PRIMARY KEY,
  bus_id INT NOT NULL,
  seat_number VARCHAR(10) NOT NULL,
  seat_type ENUM('regular','vip') DEFAULT 'regular',
  status ENUM('available','unavailable') DEFAULT 'available',
  UNIQUE KEY (bus_id, seat_number),
  FOREIGN KEY (bus_id) REFERENCES buses(id) ON DELETE CASCADE
);

-- ==========================
-- Table: routes
-- ==========================
CREATE TABLE routes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  origin_id INT NOT NULL,
  destination_id INT NOT NULL,
  distance_km DECIMAL(8,2),
  duration_min INT,
  base_price DECIMAL(12,2) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (origin_id) REFERENCES locations(id) ON DELETE CASCADE,
  FOREIGN KEY (destination_id) REFERENCES locations(id) ON DELETE CASCADE
);

-- ==========================
-- Table: schedules
-- ==========================
CREATE TABLE schedules (
  id INT AUTO_INCREMENT PRIMARY KEY,
  bus_id INT NOT NULL,
  route_id INT NOT NULL,
  departure_time DATETIME NOT NULL,
  arrival_time DATETIME,
  status ENUM('scheduled','departed','arrived','cancelled') DEFAULT 'scheduled',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (bus_id) REFERENCES buses(id) ON DELETE CASCADE,
  FOREIGN KEY (route_id) REFERENCES routes(id) ON DELETE CASCADE
);

-- ==========================
-- Table: bookings
-- ==========================
CREATE TABLE bookings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  booking_code VARCHAR(50) NOT NULL UNIQUE,
  customer_id INT NOT NULL,
  schedule_id INT NOT NULL,
  total_amount DECIMAL(12,2) NOT NULL,
  status ENUM('new','processing','completed','cancelled') DEFAULT 'new',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
  FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE CASCADE
);

-- ==========================
-- Table: booking_seats
-- ==========================
CREATE TABLE booking_seats (
  id INT AUTO_INCREMENT PRIMARY KEY,
  booking_id INT NOT NULL,
  seat_id INT NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  UNIQUE KEY (booking_id, seat_id),
  FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
  FOREIGN KEY (seat_id) REFERENCES seats(id) ON DELETE CASCADE
);

-- ==========================
-- Table: tickets
-- ==========================
CREATE TABLE tickets (
  id INT AUTO_INCREMENT PRIMARY KEY,
  booking_seat_id INT NOT NULL,
  ticket_code VARCHAR(100) NOT NULL UNIQUE,
  status ENUM('valid','used','cancelled') DEFAULT 'valid',
  issued_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (booking_seat_id) REFERENCES booking_seats(id) ON DELETE CASCADE
);

-- ==========================
-- Table: payments
-- ==========================
CREATE TABLE payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  booking_id INT NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  method ENUM('bank_transfer','credit_card','ewallet','cash') NOT NULL,
  status ENUM('pending','success','failed') DEFAULT 'pending',
  transaction_code VARCHAR(100),
  paid_at DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE
);
