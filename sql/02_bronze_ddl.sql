-- Reconstructed from the supplied schema and project requirements.
-- Not executed against a clean SQL Server in this session. Existing tables are preserved.
USE olist_dwh;
GO
IF OBJECT_ID(N'bronze.olist_customers', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.olist_customers (
        customer_id NVARCHAR(64) NULL,
        customer_unique_id NVARCHAR(64) NULL,
        customer_zip_code_prefix NVARCHAR(64) NULL,
        customer_city NVARCHAR(100) NULL,
        customer_state NVARCHAR(64) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'bronze.olist_orders', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.olist_orders (
        order_id NVARCHAR(64) NULL,
        customer_id NVARCHAR(64) NULL,
        order_status NVARCHAR(64) NULL,
        order_purchase_timestamp NVARCHAR(64) NULL,
        order_approved_at NVARCHAR(64) NULL,
        order_delivered_carrier_date NVARCHAR(64) NULL,
        order_delivered_customer_date NVARCHAR(64) NULL,
        order_estimated_delivery_date NVARCHAR(64) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'bronze.olist_order_items', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.olist_order_items (
        order_id NVARCHAR(64) NULL,
        order_item_id NVARCHAR(64) NULL,
        product_id NVARCHAR(64) NULL,
        seller_id NVARCHAR(64) NULL,
        shipping_limit_date NVARCHAR(64) NULL,
        price NVARCHAR(64) NULL,
        freight_value NVARCHAR(64) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'bronze.olist_order_payments', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.olist_order_payments (
        order_id NVARCHAR(64) NULL,
        payment_sequential NVARCHAR(64) NULL,
        payment_type NVARCHAR(64) NULL,
        payment_installments NVARCHAR(64) NULL,
        payment_value NVARCHAR(64) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'bronze.olist_order_reviews', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.olist_order_reviews (
        review_id NVARCHAR(64) NULL,
        order_id NVARCHAR(64) NULL,
        review_score NVARCHAR(64) NULL,
        review_comment_title NVARCHAR(MAX) NULL,
        review_comment_message NVARCHAR(MAX) NULL,
        review_creation_date NVARCHAR(64) NULL,
        review_answer_timestamp NVARCHAR(64) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'bronze.olist_products', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.olist_products (
        product_id NVARCHAR(64) NULL,
        product_category_name NVARCHAR(100) NULL,
        product_name_lenght NVARCHAR(64) NULL,
        product_description_lenght NVARCHAR(64) NULL,
        product_photos_qty NVARCHAR(64) NULL,
        product_weight_g NVARCHAR(64) NULL,
        product_length_cm NVARCHAR(64) NULL,
        product_height_cm NVARCHAR(64) NULL,
        product_width_cm NVARCHAR(64) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'bronze.olist_sellers', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.olist_sellers (
        seller_id NVARCHAR(64) NULL,
        seller_zip_code_prefix NVARCHAR(64) NULL,
        seller_city NVARCHAR(100) NULL,
        seller_state NVARCHAR(64) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'bronze.olist_geolocation', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.olist_geolocation (
        geolocation_zip_code_prefix NVARCHAR(64) NULL,
        geolocation_lat NVARCHAR(64) NULL,
        geolocation_lng NVARCHAR(64) NULL,
        geolocation_city NVARCHAR(100) NULL,
        geolocation_state NVARCHAR(64) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO

IF OBJECT_ID(N'bronze.product_category_name_translation', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.product_category_name_translation (
        product_category_name NVARCHAR(100) NULL,
        product_category_name_english NVARCHAR(100) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        dwh_source_file NVARCHAR(260) NOT NULL,
        dwh_batch_id INT NOT NULL
    );
END;
GO
