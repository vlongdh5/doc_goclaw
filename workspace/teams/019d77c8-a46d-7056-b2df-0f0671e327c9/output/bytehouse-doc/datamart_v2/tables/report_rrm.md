# Table: report_rrm

## DDL

```sql
CREATE TABLE datamart_v2.report_rrm UUID '95dc79ca-54be-4b69-b7aa-4521027f1d47'
(
    `type` String,
    `property_id` Nullable(String),
    `property_code` Nullable(String),
    `room_class` Nullable(String),
    `room_type_code` Nullable(String),
    `staying_date` Nullable(Date),
    `booking` Nullable(String),
    `booking_status` Nullable(String),
    `adults` Int64,
    `children` Int64,
    `allotment_code` Nullable(String),
    `market_code` Nullable(String),
    `market_segment` Nullable(String),
    `nationality` Nullable(String),
    `geo_nationality` Nullable(String),
    `rate_code` Nullable(String),
    `agent_name` Nullable(String),
    `company_name` Nullable(String),
    `room_night` Int64,
    `room_revenue` Decimal(38, 2),
    `fb_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `promotion_code` Nullable(String),
    `sub_promotion_code` Nullable(String),
    `created_at` Nullable(DateTime64(3)),
    `room_number` String,
    `itinerary_number` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `created_at_7utc` Nullable(DateTime('Asia/Bangkok'))
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 29
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:23
