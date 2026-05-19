# Table: stg__group_pickup_tmp

## DDL

```sql
CREATE TABLE datamart_v2.stg__group_pickup_tmp UUID 'f2598d12-af40-46e2-8e5f-d723f682610d'
(
    `id` String,
    `allotment_id` FixedString(16),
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
    `zone` Nullable(String),
    `allotted` Nullable(Float64),
    `property_id` String,
    `organization_id` Nullable(String),
    `pickup` Int64
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:25
