# Gold data dictionary

Based on the actual schema supplied by the author. Keys are NOT NULL. Other nullability is shown below. No generated fact identity or total_item_value column exists in the supplied Gold schema; sales total can be derived as price + freight_value.

## gold.dim_customer

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| customer_key | int | PK; generated surrogate | Generated |
| customer_unique_id | varchar(32) | Person business key | silver.customers.customer_unique_id |
| geography_key | int | FK dim_geography | Postal-prefix Lookup/join |
| city | nvarchar(100) | Observed city; SCD2 attribute | silver.customers.city |
| state | char(2) | Observed state; SCD2 attribute | silver.customers.state |
| valid_from | datetime2 | Inclusive version start | silver.orders.order_purchase_ts |
| valid_to | datetime2 nullable | Exclusive next version start; NULL for last | Next changed-location purchase timestamp |
| is_current | bit | One current row per person | valid_to IS NULL |

## gold.dim_date

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| date_key | int | PK YYYYMMDD; Unknown -1 | Generated |
| full_date | date nullable | Calendar date; NULL for Unknown | Generated 2016-01-01 to 2019-12-31 |
| year | smallint nullable | Calendar year | YEAR(full_date) |
| quarter | tinyint nullable | Calendar quarter | DATEPART |
| month | tinyint nullable | Month number | MONTH |
| month_name | nvarchar(12) | English month name | CHOOSE |
| day_of_week | tinyint nullable | Monday 1 through Sunday 7 | DATEDIFF from Monday |
| day_name | nvarchar(12) | English weekday | CHOOSE |
| is_weekend | bit nullable | Saturday/Sunday flag | weekday number |

## gold.dim_geography

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| geography_key | int | PK surrogate | Generated |
| zip_code_prefix | char(5) | Postal-prefix business key | Union of Silver location prefixes |
| city | nvarchar(100) nullable | Representative city | Geolocation preferred, customer then seller fallback |
| state | char(2) nullable | Representative state | Same priority |
| latitude | decimal(10,7) nullable | Mean latitude | silver.geolocation.latitude |
| longitude | decimal(10,7) nullable | Mean longitude | silver.geolocation.longitude |

## gold.dim_order_status

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| order_status_key | int | PK surrogate | Generated |
| order_status | varchar(32) | Status business key | silver.orders.order_status |
| is_completed | bit | Delivered flag | order_status = delivered |

## gold.dim_payment_type

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| payment_type_key | int | PK surrogate | Generated |
| payment_type | varchar(32) | Method business key | silver.order_payments.payment_type |

## gold.dim_product

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| product_key | int | PK surrogate | Generated |
| product_id | varchar(32) | Product business key | silver.products.product_id |
| category_pt | nvarchar(100) | Portuguese category | silver.products.category_pt |
| category_en | nvarchar(100) | English category | silver.products.category_en |
| weight_g | int nullable | Weight in grams | silver.products.weight_g |
| photos_qty | int nullable | Photo count | silver.products.photos_qty |

## gold.dim_seller

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| seller_key | int | PK surrogate | Generated |
| seller_id | varchar(32) | Seller business key | silver.sellers.seller_id |
| geography_key | int | FK dim_geography | Seller postal prefix |
| city | nvarchar(100) nullable | Seller city | silver.sellers.city |
| state | char(2) nullable | Seller state | silver.sellers.state |

## gold.fact_sales

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| order_id | varchar(32) | Order degenerate dimension; part of grain | silver.order_items.order_id |
| order_item_id | int | Item sequence; part of grain | silver.order_items.order_item_id |
| price | decimal(10,2) | Item revenue excluding freight | silver.order_items.price |
| freight_value | decimal(10,2) | Freight charge | silver.order_items.freight_value |
| days_to_deliver | int nullable | Purchase-to-delivery calendar boundaries | DATEDIFF purchase/delivered |
| delivery_delay_days | int nullable | Estimated-to-actual calendar boundaries | DATEDIFF estimate/delivered |
| is_late | bit nullable | Actual delivery date after estimated date | SQL source CASE |
| date_key | int | FK dim_date; purchase date | SSIS Lookup |
| customer_key | int | FK dim_customer; purchase-time version | SSIS order/version Lookup |
| product_key | int | FK dim_product | SSIS product Lookup |
| seller_key | int | FK dim_seller | SSIS seller Lookup |
| order_status_key | int | FK dim_order_status | SSIS status Lookup |

## gold.fact_payments

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| order_id | varchar(32) | Order; part of payment-line grain | silver.order_payments.order_id |
| payment_sequential | int | Payment sequence; part of grain | silver.order_payments.payment_sequential |
| payment_installments | int | Installment count | silver.order_payments.payment_installments |
| payment_value | decimal(10,2) | Payment amount | silver.order_payments.payment_value |
| date_key | int | FK dim_date; purchase date proxy | SSIS date Lookup |
| customer_key | int | FK dim_customer; purchase-time version | SSIS customer Lookup |
| payment_type_key | int | FK dim_payment_type | SSIS method Lookup |

## gold.fact_reviews

| Column | SQL type | Meaning | Source |
|---|---|---|---|
| review_id | varchar(32) | Retained review business key/grain | silver.order_reviews.review_id |
| order_id | varchar(32) | Order degenerate dimension | silver.order_reviews.order_id |
| review_score | tinyint | Score 1–5 | silver.order_reviews.review_score |
| date_key | int | FK dim_date; review creation date | SSIS date Lookup |
| customer_key | int | FK dim_customer; purchase-time version | SSIS customer Lookup |