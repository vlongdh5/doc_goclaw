# Table: cirrus_fnb_payment

## DDL

```sql
CREATE TABLE datamart_v2.cirrus_fnb_payment UUID '2858ea18-2ac0-49c0-89cf-3a0a4cfbb26a'
(
    `property_id` String,
    `property_code` Nullable(String),
    `business_date` Nullable(Date),
    `order_id` String,
    `order_payment_id` Nullable(String),
    `payment_method` Nullable(Int32),
    `payment_method_name` Nullable(String),
    `deposit` Nullable(Decimal(21, 3)),
    `change_amount` Nullable(Decimal(21, 3)),
    `tip` Nullable(Decimal(21, 3)),
    `payment` Nullable(Decimal(38, 3))
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 11
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:13
