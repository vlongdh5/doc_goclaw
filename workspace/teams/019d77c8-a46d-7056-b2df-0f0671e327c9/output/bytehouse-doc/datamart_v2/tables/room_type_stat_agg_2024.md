# Table: room_type_stat_agg_2024

## DDL

```sql
CREATE TABLE datamart_v2.room_type_stat_agg_2024 UUID 'b8d83592-bcac-4843-b404-771e4f12988f'
(
    `business_date` Nullable(Date),
    `room_type` Nullable(String),
    `room_type_desc` Nullable(String),
    `number_of_room` Nullable(Int32),
    `property_id` String,
    `organization_id` Nullable(String),
    `resort` Nullable(String),
    `room_revenue` Decimal(38, 2),
    `stay_rooms` UInt64,
    `stay_persons` UInt64,
    `stay_adults` UInt64,
    `stay_children` UInt64,
    `processing_time` DateTime('Asia/Bangkok'),
    `key` Nullable(String)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 14
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:24
