USE dm;

-- create dim_date
CREATE TABLE dim_date (
	date_key INT PRIMARY KEY,
    full_date DATE,
    year_number INT,
    quarter_number INT,
    month_number INT,
    month_name VARCHAR(50),
    day_name VARCHAR(50)
);

INSERT INTO dim_date (date_key, full_date, year_number, quarter_number, month_number, month_name, day_name) 
SELECT CAST(DATE_FORMAT(order_date, '%Y%m%d') AS UNSIGNED), order_date, YEAR(order_date), QUARTER(order_date), MONTH(order_date), MONTHNAME(order_date), DAYNAME(order_Date) 
FROM raw_sales;

SELECT * FROM dim_date;

-- incremental_load
INSERT INTO dim_date (date_key, full_date, year_number, quarter_number, month_number, month_name, day_name)
SELECT DISTINCT
       CAST(DATE_FORMAT(r.order_date, '%Y%m%d') AS UNSIGNED),
       r.order_date, YEAR(r.order_date), QUARTER(r.order_date),
       MONTH(r.order_date), MONTHNAME(r.order_date), DAYNAME(r.order_date)
FROM raw_sales r
WHERE NOT EXISTS (
    SELECT 1 FROM dim_date d
    WHERE d.full_date = r.order_date
);


-- add this dimension column in fact table 
ALTER TABLE fact_sales ADD COLUMN date_key INT;

UPDATE fact_sales fs
JOIN dim_date dd ON fs.order_date = dd.full_date
SET fs.date_key = dd.date_key;

SELECT * FROM fact_sales;

-- edit update query of fact_sales
INSERT INTO fact_sales (order_id, order_date, customer_key, product_key, store_key, quantity, unit_price, total_amount, date_key)
SELECT r.order_id, r.order_date, dc.customer_key, dp.product_key, ds.store_key, r.quantity, r.unit_price, (r.quantity * r.unit_price), dd.date_key
FROM raw_sales r
JOIN dim_customer dc ON dc.customer_id = r.customer_id
JOIN dim_product dp ON dp.product_id = r.product_id
JOIN dim_store ds ON ds.store_id = r.store_id
JOIN dim_date dd ON dd.full_date = r.order_date
WHERE NOT EXISTS (
		SELECT 1 FROM fact_sales fs
		WHERE fs.order_id = r.order_id
);