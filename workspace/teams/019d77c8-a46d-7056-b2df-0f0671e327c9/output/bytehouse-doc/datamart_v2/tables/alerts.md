# Table: alerts

## DDL

```sql
CREATE TABLE datamart_v2.alerts UUID '394063d1-a473-4999-92e2-1efc4b3efdd4'
(
    `id` String,
    `conf_no` String,
    `room_no` Nullable(String),
    `name` String,
    `arr_date` Date,
    `dep_date` Date,
    `room_type` String,
    `alert_area` String,
    `alert_code` String,
    `alert_description` String,
    `property` Nullable(String),
    `created_at` DateTime64(3),
    `created_by` String,
    `modified_at` Nullable(DateTime64(3)),
    `modified_by` String,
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
- **Columns:** 18
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:12
