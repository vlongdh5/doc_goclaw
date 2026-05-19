# Table: block_info_2

## DDL

```sql
CREATE TABLE datamart_v2.block_info_2 UUID '03ea8ffb-e140-4b8a-8c33-105e5c0e0332'
(
    `block_id` String,
    `property` Nullable(String),
    `allotment_date` Nullable(Date32),
    `block_code` String,
    `block_name` Nullable(String),
    `block_status` Nullable(String),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `room_type` Nullable(String),
    `original` Nullable(Int64),
    `current` Int64,
    `pickup` Int64,
    `available` Int64,
    `cutoff_date` Nullable(Date32),
    `cut_off_day` Nullable(Int32),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `rate_code` Nullable(String),
    `agent_name` Nullable(String),
    `agent_code` Nullable(Int64),
    `company_name` Nullable(String),
    `company_code` Nullable(Int64),
    `market` Nullable(String),
    `source` Nullable(String),
    `rate1` Decimal(38, 4),
    `room_revenue` Decimal(38, 4),
    `total_revenue` Decimal(38, 4),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:13
