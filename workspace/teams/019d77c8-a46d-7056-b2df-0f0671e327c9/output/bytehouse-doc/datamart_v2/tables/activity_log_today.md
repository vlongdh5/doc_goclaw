# Table: activity_log_today

## DDL

```sql
CREATE TABLE datamart_v2.activity_log_today UUID '918d9730-c831-4edc-9b55-7d3f620ac35e'
(
    `log_date` Date,
    `created_at` DateTime64(3),
    `description` Nullable(String),
    `activity_group_code` Nullable(String),
    `activity_group_name` Nullable(String),
    `activity_type_code` Nullable(String),
    `activity_type_name` Nullable(String),
    `id` String,
    `full_name` Nullable(String),
    `execution_time` Int64,
    `activity_group_id` Int32,
    `activity_type_id` Int32,
    `modified_at` Nullable(DateTime64(3)),
    `created_by` Nullable(String),
    `modified_by` Nullable(String),
    `confirmation_no` Nullable(String),
    `room_number` Nullable(String),
    `email` Nullable(String),
    `category` Nullable(String),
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
- **Columns:** 22
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:12
