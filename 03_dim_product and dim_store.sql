use dm;


-- Create dim_product.
CREATE TABLE dim_product (
	product_KEY INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL UNIQUE,
    product_name VARCHAR(50),
    category VARCHAR(50)
);

-- Load it from raw_sales.
INSERT INTO dim_product (product_id, product_name, category)
SELECT DISTINCT r.product_id, r.product_name, r.category FROM raw_sales r
WHERE NOT EXISTS (
	SELECT 1 FROM dim_product dp
    WHERE dp.product_id = r.product_id
);
    
SELECT * FROM dim_product;



-- Create dim_store
CREATE TABLE dim_store (
	store_key INT AUTO_INCREMENT PRIMARY KEY,
    store_id INT NOT NULL UNIQUE,
    store_name VARCHAR(50)
);

-- Load it from raw_sales.
INSERT INTO dim_store (store_id, store_name)
SELECT DISTINCT r.store_id, r.store_name FROM raw_sales r
WHERE NOT EXISTS (
	SELECT 1 FROM dim_store ds
    WHERE ds.store_id = r.store_id
);

SELECT * FROM dim_store;
