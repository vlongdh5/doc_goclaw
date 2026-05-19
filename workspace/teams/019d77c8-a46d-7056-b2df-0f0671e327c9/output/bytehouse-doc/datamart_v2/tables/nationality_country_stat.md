# Table: nationality_country_stat

## DDL

```sql
CREATE TABLE datamart_v2.nationality_country_stat UUID 'f0983ca0-cb82-441b-8ae9-b09db7d26e28'
(
    `business_date` Nullable(Date),
    `resort` Nullable(String),
    `room_type` Nullable(String),
    `resv_name_id` Nullable(String),
    `trunc_begin_date` Nullable(Date),
    `full_name` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `trunc_end_date` Nullable(Date),
    `country` Nullable(String),
    `nationality` String,
    `primary_yn` String,
    `arr_rooms` UInt8,
    `arr_persons` UInt8,
    `stay_rooms` UInt8,
    `stay_persons` UInt8,
    `country_name` Nullable(String),
    `nationality_name` Nullable(String),
    `id` String,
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
