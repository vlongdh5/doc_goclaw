# Table: data_reservation_status_03102025_04102025

## DDL

```sql
CREATE TABLE datamart_v2.data_reservation_status_03102025_04102025 UUID '9beef184-9387-4977-ad2d-35a219bc0f96'
(
    `ConfirmationNumber` Int64,
    `Status` String,
    `PrevStatus` String,
    `Balance` Nullable(Float64),
    `total_payment` Float64,
    `total_charge` Float64
)
ENGINE = CnchMergeTree
PRIMARY KEY ConfirmationNumber
ORDER BY ConfirmationNumber
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
COMMENT '03102025 04102025 mvp nha trang '
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:14
