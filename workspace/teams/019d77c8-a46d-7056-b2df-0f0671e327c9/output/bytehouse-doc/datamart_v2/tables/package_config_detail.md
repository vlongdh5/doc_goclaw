# Table: package_config_detail

## DDL

```sql
CREATE TABLE datamart_v2.package_config_detail UUID 'be2f4f23-3c9b-4112-892e-95a5cd77c25e'
(
    `property_code` Nullable(String),
    `package_code` Nullable(String),
    `package_name` Nullable(String),
    `trx_id` Nullable(String),
    `trx_code` Nullable(String),
    `description` Nullable(String),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `package_type` Nullable(String),
    `calculation_rule` Nullable(String),
    `posting_rhythm` Nullable(String),
    `price_adult` Nullable(Decimal(19, 4)),
    `price_child` Nullable(Decimal(19, 4)),
    `organization_id` Nullable(String),
    `property_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `is_breakfast` Nullable(Int8),
    `is_lunch` Nullable(Int8),
    `is_dinner` Nullable(Int8)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 19
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:21
