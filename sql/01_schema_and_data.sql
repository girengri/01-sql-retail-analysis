-- ============================================
-- PROYECTO 1: RETAIL ANALYSIS (MySQL 8.0+)
-- ============================================

CREATE DATABASE IF NOT EXISTS retail_analysis;
USE retail_analysis;

-- Limpieza previa (orden inverso por llaves foráneas)
DROP TABLE IF EXISTS sales;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS regions;
DROP TABLE IF EXISTS customers;

-- 1. DIMENSIÓN REGIONES
CREATE TABLE regions (
    region_id INT PRIMARY KEY,
    region_name VARCHAR(50) NOT NULL
);

-- 2. DIMENSIÓN PRODUCTOS
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL
);

-- 3. DIMENSIÓN CLIENTES
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    registration_date DATE NOT NULL
);

-- 4. TABLA DE HECHOS: VENTAS
CREATE TABLE sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    sale_date DATE NOT NULL,
    region_id INT NOT NULL,
    product_id INT NOT NULL,
    customer_id INT NOT NULL,
    quantity INT NOT NULL,
    discount DECIMAL(5,2) DEFAULT 0,
    FOREIGN KEY (region_id) REFERENCES regions(region_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- DATOS: REGIONES
INSERT INTO regions VALUES
(1, 'Norte'), (2, 'Sur'), (3, 'Centro'), (4, 'Occidente');

-- DATOS: PRODUCTOS
INSERT INTO products VALUES
(101, 'Laptop Pro 15', 'Tecnología', 1200.00),
(102, 'Mouse Inalámbrico', 'Accesorios', 25.00),
(103, 'Monitor 27"', 'Tecnología', 350.00),
(104, 'Teclado Mecánico', 'Accesorios', 80.00),
(105, 'Impresora Láser', 'Oficina', 250.00),
(106, 'Silla Ergonómica', 'Muebles', 400.00),
(107, 'Escritorio Ajustable', 'Muebles', 550.00),
(108, 'Webcam HD', 'Accesorios', 60.00),
(109, 'Disco SSD 1TB', 'Tecnología', 120.00),
(110, 'Auriculares BT', 'Accesorios', 90.00),
(111, 'Tablet 10"', 'Tecnología', 450.00),
(112, 'Lámpara LED', 'Oficina', 35.00);

-- DATOS: CLIENTES (1-4 compraron desde Oct/Nov; 5-8 aparecen en Dic)
INSERT INTO customers VALUES
(1, 'Andrés García', '2026-09-15'),
(2, 'María López', '2026-09-20'),
(3, 'Carlos Ruiz', '2026-10-01'),
(4, 'Ana Torres', '2026-10-10'),
(5, 'Luis Gómez', '2026-11-25'),
(6, 'Diana Pérez', '2026-11-28'),
(7, 'Jorge Díaz', '2026-12-01'),
(8, 'Camila Rojas', '2026-12-05');

-- DATOS: VENTAS (41 transacciones)
INSERT INTO sales (sale_date, region_id, product_id, customer_id, quantity, discount) VALUES
('2026-10-02', 1, 101, 1, 5, 0.05),
('2026-10-02', 1, 102, 2, 20, 0),
('2026-10-03', 2, 103, 3, 8, 0.10),
('2026-10-05', 3, 101, 4, 3, 0),
('2026-10-06', 4, 104, 1, 15, 0.05),
('2026-10-08', 1, 105, 2, 4, 0),
('2026-10-10', 2, 106, 3, 6, 0.10),
('2026-10-12', 3, 107, 4, 2, 0),
('2026-10-15', 4, 108, 1, 10, 0),
('2026-10-18', 1, 109, 2, 12, 0.05),
('2026-10-20', 2, 110, 3, 18, 0),
('2026-10-22', 3, 111, 4, 7, 0.10),
('2026-10-25', 4, 112, 1, 25, 0),
('2026-10-28', 1, 101, 2, 4, 0),
('2026-10-30', 2, 102, 3, 30, 0.05),
('2026-11-01', 1, 103, 4, 10, 0.10),
('2026-11-03', 3, 101, 1, 6, 0),
('2026-11-05', 2, 104, 2, 12, 0),
('2026-11-07', 4, 105, 3, 5, 0.05),
('2026-11-10', 1, 106, 4, 8, 0),
('2026-11-12', 3, 107, 1, 3, 0),
('2026-11-15', 2, 108, 2, 15, 0),
('2026-11-18', 4, 109, 3, 20, 0.10),
('2026-11-20', 1, 110, 4, 25, 0),
('2026-11-22', 3, 111, 1, 4, 0),
('2026-11-24', 2, 112, 2, 40, 0.05),
('2026-11-26', 4, 101, 3, 2, 0),
('2026-11-28', 1, 102, 4, 35, 0),
('2026-11-30', 3, 103, 1, 9, 0.05),
('2026-12-01', 1, 101, 7, 7, 0.10),
('2026-12-02', 2, 102, 8, 22, 0),
('2026-12-03', 3, 104, 7, 18, 0.05),
('2026-12-04', 4, 106, 8, 4, 0),
('2026-12-05', 1, 105, 7, 6, 0.10),
('2026-12-06', 2, 107, 8, 5, 0),
('2026-12-07', 3, 108, 7, 12, 0),
('2026-12-08', 4, 110, 8, 15, 0.05),
('2026-12-09', 1, 111, 7, 9, 0),
('2026-12-10', 2, 112, 8, 50, 0.10),
('2026-12-10', 3, 101, 7, 5, 0),
('2026-12-10', 4, 103, 8, 6, 0.05);