# Table: group_pickup

## DDL

```sql
CREATE TABLE datamart_v2.group_pickup UUID 'c01fa2b4-920a-4209-9b91-6a462aa324c6'
(
    `allotment_id` Nullable(String),
    `property_code` Nullable(String),
    `allotment_code` Nullable(String),
    `allotment_name` Nullable(String),
    `agent_code` Nullable(String),
    `agent_id` Nullable(String),
    `company_code` String,
    `company_id` String,
    `rate_code` Nullable(String),
    `guarantee_code` String,
    `description` Nullable(String),
    `booking_status` Nullable(String),
    `begin_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `market_code` String,
    `channel` String,
    `source_code` String,
    `owner` String,
    `cutoff_days` Nullable(Int16),
    `cutoff_date` Nullable(Date32),
    `allotment_date` Date,
    `week_day` String,
    `zone` String,
    `allotted` Nullable(Float64),
    `property_id` String,
    `organization_id` Nullable(String),
    `pickup` Int64,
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
- **Extracted:** 2026-04-19 13:04:18
