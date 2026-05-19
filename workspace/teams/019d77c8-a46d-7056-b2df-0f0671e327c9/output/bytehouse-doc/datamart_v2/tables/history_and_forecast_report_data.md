# Table: history_and_forecast_report_data

## DDL

```sql
CREATE TABLE datamart_v2.history_and_forecast_report_data UUID '70540fbd-20b5-4b83-8c7f-26b3c0238d36'
(
    `date` Date,
    `property` Nullable(String),
    `property_id` Nullable(String),
    `deduct` Int64,
    `arrival` Int64,
    `departure` Int64,
    `total` Nullable(Int64),
    `formatted_occ_percent` Float64,
    `occ_percent` Float64,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 10
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:19
