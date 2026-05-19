# Table: noshow

## DDL

```sql
CREATE TABLE datamart_v2.noshow UUID 'c4ce3cc2-1b46-4e88-9427-909552032b23'
(
    `id` Nullable(String),
    `room` Nullable(String),
    `confirmation_number` String,
    `name` Nullable(String),
    `travel_agent_company` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `room_type_code` String,
    `rate_code` Nullable(String),
    `rate_amount` Decimal(38, 4),
    `night` UInt8,
    `payment` String,
    `potential_revenue` Decimal(38, 4),
    `deposit` Decimal(38, 5),
    `property` Nullable(String),
    `business_date` Nullable(Date),
    `prof_profile_type` Nullable(String),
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
- **Columns:** 20
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:21
