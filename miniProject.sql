-- 1. Tạo Cơ sở dữ liệu
CREATE DATABASE SalesManagement;
USE SalesManagement;

-- 2. Tạo bảng Danh mục (Category)
CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

-- 3. Tạo bảng Sản phẩm (Product)
CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(200) NOT NULL,
    price DECIMAL(15, 2) NOT NULL CHECK (price > 0),
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

-- 4. Tạo bảng Khách hàng (Customer)
CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    birthday DATE,
    gender TINYINT 
);

-- 5. Tạo bảng Đơn hàng (Order)
CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(15, 2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

-- 6. Tạo bảng Chi tiết đơn hàng (Order_Detail)
CREATE TABLE Order_Detail (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(15, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Category (category_name) VALUES ('Điện tử'), ('Thời trang'), ('Gia dụng');

INSERT INTO Product (product_name, price, category_id) VALUES 
('iPhone 15', 25000000, 1), ('Macbook M3', 45000000, 1), 
('Áo thun', 200000, 2), ('Nồi cơm điện', 1500000, 3), ('Chuột không dây', 500000, 1);

INSERT INTO Customer (full_name, email, birthday, gender) VALUES 
('Nguyen Van A', 'a@gmail.com', '2005-01-01', 1),
('Tran Thi B', 'b@gmail.com', '1998-05-15', 0),
('Le Van C', 'c@gmail.com', '2000-10-20', 1),
('Pham Minh D', 'd@gmail.com', '2008-12-30', 1),
('Hoang An E', 'e@gmail.com', '1995-02-10', 0);

INSERT INTO Orders (customer_id, order_date) VALUES (1, NOW()), (2, NOW()), (3, NOW());

INSERT INTO Order_Detail (order_id, product_id, quantity, unit_price) VALUES 
(1, 1, 1, 25000000), (1, 5, 2, 500000), (2, 2, 1, 45000000);


-- Cập nhật giá sản phẩm
UPDATE Product 
SET price = 24000000 
WHERE product_name = 'iPhone 15';

-- Cập nhật email khách hàng
UPDATE Customer 
SET email = 'vanc_new@gmail.com' 
  WHERE full_name = 'Le Van C';

-- Xóa một đơn hàng (Lưu ý: Thường cần xóa chi tiết trước nếu không có ON DELETE CASCADE)
DELETE FROM Order_Detail WHERE order_id = 3;
DELETE FROM Orders WHERE order_id = 3;

SELECT full_name, email, 
    CASE 
        WHEN gender = 1 THEN 'Nam'
        WHEN gender = 0 THEN 'Nữ'
        ELSE 'Khác'
    END AS gender_text
FROM Customer;


SELECT full_name, (YEAR(NOW()) - YEAR(birthday)) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;


SELECT c.category_name, COUNT(p.product_id) AS total_products
FROM Category c
JOIN Product p ON c.category_id = p.category_id
GROUP BY c.category_id
HAVING total_products >= 2;


SELECT full_name FROM Customer 
WHERE customer_id IN (
    SELECT customer_id FROM Orders 
    WHERE order_id IN (
        SELECT order_id FROM Order_Detail 
        WHERE product_id IN (
            SELECT product_id FROM Product 
            WHERE category_id = (SELECT category_id FROM Category WHERE category_name = 'Điện tử')
        )
    )
);


SELECT p1.product_name, p1.price, p1.category_id
FROM Product p1
WHERE p1.price = (
    SELECT MAX(p2.price) 
    FROM Product p2 
    WHERE p2.category_id = p1.category_id
);