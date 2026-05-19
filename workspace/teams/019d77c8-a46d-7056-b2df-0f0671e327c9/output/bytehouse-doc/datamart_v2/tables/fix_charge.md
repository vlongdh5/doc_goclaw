# Table: fix_charge

## DDL

```sql
CREATE TABLE datamart_v2.fix_charge UUID '9c4c6e8f-0e35-4b2e-86d0-80911034e9fe'
(
    `confirmation_number` Nullable(String),
    `arrival_date` Nullable(DateTime64(3)),
    `departure_date` Nullable(DateTime64(3)),
    `status` Nullable(String),
    `price` Decimal(11, 2),
    `quantity` Int32,
    `from_date` Date,
    `to_date` Date,
    `frequency` String,
    `reference_text` Nullable(String),
    `transaction_code` Nullable(String),
    `description` Nullable(String),
    `created_at` Nullable(DateTime64(3)),
    `created_by` String,
    `property_id` String,
    `id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:15
