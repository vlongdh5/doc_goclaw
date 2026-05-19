# Table: mvp_departure_list_with_mcr

## DDL

```sql
CREATE TABLE datamart_v2.mvp_departure_list_with_mcr UUID 'ebb6bebe-0e99-4322-90d6-682c8980109b'
(
    `id` String,
    `itinerary_number` String,
    `confirmation_number` String,
    `assigned_room_number` Nullable(String),
    `room_type_code` String,
    `name` Nullable(String),
    `company` Nullable(String),
    `agent` Nullable(String),
    `vip_code` Nullable(String),
    `nationality` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `actual_check_out_date` Nullable(DateTime64(3)),
    `number_of_adult` Nullable(Int32),
    `number_of_child` Nullable(Int32),
    `number_of_infant` Nullable(Int32),
    `status` String,
    `rate_code` Nullable(String),
    `block_booking_code` Nullable(String),
    `payment` String,
    `profile_type` Nullable(String),
    `comment` Nullable(String),
    `internal_comment` Nullable(String),
    `property_id` String,
    `email` Nullable(String),
    `phone` Nullable(String),
    `mcr_id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:20
