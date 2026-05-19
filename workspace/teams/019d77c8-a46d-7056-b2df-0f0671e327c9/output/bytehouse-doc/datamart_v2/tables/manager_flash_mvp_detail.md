# Table: manager_flash_mvp_detail

## DDL

```sql
CREATE TABLE datamart_v2.manager_flash_mvp_detail UUID 'e89d84ef-dfe2-4e2c-86d9-afe49bd55243'
(
    `property_id` Nullable(String),
    `business_date` Nullable(Date32),
    `room_class` String,
    `room_type` Nullable(String),
    `allotment_code` Nullable(String),
    `resv_name_id` Nullable(String),
    `resv_status` Nullable(String),
    `market_code` Nullable(String),
    `source_code` Nullable(String),
    `rate_code` Nullable(String),
    `agent` Nullable(String),
    `company` Nullable(String),
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `room` String,
    `room_real` String,
    `is_parent` String,
    `has_child` Nullable(String),
    `stay_room_villa` Int64,
    `stay_adults` Int64,
    `stay_children` Int64,
    `id` String
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 24
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:20
