# Data lineage and reconciliation

Counts below were observed in the user's SQL Server results, 30 November 2026.

| Entity | Bronze | Silver | Explanation |
|---|---:|---:|---|
| customers | 99441 | 99441 | Clean IDs and locations |
| orders | 99441 | 99441 | Typed dates/status and delivered flag |
| order_items | 112650 | 112650 | Typed numbers/dates and total_item_value |
| order_payments | 103886 | 103886 | Typed payment lines |
| products | 32951 | 32951 | Corrected spelling and English categories |
| sellers | 3095 | 3095 | Clean IDs/locations |
| category_translation | 71 | 73 | Added two missing translations |
| order_reviews | 99224 | 98410 | Removed 814 duplicate review_id records |
| geolocation | 1000163 | 19015 | Aggregated repeated postal prefixes |

| Gold table | Rows including Unknown where applicable | Source |
|---|---:|---|
| dim_date | 1462 | Generated calendar 2016–2019 plus Unknown |
| dim_order_status | 9 | Silver order statuses plus Unknown |
| dim_payment_type | 5 | Four defined methods plus Unknown |
| dim_product | 32952 | Silver products plus Unknown |
| dim_geography | 19178 | Postal-prefix union: geography/customers/sellers plus Unknown |
| dim_seller | 3096 | Silver sellers plus Unknown |
| dim_customer | 96221 | Purchase-time city/state versions plus Unknown |
| fact_sales | 112650 | Silver items left joined to order/customer context |
| fact_payments | 103886 | Silver payment lines and order context |
| fact_reviews | 98410 | Deduplicated Silver reviews |

Customer current members excluding Unknown: 96096. Therefore historical non-current versions: 124. Sales item price sum: 13591643.70. Payment value sum: 16008872.12.

Customer keys in facts are resolved at order purchase time, even for reviews. Sales/payment dates use purchase date; review dates use review_creation_ts. Missing dimension matches use -1. Geography coordinates may be NULL for prefixes supplied only by customer/seller sources.

The screenshots show batches 2 and 3 succeeded and fact/customer counts stayed the same. The complete set of counts was separately verified. An all-table before/after snapshot and key-mapping comparison are still recommended.

SQL validation tasks currently fail rather than capture individual rejected rows; the four SSIS cleansing flows have configured error destinations. Historical development error rows can remain in etl.error_rows and must not be described as failures of the latest batch without filtering by batch_id.
