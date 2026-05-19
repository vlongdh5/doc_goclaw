# Table: market_segment

## DDL

```sql
CREATE TABLE datamart_v2.market_segment UUID 'bebc887d-9c02-4d2f-bdd6-59502bbfe242'
(
    `market_group_code` Int64,
    `market_group` String,
    `market_code` String,
    `market_segment` String,
    `short_market` String,
    `market_type` String
)
ENGINE = CnchMergeTree
PRIMARY KEY market_code
ORDER BY market_code
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:20
