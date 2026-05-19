# Table: rate_detail

## DDL

```sql
CREATE TABLE datamart_v2.rate_detail UUID '5b8502fb-f7f5-4e65-8443-50716ac83315'
(
    `rate_code` Nullable(String),
    `begin_date` Nullable(Date),
    `end_date` Nullable(Date32),
    `weekdays` Nullable(String),
    `room_types` String,
    `adult_1` Nullable(Decimal(38, 4)),
    `adult_2` Nullable(Decimal(38, 4)),
    `adult_3` Nullable(Decimal(38, 4)),
    `adult_4` Nullable(Decimal(38, 4)),
    `adult_5` Nullable(Decimal(38, 4)),
    `adult_6` Nullable(Decimal(38, 4)),
    `adult_e` Nullable(Decimal(38, 4)),
    `child_1` Nullable(Decimal(38, 4)),
    `child_2` Nullable(Decimal(38, 4)),
    `child_3` Nullable(Decimal(38, 4)),
    `child_4` Nullable(Decimal(38, 4)),
    `child_e` Nullable(Decimal(38, 4)),
    `processing_time` DateTime('Asia/Bangkok'),
    `property_id` Nullable(String)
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
