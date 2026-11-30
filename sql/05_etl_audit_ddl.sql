-- Reconstructed from the supplied schema and project requirements.
-- Not executed against a clean SQL Server in this session. Existing tables are preserved.
USE olist_dwh;
GO
IF OBJECT_ID(N'etl.batch_log', N'U') IS NULL
BEGIN
    CREATE TABLE etl.batch_log (
        batch_id INT IDENTITY(1,1) NOT NULL,
        start_ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        end_ts DATETIME2 NULL,
        status VARCHAR(20) NOT NULL,
        CONSTRAINT pk_batch_log PRIMARY KEY(batch_id)
    );
END;
GO
IF OBJECT_ID(N'etl.load_log', N'U') IS NULL
BEGIN
    CREATE TABLE etl.load_log (
        load_log_id BIGINT IDENTITY(1,1) NOT NULL,
        batch_id INT NOT NULL,
        package NVARCHAR(260) NOT NULL,
        table_name NVARCHAR(257) NOT NULL,
        rows_read BIGINT NOT NULL,
        rows_written BIGINT NOT NULL,
        rows_error BIGINT NOT NULL,
        ts DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        CONSTRAINT pk_load_log PRIMARY KEY(load_log_id),
        CONSTRAINT fk_load_log_batch_log FOREIGN KEY(batch_id) REFERENCES etl.batch_log(batch_id)
    );
END;
GO
IF OBJECT_ID(N'etl.error_rows', N'U') IS NULL
BEGIN
    CREATE TABLE etl.error_rows (
        error_row_id BIGINT IDENTITY(1,1) NOT NULL,
        batch_id INT NOT NULL,
        table_name NVARCHAR(257) NOT NULL,
        error_code INT NULL,
        error_column INT NULL,
        raw_row NVARCHAR(MAX) NULL,
        CONSTRAINT pk_error_rows PRIMARY KEY(error_row_id),
        CONSTRAINT fk_error_rows_batch_log FOREIGN KEY(batch_id) REFERENCES etl.batch_log(batch_id)
    );
END;
GO
