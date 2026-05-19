# Table: profile_production_statistic

## DDL

```sql
CREATE TABLE datamart_v2.profile_production_statistic UUID '26badc5f-c465-4707-9e09-7ed54161dbef'
(
    `id` String,
    `business_date` Nullable(Date32),
    `resort` Nullable(String),
    `confirmation_number` Nullable(String),
    `ref_number` Nullable(String),
    `rate_code` Nullable(String),
    `source_code` Nullable(String),
    `market_code` Nullable(String),
    `room_type_code` Nullable(String),
    `resv_status` Nullable(String),
    `arrival_date` Nullable(Date),
    `departure_date` Nullable(Date),
    `quantity` UInt64,
    `room_no` String,
    `room_class` String,
    `room_revenue_net` Decimal(38, 2),
    `food_revenue_net` Decimal(38, 2),
    `other_revenue_net` Decimal(38, 2),
    `total_revenue_net` Decimal(38, 2),
    `non_revenue_net` Decimal(38, 2),
    `arr_person` UInt64,
    `arr_room` UInt64,
    `day_use_room` UInt64,
    `canceled_room` UInt64,
    `no_show_room` UInt64,
    `stayed_room` UInt64,
    `stay_person` UInt64,
    `stay_adult` UInt64,
    `stay_child` UInt64,
    `guest_id` Nullable(String),
    `guest_name` Nullable(String),
    `company_id` Nullable(String),
    `company_name` Nullable(String),
    `ta_id` Nullable(String),
    `travel_agent_name` Nullable(String),
    `profile_type` String,
    `property_id` String,
    `organization_id` Nullable(String),
    `profile_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 40
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:22
