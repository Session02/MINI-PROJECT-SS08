CREATE DATABASE Sales_Management_ss08;
USE Sales_Management_ss08;

CREATE TABLE customers (
	cus_id VARCHAR(10) PRIMARY KEY,
    cus_name VARCHAR(100) NOT NULL,
    gender BIT NOT NULL,
    birthday DATE,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) UNIQUE,
    address VARCHAR(255),
    customer_type VARCHAR(29) DEFAULT 'Normal'
);

CREATE TABLE categorys (
	cat_id VARCHAR(10) PRIMARY KEY,
    cat_name VARCHAR(100) NOT NULL UNIQUE,
    cat_status BIT DEFAULT 1
);

CREATE TABLE products (
	pro_id VARCHAR(10) PRIMARY KEY,
    pro_name VARCHAR(200) NOT NULL,
    pro_price DECIMAL(18, 2) NOT NULL CHECK (pro_price >= 0),
    pro_quantity INT DEFAULT 0 CHECK (pro_quantity >= 0),
    created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    cat_id VARCHAR(10),

    FOREIGN KEY (cat_id) REFERENCES categorys(cat_id)
);

CREATE TABLE orders (
	order_id VARCHAR(10) PRIMARY KEY,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    cus_id VARCHAR(10),
    order_status VARCHAR(50),

    FOREIGN KEY (cus_id) REFERENCES customers(cus_id)
);


CREATE TABLE order_details (
	order_id VARCHAR(10),
    pro_id VARCHAR(10),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(18, 2) NOT NULL,

    PRIMARY KEY (order_id, pro_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (pro_id) REFERENCES products(pro_id)
);

INSERT INTO customers
VALUES 
('C01', 'nguyen Van A', 1, '2002-05-10', 'a@gmail.com', '0955566677', 'HCM', 'VIP'),
('C02', 'nguyen Van B', 0, '1999-04-10', 'b@gmail.com', '0911122233', 'Ha Noi', 'Normal'),
('C03', 'nguyen Van C', 1, '2000-09-17', 'c@gmail.com', '0922233344', 'Can Tho', 'VIP'),
('C04', 'nguyen Van D', 0, '2007-01-10', 'd@gmail.com', '0933344455', 'Hai Phong', 'Normal'),
('C05', 'nguyen Van E', 1, '2001-05-27', 'e@gmail.com', '0944455566', 'Da Nang', 'VIP');

INSERT INTO categorys 
VALUES
('CAT01', 'Điện tử', 1),
('CAT02', 'Laptop', 1),
('CAT03', 'Phụ kiện', 1),
('CAT04', 'Gia dụng', 1),
('CAT05', 'Gaming', 1);

INSERT INTO products 
VALUES
('P01', 'iPhone 15', 25000000, 10, '2026-05-01 08:00:00', 'CAT01'),
('P02', 'Samsung S24', 22000000, 12, '2026-05-01 09:00:00', 'CAT01'),
('P03', 'MacBook Air M2', 30000000, 5, '2026-05-02 10:00:00', 'CAT02'),
('P04', 'Asus TUF Gaming', 27000000, 7, '2026-05-02 11:00:00', 'CAT02'),
('P05', 'Tai nghe Bluetooth', 500000, 20, '2026-05-03 12:00:00', 'CAT03'),
('P06', 'Chuột Logitech', 700000, 25, '2026-05-03 13:00:00', 'CAT03'),
('P07', 'Nồi cơm điện', 1500000, 15, '2026-05-04 14:00:00', 'CAT04'),
('P08', 'Máy hút bụi', 3500000, 8, '2026-05-04 15:00:00', 'CAT04'),
('P09', 'PS5', 18000000, 6, '2026-05-05 16:00:00', 'CAT05'),
('P10', 'Bàn phím cơ', 1200000, 18, '2026-05-05 17:00:00', 'CAT05');

INSERT INTO orders 
VALUES
('O01', '2026-05-06 08:00:00', 'C01', 'Completed'),
('O02', '2026-05-06 09:00:00', 'C02', 'Completed'),
('O03', '2026-05-06 10:00:00', 'C03', 'Pending'),
('O04', '2026-05-06 11:00:00', 'C01', 'Completed'),
('O05', '2026-05-06 12:00:00', 'C05', 'Cancelled');

INSERT INTO order_details 
VALUES
('O01', 'P01', 1, 25000000),
('O01', 'P05', 2, 500000),
('O02', 'P03', 1, 30000000),
('O02', 'P06', 1, 700000),
('O03', 'P09', 1, 18000000),
('O03', 'P10', 1, 1200000),
('O04', 'P02', 1, 22000000),
('O04', 'P05', 3, 500000),
('O05', 'P07', 1, 1500000),
('O05', 'P08', 1, 3500000);

-- cập nhật dữ liệu
UPDATE products
SET pro_price = 26000000
WHERE pro_id = 'P01';

UPDATE customers
SET email = 'newemail@gmail.com'
WHERE cus_id = 'C02';


-- xoá dữ liệu
DELETE FROM order_details
WHERE order_id = 'O05';

DELETE FROM orders
WHERE order_id = 'O05';

-- truy vấn dữ liệu:
-- 1.
SELECT 
    cus_name AS 'Họ tên',
    email AS 'Email',
    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nữ'
    END AS 'Giới tính'
FROM customers;

-- 2.
SELECT 
    cus_name,
    YEAR(NOW()) - YEAR(birthday) AS age
FROM customers
ORDER BY age ASC
LIMIT 3;


-- 3.
SELECT 
    o.order_id,
    o.order_date,
    c.cus_name
FROM orders o
INNER JOIN customers c
ON o.cus_id = c.cus_id;

-- 4. 
SELECT 
    c.cat_name,
    COUNT(p.pro_id) AS total_product
FROM  categorys c
INNER JOIN products p
ON c.cat_id = p.cat_id
GROUP BY c.cat_name
HAVING COUNT(p.pro_id) >= 2;


-- 5. 
SELECT *
FROM products
WHERE pro_price > (
    SELECT AVG(pro_price)
    FROM products
);


-- 6.
SELECT *
FROM customers
WHERE cus_id NOT IN (
    SELECT cus_id
    FROM orders
);

-- 7.
SELECT 
    c.cat_name,
    SUM(od.quantity * od.unit_price) AS revenue
FROM categorys c
INNER JOIN products p
ON c.cat_id = p.cat_id
INNER JOIN order_details od
ON p.pro_id = od.pro_id
GROUP BY c.cat_name
HAVING revenue > (
    SELECT AVG(total_revenue) * 1.2
    FROM (
        SELECT SUM(quantity * unit_price) AS total_revenue
        FROM order_details
        GROUP BY order_id
    ) temp
);

-- 8.
SELECT *
FROM products p1
WHERE pro_price = (
    SELECT MAX(pro_price)
    FROM products p2
    WHERE p1.cat_id = p2.cat_id
);


-- 9.
SELECT cus_name
FROM customers
WHERE customer_type = 'VIP'
AND cus_id IN (
    SELECT cus_id
    FROM orders
    WHERE order_id IN (
        SELECT order_id
        FROM order_details
        WHERE pro_id IN (
            SELECT pro_id
            FROM products
            WHERE cat_id IN (
                SELECT cat_id
                FROM categorys
                WHERE cat_name = 'Điện tử'
            )
        )
    )
);