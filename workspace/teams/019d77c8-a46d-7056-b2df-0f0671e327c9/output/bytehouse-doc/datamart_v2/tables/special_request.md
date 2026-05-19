# Table: special_request

## DDL

```sql
CREATE TABLE datamart_v2.special_request UUID 'ed7a6e59-aca3-46de-afb5-28c9236610d8'
(
    `id` String,
    `confirmation` String,
    `name` String,
    `room_no` Nullable(String),
    `room_type` String,
    `adults` Int64,
    `children` Int64,
    `nights` Int64,
    `company` Nullable(String),
    `travel_agent` Nullable(String),
    `arr_date` Date,
    `dep_date` Date,
    `specials_code` Nullable(String),
    `special_description` Nullable(String),
    `property` Nullable(String),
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
- **Extracted:** 2026-04-19 13:04:25
