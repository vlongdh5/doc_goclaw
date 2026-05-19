# Table: exchange_rate

## DDL

```sql
CREATE TABLE datamart_v2.exchange_rate UUID 'f7afac96-1146-4e94-bad4-c8997fb4dbe7'
(
    `business_date` Date,
    `code` Nullable(String),
    `description` Nullable(String),
    `rate` Nullable(Decimal(20, 9)),
    `created_at` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `created_by` Nullable(String),
    `email` Nullable(String),
    `firstname` Nullable(String),
    `lastname` Nullable(String),
    `begin` Nullable(DateTime64(3)),
    `next_begin` Nullable(DateTime64(3)),
    `property_name` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 15
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:15
