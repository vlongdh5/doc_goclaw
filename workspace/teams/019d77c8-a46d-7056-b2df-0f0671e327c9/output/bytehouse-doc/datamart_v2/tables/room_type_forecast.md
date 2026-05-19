# Table: room_type_forecast

## DDL

```sql
CREATE TABLE datamart_v2.room_type_forecast UUID 'f0871863-7d78-43b2-ae3e-b1e56c70ff00'
(
    `property_code` Nullable(String),
    `staying_date` Date,
    `code` Nullable(String),
    `name` Nullable(String),
    `number_of_room` Nullable(Int32),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `no_rooms` Int64,
    `ooo` UInt64,
    `oos` UInt64,
    `processing_time` DateTime('Asia/Bangkok'),
    `key` String,
    `room_type` String
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 13
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:24
