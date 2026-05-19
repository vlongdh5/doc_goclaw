# View: v_room_type_stat_agg

## DDL

```sql
CREATE VIEW datamart_v2.v_room_type_stat_agg UUID 'de941edb-0fb5-402d-92f5-21d25aa6c129'
AS WITH
    cirrus_reservation_stat AS (SELECT business_date, resort, room_type, sum(room_revenue), sum(multiIf(room_type IN ('PM','PF'), 0, stay_rooms)), sum(multiIf(room_type IN ('PM','PF'), 0, stay_persons)), sum(multiIf(room_type IN ('PM','PF'), 0, stay_adults)), sum(multiIf(room_type IN ('PM','PF'), 0, stay_children)) FROM datamart.cirrus_reservation_stat GROUP BY business_date, resort, room_type),
    pro_room_type AS (SELECT hotelId AS hotel_id, code, name, numberOfRoom AS number_of_room, status, isDeleted FROM vp_prod_pms_property.pro_room_type WHERE status = 1 AND is_deleted = 0),
    pro_hotel AS (SELECT id, code, organizationId AS organization_id FROM vp_prod_pms_property.pro_hotel),
    room_type_stat AS (SELECT ... FROM cirrus_reservation_stat INNER JOIN pro_hotel ON cirrus_reservation_stat.resort = pro_hotel.code LEFT JOIN pro_room_type ON pro_room_type.hotel_id = pro_hotel.id AND cirrus_reservation_stat.room_type = pro_room_type.code)
SELECT business_date, room_type, room_type_desc, number_of_room, property_id, organization_id, resort, sum(room_revenue), sum(stay_rooms), sum(stay_persons), sum(stay_adults), sum(stay_children), now() AS processing_time FROM room_type_stat GROUP BY 1,2,3,4,5,6,7
```

## CTE Analysis

- **CTEs:** 4

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | cirrus_reservation_stat | cirrus_reservation_stat | datamart | Aggregated: GROUP BY 3 columns with sum() on 5 metrics; multiIf excludes PM/PF room types from stay counts |
| 2 | pro_room_type | pro_room_type | vp_prod_pms_property | Filter: status = 1 AND is_deleted = 0 |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 4 | room_type_stat | cirrus_reservation_stat + pro_hotel + pro_room_type | — | INNER + LEFT JOIN; contains all join logic |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| cirrus_reservation_stat | datamart | cirrus_reservation_stat |
| pro_room_type | vp_prod_pms_property | pro_room_type |
| pro_hotel | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations (within room_type_stat CTE)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | cirrus_reservation_stat | pro_hotel | INNER | cirrus_reservation_stat.resort = pro_hotel.code | YES (datamart → vp_prod_pms_property) |
| 2 | pro_hotel | pro_room_type | LEFT | pro_room_type.hotel_id = pro_hotel.id AND cirrus_reservation_stat.room_type = pro_room_type.code | NO |

## Join Patterns

- **Total JOINs:** 2 (within room_type_stat CTE)
- **INNER:** 1
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 1: datamart → vp_prod_pms_property)
- **Max Chain Depth:** 2 (cirrus_reservation_stat → pro_hotel → pro_room_type)
- **Composite Key JOINs:** JOIN 2 (2-col: hotel_id + room_type code)
- **Multi-Database:** 2 databases involved (datamart, vp_prod_pms_property)

## Special Patterns

- **multiIf exclusion:** cirrus_reservation_stat CTE uses multiIf(room_type IN ('PM', 'PF'), 0, stay_rooms/persons/adults/children) to exclude pseudo room types from stay counts
- **2-level aggregation:** First aggregation in cirrus_reservation_stat CTE (GROUP BY 3), second in main query (GROUP BY 7)
- **Cross-database join:** datamart.cirrus_reservation_stat joined with vp_prod_pms_property tables via resort code
- **Code-based matching:** JOIN 1 matches on resort code (string), JOIN 2 matches on both hotel_id (binary UUID) and room_type code
- **Chain pattern:** cirrus_reservation_stat → pro_hotel → pro_room_type (linear chain, not star)
- **Final GROUP BY:** 7 columns (business_date, room_type, room_type_desc, number_of_room, property_id, organization_id, resort)
- **Simple structure for "complex" view:** Only 2 JOINs despite being in complex folder

## Validation Queries

```sql
-- JOIN 1: cirrus_reservation_stat INNER JOIN pro_hotel
SELECT crs.resort, ph.code FROM datamart.cirrus_reservation_stat crs INNER JOIN vp_prod_pms_property.pro_hotel ph ON crs.resort = ph.code LIMIT 100;

-- JOIN 2: pro_hotel LEFT JOIN pro_room_type (with cirrus room_type condition)
-- Validated structurally: pro_hotel LEFT JOIN pro_room_type on hotel_id
SELECT ph.id, prt.hotelId, prt.code FROM vp_prod_pms_property.pro_hotel ph LEFT JOIN vp_prod_pms_property.pro_room_type prt ON prt.hotelId = ph.id WHERE prt.status = 1 AND prt.isDeleted = 0 LIMIT 100;
```
