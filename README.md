# Olist SSIS Medallion Data Warehouse

Author: Annatolia Pamela Khumbula

## Overview
This project loads nine Olist CSV extracts into SQL Server using SSIS. Bronze preserves source text; Silver cleans and types records; Gold provides seven dimensions and three facts. The master package runs the four child packages in sequence.

Assignment: https://github.com/KetroSithole/brightlearn_olist_dwh_2026
Dataset: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

## Verified results
The submitted execution evidence from 30 November 2026 shows batches 2 and 3 succeeded. Sales, payment, review and customer dimension counts stayed unchanged across those runs. All ten supplied data quality queries returned zero rows. Sales price reconciled at 13,591,643.70 and payments at 16,008,872.12.

| Gold fact | Grain | Rows |
|---|---|---:|
| fact_sales | One order item | 112650 |
| fact_payments | One payment line per order | 103886 |
| fact_reviews | One retained review_id | 98410 |

See docs/data_lineage.md for all layer counts.

## Packages
- 00_master.dtsx: start batch, execute Bronze, Silver, dimensions and facts, then mark successful.
- 01_bronze_load.dtsx: truncate and load nine files.
- 02_silver_transform.dtsx: customer/order/item/payment data flows and five SQL loading tasks.
- 03_gold_dimensions.dtsx: sequential date, status/payment, product, geography, seller and customer tasks.
- 04_gold_facts.dtsx: clear and reload each fact with SSIS Lookups and Unknown key assignment.

## How to run
1. Review the reconstructed DDL caveat in docs/submission_status.md; the included DDL has not been clean-server tested here. Upload the actual SSIS solution before attempting to run.
1. Install SQL Server and Visual Studio with the SSIS Projects extension.
1. Run the database, schema, Bronze, Silver, Gold and audit DDL scripts in order.
1. Obtain the nine CSVs from Kaggle; do not commit them.
1. Open the SSIS solution and configure its SQL Server connections and CSV file locations for your machine.
1. Build the project and execute 00_master.dtsx.
1. Run tests/data_quality_checks.sql. Each check must return zero rows.
1. Run sql/06_analytics_queries.sql and save the actual outputs.
1. Execute the master again and compare every layer's counts and dimension key mappings.

The proven runs used local machine connections and CSV paths. Portability through project parameters still needs final verification; do not assume the package will run on a different machine without connection changes.

## Design decisions
Separate sales and payments avoid multiplying revenue when an order has several items and several payment lines. Reviews are deduplicated before loading their separate fact. Review-to-seller analytics use distinct order/seller pairs.

Customer identity uses customer_unique_id. customer_id identifies the order-specific customer record. Customer SCD2 observations use purchase timestamps. A new version starts when city or state changes. Intervals include valid_from and exclude valid_to; NULL valid_to identifies the last version. Same-timestamp observations are resolved deterministically by customer_id and order_id. SQL MERGE in an Execute SQL Task was chosen to express this historical sequence and preserve keys on unchanged reruns. This reconstructs observed history; it is not proof of the actual date a customer moved.

Gold dimensions preserve keys through updates and insert missing business keys. Each has an Unknown member with key -1. Fact Lookup failures produce NULL output keys, which Derived Column transformations replace with -1.

## Cleansing and source quirks
- UTF-8 and quoted text are used for CSV ingestion.
- Customer/seller cities are proper-cased, states upper-cased, and postal prefixes padded to five characters.
- Orders retain missing delivery dates; delivery measures remain NULL where required dates are unavailable.
- Order items use decimal prices and freight, with a calculated total in Silver.
- Undefined payments become Unknown before Gold loading.
- Review duplicates retain the latest answer timestamp. Comments remain Unicode text.
- Product name/description length spelling errors are corrected in Silver.
- Missing product categories map to Unknown.
- Two missing category translations are supplied.
- Geolocation collapses to one postal prefix using mean coordinates and the most frequent city/state pair.
- SQL conversion tasks validate source values and fail/roll back on invalid input rather than silently discarding it. These SQL failures are not yet proven to capture individual bad records in etl.error_rows.

SSIS numeric conversion required English (United States) locale to interpret dot-decimal prices. This setting resolved the item conversion failure.

## Architecture
```mermaid
flowchart TD
    src["Nine CSV extracts"] --> bronze["Bronze: raw text"]
    bronze --> silver["Silver: clean entities"]
    silver --> dims["Gold dimensions"]
    silver --> facts["Gold facts"]
    dims --> facts
    facts --> analytics["Gold-only analytics"]
    audit["ETL audit tables"] -.-> bronze
    audit -.-> silver
    audit -.-> facts
```

## Gold relationships
```mermaid
erDiagram
    dim_geography ||--o{ dim_customer : locates
    dim_geography ||--o{ dim_seller : locates
    dim_date ||--o{ fact_sales : dates
    dim_customer ||--o{ fact_sales : buys
    dim_product ||--o{ fact_sales : describes
    dim_seller ||--o{ fact_sales : fulfils
    dim_order_status ||--o{ fact_sales : classifies
    dim_date ||--o{ fact_payments : dates
    dim_customer ||--o{ fact_payments : pays
    dim_payment_type ||--o{ fact_payments : classifies
    dim_date ||--o{ fact_reviews : dates
    dim_customer ||--o{ fact_reviews : writes
```

## Orchestration
```mermaid
flowchart TD
    start["start_batch: insert RUNNING, capture batch_id"] --> bronze["run_bronze"]
    bronze --> silver["run_silver"]
    silver --> dimensions["run_gold_dimensions"]
    dimensions --> facts["run_gold_facts"]
    facts --> finish["finish_batch: SUCCEEDED"]
```

## Analytics
Eight Gold-only queries are supplied in sql/06_analytics_queries.sql. Their business results have not yet been supplied for documentation. Revenue in sales queries means item price excluding freight; payment mix uses payment_value. Late percentages exclude orders without a known delivered date/estimate. Repeat-customer calculations use the union of orders represented across all three facts, not an assertion of coverage for orders missing from all facts.

## Evidence and remaining verification
- Confirmed: Bronze/Silver/Gold counts, two successful master runs, ten zero-row quality results, revenue reconciliation.
- Not yet verified: stable surrogate-key mappings across runs (counts alone do not prove this), complete all-table rerun snapshot, analytics outputs, failure-path batch status, automated per-table load logging, project parameters/connections, required Silver Lookup, and individual bad-row capture for SQL tasks.
- Original manual batch 1 was left RUNNING during development; batches 2 and 3 are the successful master executions.
- Deployment/scheduling and a dashboard are not claimed.

## Lessons learned
Column metadata must match SQL types. An OLE DB source had to be recreated to refresh customer identifier metadata. Lookup joins must be explicitly mapped. Decimal parsing depends on component locale. Deterministic deduplication and truncate/reload prevent row-count growth.

## Submission assets
The final repository must include the actual current SSIS solution, reproducible DDL, SQL queries/tests, editable draw.io files and PNG exports. Documentation describes the observed build and does not replace those executable assets.

## Diagram exports

![Architecture](docs/architecture.png)

![Gold schema](docs/star_schema.png)

![SSIS flow](docs/ssis_flow.png)
