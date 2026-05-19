# Table: zero_room_rate

## DDL

```sql
CREATE TABLE datamart_v2.zero_room_rate UUID '8f0c8728-3f1b-4b08-8133-3dd4d2056600'
(
    `reservation_snapshot_id` String,
    `room_no` Nullable(String),
    `name` Nullable(String),
    `title` Nullable(String),
    `prs` Nullable(Int64),
    `ratecode` Nullable(String),
    `market_code` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `balance` Nullable(Decimal(19, 5)),
    `room_type` String,
    `company` String,
    `agent` String,
    `comment` Nullable(String),
    `confirmation_number` String,
    `itinerary_number` String,
    `code` Nullable(String),
    `biz_date_snapshot_at` Nullable(Date),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 21
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:26
