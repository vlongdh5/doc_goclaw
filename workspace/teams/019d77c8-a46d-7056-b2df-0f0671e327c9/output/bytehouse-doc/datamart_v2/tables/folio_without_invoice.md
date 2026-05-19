# Table: folio_without_invoice

## DDL

```sql
CREATE TABLE datamart_v2.folio_without_invoice UUID '76550704-575a-49a7-99de-cc295821c9ef'
(
    `id` String,
    `arrival_date` Nullable(Date),
    `bill_no` Nullable(Int64),
    `business_date` Nullable(Date),
    `checkout_date` Nullable(Date),
    `confirmation_number` Nullable(String),
    `departure_date` Nullable(Date),
    `e_invoice_status` Nullable(Int8),
    `full_name` Nullable(String),
    `gross_amount` Nullable(Decimal(38, 2)),
    `net_amount` Nullable(Decimal(38, 2)),
    `organization_id` Nullable(String),
    `prop_id` Nullable(String),
    `property_id` Nullable(String),
    `property_name` Nullable(String),
    `room` Nullable(String),
    `service_charge` Nullable(Decimal(38, 2)),
    `tax_address` Nullable(String),
    `tax_code` Nullable(String),
    `tax_ttdb` Nullable(Decimal(38, 2)),
    `tax` Nullable(Decimal(38, 2)),
    `ttdb` String,
    `vat` String,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 24
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:16
