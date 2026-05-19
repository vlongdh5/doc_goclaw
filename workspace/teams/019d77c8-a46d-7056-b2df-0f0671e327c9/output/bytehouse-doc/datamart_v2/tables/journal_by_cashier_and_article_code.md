# Table: journal_by_cashier_and_article_code

## DDL

```sql
CREATE TABLE datamart_v2.journal_by_cashier_and_article_code UUID 'c8747c8f-0f77-475a-ba62-5cbd8d393577'
(
    `id` String,
    `transaction_date` Nullable(DateTime64(3)),
    `business_date` Nullable(Date),
    `created_at` Nullable(DateTime64(3)),
    `created_by` Nullable(String),
    `room_number` Nullable(String),
    `original_room_number` Nullable(String),
    `article_text` Nullable(String),
    `article_code` Nullable(String),
    `transaction_account_code` String,
    `article_description` Nullable(String),
    `folio_id` Nullable(String),
    `transaction_type` Nullable(String),
    `category_code` Nullable(String),
    `category_type` Nullable(String),
    `room_type_code` Nullable(String),
    `reference_text` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `confirmation_number` Nullable(String),
    `original_confirmation_number` Nullable(String),
    `package_in_rate_code` Nullable(String),
    `rate_code` Nullable(String),
    `debit` Nullable(Decimal(18, 2)),
    `credit` Nullable(Decimal(18, 2)),
    `property_name` Nullable(String),
    `property_code` Nullable(String),
    `cashier_name` Nullable(String),
    `cashier_code` Nullable(String),
    `guest_name` Nullable(String),
    `quantity` Nullable(Int32),
    `type_of_room` Nullable(String),
    `market_code` Nullable(String),
    `check_no` Nullable(String),
    `currency` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `cashier` Nullable(String),
    `gross_net_ind` String,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 39
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:19
