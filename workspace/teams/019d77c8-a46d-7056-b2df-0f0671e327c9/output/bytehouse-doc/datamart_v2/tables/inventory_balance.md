# Table: inventory_balance

## DDL

```sql
CREATE TABLE datamart_v2.inventory_balance UUID 'c196af3c-1012-4d88-8ea9-594d7e40fea8'
(
    `property_id` Nullable(String),
    `property_code` Nullable(String),
    `business_date` Date,
    `item_id` Nullable(String),
    `sku` Nullable(String),
    `name` Nullable(String),
    `max_qty` Int32,
    `occ` Int64,
    `available` Int64,
    `day_of_week` String,
    `id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 12
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:19
