# Table: cirrus_room_category_stat_today

## DDL

```sql
CREATE TABLE datamart_v2.cirrus_room_category_stat_today UUID '7e5d4f0e-6bd1-4e0d-af47-2e3c8978c45a'
(
    `resort` Nullable(String),
    `business_date` Date,
    `room_class` Nullable(String),
    `existing_room` Nullable(Int32),
    `oo_room` Nullable(Int32),
    `os_room` Nullable(Int32),
    `existing_bed` Int32,
    `oo_beds` UInt8,
    `os_beds` UInt8,
    `room_type` Nullable(String),
    `room_category` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `id` Nullable(String),
    `pseudo_id` String
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 15
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:14
