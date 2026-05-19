# Table: folio_detail

## DDL

```sql
CREATE TABLE datamart_v2.folio_detail UUID '404783d6-9701-4861-9ac6-250de81b15b6'
(
    `gen_date` Date,
    `folio_no` Nullable(Int64),
    `business_date` Date,
    `room_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `ta_rec_loc` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `status` String,
    `guestname` Nullable(String),
    `folio_name` Nullable(String),
    `profile_type` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `transaction_account_code` Nullable(String),
    `debit` Decimal(18, 2),
    `credit` Decimal(18, 2),
    `sum_debit` Decimal(38, 2),
    `sum_credit` Decimal(38, 2),
    `posting_text` Nullable(String),
    `itinerary_number` String,
    `alias_name` String,
    `ar_number` String,
    `code` Nullable(String),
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
- **Columns:** 26
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:16
