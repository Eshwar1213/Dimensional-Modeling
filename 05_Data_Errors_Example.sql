use dm;

-- edit for practice
UPDATE raw_sales
SET product_name = 'Laptop_pro'
WHERE order_id = 1004;

-- 6. (Challenge) Write a query on raw_sales that finds any product_id having more than one product name.
SELECT product_id,
       COUNT(DISTINCT product_name) AS name_count,
       GROUP_CONCAT(DISTINCT product_name) AS names
FROM raw_sales
GROUP BY product_id
HAVING COUNT(DISTINCT product_name) > 1;

-- output:
-- product_id      name_count      names
-- 101             2               Laptop, Laptop_pro


-- 07. Find any customer_id that has more than one city. It's the same pattern with different columns.
SELECT customer_id,
       MAX(customer_name) AS customer_name,
       COUNT(DISTINCT customer_city) AS city_count,
       GROUP_CONCAT(DISTINCT customer_city) AS cities
FROM raw_sales
GROUP BY customer_id
HAVING COUNT(DISTINCT customer_city) > 1;

-- output:
-- customer_id      customer_name       city_count      cities
-- 1                Arun                2               Coimbatore, Salem


-- 08. Find any store that sold more than 1 different product. Show the store_id, the number of products and their names.
SELECT store_id, 
	   MAX(store_name) as store_name, 
	   COUNT(DISTINCT product_id) as product_count, 
	   GROUP_CONCAT(DISTINCT product_name) as names 
FROM raw_sales
GROUP BY store_id
HAVING product_count > 1;


-- output:
-- store_id	store_name	product_count	names
-- 11	        Central	    3	            Laptop, Laptop_pro, Notebook, Pen
-- 12	        Marina	    2	            Mouse, Notebook



-- before:
SELECT * FROM dim_customer;

-- output:
-- customer_key customer_id customer_name customer_city
-- 1	1	Arun	**Salem**
-- 2	2	Priya	Chennai
-- 3	3	Karthik	Erode
-- 11	4	Divya	Salem
-- 12	5	Meena	Madurai



-- after:    -- Solve by SCD Type 1  --customer_city is latest one 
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


-- (The jump in customer_key from 3 to 11 is normal. AUTO_INCREMENT can leave gaps, and surrogate keys only need to be unique.)



SELECT * FROM dim_product;

-- output:
-- product_key  product_id  product_name    category
-- 1	        101	        **Laptop**	    Electronics
-- 2	        102	        Mouse	        Electronics
-- 3	        103	        Notebook	    Stationery
-- 4	        104	        Pen	            Stationery
                      
UPDATE dim_product dp
JOIN raw_sales r ON r.product_id = dp.product_id
SET dp.product_name = r.product_name
WHERE r.order_date = (
    SELECT MAX(r2.order_date)
    FROM raw_sales r2
    WHERE r2.product_id = r.product_id
);

SELECT * FROM dim_product;

-- output:
-- product_key  product_id  product_name    category
-- 1	        101	        **Laptop_pro**	Electronics
-- 2	        102	        Mouse	        Electronics
-- 3	        103	        Notebook	    Stationery
-- 4	        104	        Pen	            Stationery


UPDATE raw_sales
SET category = 'Office'
WHERE order_id = 1006;

SELECT * FROM dim_product;

-- output:
-- product_key  product_id  product_name    category
-- 1	        101	        Laptop_pro	    Electronics
-- 2	        102	        Mouse	        Electronics
-- 3	        103	        Notebook	    Stationery
-- 4	        104	        Pen	            **Stationery**

UPDATE dim_product dp
JOIN raw_sales r 
ON dp.product_id = r.product_id
SET dp.category = r.category
WHERE r.order_date = ( 
                        SELECT MAX(order_date) 
                        FROM raw_sales r2 
                        WHERE r2.product_id = r.product_id);

SELECT * FROM dim_product;

-- output:
-- product_key  product_id  product_name    category
-- 1	        101	        Laptop_pro	    Electronics
-- 2	        102	        Mouse	        Electronics
-- 3	        103	        Notebook	    Stationery
-- 4	        104	        Pen	            **Office**

-- Pen is now Office and its product_key is unchanged. You've got SCD Type 1.
-- Tip: one query can update both columns with SET dp.product_name = r.product_name, dp.category = r.category.

