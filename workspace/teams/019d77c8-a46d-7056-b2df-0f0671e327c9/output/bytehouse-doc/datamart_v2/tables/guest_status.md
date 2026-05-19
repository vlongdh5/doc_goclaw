# Table: guest_status

## DDL

```sql
CREATE TABLE datamart_v2.guest_status UUID '604f5a93-3ccd-4aa7-8c39-54828f71ef78'
(
    `staying_id` String,
    `room_number` Nullable(String),
    `room_type_code` Nullable(String),
    `last_name` Nullable(String),
    `first_name` Nullable(String),
    `full_name` Nullable(String),
    `vip_level` Nullable(String),
    `nationality` Nullable(String),
    `guest_status` String,
    `arrival_date` Date,
    `departure_date` Date,
    `actual_checkin` Nullable(DateTime64(6)),
    `actual_checkout` Nullable(DateTime64(6)),
    `confirmation_number` Nullable(String),
    `itinerary_number` Nullable(String),
    `resv_status` Nullable(String),
    `property` Nullable(String),
    `travel_agent` Nullable(String),
    `company` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 22
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:19
