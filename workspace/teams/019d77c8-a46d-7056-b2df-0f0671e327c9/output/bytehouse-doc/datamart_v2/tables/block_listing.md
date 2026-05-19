# Table: block_listing

## DDL

```sql
CREATE TABLE datamart_v2.block_listing UUID 'afa588c5-f543-49fb-82db-b1984fb4ec38'
(
    `id` String,
    `property` Nullable(String),
    `created_date` Date,
    `creator` String,
    `block_code` String,
    `block_name` Nullable(String),
    `block_status` Nullable(String),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `market` Nullable(String),
    `rate` Nullable(String),
    `room` Int64,
    `available_rooms` Int64,
    `avg` Nullable(Float64),
    `total_amount` Nullable(Float64),
    `cut_off_date` Nullable(Date32),
    `agent_name` Nullable(String),
    `agent_code` Nullable(Int64),
    `company_name` Nullable(String),
    `company_code` Nullable(Int64),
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
- **Columns:** 23
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:13
