# Table: hotel_profile_tmp

## DDL

```sql
CREATE TABLE datamart_v2.hotel_profile_tmp UUID 'c2aee2cb-3270-43f2-b962-d38d85745757'
(
    `id` String,
    `guest_id` Nullable(String),
    `first_name` Nullable(String),
    `last_name` Nullable(String),
    `full_name` Nullable(String),
    `card_type` Nullable(String),
    `address` String,
    `address1` String,
    `title` String,
    `confirmation_number` String,
    `arrival_date` Date,
    `departure_date` Date,
    `staying_status` String,
    `rate_amount` Nullable(Decimal(19, 4)),
    `purpose_of_stay` Nullable(String),
    `room_no` String,
    `nationality` Nullable(String),
    `email` String,
    `phone_number` String,
    `id_card_passpord_no` String,
    `card_issued_date` Nullable(Date32),
    `card_issued_place` String,
    `card_expired_date` Nullable(Date32),
    `dateof_birth` Nullable(Date32),
    `gender` Nullable(String),
    `country` Nullable(String),
    `vip_code` Nullable(String),
    `type` Nullable(String),
    `iti_no` String,
    `block_code` Nullable(String),
    `reservation_status` String,
    `property` Nullable(String),
    `pearl_club_id` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `mcr_id` String,
    `loyalty_id` Nullable(String)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 38
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:19
