# Table: exchange_report

## DDL

```sql
CREATE TABLE datamart_v2.exchange_report UUID '07497c58-39ba-4ca7-9262-2f3e75c02b67'
(
    `id` String,
    `code` Nullable(String),
    `business_date` Nullable(Date),
    `cashier` Nullable(String),
    `original_currency` Nullable(String),
    `original_amount` Nullable(Decimal(18, 4)),
    `amount_vnd` Nullable(Decimal(18, 2)),
    `reference_text` Nullable(String),
    `original_confirmation_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `original_room_number` Nullable(String),
    `organization_id` Nullable(String),
    `property_id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 14
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:15
