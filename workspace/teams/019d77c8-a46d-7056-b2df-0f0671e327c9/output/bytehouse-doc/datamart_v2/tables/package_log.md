# Table: package_log

## DDL

```sql
CREATE TABLE datamart_v2.package_log UUID '72c14747-0252-4b34-8d96-7da435d32077'
(
    `id` String,
    `log_time_utc` Nullable(DateTime64(3)),
    `log_date` Nullable(Date),
    `log_time` Nullable(DateTime64(3)),
    `username` Nullable(String),
    `confirmation_no` Nullable(String),
    `room_number` Nullable(String),
    `guest_name` Nullable(String),
    `arrival_date` Nullable(Date),
    `departure_date` Nullable(Date),
    `checkin_at` Nullable(DateTime64(3)),
    `checkout_at` Nullable(DateTime64(3)),
    `type` String,
    `description` Nullable(String),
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
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:22
