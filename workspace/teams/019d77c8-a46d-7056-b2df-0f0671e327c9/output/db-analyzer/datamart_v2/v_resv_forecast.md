# View: v_resv_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_resv_forecast UUID '5b0d3531-50fc-468e-b232-7c24b7267b61'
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
    GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14
) AS otb
INNER JOIN vp_prod_pms_property.pro_hotel AS h ON otb.property_id = h.id
WHERE h.isDeleted = 0
```

## CTE Analysis

- **CTEs:** 0 (inline subquery: otb)

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| otb | datamart_v2 | cirrus_otb_today |
| h | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | cirrus_otb_today (otb) | pro_hotel (h) | INNER | otb.property_id = h.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 1
- **LEFT:** 0
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1
- **Max Chain Depth:** 1

## Special Patterns

- **Inline subquery:** otb aggregates from cirrus_otb_today (business_date = today())
- **Computed columns:** TotalRooms (from pro_hotel), OccPercent = NumberofRooms / numberOfRooms, MultipleOccPercent = MultipleOcc / numberOfRooms
- **Aggregation:** 10 sum() columns in otb subquery
- **Filter:** h.isDeleted = 0
- **Multi-Database:** 2 databases (datamart_v2, vp_prod_pms_property)

## Validation Queries

```sql
-- JOIN 1: cirrus_otb_today INNER JOIN pro_hotel
SELECT cot.property_id, h.id FROM datamart_v2.cirrus_otb_today cot INNER JOIN vp_prod_pms_property.pro_hotel h ON cot.property_id = h.id WHERE cot.business_date = today() AND h.isDeleted = 0 LIMIT 100;
```
