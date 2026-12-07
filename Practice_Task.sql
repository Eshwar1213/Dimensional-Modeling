use dm;

-- 1. Create and load dim_customer. Divya should appear in it.
INSERT INTO dim_customer (customer_id, customer_name, customer_city)
SELECT DISTINCT r.customer_id, r.customer_name, r.customer_city
FROM raw_sales r
WHERE NOT EXISTS (
    SELECT 1 FROM dim_customer dc
    WHERE dc.customer_id = r.customer_id
);

SELECT * FROM dim_customer;

-- 2. Show all products in the Stationery category.
SELECT product_name FROM dim_product 
WHERE category = 'Stationery';

-- 3. Count the customers in each city, highest first.
SELECT customer_city, COUNT(*) as total_customers FROM dim_customer
GROUP BY customer_city
ORDER by total_customers DESC;

-- 4. Show only the cities with more than 1 customer.
SELECT customer_city, COUNT(*) as total_customers FROM dim_customer
GROUP BY customer_city
HAVING total_customers > 1
ORDER by total_customers DESC;

-- 5. Insert a sale 1007 with a new customer and a new store (make up the values), then load both dimensions.
INSERT INTO raw_sales VALUES (1007,'2026-03-05',5,'Meena','Madurai',102,'Mouse','Electronics',13,'Fort',3,500);

INSERT INTO dim_customer (customer_id, customer_name, customer_city)
SELECT DISTINCT r.customer_id, r.customer_name, r.customer_city
FROM raw_sales r
WHERE NOT EXISTS (
    SELECT 1 FROM dim_customer dc
    WHERE dc.customer_id = r.customer_id
);

INSERT INTO dim_product (product_id, product_name, category)
SELECT DISTINCT r.product_id, r.product_name, r.category FROM raw_sales r
WHERE NOT EXISTS (
	SELECT 1 FROM dim_product dp
    WHERE dp.product_id = r.product_id
);

INSERT INTO dim_store (store_id, store_name)
SELECT DISTINCT r.store_id, r.store_name FROM raw_sales r
WHERE NOT EXISTS (
	SELECT 1 FROM dim_store ds
    WHERE ds.store_id = r.store_id
);


-- Tasks 3
-- (Easy) Total sales for each store name.
SELECT ds.store_name, SUM(fs.total_amount) as total_sales
FROM fact_sales fs
JOIN dim_store ds ON fs.store_key = ds.store_key
GROUP BY ds.store_name;

-- (Easy) Total quantity sold for each category.
SELECT dp.category, SUM(fs.quantity) as Total_quantity
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dp.category;

-- (Medium) Total sales for each customer name, highest first.
SELECT dc.customer_name, SUM(fs.total_amount) as total_sales
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.customer_key, dc.customer_name
ORDER BY total_sales DESC;

-- (Medium) Total sales for each store and category together.
SELECT ds.store_name, dp.category, SUM(fs.total_amount) as total_sales
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
JOIN dim_store ds ON fs.store_key = ds.store_key
GROUP BY ds.store_name, dp.category;

-- (Practice) Rewrite your fact load with NOT EXISTS, so it's safe to run again.
INSERT INTO fact_sales (order_id, order_date, customer_key, product_key, store_key, quantity, unit_price, total_amount)
SELECT r.order_id, r.order_date, dc.customer_key, dp.product_key, ds.store_key, r.quantity, r.unit_price, (r.quantity * r.unit_price) as total_amount
FROM raw_sales r
JOIN dim_customer dc ON dc.customer_id = r.customer_id
JOIN dim_product dp ON dp.product_id = r.product_id
JOIN dim_store ds ON ds.store_id = r.store_id
WHERE NOT EXISTS (
		SELECT 1 FROM fact_sales fs
		WHERE fs.order_id = r.order_id
);


-- 1. Total sales for Electronics only.
SELECT SUM(total_amount) FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
WHERE dp.category = 'Electronics';

-- 2. Number of orders for each store.
SELECT ds.store_name, COUNT(fs.order_id) as Total_orders
FROM fact_sales fs
JOIN dim_store ds ON fs.store_key = ds.store_key
GROUP BY ds.store_key, ds.store_name;

-- 3. Customers whose total sales are more than 1500.
SELECT dc.customer_name, SUM(fs.total_amount) as Total_sales
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.customer_key, dc.customer_name
HAVING total_sales > 1500;

-- 4. Average order amount for each city.
SELECT dc.customer_city, AVG(fs.total_amount) as Average_order_amt
FROM fact_sales fs
JOIN dim_customer dc ON fs.customer_key = dc.customer_key
GROUP BY dc.customer_city;

-- 5. The top 2 products by total sales.
SELECT dp.product_name, SUM(fs.quantity) as quantity_sold, SUM(fs.total_amount) as Total_sales
FROM fact_sales fs
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP by dp.product_key, dp.product_name
ORDER BY total_sales DESC
LIMIT 2;


-- 6. Total sales for each month (hint: MONTH(order_date)).
SELECT YEAR(order_date) AS sales_year,
       MONTH(order_date) AS sales_month,
       SUM(total_amount) AS total_sales
FROM fact_sales
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY sales_year, sales_month;

-- 1. Fill fact_sales.date_key using UPDATE ... JOIN, like your Type 1 updates. Match fact_sales.order_date with dim_date.full_date.
UPDATE fact_sales fs
JOIN dim_date dd ON fs.order_date = dd.full_date
SET fs.date_key = dd.date_key;

SELECT * FROM fact_sales;

-- 2. Show total sales for each month name.
SELECT dd.month_name, SUM(fs.total_amount) as Total_sales
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.month_number, dd.month_name
ORDER BY dd.month_number;

-- 3. Show total sales for each day name.
SELECT dd.day_name, SUM(fs.total_amount) as Total_sales
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
GROUP BY dd.day_name;

-- 4. Show total quantity for each quarter and category.
SELECT dd.quarter_number, dp.category, SUM(fs.quantity) AS total_quantity
FROM fact_sales fs
JOIN dim_date dd ON fs.date_key = dd.date_key
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY dd.quarter_number, dp.category;
