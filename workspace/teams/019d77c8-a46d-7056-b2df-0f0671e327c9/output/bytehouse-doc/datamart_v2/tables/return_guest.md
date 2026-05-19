# Table: return_guest

## DDL

```sql
CREATE TABLE datamart_v2.return_guest UUID '84ab7aa3-156b-4ca5-a616-902667e532e6'
(
    `reservation_id` String,
    `reference_id` Nullable(String),
    `property_id` String,
    `confirmation_number` String,
    `arrival_date` Date,
    `departure_date` Date,
    `assigned_room_number` Nullable(String),
    `room_type_code` String,
    `status` String,
    `guest` String,
    `country_code` Nullable(String),
    `nationality` Nullable(String),
    `dob` Nullable(Date32),
    `history_booking` String,
    `history_special_request` Nullable(String)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 15
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:23
