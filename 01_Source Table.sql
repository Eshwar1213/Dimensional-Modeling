CREATE DATABASE dm;
USE dm;

CREATE TABLE raw_sales (
    order_id INT, order_date DATE,
    customer_id INT, customer_name VARCHAR(50), customer_city VARCHAR(50),
    product_id INT, product_name VARCHAR(50), category VARCHAR(50),
    store_id INT, store_name VARCHAR(50),
    quantity INT, unit_price DECIMAL(10,2)
);

INSERT INTO raw_sales VALUES
(1001,'2026-01-05',1,'Arun','Salem',101,'Laptop','Electronics',11,'Central',1,55000),
(1002,'2026-01-06',2,'Priya','Chennai',102,'Mouse','Electronics',12,'Marina',2,500),
(1003,'2026-01-10',1,'Arun','Salem',103,'Notebook','Stationery',11,'Central',5,60),
(1004,'2026-02-02',3,'Karthik','Erode',101,'Laptop','Electronics',11,'Central',1,54000),
(1005,'2026-02-15',2,'Priya','Chennai',103,'Notebook','Stationery',12,'Marina',10,60);

SELECT * FROM raw_sales;
