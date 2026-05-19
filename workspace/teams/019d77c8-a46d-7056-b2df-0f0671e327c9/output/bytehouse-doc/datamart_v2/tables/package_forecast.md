# Table: package_forecast

## DDL

```sql
CREATE TABLE datamart_v2.package_forecast UUID '1afb52e4-a430-4874-b69a-2e1766ba0228'
(
    `id` Nullable(String),
    `property_code` Nullable(String),
    `organization_id` Nullable(String),
    `staying_date` Date,
    `week_date_name` String,
    `dep_rooms` Int64,
    `dep_persons` Int64,
    `breakfasts` Int64,
    `lunches` Int64,
    `dinners` Int64,
    `vap` Int64,
    `saf` Int64,
    `total` Int64,
    `room_occ_origin` UInt64,
    `adults_in_house` Int64,
    `children_in_house` Int64,
    `arr_rooms_origin` UInt64,
    `arr_persons_origin` Int64,
    `b_breakfasts` Decimal(38, 2),
    `b_lunches` Decimal(38, 2),
    `b_dinners` Decimal(38, 2),
    `b_vap` Decimal(38, 2),
    `b_saf` Decimal(38, 2),
    `b_total` Decimal(38, 2),
    `b_room_occ` Int64,
    `b_arr_rooms` Int64,
    `b_arr_persons` Decimal(38, 2),
    `a_breakfasts` Decimal(38, 2),
    `a_lunches` Decimal(38, 2),
    `a_dinners` Decimal(38, 2),
    `a_vap` Decimal(38, 2),
    `a_saf` Decimal(38, 2),
    `a_total` Decimal(38, 2),
    `a_room_occ` Int64,
    `a_arr_rooms` Int64,
    `a_arr_persons` Decimal(38, 2),
    `property_id` String,
    `processing_time` DateTime('Asia/Bangkok'),
    `week_date` String,
    `arr_rooms` Int64,
    `arr_persons` Int64,
    `room_occ` Int64
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 42
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:22
