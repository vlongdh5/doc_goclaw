# Table: reservation_master_data

## DDL

```sql
CREATE TABLE datamart_v2.reservation_master_data UUID '1f24d693-b5a1-4306-a86b-5d5b6eaf115e'
(
    `reservation_id` String,
    `profile_id` Nullable(String),
    `organization` Nullable(String),
    `property` Nullable(String),
    `booking_id` String,
    `party_id` String,
    `ref_number` Nullable(String),
    `group_code` Nullable(String),
    `creation_date` DateTime64(3, 'Asia/Bangkok'),
    `number_of_rooms` UInt8,
    `room` Nullable(String),
    `room_type` String,
    `room_type_to_charge` String,
    `zone` Nullable(String),
    `purpose_of_stay` Nullable(String),
    `adults` Int32,
    `children` Int32,
    `rate_code` String,
    `rate_amount` Nullable(Decimal(19, 4)),
    `market` Nullable(String),
    `status` String,
    `guest_name` String,
    `country` Nullable(String),
    `nationality` Nullable(String),
    `guest_phone` Nullable(String),
    `guest_email` Nullable(String),
    `vip` Nullable(String),
    `agent` String,
    `company` String,
    `booker` String,
    `booker_email` Nullable(String),
    `booker_phone` Nullable(String),
    `balance` Nullable(Decimal(19, 5)),
    `check_in` Nullable(Date),
    `check_out` Nullable(Date),
    `bookable_package` Nullable(String),
    `ta_rec_loc` Nullable(String),
    `staying_date` Date,
    `confirmation_number` Nullable(String),
    `agent_alias` Nullable(String),
    `company_alias` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `created_by_name` Nullable(String),
    `comment` Nullable(String),
    `internal_comment` Nullable(String),
    `allotment_id` Nullable(String),
    `allotment_name` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `special_request` Nullable(String),
    `promotion_code` Nullable(String),
    `fix_charge` Nullable(Decimal(38, 2)),
    `package_bookable` Nullable(Decimal(38, 2)),
    `total_amount` Nullable(Decimal(38, 4))
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 54
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:23
