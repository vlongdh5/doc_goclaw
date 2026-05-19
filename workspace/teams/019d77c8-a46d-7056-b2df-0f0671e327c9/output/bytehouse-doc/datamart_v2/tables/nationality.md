# Table: nationality

## DDL

```sql
CREATE TABLE datamart_v2.nationality UUID '3fd88a66-7ed7-4aeb-aec8-45b8a3dcaf7b'
(
    `id` String,
    `arrival_date` Nullable(Date),
    `confirmation_no` String,
    `guest_full_name` Nullable(String),
    `guest_name_id` Nullable(String),
    `country` Nullable(String),
    `country_desc` Nullable(String),
    `nationality` Nullable(String),
    `nationality_desc` Nullable(String),
    `code` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 11
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:21
