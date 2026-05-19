# Table: birthday

## DDL

```sql
CREATE TABLE datamart_v2.birthday UUID '651a2aa4-b645-45db-aad2-2d896c22fa15'
(
    `id` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `room_type_code` String,
    `resv_status` String,
    `guest_name` String,
    `guest_status` Nullable(String),
    `code` Nullable(String),
    `vip_code` Nullable(String),
    `country` Nullable(String),
    `dob` Nullable(Date32),
    `day` Nullable(UInt8),
    `month` Nullable(UInt8),
    `ta_com_name` Nullable(String),
    `room_number` Nullable(String),
    `profile_type` Nullable(String),
    `confirmation_number` String,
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
- **Columns:** 20
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:13
