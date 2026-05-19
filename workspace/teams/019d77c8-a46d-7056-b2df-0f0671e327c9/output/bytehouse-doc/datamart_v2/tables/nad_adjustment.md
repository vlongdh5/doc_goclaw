# Table: nad_adjustment

## DDL

```sql
CREATE TABLE datamart_v2.nad_adjustment UUID '83819331-6342-4b87-87bd-00c646cee4d4'
(
    `property_code` Nullable(String),
    `business_date` Nullable(Date),
    `original_room_number` Nullable(String),
    `room_number` Nullable(String),
    `main_guest` Nullable(String),
    `transaction_account_code` String,
    `posting_text` Nullable(String),
    `amount` Nullable(Decimal(17, 2)),
    `currency` Nullable(String),
    `reference_text` Nullable(String),
    `card_number` Nullable(String),
    `original_confirmation_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `check_no` Nullable(String),
    `cashier_code` Nullable(String),
    `cashier_name` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `posting_source` Nullable(String),
    `itinerary_number` Nullable(String),
    `generate_type` Nullable(String),
    `category_code` Nullable(String),
    `parent_id` Nullable(String),
    `type` String,
    `id` String,
    `reference_id` Nullable(String),
    `transaction_date` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `transaction_reference_type` Nullable(String),
    `include_exclude` Nullable(Int32),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `source` String
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 32
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:21
