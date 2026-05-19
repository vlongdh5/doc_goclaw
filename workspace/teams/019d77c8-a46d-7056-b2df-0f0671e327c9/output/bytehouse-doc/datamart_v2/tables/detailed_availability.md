# Table: detailed_availability

## DDL

```sql
CREATE TABLE datamart_v2.detailed_availability UUID 'e9ca97aa-f6f3-41e6-b7fe-bdac7626cd87'
(
    `property` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `room_class` Nullable(String),
    `room_type` Nullable(String),
    `total_room` Int32,
    `date` Date,
    `room_ooo` Int16,
    `room_overbooked` UInt8,
    `room_occupied` Int64,
    `room_ooo_fo` Int64,
    `deduct_indiv_fo` Int64,
    `deduct_group_fo` Int64,
    `no_show` Int64,
    `deduct_non_pickup` Int64,
    `available_room` Int64,
    `available_room_minus_ooo` Int64,
    `available_room_minus_overbook` Int64,
    `available_room_minus_ooo_overbook` Int64,
    `available_room_minus_ooo_fo` Int64,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 21
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:14
