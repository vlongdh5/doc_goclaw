# Table: cirrus_otb_snapshot

## DDL

```sql
CREATE TABLE datamart_v2.cirrus_otb_snapshot UUID 'cfc9b13a-2c8b-4f14-a428-adeed1126520'
(
    `business_date` Date,
    `resort` Nullable(String),
    `event_type` String,
    `event_id` String,
    `considered_date` Nullable(Date32),
    `allotment_header_id` Nullable(String),
    `room_category` String,
    `room_class` Nullable(String),
    `market_code` Nullable(String),
    `source_code` Nullable(String),
    `rate_code` Nullable(String),
    `region_code` String,
    `group_id` String,
    `resv_type` String,
    `resv_inv_type` Nullable(String),
    `pseudo_room_yn` String,
    `arr_rooms` UInt8,
    `adults` Nullable(Int64),
    `children` Int32,
    `dep_rooms` UInt8,
    `no_rooms` Nullable(Int32),
    `oo_rooms` UInt8,
    `os_room` UInt8,
    `gross_rate` Nullable(Decimal(19, 4)),
    `remaining_block_rooms` Nullable(Int32),
    `pickedup_block_rooms` Nullable(Int32),
    `single_occupancy` Nullable(Int32),
    `multiple_occupancy` Nullable(Int32),
    `arr_persons` Int64,
    `dep_persons` Int64,
    `day_use_rooms` UInt8,
    `day_use_persons` Int64,
    `resv_status` Nullable(String),
    `day_use_yn` String,
    `net_room_revenue` Decimal(38, 2),
    `extra_revenue` Decimal(38, 2),
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `non_revenue` Decimal(38, 2),
    `room_revenue_tax` Decimal(38, 2),
    `food_revenue_tax` Decimal(38, 2),
    `other_revenue_tax` Decimal(38, 2),
    `total_revenue_tax` Decimal(38, 2),
    `non_revenue_tax` Decimal(38, 2),
    `quantity` UInt8,
    `trunc_begin_date` Nullable(Date32),
    `trunc_end_date` Nullable(Date32),
    `business_date_created` Nullable(DateTime64(3)),
    `sys_date_created` DateTime64(3),
    `sys_date_modified` Nullable(DateTime64(3)),
    `booked_room_category` String,
    `room_type` Nullable(String),
    `rm_type_charge` Nullable(String),
    `gender` Nullable(String),
    `city` Nullable(String),
    `postal_code` Nullable(String),
    `vip` Nullable(String),
    `res_insert_source` Nullable(String),
    `company_id` Nullable(String),
    `agent_id` Nullable(String),
    `source_profile_id` Nullable(String),
    `country` Nullable(String),
    `nationality` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 67
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:13
