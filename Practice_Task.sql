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

