# Table: vinid_transaction_details

## DDL

```sql
CREATE TABLE datamart_v2.vinid_transaction_details UUID 'bc2233c6-158a-4b8e-b418-a774ac0842e3'
(
    `message` Nullable(String),
    `guest_first_name` Nullable(String),
    `guest_full_name` Nullable(String),
    `guest_last_name` Nullable(String),
    `profile_id` Nullable(String),
    `amount` Nullable(Decimal(17, 2)),
    `business_date` Nullable(Date),
    `created_by` Nullable(String),
    `confirmation_number` Nullable(String),
    `created_at` Nullable(DateTime64(3)),
    `transaction_id` String,
    `is_wrapper` Nullable(Int8),
    `original_room_number` Nullable(String),
    `room_number` Nullable(String),
    `transaction_account_code` String,
    `transaction_date` Nullable(DateTime64(3)),
    `transaction_ref_id` Nullable(String),
    `property_code` Nullable(String),
    `property_id` Nullable(String),
    `property_name` Nullable(String),
    `organization_id` Nullable(String),
    `reservation_id` Nullable(String),
    `card_name` Nullable(String),
    `card_id` Nullable(String),
    `vin_invoice_no` Nullable(String),
    `vinclub_card_name` Nullable(String),
    `vinclub_card_id` Nullable(String),
    `vinclub_invoice_no` Nullable(String),
    `id` String,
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
- **Extracted:** 2026-04-19 13:04:26
