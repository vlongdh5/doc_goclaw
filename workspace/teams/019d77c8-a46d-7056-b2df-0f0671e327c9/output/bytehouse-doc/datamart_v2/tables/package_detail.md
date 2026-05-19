# Table: package_detail

## DDL

```sql
CREATE TABLE datamart_v2.package_detail UUID '6873c2c2-dd7a-4cd9-b84d-fa8efbd4b150'
(
    `automation_posting_activity_id` String,
    `row_num` UInt64,
    `business_date` Nullable(Date),
    `price` Nullable(Decimal(19, 2)),
    `transaction_account_code` Nullable(String),
    `transaction_account_text` Nullable(String),
    `package_in_rate_code` Nullable(String),
    `package_type` Nullable(String),
    `rate_code` Nullable(String),
    `rate_amount` Nullable(Decimal(38, 2)),
    `confirmation_number` String,
    `main_guest_full_name` Nullable(String),
    `room_number` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `reservation_status` String,
    `itinerary_number` String,
    `comment` Nullable(String),
    `property` Nullable(String),
    `quantity_per_staying_date` Nullable(Int32),
    `breakfast` Int16,
    `lunch` Int16,
    `dinner` Int16,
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
- **Columns:** 26
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:22
