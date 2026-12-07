-- raw_sales Table
(1001,'2026-01-05',1,'Arun','Salem',101,'Laptop','Electronics',11,'Central',1,55000)
(1003,'2026-01-10',1,'Arun','Coimbatore',103,'Notebook','Stationery',11,'Central',5,60),

-- in both records person is same but city is different



-- before:
SELECT * FROM dim_customer;

-- output:
-- customer_key customer_id customer_name customer_city
-- 1	1	Arun	**Salem**
-- 2	2	Priya	Chennai
-- 3	3	Karthik	Erode
-- 11	4	Divya	Salem
-- 12	5	Meena	Madurai



-- after:    -- Solve by SCD Type 1  -- customer_city is latest one -- no history remains
UPDATE dim_customer dc
JOIN raw_sales r ON r.customer_id = dc.customer_id
SET dc.customer_city = r.customer_city
WHERE r.order_date = (
    SELECT MAX(r2.order_date)
    FROM raw_sales r2
    WHERE r2.customer_id = r.customer_id
);

select * from dim_customer;

-- output:
-- customer_key customer_id customer_name customer_city
-- 1	1	Arun	**Coimbatore**
-- 2	2	Priya	Chennai
-- 3	3	Karthik	Erode
-- 11	4	Divya	Salem
-- 12	5	Meena	Madurai


-- after:    -- Solve by SCD Type 2  -- customer_city is latest one -- history also remains

-- allow the same customer_id on several rows
ALTER TABLE dim_customer DROP INDEX customer_id;

ALTER TABLE dim_customer
    ADD COLUMN start_date DATE DEFAULT '1900-01-01',
    ADD COLUMN end_date   DATE,
    ADD COLUMN is_current TINYINT DEFAULT 1;

-- close the old row
UPDATE dim_customer dc
JOIN raw_sales r ON r.customer_id = dc.customer_id
SET dc.end_date = DATE_SUB(r.order_date, INTERVAL 1 DAY),
    dc.is_current = 0
WHERE dc.is_current = 1
  AND dc.customer_city <> r.customer_city
  AND r.order_date = (SELECT MAX(r2.order_date) FROM raw_sales r2
                      WHERE r2.customer_id = r.customer_id);

-- output:
-- customer_key    customer_id     customer_name   customer_city    start_date      end_date    is_current
-- 1	            1	            Arun	        **Salem**       **1900-01-01	2026-01-09**	0
-- 2	            2	            Priya	        Chennai	        1900-01-01	    NULL    	    1
-- 3	            3	            Karthik	        Erode	        1900-01-01	    NULL	        1
-- 11	            4	            Divya	        Salem	        1900-01-01	    NULL	        1
-- 12	            5	            Meena	        Madurai	        1900-01-01	    NULL	        1


-- add the new row
INSERT INTO dim_customer
    (customer_id, customer_name, customer_city, start_date)
SELECT DISTINCT r.customer_id, r.customer_name, r.customer_city,
       CASE WHEN EXISTS (SELECT 1 FROM dim_customer o
                         WHERE o.customer_id = r.customer_id)
            THEN r.order_date ELSE '1900-01-01' END
FROM raw_sales r
WHERE r.order_date = (SELECT MAX(r2.order_date) FROM raw_sales r2
                      WHERE r2.customer_id = r.customer_id)
  AND NOT EXISTS (SELECT 1 FROM dim_customer d
                  WHERE d.customer_id = r.customer_id
                    AND d.is_current = 1);

-- output: (history remains)
-- customer_key    customer_id     customer_name   customer_city    start_date      end_date    is_current
-- 1	            1	            Arun	        **Salem**       **1900-01-01	2026-01-09**	0          old_data
-- 2	            2	            Priya	        Chennai	        1900-01-01	    NULL    	    1
-- 3	            3	            Karthik	        Erode	        1900-01-01	    NULL	        1
-- 11	            4	            Divya	        Salem	        1900-01-01	    NULL	        1
-- 12	            5	            Meena	        Madurai	        1900-01-01	    NULL	        1
-- 13	            1	            Arun	        **Coimbatore**	**2026-01-10	NULL **         1          new_data
