-- ============================================================
-- Week 7 Assignment: Database Design and Normalization

-- ============================================================

CREATE DATABASE IF NOT EXISTS normalization_demo;
USE normalization_demo;

-- ============================================================
-- QUESTION 1: Achieving First Normal Form (1NF)
-- Violation: Products column holds repeating group
--            ("Laptop, Mouse") -> not atomic
-- Fix: one product per row, composite PK (OrderID, Product)
-- ============================================================

-- Original unnormalized table (context)
CREATE TABLE ProductDetail (
    OrderID      INT,
    CustomerName VARCHAR(100),
    Products     VARCHAR(255)
);

INSERT INTO ProductDetail (OrderID, CustomerName, Products) VALUES
    (101, 'John Doe',    'Laptop, Mouse'),
    (102, 'Jane Smith',  'Tablet, Keyboard, Mouse'),
    (103, 'Emily Clark', 'Phone');

-- Normalized 1NF table
CREATE TABLE ProductDetail_1NF (
    OrderID      INT          NOT NULL,
    CustomerName VARCHAR(100) NOT NULL,
    Product      VARCHAR(50)  NOT NULL,
    PRIMARY KEY (OrderID, Product)
);

INSERT INTO ProductDetail_1NF (OrderID, CustomerName, Product) VALUES
    (101, 'John Doe',    'Laptop'),
    (101, 'John Doe',    'Mouse'),
    (102, 'Jane Smith',  'Tablet'),
    (102, 'Jane Smith',  'Keyboard'),
    (102, 'Jane Smith',  'Mouse'),
    (103, 'Emily Clark', 'Phone');

-- ============================================================
-- QUESTION 2: Achieving Second Normal Form (2NF)
-- Partial dependency: CustomerName depends on OrderID only,
--                     not on the full key (OrderID, Product)
-- Fix: split into Orders (order-level data) and
--      OrderItems (line-item data with FKs)
-- ============================================================

-- Original 1NF table with partial dependency (context)
CREATE TABLE OrderDetails (
    OrderID      INT,
    CustomerName VARCHAR(100),
    Product      VARCHAR(50),
    Quantity     INT,
    PRIMARY KEY (OrderID, Product)
);

INSERT INTO OrderDetails (OrderID, CustomerName, Product, Quantity) VALUES
    (101, 'John Doe',    'Laptop',   2),
    (101, 'John Doe',    'Mouse',    1),
    (102, 'Jane Smith',  'Tablet',   3),
    (102, 'Jane Smith',  'Keyboard', 1),
    (102, 'Jane Smith',  'Mouse',    2),
    (103, 'Emily Clark', 'Phone',    1);

-- Orders table: CustomerName depends on OrderID alone
CREATE TABLE Orders (
    OrderID      INT          PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL
);

-- OrderItems table: Quantity depends on the full composite key
CREATE TABLE OrderItems (
    OrderID  INT         NOT NULL,
    Product  VARCHAR(50) NOT NULL,
    Quantity INT         NOT NULL,
    PRIMARY KEY (OrderID, Product),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

-- Migrate data (DISTINCT removes the repeated CustomerName values)
INSERT INTO Orders (OrderID, CustomerName)
SELECT DISTINCT OrderID, CustomerName
FROM OrderDetails;

INSERT INTO OrderItems (OrderID, Product, Quantity)
SELECT OrderID, Product, Quantity
FROM OrderDetails;
