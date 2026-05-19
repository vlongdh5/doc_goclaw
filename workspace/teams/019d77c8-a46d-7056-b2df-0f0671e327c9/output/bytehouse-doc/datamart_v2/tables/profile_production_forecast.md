# Table: profile_production_forecast

## DDL

```sql
CREATE TABLE datamart_v2.profile_production_forecast UUID 'f3450e1a-d0ce-496e-9d21-e3bb2abfe2b0'
(
    `resort` Nullable(String),
    `event_type` String,
    `event_id` String,
    `considered_date` Nullable(Date),
    `allotment_header_id` Nullable(String),
    `market_code` Nullable(String),
    `source_code` Nullable(String),
    `rate_code` Nullable(String),
    `arr_rooms` UInt8,
    `adults` Nullable(Int64),
    `children` Int32,
    `dep_rooms` UInt8,
    `no_rooms` Nullable(Int32),
    `gross_rate` Nullable(Decimal(19, 4)),
    `arr_persons` Int64,
    `dep_persons` Int64,
    `resv_status` Nullable(String),
    `net_room_revenue` Decimal(38, 2),
    `extra_revenue` Decimal(38, 2),
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `quantity` UInt8,
    `trunc_begin_date` Nullable(Date32),
    `trunc_end_date` Nullable(Date32),
    `room_type` Nullable(String),
    `rm_type_charge` Nullable(String),
    `room_class` Nullable(String),
    `agent_alias_name` Nullable(String),
    `company_alias_name` Nullable(String),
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
- **Columns:** 34
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:22
