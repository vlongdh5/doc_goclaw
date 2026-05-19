# Table: reservation_statistics

## DDL

```sql
CREATE TABLE datamart_v2.reservation_statistics UUID '4b07303d-8e29-4c5b-bd2d-aa556d74b106'
(
    `id` String,
    `organization_id` Nullable(String),
    `property_id` String,
    `code` Nullable(String),
    `staying_date` Nullable(Date32),
    `market_code` String,
    `total_rooms` Nullable(Int64),
    `stay_rooms` UInt64,
    `person` UInt64,
    `adults` UInt64,
    `children` UInt64,
    `infants` Int64,
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `adr` Float64,
    `stay_rooms_single` UInt64,
    `stay_rooms_multiple` UInt64,
    `occ` Nullable(Float64),
    `single_occ` Nullable(Float64),
    `multi_occ` Nullable(Float64),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 22
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:23
