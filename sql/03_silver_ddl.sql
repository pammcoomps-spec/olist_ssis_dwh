-- Reconstructed from the supplied schema and project requirements.
-- Not executed against a clean SQL Server in this session. Existing tables are preserved.
USE olist_dwh;
GO
IF OBJECT_ID(N'silver.category_translation', N'U') IS NULL
BEGIN
    CREATE TABLE silver.category_translation (
        category_pt NVARCHAR(100) NOT NULL,
        category_en NVARCHAR(100) NOT NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_category_translation PRIMARY KEY (category_pt)
    );
END;
GO

IF OBJECT_ID(N'silver.customers', N'U') IS NULL
BEGIN
    CREATE TABLE silver.customers (
        customer_id VARCHAR(32) NOT NULL,
        customer_unique_id VARCHAR(32) NOT NULL,
        zip_code_prefix CHAR(5) NULL,
        city NVARCHAR(100) NULL,
        state CHAR(2) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_customers PRIMARY KEY (customer_id)
    );
END;
GO

IF OBJECT_ID(N'silver.geolocation', N'U') IS NULL
BEGIN
    CREATE TABLE silver.geolocation (
        zip_code_prefix CHAR(5) NOT NULL,
        latitude DECIMAL(10,7) NULL,
        longitude DECIMAL(10,7) NULL,
        city NVARCHAR(100) NULL,
        state CHAR(2) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_geolocation PRIMARY KEY (zip_code_prefix)
    );
END;
GO

IF OBJECT_ID(N'silver.order_items', N'U') IS NULL
BEGIN
    CREATE TABLE silver.order_items (
        order_id VARCHAR(32) NOT NULL,
        order_item_id INT NOT NULL,
        product_id VARCHAR(32) NOT NULL,
        seller_id VARCHAR(32) NOT NULL,
        shipping_limit_ts DATETIME2 NULL,
        price DECIMAL(10,2) NOT NULL,
        freight_value DECIMAL(10,2) NOT NULL,
        total_item_value DECIMAL(11,2) NOT NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_order_items PRIMARY KEY (order_id,order_item_id)
    );
END;
GO

IF OBJECT_ID(N'silver.order_payments', N'U') IS NULL
BEGIN
    CREATE TABLE silver.order_payments (
        order_id VARCHAR(32) NOT NULL,
        payment_sequential INT NOT NULL,
        payment_type VARCHAR(32) NOT NULL,
        payment_installments INT NOT NULL,
        payment_value DECIMAL(10,2) NOT NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_order_payments PRIMARY KEY (order_id,payment_sequential)
    );
END;
GO

IF OBJECT_ID(N'silver.order_reviews', N'U') IS NULL
BEGIN
    CREATE TABLE silver.order_reviews (
        review_id VARCHAR(32) NOT NULL,
        order_id VARCHAR(32) NOT NULL,
        review_score TINYINT NOT NULL,
        review_comment_title NVARCHAR(MAX) NULL,
        review_comment_message NVARCHAR(MAX) NULL,
        review_creation_ts DATETIME2 NULL,
        review_answer_ts DATETIME2 NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_order_reviews PRIMARY KEY (review_id)
    );
END;
GO

IF OBJECT_ID(N'silver.orders', N'U') IS NULL
BEGIN
    CREATE TABLE silver.orders (
        order_id VARCHAR(32) NOT NULL,
        customer_id VARCHAR(32) NOT NULL,
        order_status VARCHAR(32) NOT NULL,
        order_purchase_ts DATETIME2 NOT NULL,
        order_approved_ts DATETIME2 NULL,
        order_delivered_carrier_ts DATETIME2 NULL,
        order_delivered_customer_ts DATETIME2 NULL,
        order_estimated_delivery_ts DATETIME2 NULL,
        is_delivered BIT NOT NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_orders PRIMARY KEY (order_id)
    );
END;
GO

IF OBJECT_ID(N'silver.products', N'U') IS NULL
BEGIN
    CREATE TABLE silver.products (
        product_id VARCHAR(32) NOT NULL,
        category_pt NVARCHAR(100) NOT NULL,
        category_en NVARCHAR(100) NOT NULL,
        product_name_length INT NULL,
        product_description_length INT NULL,
        photos_qty INT NULL,
        weight_g INT NULL,
        length_cm INT NULL,
        height_cm INT NULL,
        width_cm INT NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_products PRIMARY KEY (product_id)
    );
END;
GO

IF OBJECT_ID(N'silver.sellers', N'U') IS NULL
BEGIN
    CREATE TABLE silver.sellers (
        seller_id VARCHAR(32) NOT NULL,
        zip_code_prefix CHAR(5) NULL,
        city NVARCHAR(100) NULL,
        state CHAR(2) NULL,
        dwh_load_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_sellers PRIMARY KEY (seller_id)
    );
END;
GO
