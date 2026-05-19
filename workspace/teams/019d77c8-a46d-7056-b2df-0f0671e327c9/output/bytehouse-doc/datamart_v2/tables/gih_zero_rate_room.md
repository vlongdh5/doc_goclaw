# Table: gih_zero_rate_room

## DDL

```sql
CREATE TABLE datamart_v2.gih_zero_rate_room UUID '8f1b383d-d9b4-418f-a131-000353be81b1'
(
    `id` String,
    `reservation_id` String,
    `staying_date` Date,
    `source_code` Nullable(String),
    `status` Nullable(String),
    `first_name` Nullable(String),
    `last_name` Nullable(String),
    `rate_code` Nullable(String),
    `market_code` Nullable(String),
    `arrival_date` Nullable(Date),
    `departure_date` Nullable(Date),
    `balance` Nullable(Decimal(19, 5)),
    `room_type_code` Nullable(String),
    `room_number` Nullable(String),
    `state` Nullable(String),
    `block_booking_code` Nullable(String),
    `profile_type` Nullable(String),
    `travel_agent_last_name` Nullable(String),
    `travel_agent_first_name` Nullable(String),
    `company_agent_last_name` Nullable(String),
    `company_agent_first_name` Nullable(String),
    `opera_confirmation_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `organization_id` Nullable(String),
    `property_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 26
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:16
