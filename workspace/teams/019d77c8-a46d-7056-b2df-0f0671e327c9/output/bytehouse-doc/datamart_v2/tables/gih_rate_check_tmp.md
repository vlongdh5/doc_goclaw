# Table: gih_rate_check_tmp

## DDL

```sql
CREATE TABLE datamart_v2.gih_rate_check_tmp UUID '042652c0-147c-4a66-9642-6337a6333f8b'
(
    `fixed_charges` Nullable(Decimal(38, 2)),
    `guest_name` Nullable(String),
    `guest_full_name` String,
    `organization_id` Nullable(String),
    `profile_type` Nullable(String),
    `property_id` Nullable(String),
    `property_code` Nullable(String),
    `origin_code` Nullable(String),
    `payment_method` Nullable(String),
    `effective_rate_code` Nullable(String),
    `original_rate_code` Nullable(String),
    `packages` Nullable(String),
    `booked_room_category_label` Nullable(String),
    `room_category_label` Nullable(String),
    `staying_date` Nullable(Date),
    `arrival_date` Date,
    `block_code` Nullable(String),
    `block_booking_id` Nullable(String),
    `comment` Nullable(String),
    `confirmation_number` String,
    `currency` Nullable(String),
    `departure_date` Date,
    `itinerary_number` String,
    `main_guest_id` Nullable(String),
    `market_code` Nullable(String),
    `reservation_id` String,
    `source_code` Nullable(String),
    `room_number` Nullable(String),
    `status` Nullable(String),
    `adults` Nullable(Int32),
    `children` Nullable(Int32),
    `infant` Nullable(Int32),
    `person` Nullable(Int64),
    `original_rate_code_amt` Nullable(Decimal(38, 4)),
    `effective_rate_code_amt` Nullable(Decimal(38, 4)),
    `effective_rate_original_code_amt` Nullable(Decimal(38, 4)),
    `rate_amount_variance` Nullable(Decimal(38, 4)),
    `processing_time` DateTime('Asia/Bangkok'),
    `PrsAdlChl` Nullable(String),
    `IsPseudoRoom` UInt8,
    `IsVariance` UInt8
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 41
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:16
