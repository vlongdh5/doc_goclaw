# Table: cirrus_fnb_transaction

## DDL

```sql
CREATE TABLE datamart_v2.cirrus_fnb_transaction UUID '97e663ee-c00d-42e1-bdc1-356b2d6ef2ca'
(
    `order_detail_id` Nullable(String),
    `business_date` Nullable(Date),
    `property_id` String,
    `property_code` Nullable(String),
    `order_id` String,
    `outlet_id` Nullable(String),
    `outlet_code` Nullable(String),
    `outlet_name` Nullable(String),
    `category_code` Nullable(String),
    `category_name` Nullable(String),
    `number_of_guest` Nullable(Int32),
    `order_start` Nullable(DateTime64(6)),
    `order_end` Nullable(DateTime64(6)),
    `item_code` Nullable(String),
    `item_name` Nullable(String),
    `item_short_name` Nullable(String),
    `net_price` Nullable(Decimal(21, 3)),
    `gross_price` Nullable(Decimal(38, 3)),
    `quantity` Nullable(Decimal(38, 3)),
    `discount` Nullable(Decimal(38, 3)),
    `vin_id_card_number` Nullable(String),
    `vin_id_card_name` Nullable(String),
    `confirmation_number` Nullable(String),
    `total` Nullable(Decimal(38, 3)),
    `outsite` String
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 25
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:13
