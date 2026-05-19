# View: v_resv_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_resv_forecast UUID '5b0d3531-50fc-468e-b232-7c24b7267b61'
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
AS SELECT
    otb.*,
    h.numberOfRooms AS TotalRooms,
    otb.NumberofRooms / h.numberOfRooms AS OccPercent,
    otb.MultipleOcc / h.numberOfRooms AS MultipleOccPercent
FROM
(
    SELECT
        toDate(considered_date) AS StayDate,
        room_class AS RoomClass,
        room_type AS RoomType,
        coalesce(market_code, '') AS MarketCode,
        coalesce(source_code, '') AS SourceCode,
        resv_type AS ReservationType,
        resv_status AS ReservationStatus,
        rate_code AS RateCode,
        multiIf(resv_inv_type = 'D', 'Deduct', 'Non-Deduct') AS Include,
        allotment_header_id AS Block,
        coalesce(country, '') AS Country,
        resort AS Property,
        event_type AS Type,
        property_id,
        sum(net_room_revenue) / sum(nullIf(no_rooms, 0)) AS ADR,
        sum(net_room_revenue) AS RoomRevenue,
        sum(gross_rate) AS GrossRate,
        sum(arr_rooms) AS ArrivalRooms,
        sum(no_rooms) AS NumberofRooms,
        sum(coalesce(adults, 0) + coalesce(children, 0)) AS NumberofGuests,
        sum(single_occupancy) AS SingleOcc,
        sum(multiple_occupancy) AS MultipleOcc
    FROM datamart_v2.cirrus_otb_today
    WHERE business_date = today()
    GROUP BY
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        11,
        12,
        13,
        14
) AS otb
INNER JOIN vp_prod_pms_property.pro_hotel AS h ON otb.property_id = h.id
WHERE h.isDeleted = 0
```

## Metadata

- **Engine:** View
- **Columns:** 25
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:46
