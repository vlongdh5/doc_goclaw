# Table: rate_change

## DDL

```sql
CREATE TABLE datamart_v2.rate_change UUID '2476e88a-558c-4168-89f4-2dde6b081577'
(
    `id` String,
    `resort` Nullable(String),
    `reservation_id` Nullable(String),
    `confirmation_number` Nullable(String),
    `room_number` Nullable(String),
    `status` Nullable(String),
    `source_code` Nullable(String),
    `market_code` Nullable(String),
    `company_name` Nullable(String),
    `travel_agent_name` Nullable(String),
    `itinerary_number` Nullable(String),
    `from_arrival_departure` Nullable(String),
    `to_arrival_departure` Nullable(String),
    `from_nights` Nullable(Int64),
    `to_nights` Nullable(Int64),
    `from_rate_plan_code` Nullable(String),
    `to_rate_plan_code` Nullable(String),
    `from_amount` Nullable(Float64),
    `to_amount` Nullable(Float64),
    `from_arrival_date` Nullable(String),
    `to_arrival_date` Nullable(String),
    `from_departure_date` Nullable(String),
    `to_departure_date` Nullable(String),
    `user` Nullable(String),
    `date` Date,
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `date2` Date,
    `flag_change` UInt8,
    `flag_date_change` UInt8
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 31
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:22
