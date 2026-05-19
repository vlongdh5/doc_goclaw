# Table: daily_forecast_agg

## DDL

```sql
CREATE TABLE datamart_v2.daily_forecast_agg UUID 'd2ebb40d-b40b-4565-9a63-1d53ca612bde'
(
    `organization_id` Nullable(String),
    `property_id` Nullable(String),
    `property_code` Nullable(String),
    `business_date` Date,
    `room_class_code` Nullable(String),
    `room_class_group` String,
    `room_capacity` UInt64,
    `breakfast_pax` Nullable(Int64),
    `lunch_pax` Nullable(Int64),
    `dinner_pax` Nullable(Int64),
    `arrival` Nullable(UInt64),
    `departure` Nullable(UInt64),
    `guest_number` Nullable(Int64),
    `occupied` Nullable(UInt64),
    `processing_time` DateTime('Asia/Bangkok'),
    `index` Nullable(String)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 16
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:14
