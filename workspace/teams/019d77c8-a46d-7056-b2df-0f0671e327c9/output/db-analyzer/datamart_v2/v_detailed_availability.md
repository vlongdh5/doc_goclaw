# View: v_detailed_availability

## DDL

```sql
CREATE VIEW datamart_v2.v_detailed_availability UUID 'e853c181-d393-4531-afee-19cc294434d6'
AS WITH
    business_date AS (SELECT arrayJoin(arrayMap(...)) AS business_date),
    date_range AS (SELECT min(business_date) AS date_min, max(business_date) AS date_max FROM business_date),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel),
    pro_room_class AS (SELECT ... FROM vp_prod_pms_property.pro_room_class),
    pro_room_type AS (SELECT ... FROM vp_prod_pms_property.pro_room_type WHERE code NOT IN ('PM', 'PF')),
    filtered_room_inventory AS (SELECT ... FROM vp_prod_pms_rate.RoomInventoryRecord CROSS JOIN date_range WHERE date >= date_min AND date <= date_max),
    filtered_room_blocking AS (SELECT ... FROM vp_prod_pms_rate.RoomBlockingDetails CROSS JOIN date_range WHERE date >= date_min AND date <= date_max),
    history_forecast AS (SELECT ... FROM vp_prod_ops_front_office.HistoryAndForecastReportData h INNER JOIN business_date ON business_date.business_date = h.Date),
    filtered_allotment_inventory AS (SELECT ... FROM vp_prod_pms_rate.AllotmentInventoryRecord air CROSS JOIN date_range WHERE air.date >= date_min AND air.date <= date_max GROUP BY ...),
    allotment_non_pickup AS (SELECT ... FROM (SELECT ... FROM filtered_room_inventory GROUP BY ...) AS rir LEFT JOIN filtered_allotment_inventory AS air ON rir.room_type_id = air.room_type_id AND rir.date = air.date AND rir.allotment_id = air.allotment_id GROUP BY ...)
SELECT ...
FROM business_date AS bd
CROSS JOIN pro_room_type AS rt
INNER JOIN pro_hotel AS h ON rt.hotel_id = h.id
INNER JOIN pro_room_class AS rc ON rt.room_class_id = rc.id
LEFT JOIN filtered_room_inventory AS rir ON rt.id = rir.room_type_id AND bd.business_date = rir.date
LEFT JOIN filtered_room_blocking AS rbd ON rt.id = binToString_1(rbd.room_type_id) AND bd.business_date = rbd.date
LEFT JOIN history_forecast AS hf ON binToString(hf.property_id) = h.id AND hf.room_type_code = rt.code AND hf.date = bd.business_date
LEFT JOIN allotment_non_pickup AS anp ON anp.date = bd.business_date AND rt.id = anp.room_type_id
GROUP BY ... ORDER BY total_room ASC
```

## CTE Analysis

- **CTEs:** 10

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | business_date | (generated) | - | Array-generated dates: today-3 to today+180 |
| 2 | date_range | business_date CTE | - | min/max of generated dates |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 4 | pro_room_class | pro_room_class | vp_prod_pms_property | |
| 5 | pro_room_type | pro_room_type | vp_prod_pms_property | Filter: code NOT IN ('PM', 'PF') |
| 6 | filtered_room_inventory | RoomInventoryRecord | vp_prod_pms_rate | CROSS JOIN date_range, date range filter |
| 7 | filtered_room_blocking | RoomBlockingDetails | vp_prod_pms_rate | CROSS JOIN date_range, date range filter |
| 8 | history_forecast | HistoryAndForecastReportData | vp_prod_ops_front_office | INNER JOIN business_date |
| 9 | filtered_allotment_inventory | AllotmentInventoryRecord | vp_prod_pms_rate | CROSS JOIN date_range, aggregated |
| 10 | allotment_non_pickup | filtered_room_inventory + filtered_allotment_inventory | vp_prod_pms_rate | LEFT JOIN, aggregated |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| pro_hotel | vp_prod_pms_property | pro_hotel |
| pro_room_class | vp_prod_pms_property | pro_room_class |
| pro_room_type | vp_prod_pms_property | pro_room_type |
| filtered_room_inventory (rir) | vp_prod_pms_rate | RoomInventoryRecord |
| filtered_room_blocking (rbd) | vp_prod_pms_rate | RoomBlockingDetails |
| history_forecast (hf) | vp_prod_ops_front_office | HistoryAndForecastReportData |
| allotment_non_pickup (anp) | vp_prod_pms_rate | RoomInventoryRecord, AllotmentInventoryRecord |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | pro_room_type (rt) | pro_hotel (h) | INNER | rt.hotel_id = h.id | NO |
| 2 | pro_room_type (rt) | pro_room_class (rc) | INNER | rt.room_class_id = rc.id | NO |
| 3 | pro_room_type (rt) + business_date (bd) | filtered_room_inventory (rir) | LEFT | rt.id = rir.room_type_id AND bd.business_date = rir.date | YES |
| 4 | pro_room_type (rt) + business_date (bd) | filtered_room_blocking (rbd) | LEFT | rt.id = binToString_1(rbd.room_type_id) AND bd.business_date = rbd.date | YES |
| 5 | pro_hotel (h) + pro_room_type (rt) + business_date (bd) | history_forecast (hf) | LEFT | binToString(hf.property_id) = h.id AND hf.room_type_code = rt.code AND hf.date = bd.business_date | YES |
| 6 | business_date (bd) + pro_room_type (rt) | allotment_non_pickup (anp) | LEFT | anp.date = bd.business_date AND rt.id = anp.room_type_id | YES |

## Sub-Query JOIN (within CTE)

| # | Source CTE | Target CTE | Join Type | Condition | Cross-DB |
|---|-----------|-----------|-----------|-----------|----------|
| 7 | filtered_room_inventory (rir) | filtered_allotment_inventory (air) | LEFT | rir.room_type_id = air.room_type_id AND rir.date = air.date AND rir.allotment_id = air.allotment_id | NO |

## Join Patterns

- **Total Main Query JOINs:** 6 (+ 1 sub-query JOIN in CTE)
- **INNER:** 2
- **LEFT:** 4 (+ 1 in CTE)
- **RIGHT:** 0
- **CROSS:** 1 (business_date CROSS JOIN pro_room_type in FROM clause)
- **Cross-DB JOINs:** 3 (JOINs 3, 4, 5)
- **Max Chain Depth:** 2 (business_date → pro_room_type → pro_hotel/pro_room_class; then LEFT JOINs to rate/front_office CTEs)

## Special Patterns

- **CROSS JOINs:** 4 total — 1 in main query (business_date × pro_room_type), 3 in CTEs (date_range expansion)
- **Composite Key JOINs:** JOINs 3 (2-col), 4 (2-col), 5 (3-col), 7 (3-col)
- **binToString/binToString_1:** 2 JOINs sử dụng (JOINs 4, 5)
- **Generated Date Range:** business_date CTE generates array of dates (today-3 to today+180)
- **Aggregated CTEs:** allotment_non_pickup, filtered_allotment_inventory
- **Multi-Database:** 3 databases (vp_prod_pms_property, vp_prod_pms_rate, vp_prod_ops_front_office)
- **GROUP BY in main query:** Aggregation with multiple coalesce/max

## Validation Queries

```sql
-- JOIN 1: pro_room_type INNER JOIN pro_hotel
SELECT rt.hotelId, h.id FROM vp_prod_pms_property.pro_room_type rt INNER JOIN vp_prod_pms_property.pro_hotel h ON rt.hotelId = h.id WHERE rt.code NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 2: pro_room_type INNER JOIN pro_room_class
SELECT rt.roomClassId, rc.id FROM vp_prod_pms_property.pro_room_type rt INNER JOIN vp_prod_pms_property.pro_room_class rc ON rt.roomClassId = rc.id WHERE rt.code NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 3: pro_room_type LEFT JOIN filtered_room_inventory (RoomInventoryRecord)
SELECT rt.id, rir.roomTypeId, rir.date FROM vp_prod_pms_property.pro_room_type rt LEFT JOIN vp_prod_pms_rate.RoomInventoryRecord rir ON rt.id = rir.roomTypeId WHERE rt.code NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 4: pro_room_type LEFT JOIN filtered_room_blocking (RoomBlockingDetails)
SELECT rt.id, rbd.roomTypeId, rbd.date FROM vp_prod_pms_property.pro_room_type rt LEFT JOIN vp_prod_pms_rate.RoomBlockingDetails rbd ON rt.id = binToString_1(rbd.roomTypeId) WHERE rt.code NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 5: history_forecast LEFT JOIN pro_hotel + pro_room_type
SELECT hf.PropertyId, h.id, hf.RoomTypeCode, rt.code, hf.Date FROM vp_prod_ops_front_office.HistoryAndForecastReportData hf LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(hf.PropertyId) = h.id LEFT JOIN vp_prod_pms_property.pro_room_type rt ON hf.RoomTypeCode = rt.code AND rt.code NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 6: allotment_non_pickup (via RoomInventoryRecord + AllotmentInventoryRecord)
SELECT rir.date, rir.room_type_id, air.date, air.room_type_id FROM (SELECT allotment_id, room_type_id, date FROM vp_prod_pms_rate.RoomInventoryRecord GROUP BY 1,2,3) rir LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord air ON rir.room_type_id = air.roomTypeId AND rir.date = air.date AND rir.allotment_id = air.allotmentId LIMIT 100;

-- Sub-JOIN 7: filtered_room_inventory LEFT JOIN filtered_allotment_inventory (3-col composite)
SELECT rir.roomTypeId, air.roomTypeId, rir.date, air.date, rir.allotmentId, air.allotmentId FROM vp_prod_pms_rate.RoomInventoryRecord rir LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord air ON rir.roomTypeId = air.roomTypeId AND rir.date = air.date AND rir.allotmentId = air.allotmentId LIMIT 100;
```
