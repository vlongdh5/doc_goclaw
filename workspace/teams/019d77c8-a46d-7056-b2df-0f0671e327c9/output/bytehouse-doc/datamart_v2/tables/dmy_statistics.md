# Table: dmy_statistics

## DDL

```sql
CREATE TABLE datamart_v2.dmy_statistics UUID '932b2fbf-9fd2-4a24-9100-d3baf0fb3fb5'
(
    `business_date` Date,
    `market_code` String,
    `market_description` String,
    `property_id` String,
    `organization_id` Nullable(String),
    `resort` Nullable(String),
    `total_rooms` Nullable(Int32),
    `day_stay_rooms` Nullable(UInt64),
    `mtd_stay_rooms` Nullable(UInt64),
    `ytd_stay_rooms` Nullable(UInt64),
    `day_room_revenue` Nullable(Decimal(38, 2)),
    `mtd_room_revenue` Nullable(Decimal(38, 2)),
    `ytd_room_revenue` Nullable(Decimal(38, 2)),
    `day_prs` Nullable(UInt64),
    `mtd_prs` Nullable(UInt64),
    `ytd_prs` Nullable(UInt64),
    `day_adr` Nullable(Decimal(38, 2)),
    `mtd_adr` Nullable(Decimal(38, 2)),
    `ytd_adr` Nullable(Decimal(38, 2)),
    `day_occ_rate` Nullable(Float64),
    `mtd_occ_rate` Nullable(Float64),
    `ytd_occ_rate` Nullable(Float64),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 23
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:15
