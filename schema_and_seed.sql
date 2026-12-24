-- Data Engineering Assignment 1 — e-commerce analytics schema + seed
-- A compact, normalised stand-in for the Olist dataset (the real one is ~45 MB
-- across 8 CSVs on Kaggle). Enough rows to demonstrate every analytics query.
-- SQLite dialect (runs with Python's sqlite3, no server needed).

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    parent_id     INTEGER REFERENCES categories(category_id)   -- for the hierarchy
);

CREATE TABLE customers (
    customer_id   INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    state         TEXT NOT NULL
);

CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    name          TEXT NOT NULL,
    category_id   INTEGER NOT NULL REFERENCES categories(category_id),
    price         REAL NOT NULL
);

CREATE TABLE orders (
    order_id      INTEGER PRIMARY KEY,
    customer_id   INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date    TEXT NOT NULL          -- YYYY-MM-DD
);

CREATE TABLE order_items (
    order_id      INTEGER NOT NULL REFERENCES orders(order_id),
    product_id    INTEGER NOT NULL REFERENCES products(product_id),
    quantity      INTEGER NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

-- Category hierarchy: Electronics > (Phones, Laptops); Books > (Fiction)
INSERT INTO categories VALUES
 (1,'Electronics',NULL),(2,'Phones',1),(3,'Laptops',1),
 (4,'Books',NULL),(5,'Fiction',4);

INSERT INTO customers VALUES
 (1,'Asha','KA'),(2,'Bhavin','KA'),(3,'Chen','MH'),
 (4,'Diya','MH'),(5,'Esha','TN');

INSERT INTO products VALUES
 (1,'Phone A',2,20000),(2,'Phone B',2,35000),
 (3,'Laptop A',3,60000),(4,'Laptop B',3,90000),
 (5,'Novel A',5,500),(6,'Novel B',5,700);

INSERT INTO orders VALUES
 (1,1,'2025-01-10'),(2,1,'2025-02-12'),(3,1,'2025-03-05'),
 (4,2,'2025-01-20'),(5,3,'2025-02-02'),(6,3,'2025-03-15'),
 (7,4,'2025-03-18'),(8,5,'2025-01-25'),(9,5,'2025-02-26');

INSERT INTO order_items VALUES
 (1,1,1),(1,5,2),      -- Asha: phone + 2 novels
 (2,3,1),              -- Asha: laptop
 (3,6,1),              -- Asha: novel
 (4,2,1),              -- Bhavin: phone
 (5,4,1),(5,5,1),      -- Chen: laptop + novel
 (6,1,2),              -- Chen: 2 phones
 (7,3,1),              -- Diya: laptop
 (8,5,3),              -- Esha: 3 novels
 (9,2,1);              -- Esha: phone
