# Table: data_feature_usage

## DDL

```sql
CREATE TABLE datamart_v2.data_feature_usage UUID 'f9c21336-e644-4f4f-8130-7890ce8be91a'
(
    `datekey` Nullable(String),
    `property` Nullable(String),
    `module` String,
    `group_name` Nullable(String),
    `type_name` Nullable(String),
    `count` UInt64,
    `date` Nullable(Date)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 7
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:14
