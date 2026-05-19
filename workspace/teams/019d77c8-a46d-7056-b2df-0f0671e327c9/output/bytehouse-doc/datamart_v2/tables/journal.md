# Table: journal

## DDL

```sql
CREATE TABLE datamart_v2.journal UUID '7eab0f8a-5431-4d76-b587-4fc32dd2d96b'
(
    `id` String,
    `business_date` Nullable(Date),
    `original_room_number` Nullable(String),
    `original_confirmation_number` Nullable(String),
    `room_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `main_guest` Nullable(String),
    `card_number` Nullable(String),
    `reference_text` Nullable(String),
    `transaction_account_code` String,
    `posting_text` Nullable(String),
    `check_no` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `currency` Nullable(String),
    `property` Nullable(String),
    `credit` Nullable(Decimal(18, 2)),
    `debit` Nullable(Decimal(18, 2)),
    `cashier_code` Nullable(String),
    `cashier_name` Nullable(String),
    `state` Nullable(Int32),
    `base_currency` Nullable(String),
    `base_currency_amount` Decimal(18, 2),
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
- **Columns:** 25
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:19
