# Table: block_by_cutoff_date

## DDL

```sql
CREATE TABLE datamart_v2.block_by_cutoff_date UUID 'e8ddaf22-6724-4384-9361-ac6cf0999eca'
(
    `id` String,
    `property` Nullable(String),
    `date` Nullable(Date32),
    `block_code` String,
    `block_name` Nullable(String),
    `block_status` Nullable(String),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `room_type` String,
    `original` Nullable(Int64),
    `current` Int64,
    `pickup` Int64,
    `available` Int64,
    `cutoff_date` Nullable(Date32),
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
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:13
