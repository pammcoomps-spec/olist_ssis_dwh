USE olist_dwh;
-- Q1: Item revenue excludes freight; order count covers orders with items.
SELECT d.[year],d.[month],SUM(s.price) AS item_revenue,COUNT(DISTINCT s.order_id) AS order_count
FROM gold.fact_sales s JOIN gold.dim_date d ON d.date_key=s.date_key
WHERE d.[year] IN (2017,2018) GROUP BY d.[year],d.[month] ORDER BY d.[year],d.[month];

-- Q2: Top English categories by item revenue.
SELECT TOP(10) p.category_en,SUM(s.price) AS item_revenue
FROM gold.fact_sales s JOIN gold.dim_product p ON p.product_key=s.product_key
GROUP BY p.category_en ORDER BY item_revenue DESC,p.category_en;

-- Q3: Seller revenue and review scores calculated separately to avoid fan-out.
;WITH revenue AS (
SELECT seller_key,SUM(price) AS item_revenue FROM gold.fact_sales GROUP BY seller_key
), seller_orders AS (
SELECT DISTINCT seller_key,order_id FROM gold.fact_sales
), scores AS (
SELECT so.seller_key,AVG(CAST(r.review_score AS DECIMAL(10,2))) AS average_review_score
FROM seller_orders so JOIN gold.fact_reviews r ON r.order_id=so.order_id GROUP BY so.seller_key
)
SELECT TOP(10) d.seller_id,v.item_revenue,r.average_review_score FROM revenue v
JOIN gold.dim_seller d ON d.seller_key=v.seller_key
LEFT JOIN scores r ON r.seller_key=v.seller_key ORDER BY v.item_revenue DESC,d.seller_id;

-- Q4: Late percentage among delivered orders with known estimates.
;WITH od AS (
SELECT s.order_id,c.state,MAX(CAST(s.is_late AS INT)) AS is_late
FROM gold.fact_sales s JOIN gold.dim_customer c ON c.customer_key=s.customer_key
WHERE s.is_late IS NOT NULL GROUP BY s.order_id,c.state
)
SELECT state,COUNT(*) AS assessed_orders,
CAST(100.0*SUM(is_late)/NULLIF(COUNT(*),0) AS DECIMAL(6,2)) AS late_percentage
FROM od GROUP BY state ORDER BY late_percentage DESC;

-- Q5: Top routes by distinct delivered order count.
;WITH routes AS (
SELECT DISTINCT s.order_id,v.state AS seller_state,c.state AS customer_state,s.days_to_deliver
FROM gold.fact_sales s JOIN gold.dim_seller v ON v.seller_key=s.seller_key
JOIN gold.dim_customer c ON c.customer_key=s.customer_key WHERE s.days_to_deliver IS NOT NULL
)
SELECT TOP(10) seller_state,customer_state,COUNT(*) AS delivered_orders,
AVG(CAST(days_to_deliver AS DECIMAL(10,2))) AS average_delivery_days
FROM routes GROUP BY seller_state,customer_state ORDER BY delivered_orders DESC,seller_state,customer_state;

-- Q6: Payment mix, independent of item-grain sales.
SELECT t.payment_type,SUM(p.payment_value) AS payment_revenue,
CAST(100.0*SUM(p.payment_value)/NULLIF(SUM(SUM(p.payment_value)) OVER(),0) AS DECIMAL(6,2)) AS revenue_percentage,
AVG(CAST(p.payment_installments AS DECIMAL(10,2))) AS average_installments
FROM gold.fact_payments p JOIN gold.dim_payment_type t ON t.payment_type_key=p.payment_type_key
GROUP BY t.payment_type ORDER BY payment_revenue DESC;

-- Q7: Customers represented by orders in any of the three facts.
;WITH co AS (
SELECT customer_key,order_id FROM gold.fact_sales UNION
SELECT customer_key,order_id FROM gold.fact_payments UNION
SELECT customer_key,order_id FROM gold.fact_reviews
), cc AS (
SELECT c.customer_unique_id,COUNT(DISTINCT co.order_id) AS order_count FROM co
JOIN gold.dim_customer c ON c.customer_key=co.customer_key
WHERE c.customer_key<>-1 GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS customers_with_orders,
SUM(CASE WHEN order_count>1 THEN 1 ELSE 0 END) AS repeat_customers,
CAST(100.0*SUM(CASE WHEN order_count>1 THEN 1 ELSE 0 END)/NULLIF(COUNT(*),0) AS DECIMAL(6,2)) AS repeat_customer_percentage FROM cc;

-- Q8: One delivery assessment per order before joining reviews.
;WITH od AS (
SELECT order_id,MAX(CAST(is_late AS INT)) AS is_late FROM gold.fact_sales
WHERE is_late IS NOT NULL GROUP BY order_id
)
SELECT CASE WHEN od.is_late=1 THEN 'Late' ELSE 'On time' END AS delivery_group,
COUNT(*) AS review_count,AVG(CAST(r.review_score AS DECIMAL(10,2))) AS average_review_score
FROM od JOIN gold.fact_reviews r ON r.order_id=od.order_id GROUP BY od.is_late ORDER BY od.is_late;
