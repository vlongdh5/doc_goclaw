# Table: folio_with_invoice

## DDL

```sql
CREATE TABLE datamart_v2.folio_with_invoice UUID '5ade4cf6-0709-4fd5-ba12-1fa2edebe7a9'
(
    `e_invoice_id` String,
    `invoice_no` Nullable(String),
    `invoice_date` Nullable(Date),
    `vat_serial` Nullable(String),
    `vat_template` Nullable(String),
    `search_key` Nullable(String),
    `payment_method` Nullable(String),
    `profile_name` Nullable(String),
    `company_name` Nullable(String),
    `address` Nullable(String),
    `tax_no` Nullable(String),
    `email` Nullable(String),
    `description` Nullable(String),
    `reference` Nullable(String),
    `folio_numbers` Nullable(String),
    `confirmation_numbers` Nullable(String),
    `posted_date` Nullable(Date),
    `posted_by` Nullable(String),
    `invoice_status` Nullable(String),
    `vat` Nullable(String),
    `net` Nullable(Decimal(38, 2)),
    `gross` Nullable(Decimal(19, 2)),
    `tax` Nullable(Decimal(19, 2)),
    `fee` Nullable(Decimal(19, 2)),
    `property` Nullable(String),
    `spec20_amount` Nullable(Decimal(19, 2)),
    `spec30_amount` Nullable(Decimal(19, 2)),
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
- **Columns:** 30
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:16
