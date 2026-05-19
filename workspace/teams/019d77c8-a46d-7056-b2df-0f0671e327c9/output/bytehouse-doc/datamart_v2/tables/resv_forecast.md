# Table: resv_forecast

## DDL

```sql
CREATE TABLE datamart_v2.resv_forecast UUID 'e6fd8283-bb0c-4cf7-ae58-f1f1a331cc39'
(
    `StayDate` Nullable(Date),
    `RoomClass` Nullable(String),
    `RoomType` Nullable(String),
    `MarketCode` String,
    `SourceCode` String,
    `ReservationType` String,
    `ReservationStatus` Nullable(String),
    `RateCode` Nullable(String),
    `Include` String,
    `Block` Nullable(String),
    `Country` String,
    `Property` Nullable(String),
    `Type` String,
    `property_id` Nullable(String),
    `ADR` Nullable(Decimal(38, 2)),
    `RoomRevenue` Decimal(38, 2),
    `GrossRate` Nullable(Decimal(38, 4)),
    `ArrivalRooms` UInt64,
    `NumberofRooms` Nullable(Int64),
    `NumberofGuests` Int64,
    `SingleOcc` Nullable(Int64),
    `MultipleOcc` Nullable(Int64),
    `TotalRooms` Nullable(Int32),
    `OccPercent` Nullable(Float64),
    `MultipleOccPercent` Nullable(Float64)
)
ENGINE = CnchMergeTree
ORDER BY tuple()
SETTINGS cnch_vw_write = 'vw-3000550035-vinhms', storage_policy = 'cnch_default_hdfs', index_granularity = 8192
```

## Metadata

- **Engine:** CnchMergeTree
- **Columns:** 25
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:23
