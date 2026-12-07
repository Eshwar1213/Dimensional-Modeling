USE dm;

-- create dim_date
CREATE TABLE dim_date (
	date_key INT PRIMARY KEY,
    full_date DATE,
    year_number INT,
    quarter_number INT,
    month_number INT,
    month_name VARCHAR(50),
    date_name VARCHAR(50)
);

INSERT INTO dim_date (date_key, full_date, year_number, quarter_number, month_number, month_name, date_name) 
SELECT CAST(DATE_FORMAT(order_date, '%Y%m%d') AS UNSIGNED), order_date, YEAR(order_date), QUARTER(order_date), MONTH(order_date), MONTHNAME(order_date), DAYNAME(order_Date) 
FROM raw_sales;

SELECT * FROM dim_date;

-- incremental_load
INSERT INTO dim_date (date_key, full_date, year_number, quarter_number, month_number, month_name, date_name)
SELECT DISTINCT
       CAST(DATE_FORMAT(r.order_date, '%Y%m%d') AS UNSIGNED),
       r.order_date, YEAR(r.order_date), QUARTER(r.order_date),
       MONTH(r.order_date), MONTHNAME(r.order_date), DAYNAME(r.order_date)
FROM raw_sales r
WHERE NOT EXISTS (
    SELECT 1 FROM dim_date d
    WHERE d.full_date = r.order_date
);