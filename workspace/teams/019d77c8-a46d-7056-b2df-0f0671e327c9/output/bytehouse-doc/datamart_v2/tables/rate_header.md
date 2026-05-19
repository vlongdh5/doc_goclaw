# Table: rate_header

## DDL

```sql
CREATE TABLE datamart_v2.rate_header UUID 'a611c271-da0a-4047-859f-75c1adec21c0'
(
    `property_code` Nullable(String),
    `rate_code` Nullable(String),
    `property_id` Nullable(String),
    `rate_name` Nullable(String),
    `rate_type` String,
    `last_generate_time` Nullable(DateTime64(3)),
    `begin_sell_date` Nullable(DateTime64(3)),
    `end_sell_date` Nullable(DateTime64(3)),
    `day_use` Nullable(String),
    `market_code` String,
    `source_code` String,
    `min_los` Nullable(Int32),
    `max_los` Nullable(Int32),
    `min_adv` Nullable(Int32),
    `max_adv` Nullable(Int32),
    `cancellation_policy` String,
    `parent_rate` String,
    `package_codes` String,
    `room_types` Nullable(String)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 19
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:22
