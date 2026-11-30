USE olist_dwh;
-- Each of the ten result sets must contain zero rows.
-- 1: Bronze source count reconciliation.
SELECT * FROM (
SELECT 'customers' AS table_name,99441 AS expected_rows,COUNT(*) AS actual_rows FROM bronze.olist_customers
UNION ALL SELECT 'orders',99441,COUNT(*) FROM bronze.olist_orders
UNION ALL SELECT 'order_items',112650,COUNT(*) FROM bronze.olist_order_items
UNION ALL SELECT 'order_payments',103886,COUNT(*) FROM bronze.olist_order_payments
UNION ALL SELECT 'order_reviews',99224,COUNT(*) FROM bronze.olist_order_reviews
UNION ALL SELECT 'products',32951,COUNT(*) FROM bronze.olist_products
UNION ALL SELECT 'sellers',3095,COUNT(*) FROM bronze.olist_sellers
UNION ALL SELECT 'geolocation',1000163,COUNT(*) FROM bronze.olist_geolocation
UNION ALL SELECT 'category_translation',71,COUNT(*) FROM bronze.product_category_name_translation
) c WHERE expected_rows<>actual_rows;
-- 2: Review deduplication.
SELECT review_id,COUNT(*) AS duplicate_count FROM silver.order_reviews GROUP BY review_id HAVING COUNT(*)>1;
-- 3: Geography aggregation.
SELECT zip_code_prefix,COUNT(*) AS duplicate_count FROM silver.geolocation GROUP BY zip_code_prefix HAVING COUNT(*)>1;
-- 4: Dimension business keys; Unknown date is intentionally NULL.
SELECT 'customer' AS dimension_name,customer_key AS bad_key FROM gold.dim_customer WHERE NULLIF(TRIM(customer_unique_id),'') IS NULL
UNION ALL SELECT 'product',product_key FROM gold.dim_product WHERE NULLIF(TRIM(product_id),'') IS NULL
UNION ALL SELECT 'seller',seller_key FROM gold.dim_seller WHERE NULLIF(TRIM(seller_id),'') IS NULL
UNION ALL SELECT 'geography',geography_key FROM gold.dim_geography WHERE NULLIF(TRIM(zip_code_prefix),'') IS NULL
UNION ALL SELECT 'order_status',order_status_key FROM gold.dim_order_status WHERE NULLIF(TRIM(order_status),'') IS NULL
UNION ALL SELECT 'payment_type',payment_type_key FROM gold.dim_payment_type WHERE NULLIF(TRIM(payment_type),'') IS NULL
UNION ALL SELECT 'date',date_key FROM gold.dim_date WHERE date_key<>-1 AND full_date IS NULL;
-- 5: Surrogate uniqueness.
;WITH dk AS (
SELECT 'customer' AS dimension_name,customer_key AS surrogate_key FROM gold.dim_customer
UNION ALL SELECT 'product',product_key FROM gold.dim_product
UNION ALL SELECT 'seller',seller_key FROM gold.dim_seller
UNION ALL SELECT 'geography',geography_key FROM gold.dim_geography
UNION ALL SELECT 'order_status',order_status_key FROM gold.dim_order_status
UNION ALL SELECT 'payment_type',payment_type_key FROM gold.dim_payment_type
UNION ALL SELECT 'date',date_key FROM gold.dim_date
)
SELECT dimension_name,surrogate_key,COUNT(*) AS duplicate_count FROM dk GROUP BY dimension_name,surrogate_key HAVING COUNT(*)>1;
-- 6: Orphan fact foreign keys.
SELECT 'sales' AS fact_table,s.order_id FROM gold.fact_sales s
LEFT JOIN gold.dim_date d ON d.date_key=s.date_key
LEFT JOIN gold.dim_customer c ON c.customer_key=s.customer_key
LEFT JOIN gold.dim_product p ON p.product_key=s.product_key
LEFT JOIN gold.dim_seller v ON v.seller_key=s.seller_key
LEFT JOIN gold.dim_order_status t ON t.order_status_key=s.order_status_key
WHERE d.date_key IS NULL OR c.customer_key IS NULL OR p.product_key IS NULL OR v.seller_key IS NULL OR t.order_status_key IS NULL
UNION ALL SELECT 'payments',p.order_id FROM gold.fact_payments p
LEFT JOIN gold.dim_date d ON d.date_key=p.date_key
LEFT JOIN gold.dim_customer c ON c.customer_key=p.customer_key
LEFT JOIN gold.dim_payment_type t ON t.payment_type_key=p.payment_type_key
WHERE d.date_key IS NULL OR c.customer_key IS NULL OR t.payment_type_key IS NULL
UNION ALL SELECT 'reviews',r.order_id FROM gold.fact_reviews r
LEFT JOIN gold.dim_date d ON d.date_key=r.date_key
LEFT JOIN gold.dim_customer c ON c.customer_key=r.customer_key
WHERE d.date_key IS NULL OR c.customer_key IS NULL;
-- 7: Sales total.
SELECT 'sales_total_mismatch' AS failed_check WHERE EXISTS (
SELECT SUM(price) FROM silver.order_items EXCEPT SELECT SUM(price) FROM gold.fact_sales);
-- 8: Payment total.
SELECT 'payment_total_mismatch' AS failed_check WHERE EXISTS (
SELECT SUM(payment_value) FROM silver.order_payments EXCEPT SELECT SUM(payment_value) FROM gold.fact_payments);
-- 9: Exactly one current customer version.
SELECT customer_unique_id,SUM(CASE WHEN is_current=1 THEN 1 ELSE 0 END) AS current_versions
FROM gold.dim_customer GROUP BY customer_unique_id HAVING SUM(CASE WHEN is_current=1 THEN 1 ELSE 0 END)<>1;
-- 10: Negative item charges.
SELECT order_id,order_item_id,price,freight_value FROM silver.order_items WHERE price<0 OR freight_value<0;
