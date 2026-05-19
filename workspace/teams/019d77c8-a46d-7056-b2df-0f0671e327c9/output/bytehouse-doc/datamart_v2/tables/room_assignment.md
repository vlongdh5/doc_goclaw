# Table: room_assignment

## DDL

```sql
CREATE TABLE datamart_v2.room_assignment UUID 'ff731bad-ba65-4f0f-9c87-b0875cadbdea'
(
    `id` String,
    `organization_id` Nullable(String),
    `property_id` String,
    `room_type_code` String,
    `room_number` Nullable(String),
    `confirmation_number` String,
    `business_date` Nullable(Date),
    `qty` UInt8,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 9
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:24
