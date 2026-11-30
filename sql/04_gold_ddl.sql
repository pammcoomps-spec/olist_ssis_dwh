-- Reconstructed from the supplied schema and project requirements.
-- Not executed against a clean SQL Server in this session. Existing tables are preserved.
USE olist_dwh;
GO
IF OBJECT_ID(N'gold.dim_date', N'U') IS NULL
BEGIN
    CREATE TABLE gold.dim_date (
        date_key INT NOT NULL,
        full_date DATE NULL,
        [year] SMALLINT NULL,
        [quarter] TINYINT NULL,
        [month] TINYINT NULL,
        month_name NVARCHAR(12) NOT NULL,
        day_of_week TINYINT NULL,
        day_name NVARCHAR(12) NOT NULL,
        is_weekend BIT NULL,
        CONSTRAINT pk_dim_date PRIMARY KEY (date_key)
    );
END;
GO

IF OBJECT_ID(N'gold.dim_geography', N'U') IS NULL
BEGIN
    CREATE TABLE gold.dim_geography (
        geography_key INT IDENTITY(1,1) NOT NULL,
        zip_code_prefix CHAR(5) NOT NULL,
        city NVARCHAR(100) NULL,
        state CHAR(2) NULL,
        latitude DECIMAL(10,7) NULL,
        longitude DECIMAL(10,7) NULL,
        CONSTRAINT pk_dim_geography PRIMARY KEY (geography_key),
        CONSTRAINT uq_dim_geography_business_key UNIQUE (zip_code_prefix)
    );
END;
GO

IF OBJECT_ID(N'gold.dim_customer', N'U') IS NULL
BEGIN
    CREATE TABLE gold.dim_customer (
        customer_key INT IDENTITY(1,1) NOT NULL,
        customer_unique_id VARCHAR(32) NOT NULL,
        geography_key INT NOT NULL,
        city NVARCHAR(100) NULL,
        state CHAR(2) NULL,
        valid_from DATETIME2 NOT NULL,
        valid_to DATETIME2 NULL,
        is_current BIT NOT NULL,
        CONSTRAINT pk_dim_customer PRIMARY KEY (customer_key),
        CONSTRAINT uq_dim_customer_business_key UNIQUE (customer_unique_id,valid_from),
        CONSTRAINT fk_dim_customer_dim_geography FOREIGN KEY (geography_key) REFERENCES gold.dim_geography (geography_key)
    );
END;
GO

IF OBJECT_ID(N'gold.dim_product', N'U') IS NULL
BEGIN
    CREATE TABLE gold.dim_product (
        product_key INT IDENTITY(1,1) NOT NULL,
        product_id VARCHAR(32) NOT NULL,
        category_pt NVARCHAR(100) NOT NULL,
        category_en NVARCHAR(100) NOT NULL,
        weight_g INT NULL,
        photos_qty INT NULL,
        CONSTRAINT pk_dim_product PRIMARY KEY (product_key),
        CONSTRAINT uq_dim_product_business_key UNIQUE (product_id)
    );
END;
GO

IF OBJECT_ID(N'gold.dim_seller', N'U') IS NULL
BEGIN
    CREATE TABLE gold.dim_seller (
        seller_key INT IDENTITY(1,1) NOT NULL,
        seller_id VARCHAR(32) NOT NULL,
        geography_key INT NOT NULL,
        city NVARCHAR(100) NULL,
        state CHAR(2) NULL,
        CONSTRAINT pk_dim_seller PRIMARY KEY (seller_key),
        CONSTRAINT uq_dim_seller_business_key UNIQUE (seller_id),
        CONSTRAINT fk_dim_seller_dim_geography FOREIGN KEY (geography_key) REFERENCES gold.dim_geography (geography_key)
    );
END;
GO

IF OBJECT_ID(N'gold.dim_order_status', N'U') IS NULL
BEGIN
    CREATE TABLE gold.dim_order_status (
        order_status_key INT IDENTITY(1,1) NOT NULL,
        order_status VARCHAR(32) NOT NULL,
        is_completed BIT NOT NULL,
        CONSTRAINT pk_dim_order_status PRIMARY KEY (order_status_key),
        CONSTRAINT uq_dim_order_status_business_key UNIQUE (order_status)
    );
END;
GO

IF OBJECT_ID(N'gold.dim_payment_type', N'U') IS NULL
BEGIN
    CREATE TABLE gold.dim_payment_type (
        payment_type_key INT IDENTITY(1,1) NOT NULL,
        payment_type VARCHAR(32) NOT NULL,
        CONSTRAINT pk_dim_payment_type PRIMARY KEY (payment_type_key),
        CONSTRAINT uq_dim_payment_type_business_key UNIQUE (payment_type)
    );
END;
GO

IF OBJECT_ID(N'gold.fact_sales', N'U') IS NULL
BEGIN
    CREATE TABLE gold.fact_sales (
        order_id VARCHAR(32) NOT NULL,
        order_item_id INT NOT NULL,
        price DECIMAL(10,2) NOT NULL,
        freight_value DECIMAL(10,2) NOT NULL,
        days_to_deliver INT NULL,
        delivery_delay_days INT NULL,
        is_late BIT NULL,
        date_key INT NOT NULL,
        customer_key INT NOT NULL,
        product_key INT NOT NULL,
        seller_key INT NOT NULL,
        order_status_key INT NOT NULL,
        CONSTRAINT pk_fact_sales PRIMARY KEY (order_id,order_item_id),
        CONSTRAINT fk_fact_sales_dim_date FOREIGN KEY (date_key) REFERENCES gold.dim_date (date_key),
        CONSTRAINT fk_fact_sales_dim_customer FOREIGN KEY (customer_key) REFERENCES gold.dim_customer (customer_key),
        CONSTRAINT fk_fact_sales_dim_product FOREIGN KEY (product_key) REFERENCES gold.dim_product (product_key),
        CONSTRAINT fk_fact_sales_dim_seller FOREIGN KEY (seller_key) REFERENCES gold.dim_seller (seller_key),
        CONSTRAINT fk_fact_sales_dim_order_status FOREIGN KEY (order_status_key) REFERENCES gold.dim_order_status (order_status_key)
    );
END;
GO

IF OBJECT_ID(N'gold.fact_payments', N'U') IS NULL
BEGIN
    CREATE TABLE gold.fact_payments (
        order_id VARCHAR(32) NOT NULL,
        payment_sequential INT NOT NULL,
        payment_installments INT NOT NULL,
        payment_value DECIMAL(10,2) NOT NULL,
        date_key INT NOT NULL,
        customer_key INT NOT NULL,
        payment_type_key INT NOT NULL,
        CONSTRAINT pk_fact_payments PRIMARY KEY (order_id,payment_sequential),
        CONSTRAINT fk_fact_payments_dim_date FOREIGN KEY (date_key) REFERENCES gold.dim_date (date_key),
        CONSTRAINT fk_fact_payments_dim_customer FOREIGN KEY (customer_key) REFERENCES gold.dim_customer (customer_key),
        CONSTRAINT fk_fact_payments_dim_payment_type FOREIGN KEY (payment_type_key) REFERENCES gold.dim_payment_type (payment_type_key)
    );
END;
GO

IF OBJECT_ID(N'gold.fact_reviews', N'U') IS NULL
BEGIN
    CREATE TABLE gold.fact_reviews (
        review_id VARCHAR(32) NOT NULL,
        order_id VARCHAR(32) NOT NULL,
        review_score TINYINT NOT NULL,
        date_key INT NOT NULL,
        customer_key INT NOT NULL,
        CONSTRAINT pk_fact_reviews PRIMARY KEY (review_id),
        CONSTRAINT fk_fact_reviews_dim_date FOREIGN KEY (date_key) REFERENCES gold.dim_date (date_key),
        CONSTRAINT fk_fact_reviews_dim_customer FOREIGN KEY (customer_key) REFERENCES gold.dim_customer (customer_key)
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'gold.dim_customer') AND name=N'uq_dim_customer_current')
    CREATE UNIQUE INDEX uq_dim_customer_current ON gold.dim_customer(customer_unique_id) WHERE is_current=1;
GO
