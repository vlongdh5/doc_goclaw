# Table: trx_with_invoice

## DDL

```sql
CREATE TABLE datamart_v2.trx_with_invoice UUID '25209c29-6a92-4fa2-bad9-82e8e6206066'
(
    `id` String,
    `bill_no` Nullable(Int64),
    `confirmation_number` Nullable(String),
    `iti_no` Nullable(String),
    `full_name` Nullable(String),
    `property_name` Nullable(String),
    `room` Nullable(String),
    `checkout_date` Nullable(Date),
    `trxid` String,
    `post_transaction_no` Nullable(Int64),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `arrival_date` Nullable(Date),
    `departure_date` Nullable(Date),
    `business_date` Nullable(Date),
    `e_invoice_status` Nullable(Int8),
    `transaction_account_code` String,
    `posting_text` Nullable(String),
    `amount` Nullable(Decimal(17, 2)),
    `invoice_no` Nullable(String),
    `invoice_date` Nullable(Date),
    `status` Nullable(String),
    `vat_info` Nullable(String),
    `confirmation_numbers` Nullable(String),
    `folio_numbers` Nullable(String),
    `include_exclude` Nullable(Int32),
    `category_type` Nullable(String),
    `category_code` Nullable(String),
    `posting_source` Nullable(String),
    `state` Nullable(Int32),
    `check_no` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `tax_percentage` Nullable(Decimal(5, 2))
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 33
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:25
