# Table: pro_room_status_in_daily_forecast

## DDL

```sql
CREATE TABLE datamart_v2.pro_room_status_in_daily_forecast UUID 'f71d1bc6-7a96-4ee6-b77a-320d37db67c6'
(
    `organizationId` Nullable(String),
    `propertyId` Nullable(String),
    `roomClassId` Nullable(String),
    `roomclasscode` Nullable(String),
    `room_total` UInt64,
    `room_OOO` UInt64,
    `room_OOS` UInt64,
    `room_dirty` UInt64,
    `room_clean` UInt64,
    `room_pickup` UInt64,
    `room_inspected` UInt64
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 11
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:22
