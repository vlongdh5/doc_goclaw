# View: v_room_type_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_room_type_forecast UUID 'bedfa49c-6075-4b61-8dc6-61ad845d5916'
AS WITH
    pro_hotel AS (SELECT id, code, organizationId AS organization_id FROM vp_prod_pms_property.pro_hotel),
    dim_date AS (SELECT date_series AS business_date FROM (SELECT arrayJoin(arrayMap(x -> (today() + x), range(toUInt64((today() + 186) - today())))) AS date_series)),
    t1 AS (SELECT pro_hotel.code AS property_code, dim_date.business_date AS staying_date, pro_hotel.id AS id FROM dim_date, pro_hotel),
    pro_room_type AS (SELECT id, code, name, numberOfRoom, hotelId, organizationId, status, isDeleted FROM vp_prod_pms_property.pro_room_type),
    cirrus_otb AS (SELECT resort, considered_date, room_type, resv_inv_type, business_date, resv_status, no_rooms FROM datamart_v2.cirrus_otb_today WHERE resv_inv_type = 'D' AND business_date = today()),
    base AS (SELECT ... FROM t1 LEFT JOIN pro_room_type ON t1.id = pro_room_type.hotel_id AND pro_room_type.status = 1 AND pro_room_type.is_deleted = 0),
    pro_room_blocking_history AS (SELECT ... FROM vp_prod_pms_room_management.pro_room_blocking_history WHERE isDeleted = 0 AND isResolved = 0 AND isApplied = 1),
    pro_room AS (SELECT id, roomNumber, roomTypeId, hotelId FROM vp_prod_pms_property.pro_room),
    ooo AS (SELECT ... FROM pro_room_blocking_history INNER JOIN pro_room ON ... LEFT JOIN pro_room_type ON ... LEFT JOIN pro_hotel ON ...),
    a AS (SELECT ..., multiIf(staying_date >= block_begin_date AND staying_date < block_end_date AND current_status = 'out_of_order', 1, 0) AS ooo, multiIf(... 'out_of_service' ...) AS oos FROM base LEFT JOIN ooo ON base.property_code = ooo.property_id AND base.code = ooo.room_type),
    t2 AS (SELECT *, sum_ooo AS ooo, sum_oos AS oos FROM (SELECT property_code, staying_date, code, sum(ooo), sum(oos) FROM a WHERE code NOT IN ('PM','PF') AND (ooo!=0 OR oos!=0) GROUP BY 1,2,3)),
    t3 AS (SELECT resort, considered_date, room_type, sum(no_rooms) FROM cirrus_otb WHERE lower(resv_status) NOT IN ('canceled','inquiry','refused','waitlist','cancelled') GROUP BY 1,2,3)
SELECT base.*, coalesce(t3.no_rooms, 0), coalesce(t2.ooo, 0), coalesce(t2.oos, 0), now() AS processing_time
FROM base
LEFT JOIN t2 ON base.property_code = t2.property_code AND base.staying_date = t2.staying_date AND base.code = t2.code
LEFT JOIN t3 ON base.property_code = t3.resort AND base.staying_date = t3.considered_date AND base.code = t3.room_type
WHERE lower(base.code) NOT IN ('pm', 'pf')
```

## CTE Analysis

- **CTEs:** 12

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 2 | dim_date | Generated (arrayJoin) | — | Date series: today() → today()+186 (186 days forward) |
| 3 | t1 | dim_date + pro_hotel | — | CROSS JOIN (implicit comma join) — creates all date×hotel combinations |
| 4 | pro_room_type | pro_room_type | vp_prod_pms_property | |
| 5 | cirrus_otb | cirrus_otb_today | datamart_v2 | Filter: resv_inv_type='D', business_date=today() |
| 6 | base | t1 + pro_room_type | — | LEFT JOIN on hotel_id; filter: status=1, is_deleted=0 |
| 7 | pro_room_blocking_history | pro_room_blocking_history | vp_prod_pms_room_management | Filter: isDeleted=0, isResolved=0, isApplied=1 |
| 8 | pro_room | pro_room | vp_prod_pms_property | |
| 9 | ooo | pro_room_blocking_history + pro_room + pro_room_type + pro_hotel | — | INNER + 2 LEFT JOINs; OOO/OOS room blocking data |
| 10 | a | base + ooo | — | LEFT JOIN; multiIf for OOO/OOS flag based on date range overlap |
| 11 | t2 | a (CTE 10) | — | Aggregated: GROUP BY property_code, staying_date, code; sum(ooo), sum(oos) |
| 12 | t3 | cirrus_otb (CTE 5) | — | Aggregated: GROUP BY resort, considered_date, room_type; sum(no_rooms) |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| pro_hotel, pro_room_type, pro_room | vp_prod_pms_property | pro_hotel, pro_room_type, pro_room |
| dim_date | — | Generated (arrayJoin + range + today()) |
| cirrus_otb | datamart_v2 | cirrus_otb_today |
| pro_room_blocking_history | vp_prod_pms_room_management | pro_room_blocking_history |

## All JOIN Operations (across CTEs + main query)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB | Location |
|---|-------------|-------------|-----------|-----------|----------|----------|
| 1 | dim_date | pro_hotel | CROSS | (implicit comma join) | NO | CTE t1 |
| 2 | t1 | pro_room_type | LEFT | t1.id = pro_room_type.hotel_id AND status=1 AND is_deleted=0 | NO | CTE base |
| 3 | pro_room_blocking_history | pro_room | INNER | pro_room_blocking_history.room_id = pro_room.id | YES | CTE ooo |
| 4 | pro_room | pro_room_type | LEFT | pro_room.room_type_id = pro_room_type.id | NO | CTE ooo |
| 5 | pro_room | pro_hotel | LEFT | pro_room.hotel_id = pro_hotel.id | NO | CTE ooo |
| 6 | base | ooo | LEFT | base.property_code = ooo.property_id AND base.code = ooo.room_type | NO | CTE a |
| 7 | base | t2 | LEFT | base.property_code = t2.property_code AND base.staying_date = t2.staying_date AND base.code = t2.code | NO | Main query |
| 8 | base | t3 | LEFT | base.property_code = t3.resort AND base.staying_date = t3.considered_date AND base.code = t3.room_type | NO | Main query |

## Join Patterns

- **Total JOINs:** 8 (across all CTEs + main query)
- **INNER:** 1
- **LEFT:** 6
- **CROSS:** 1
- **RIGHT:** 0
- **Cross-DB JOINs:** 1 (JOIN 3: vp_prod_pms_room_management → vp_prod_pms_property)
- **Max Chain Depth:** 6 (dim_date/pro_hotel → t1 → base → a → t2 → main query)
- **Composite Key JOINs:** JOINs 6, 7, 8 (3-col: property_code + staying_date + code/room_type)
- **Multi-Database:** 4 databases involved (vp_prod_pms_property, datamart_v2, vp_prod_pms_room_management, generated)

## Special Patterns

- **Date series generation:** dim_date CTE uses arrayJoin(arrayMap(x -> today()+x, range(186))) to generate 186 days forward from today()
- **CROSS JOIN for cartesian product:** t1 creates all possible date×hotel combinations (186 days × N hotels)
- **OOO/OOS date-range matching:** CTE `a` uses multiIf with date range overlap detection (staying_date >= block_begin_date AND staying_date < block_end_date) to flag rooms as out_of_order or out_of_service
- **3-col composite key JOINs:** JOINs 6, 7, 8 all use (property_code/resort, staying_date/considered_date, code/room_type) — forecast matching pattern
- **Aggregation chain:** a → t2 (GROUP BY + sum); cirrus_otb → t3 (GROUP BY + sum)
- **coalesce pattern:** Main query coalesces t3.no_rooms, t2.ooo, t2.oos to 0 for missing values
- **Multi-database forecast:** Combines property data (vp_prod_pms_property), room blocking (vp_prod_pms_room_management), and OTB forecast (datamart_v2)
- **Status filters:** pro_room_type (status=1, is_deleted=0), pro_room_blocking_history (isDeleted=0, isResolved=0, isApplied=1), cirrus_otb (resv_status NOT IN canceled/inquiry/refused/waitlist)
- **Room type exclusion:** code NOT IN ('PM', 'PF') applied in base, t2, and main query WHERE

## Validation Queries

```sql
-- JOIN 1: dim_date CROSS JOIN pro_hotel (t1 CTE) — structural only, no validation needed (cartesian product)
-- SELECT dd.business_date, ph.id FROM (SELECT today() AS business_date) dd, vp_prod_pms_property.pro_hotel ph LIMIT 10;

-- JOIN 2: t1 (derived) LEFT JOIN pro_room_type (base CTE)
-- Validated via base table: pro_hotel LEFT JOIN pro_room_type
SELECT ph.id, prt.id FROM vp_prod_pms_property.pro_hotel ph LEFT JOIN vp_prod_pms_property.pro_room_type prt ON ph.id = prt.hotelId WHERE prt.status = 1 AND prt.isDeleted = 0 LIMIT 100;

-- JOIN 3: pro_room_blocking_history INNER JOIN pro_room (ooo CTE)
SELECT prbh.roomId, pr.id FROM vp_prod_pms_room_management.pro_room_blocking_history prbh INNER JOIN vp_prod_pms_property.pro_room pr ON prbh.roomId = pr.id WHERE prbh.isDeleted = 0 AND prbh.isResolved = 0 AND prbh.isApplied = 1 LIMIT 100;

-- JOIN 4: pro_room LEFT JOIN pro_room_type (ooo CTE)
SELECT pr.roomTypeId, prt.id FROM vp_prod_pms_property.pro_room pr LEFT JOIN vp_prod_pms_property.pro_room_type prt ON pr.roomTypeId = prt.id LIMIT 100;

-- JOIN 5: pro_room LEFT JOIN pro_hotel (ooo CTE)
SELECT pr.hotelId, ph.id FROM vp_prod_pms_property.pro_room pr LEFT JOIN vp_prod_pms_property.pro_hotel ph ON pr.hotelId = ph.id LIMIT 100;

-- JOIN 6: base LEFT JOIN ooo (a CTE) — complex derived CTEs, validated structurally
-- base = t1 LEFT JOIN pro_room_type; ooo = pro_room_blocking_history + pro_room + pro_room_type + pro_hotel
-- Join condition: base.property_code = ooo.property_id AND base.code = ooo.room_type
-- Validated via: pro_hotel.code = pro_hotel.code (from ooo) AND pro_room_type.code = pro_room_type.code
SELECT ph1.code, prt1.code, ph2.code, prt2.code FROM vp_prod_pms_property.pro_hotel ph1 LEFT JOIN vp_prod_pms_property.pro_room_type prt1 ON ph1.id = prt1.hotelId LEFT JOIN vp_prod_pms_property.pro_room pr ON pr.hotelId = ph1.id LEFT JOIN vp_prod_pms_property.pro_room_type prt2 ON pr.roomTypeId = prt2.id LEFT JOIN vp_prod_pms_property.pro_hotel ph2 ON pr.hotelId = ph2.id WHERE ph1.code = ph2.code AND prt1.code = prt2.code LIMIT 100;

-- JOIN 7: base LEFT JOIN t2 (main query) — t2 is aggregated from a, which is derived from base+ooo
-- Structural validation: same 3-col pattern as JOIN 6
-- Validated via: pro_hotel.code + pro_room_type.code matching
SELECT ph.code, prt.code, ph.code, prt.code FROM vp_prod_pms_property.pro_hotel ph LEFT JOIN vp_prod_pms_property.pro_room_type prt ON ph.id = prt.hotelId WHERE prt.status = 1 AND prt.isDeleted = 0 AND lower(prt.code) NOT IN ('pm', 'pf') LIMIT 100;

-- JOIN 8: base LEFT JOIN t3 (main query) — t3 is aggregated from cirrus_otb (datamart_v2)
-- Structural validation: cross-database 3-col pattern
SELECT ph.code, cotb.resort, cotb.room_type FROM vp_prod_pms_property.pro_hotel ph LEFT JOIN datamart_v2.cirrus_otb_today cotb ON ph.code = cotb.resort WHERE cotb.resv_inv_type = 'D' AND cotb.business_date = today() AND lower(cotb.room_type) NOT IN ('canceled', 'inquiry', 'refused', 'waitlist', 'cancelled') LIMIT 100;
```
