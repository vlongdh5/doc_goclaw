# Table: ar_netoff

## DDL

```sql
CREATE TABLE datamart_v2.ar_netoff UUID 'de52c56e-5105-42fa-b9a8-319c59fe82d4'
(
    `account_number` Nullable(String),
    `account_name` Nullable(String),
    `batch_id` Nullable(String),
    `payment_note` Nullable(String),
    `batch_no` Nullable(Int32),
    `batch_date` Nullable(DateTime64(3)),
    `batch_reference_note` Nullable(String),
    `invoice_date` Nullable(Date),
    `invoice_no` Nullable(String),
    `card_number` Nullable(String),
    `confirmation_no` Nullable(String),
    `main_guest_name` Nullable(String),
    `folio_no` Nullable(String),
    `ta_rec_loc` Nullable(String),
    `transaction_number` Nullable(Int64),
    `transaction_code` Nullable(String),
    `amount` Nullable(Decimal(24, 4)),
    `property_code` Nullable(String),
    `transaction_name` Nullable(String),
    `date_created` Nullable(DateTime64(3)),
    `status` String,
    `id` String,
    `property_id` Nullable(String),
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
- **Extracted:** 2026-04-19 13:04:12
