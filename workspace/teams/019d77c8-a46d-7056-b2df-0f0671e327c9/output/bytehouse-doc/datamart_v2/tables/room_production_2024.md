# Table: room_production_2024

## DDL

```sql
CREATE TABLE datamart_v2.room_production_2024 UUID '1593f326-0a93-446e-adbc-f60f1d81bf92'
(
    `company_first_name` Nullable(String),
    `company_full_name` Nullable(String),
    `company_last_name` Nullable(String),
    `folio_no` Nullable(Int64),
    `invoice_no` Nullable(String),
    `profile_type` Nullable(Int32),
    `main_guest_first_name` Nullable(String),
    `guest_full_name` Nullable(String),
    `main_guest_last_name` Nullable(String),
    `nationality` Nullable(String),
    `business_date` Nullable(Date),
    `category_code` Nullable(String),
    `category_type` Nullable(String),
    `confirmation_number` Nullable(String),
    `currency` Nullable(String),
    `gross_amount` Nullable(Decimal(18, 2)),
    `transaction_id` String,
    `net_amount` Nullable(Decimal(17, 2)),
    `original_confirmation_number` Nullable(String),
    `original_room_number` Nullable(String),
    `product` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `description` Nullable(String),
    `quantity` Nullable(Int32),
    `rate_code` Nullable(String),
    `reference_text` Nullable(String),
    `room_code` Nullable(String),
    `room_number` Nullable(String),
    `transaction_account_code` String,
    `transaction_date` Nullable(DateTime64(3)),
    `transaction_type` Nullable(String),
    `code` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `room_type_code` Nullable(String),
    `org_room_class` Nullable(String),
    `room_class` Nullable(String),
    `arrival_date` Nullable(Date),
    `group_code` Nullable(String),
    `departure_date` Nullable(Date),
    `first_name` Nullable(String),
    `itinerary_number` Nullable(String),
    `last_name` Nullable(String),
    `market` Nullable(String),
    `number_of_adult` Int32,
    `number_of_child` Int32,
    `number_of_infant` Int32,
    `travel_agent_first_name` Nullable(String),
    `travel_agent_full_name` Nullable(String),
    `travel_agent_last_name` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 51
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:24
