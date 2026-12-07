# Dimensional Modeling with SQL (MySQL)

My hands-on practice of dimensional modeling, using a small retail sales dataset to turn a flat table (`raw_sales`) into a star schema.

## Star schema

```
     dim_customer        dim_product
              \            /
               \          /
                fact_sales
               /          \
              /            \
        dim_store          dim_date
```

**Grain:** one row in `fact_sales` is one order of one product.

| Table | Type | Main columns |
|---|---|---|
| `fact_sales` | Fact | dimension keys, quantity, unit_price, total_amount |
| `dim_customer` | Dimension | customer_key, customer_id, name, city |
| `dim_product` | Dimension | product_key, product_id, name, category |
| `dim_store` | Dimension | store_key, store_id, name |
| `dim_date` | Dimension | date_key, date, year, quarter, month, day |

## Concepts practised

- Fact and dimension tables
- Natural keys and surrogate keys
- Re-runnable loads of new records using `NOT EXISTS`
- Load order: raw data, then dimensions, then fact
- SCD Type 1: overwrite the old value
- SCD Type 2: keep history with `start_date`, `end_date` and `is_current`
- Data checks with `GROUP BY` and `HAVING`
- Star joins and aggregations

## Example query

Total sales by store and category:

```sql
SELECT ds.store_name, dp.category, SUM(fs.total_amount) AS total_sales
FROM fact_sales fs
JOIN dim_store ds ON fs.store_key = ds.store_key
JOIN dim_product dp ON fs.product_key = dp.product_key
GROUP BY ds.store_name, dp.category;
```

## How to run

1. Create a MySQL database.
2. Create `raw_sales` and insert the sample data.
3. Create and load the dimension tables.
4. Create and load `fact_sales`.
5. Run the SCD and analysis queries.
