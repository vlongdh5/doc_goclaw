# Table: manager_flash_tmp

## DDL

```sql
CREATE TABLE datamart_v2.manager_flash_tmp UUID '626900b8-4d0c-43ae-9599-2b43a271f69e'
(
    `id` Nullable(String),
    `organization_id` Nullable(String),
    `resort` Nullable(String),
    `property_id` Nullable(String),
    `room_class` Nullable(String),
    `type_of_room` Nullable(String),
    `total_rooms_in_hotel` Nullable(Int64),
    `business_date` Date,
    `out_of_order_rooms` UInt64,
    `out_of_service_rooms` UInt64,
    `total_rooms_in_hotel_minus_ooo_rooms` Int64,
    `canceled_reservations_for_today` UInt64,
    `reservations_cancellations_made_today` UInt64,
    `reservations_made_today` UInt64,
    `payment` Decimal(38, 2),
    `arrival_rooms_for_tomorrow` UInt64,
    `arrival_persons_for_tomorrow` Int64,
    `rooms_occupied` UInt64,
    `stay_room_converted` Int64,
    `available_rooms` Int64,
    `available_rooms_minus_ooo_rooms` Int64,
    `complimentary_rooms` UInt64,
    `house_use_rooms` UInt64,
    `complimentary` UInt64,
    `rooms_occupied_minus_complimentary` Int64,
    `rooms_occupied_minus_house_use` Int64,
    `rooms_occupied_minus_complimentary_and_house_use` Int64,
    `day_use_rooms` UInt64,
    `adults` Int64,
    `children` Int64,
    `total_persons` Int64,
    `stay_adults` UInt64,
    `stay_children` UInt64,
    `stay_persons` UInt64,
    `individual_persons` Int64,
    `block_persons` Int64,
    `vip_persons` UInt64,
    `individual_rooms` UInt64,
    `block_rooms` UInt64,
    `company_rooms` UInt64,
    `travel_agent_rooms` UInt64,
    `arrival_rooms` UInt64,
    `arrival_persons` Int64,
    `actual_arrival_rooms` UInt64,
    `actual_arrival_persons` UInt64,
    `departure_rooms` UInt64,
    `departure_persons` UInt64,
    `individual_departure_rooms` UInt64,
    `individual_departure_persons` UInt64,
    `no_show_rooms` UInt64,
    `no_show_persons` Int64,
    `room_revenue` Decimal(38, 2),
    `fnb_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `block_revenue` Decimal(38, 2),
    `block_room_revenue` Decimal(38, 2),
    `individual_revenue` Decimal(38, 2),
    `individual_room_revenue` Decimal(38, 2),
    `departure_rooms_for_tomorrow` UInt64,
    `departure_persons_for_tomorrow` Int64,
    `processing_time` DateTime('Asia/Bangkok')
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 62
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:20
