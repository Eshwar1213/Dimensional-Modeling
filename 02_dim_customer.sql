USE dm;

-- create dim_customer

-- create
CREATE TABLE dim_customer (
	customer_key INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL UNIQUE,
    customer_name VARCHAR(50),
    customer_city VARCHAR(50)
);

-- load (DISTINCT removes repeated rows. We skip customer_key because the database fills it in.)
INSERT INTO dim_customer (customer_id, customer_name, customer_city)
SELECT DISTINCT customer_id, customer_name, customer_city 
FROM raw_sales;

SELECT * FROM dim_customer;


-- re run
INSERT INTO dim_customer (customer_id, customer_name, customer_city)
SELECT DISTINCT customer_id, customer_name, customer_city 
FROM raw_sales;  -- (No new record -- Error -- Duplicate entry)

-- Right way to dim_customer load new records
-- incremental load 
INSERT INTO dim_customer (customer_id, customer_name, customer_city)
SELECT DISTINCT r.customer_id, r.customer_name, r.customer_city
FROM raw_sales r
WHERE NOT EXISTS (
    SELECT 1 FROM dim_customer dc
    WHERE dc.customer_id = r.customer_id
);  -- (No new record -- Run Successfully -- Return 0 rows)


SELECT customer_city, COUNT(*) AS total_customers
FROM dim_customer
GROUP BY customer_city;