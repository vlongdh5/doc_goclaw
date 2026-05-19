# Table: room_back_to_back

## DDL

```sql
CREATE TABLE datamart_v2.room_back_to_back UUID 'cdf45210-f81c-4390-b811-23887e1a0df6'
(
    `id` String,
    `property_id` String,
    `organization_id` String,
    `room_type_code` Nullable(String),
    `room_number` Nullable(String),
    `biz_date` Date,
    `description_input` Nullable(String),
    `description_output` Nullable(String),
    `description` Nullable(String),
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
- **Extracted:** 2026-04-19 13:04:24
