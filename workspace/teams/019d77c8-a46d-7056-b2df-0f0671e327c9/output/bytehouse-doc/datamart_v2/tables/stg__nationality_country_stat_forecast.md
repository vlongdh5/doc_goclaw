# Table: stg__nationality_country_stat_forecast

## DDL

```sql
CREATE TABLE datamart_v2.stg__nationality_country_stat_forecast UUID '64ee95e2-d157-4eee-9459-ba39a51b7235'
(
    `resort` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `business_date` Date,
    `trunc_begin_date` Date,
    `resv_name_id` String,
    `trunc_end_date` Date,
    `room_type` String,
    `full_name` Nullable(String),
    `country` Nullable(String),
    `nationality` Nullable(String),
    `primary_yn` String,
    `arr_rooms` UInt8,
    `arr_persons` UInt8,
    `stay_rooms` UInt8,
    `stay_persons` UInt8,
    `id` String
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:25
