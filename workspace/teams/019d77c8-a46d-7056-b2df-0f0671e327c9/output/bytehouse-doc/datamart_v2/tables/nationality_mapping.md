# Table: nationality_mapping

## DDL

```sql
CREATE TABLE datamart_v2.nationality_mapping UUID '1b1df1c1-2102-475a-b00f-5add7f739176'
(
    `nation_group_code` Int64,
    `nation_group` String,
    `nation_code` String,
    `nationality` String,
    `short_nation` String,
    `org_id` String
)
ENGINE = CnchMergeTree
PRIMARY KEY nation_code
ORDER BY nation_code
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:21
