# Table: block_info

## DDL

```sql
CREATE TABLE datamart_v2.block_info UUID '28dfa4d5-613f-4925-98d1-c45e31eb6706'
(
    `id` String,
    `property` Nullable(String),
    `block_code` String,
    `block_name` Nullable(String),
    `rate_code` Nullable(String),
    `agent_name` Nullable(String),
    `agent_code` Nullable(Int64),
    `company_name` String,
    `company_code` Nullable(Int64),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `market` Nullable(String),
    `source` Nullable(String),
    `block_status` Nullable(String),
    `allotment_date` Nullable(Date),
    `room_type` Nullable(String),
    `original` Int64,
    `current` Int64,
    `pickup` Int64,
    `available` Int64,
    `rate1` Decimal(38, 4),
    `rate2` Nullable(Decimal(38, 6)),
    `rate3` Nullable(Decimal(38, 6)),
    `rate4` Nullable(Decimal(38, 6)),
    `room_revenue` Decimal(38, 4),
    `total_revenue` Decimal(38, 4),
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
- **Columns:** 29
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:13
