-- -------------------------
-- E-COMMERCE DATABASE SCHEMA
-- Single file for assignment: CREATE DATABASE + CREATE TABLEs + constraints
-- Save as: ecommerce_schema.sql
-- -------------------------

CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;
-- 1) USERS
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 1a) USER PROFILES (one-to-one with users)
CREATE TABLE user_profiles (
  user_id INT PRIMARY KEY, -- enforces 1:1 by using user_id as PK
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  phone VARCHAR(20),
  date_of_birth DATE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 2) CATEGORIES
CREATE TABLE categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
) ENGINE=InnoDB;

-- 3) SUPPLIERS
CREATE TABLE suppliers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(150) NOT NULL,
  contact_email VARCHAR(255),
  phone VARCHAR(20)
) ENGINE=InnoDB;

-- 4) PRODUCTS
CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(50) NOT NULL UNIQUE,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
  category_id INT,
  supplier_id INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 5) INVENTORY (one-to-one-ish: product -> inventory)
CREATE TABLE inventory (
  product_id INT PRIMARY KEY,
  quantity INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 6) TAGS (for product categorization) and product_tags (many-to-many)
CREATE TABLE tags (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE product_tags (
  product_id INT NOT NULL,
  tag_id INT NOT NULL,
  PRIMARY KEY (product_id, tag_id),
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 8) ADDRESSES (one-to-many: user -> addresses)
CREATE TABLE addresses (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  line1 VARCHAR(255) NOT NULL,
  line2 VARCHAR(255),
  city VARCHAR(100) NOT NULL,
  state VARCHAR(100),
  postal_code VARCHAR(20),
  country VARCHAR(100) NOT NULL DEFAULT 'Kenya',
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 9) ORDERS (many orders per user). Orders reference an optional shipping address.
CREATE TABLE orders (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  status ENUM('pending','paid','shipped','completed','cancelled') NOT NULL DEFAULT 'pending',
  total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
  shipping_address_id INT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT,
  FOREIGN KEY (shipping_address_id) REFERENCES addresses(id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- 10) ORDER ITEMS (joins orders and products) -> many-to-many implemented via join table
CREATE TABLE order_items (
  order_id BIGINT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 11) PAYMENTS (one-to-one with orders enforced by UNIQUE on order_id)
CREATE TABLE payments (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT NOT NULL UNIQUE,
  amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
  method ENUM('card','mpesa','paypal','bank_transfer') NOT NULL,
  status ENUM('pending','completed','failed','refunded') NOT NULL DEFAULT 'pending',
  paid_at TIMESTAMP NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 12) REVIEWS (user reviews product). Unique per user-product to prevent multiple reviews by same user.
CREATE TABLE reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  product_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  title VARCHAR(255),
  body TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (user_id, product_id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT INTO users (username, email, password_hash) VALUES
('alice', 'alice@example.com', 'hash1'),
('bob', 'bob@example.com', 'hash2');

INSERT INTO user_profiles (user_id, first_name, last_name, phone) VALUES
(1, 'Alice', 'Mugambi', '0712000001'),
(2, 'Bob', 'Otieno', '0712000002');

INSERT INTO categories (name, description) VALUES
('Electronics','Phones, computers and accessories'),
('Home','Home & kitchen');

INSERT INTO suppliers (name, contact_email, phone) VALUES
('Acme Supplies','contact@acme.com','0712345678');

INSERT INTO products (sku, name, description, price, category_id, supplier_id) VALUES
('SKU-001','Wireless Earbuds','Noise-cancelling earbuds',59.99,1,1),
('SKU-002','Stainless Kettle','Electric kettle 1.7L',29.50,2,1);

INSERT INTO inventory (product_id, quantity) VALUES
(1, 50),
(2, 20);

INSERT INTO addresses (user_id, line1, city, country, is_default) VALUES
(1, '12 River Road', 'Nairobi', 'Kenya', TRUE);
-- Create an order with items 
INSERT INTO orders (user_id, total, shipping_address_id, status) VALUES 
(1, 119.98, 1, 'pending');
-- find last order id or use the returned auto-increment
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(LAST_INSERT_ID(), 1, 2, 59.99);

-- Complete payment for that order
INSERT INTO payments (order_id, amount, method, status, paid_at) VALUES 
(LAST_INSERT_ID(), 119.98, 'card', 'completed', NOW());
