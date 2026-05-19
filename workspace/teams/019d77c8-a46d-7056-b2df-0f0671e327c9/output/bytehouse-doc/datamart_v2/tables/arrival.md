# Table: arrival

## DDL

```sql
CREATE TABLE datamart_v2.arrival UUID '45b74332-0631-4772-8f8c-46501fa6602a'
(
    `id` Nullable(String),
    `confirmation_number` String,
    `itinerary_number` String,
    `arrival_date` Date,
    `departure_date` Date,
    `actual_check_in_date` Nullable(DateTime64(6)),
    `actual_check_out_date` Nullable(DateTime64(6)),
    `adults` Int32,
    `child` Int32,
    `inf` Int32,
    `noroom` UInt8,
    `inventory_name` Nullable(String),
    `inventory_qty` Int32,
    `inventory_start_date` Nullable(DateTime64(6)),
    `inventory_end_date` Nullable(DateTime64(6)),
    `special_request` Nullable(String),
    `comment` Nullable(String),
    `area` Nullable(String),
    `room_type_code` String,
    `resv_status` String,
    `guest_name` String,
    `guest_status` Nullable(String),
    `rate_code` Nullable(String),
    `rate_amount` Nullable(Decimal(19, 4)),
    `block_code` Nullable(String),
    `code` Nullable(String),
    `vip_code` Nullable(String),
    `ta_com_name` Nullable(String),
    `room_number` Nullable(String),
    `profile_type` Nullable(String),
    `staying_date` Nullable(Date),
    `eta` Nullable(String),
    `etd` Nullable(String),
    `src_confirmation_number` Nullable(String),
    `health_declaration_code` Nullable(String),
    `fix_charge_amount` Nullable(Decimal(38, 2)),
    `property_id` String,
    `organization_id` Nullable(String),
    `room_status` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 40
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:12
