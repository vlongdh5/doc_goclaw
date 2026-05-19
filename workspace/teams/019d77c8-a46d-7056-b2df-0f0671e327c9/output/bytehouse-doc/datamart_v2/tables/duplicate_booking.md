# Table: duplicate_booking

## DDL

```sql
CREATE TABLE datamart_v2.duplicate_booking UUID 'c857ec10-3853-4a7a-86dd-6eda5733b367'
(
    `count1` UInt64,
    `arrival_date` Nullable(Date),
    `assigned_room_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `departure_date` Nullable(Date),
    `itinerary_number` Nullable(String),
    `organization_id` Nullable(String),
    `property_id` Nullable(String),
    `rate_code` Nullable(String),
    `room_type_code` Nullable(String),
    `source_code` Nullable(String),
    `status` Nullable(String),
    `ta_rec_loc` Nullable(String),
    `check2` Nullable(String),
    `full_name` Nullable(String),
    `resort` Nullable(String),
    `ta_com_name` Nullable(String),
    `reservation_room_rate_id` Nullable(String),
    `note` String,
    `id` String,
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
- **Extracted:** 2026-04-19 13:04:15
