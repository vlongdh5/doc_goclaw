# Table: mvp_fb_statistics_detail

## DDL

```sql
CREATE TABLE datamart_v2.mvp_fb_statistics_detail UUID 'cb1c93cc-da3b-40da-9a78-7f9f9888b075'
(
    `property_id` String,
    `business_date` Nullable(Date),
    `id` String,
    `transaction_account_id` Nullable(String),
    `transaction_account_code` String,
    `amount` Nullable(Decimal(17, 2)),
    `original_confirmation_number` Nullable(String),
    `transaction_type` Nullable(String),
    `generate_type` Nullable(String),
    `posting_source` Nullable(String),
    `fb_type` Nullable(String),
    `outlet_code` Nullable(String),
    `outlet_name` Nullable(String),
    `check_no` Nullable(String),
    `cover` Nullable(Int32),
    `ticket` Nullable(UInt8),
    `period` Nullable(String),
    `is_inhouse` UInt8,
    `rate_code` Nullable(String),
    `rate_type` String,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 21
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:21
