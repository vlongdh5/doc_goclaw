# Table: group_package_summary_by_current_date

## DDL

```sql
CREATE TABLE datamart_v2.group_package_summary_by_current_date UUID '7822cc3f-b5f6-496f-8d09-7ca01b54737f'
(
    `date` Nullable(Date32),
    `id` FixedString(16),
    `pax_room` Int64,
    `uuid_id` Nullable(String),
    `property_id` Nullable(String),
    `uuid_room_type_id` Nullable(String),
    `room_type_code` String,
    `quantity` Int16,
    `pickup` Int64,
    `organization_id` Nullable(String),
    `breakfast` Int64,
    `lunch` Int64,
    `dinner` Int64,
    `vap` Int64,
    `saf` Int64,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 16
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:18
