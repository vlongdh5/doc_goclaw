# Table: dim_date_agg

## DDL

```sql
CREATE TABLE datamart_v2.dim_date_agg UUID '13235fbb-de64-4a9e-909a-2de180f51afe'
(
    `date_day` Date,
    `filter` String
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 2
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:15
