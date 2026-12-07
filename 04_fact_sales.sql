use dm;

-- create fact table
CREATE TABLE fact_sales (
	order_id INT PRIMARY KEY,
    order_date DATE,
    customer_key INT,
    product_key INT,
    store_key INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    total_amount DECIMAL(12,2),
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    FOREIGN KEY (store_key) REFERENCES dim_store(store_key)
);


INSERT INTO fact_sales (order_id, order_date, customer_key, product_key, store_key, quantity, unit_price, total_amount)
SELECT r.order_id, r.order_date, dc.customer_key, dp.product_key, ds.store_key, r.quantity, r.unit_price, (r.quantity * r.unit_price) as total_amount
FROM raw_sales r
JOIN dim_customer dc ON dc.customer_id = r.customer_id
JOIN dim_product dp ON dp.product_id = r.product_id
JOIN dim_store ds ON ds.store_id = r.store_id;

SELECT * FROM fact_sales;


-- incremental load 
INSERT INTO fact_sales (order_id, order_date, customer_key, product_key, store_key, quantity, unit_price, total_amount)
SELECT DISTINCT r.order_id, r.order_date, dc.customer_key, dp.product_key, ds.store_key, r.quantity, r.unit_price, (r.quantity * r.unit_price) as total_amount
FROM raw_sales r
JOIN dim_customer dc ON dc.customer_id = r.customer_id
JOIN dim_product dp ON dp.product_id = r.product_id
JOIN dim_store ds ON ds.store_id = r.store_id
WHERE NOT EXISTS (
		SELECT 1 FROM fact_sales fs
		WHERE fs.order_id = r.order_id
);


-- Querying Star Schema, For example, sales by city:
SELECT dc.customer_city, SUM(fs.total_amount) as Total_sales
FROM fact_sales fs
JOIN dim_customer dc 
ON fs.customer_key = dc.customer_key
GROUP BY dc.customer_city;