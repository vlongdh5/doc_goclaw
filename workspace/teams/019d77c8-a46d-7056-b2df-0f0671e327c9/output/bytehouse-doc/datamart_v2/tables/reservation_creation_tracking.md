# Table: reservation_creation_tracking

## DDL

```sql
CREATE TABLE datamart_v2.reservation_creation_tracking UUID '400cbd5c-842c-4306-a23f-054b621e0209'
(
    `room_type_code` String,
    `room_type_to_charge` Nullable(String),
    `room_class` Nullable(String),
    `confirmation_number` String,
    `itinerary_number` String,
    `ta_rec_loc` Nullable(String),
    `ref_number` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `status` String,
    `booking_date` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `number_of_adult` Int32,
    `number_of_child` Int32,
    `source_code` Nullable(String),
    `market_code` Nullable(String),
    `rate_code` Nullable(String),
    `created_at` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `created_at_date` Nullable(Date),
    `created_by` Nullable(FixedString(16)),
    `created_by_name` Nullable(String),
    `modified_at` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `modified_by` Nullable(String),
    `modified_by_name` Nullable(String),
    `business_date` Nullable(Date),
    `booker_full_name` Nullable(String),
    `booker_phone` Nullable(String),
    `booker_email` Nullable(String),
    `guest_full_name` Nullable(String),
    `ta_full_name` Nullable(String),
    `ta_alias_name` Nullable(String),
    `comp_full_name` Nullable(String),
    `comp_alias_name` Nullable(String),
    `group_code` String,
    `group_name` String,
    `property_code` Nullable(String),
    `property_name` Nullable(String),
    `comment` Nullable(String),
    `internal_comment` Nullable(String),
    `rate_amount` Decimal(19, 4),
    `country` Nullable(String),
    `nationality` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `reservation_id` String,
    `processing_time` DateTime('Asia/Bangkok'),
    `payment_due_date` Nullable(DateTime64(3)),
    `payment_status` Nullable(String),
    `guarantee_type` Nullable(String),
    `settled_amount` Nullable(Decimal(13, 4)),
    `request_amount` Nullable(Decimal(13, 4)),
    `assigned_room_number` Nullable(String),
    `total_room_rate` Nullable(Decimal(38, 2)),
    `balance` Nullable(Decimal(19, 5))
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 53
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:23
