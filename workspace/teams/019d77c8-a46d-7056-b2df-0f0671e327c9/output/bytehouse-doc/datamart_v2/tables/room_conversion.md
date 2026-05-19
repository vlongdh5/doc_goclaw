# Table: room_conversion

## DDL

```sql
CREATE TABLE datamart_v2.room_conversion UUID 'fabe4cfb-bf5b-44da-8782-e3898f2de09d'
(
    `property_id` String,
    `room_class` Nullable(String),
    `resort` String,
    `room_type` String,
    `room_type_name` String,
    `conversion_rate` Int64,
    `conversion_rate_2` Float64
)
ENGINE = CnchMergeTree
PRIMARY KEY property_id
ORDER BY property_id
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 7
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:24
