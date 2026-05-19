# View: v_v_reservation_stat

## DDL

```sql
CREATE VIEW datamart_v2.v_v_reservation_stat UUID '7b0c83d6-23e2-4271-af27-6a8b1c6a5e8a'
AS WITH
    cirrus_reservation_stat AS (SELECT ... FROM datamart.cirrus_reservation_stat),
    pro_hotel AS (SELECT id, organizationId AS organization_id, numberOfRooms AS number_of_rooms FROM vp_prod_pms_property.pro_hotel),
    market AS (SELECT code, orgId AS org_id, description FROM vp_prod_pms_rate.Market)
SELECT
    toDate(cirrus_reservation_stat.business_date) AS business_date,
    cirrus_reservation_stat.resv_name_id AS resv_name_id,
    any(cirrus_reservation_stat.resort) AS resort,
    any(cirrus_reservation_stat.market_code) AS market_code,
    any(coalesce(market.description, '')) AS market_description,
    sum(cirrus_reservation_stat.room_revenue) AS room_revenue,
    any(pro_hotel.id) AS property_id,
    any(pro_hotel.organization_id) AS organization_id,
    sum(multiIf(cirrus_reservation_stat.room_type IN ('PM', 'PF'), 0, cirrus_reservation_stat.stay_rooms)) AS stay_rooms,
    sum(multiIf(cirrus_reservation_stat.room_type IN ('PM', 'PF'), 0, cirrus_reservation_stat.stay_persons)) AS stay_persons,
    sum(cirrus_reservation_stat.stay_children) AS stay_children,
    sum(cirrus_reservation_stat.stay_adults) AS stay_adults,
    any(pro_hotel.number_of_rooms) AS total_rooms,
    any(now('Asia/Bangkok')) AS processing_time
FROM cirrus_reservation_stat
INNER JOIN pro_hotel ON cirrus_reservation_stat.property_id = pro_hotel.id
LEFT JOIN market ON (cirrus_reservation_stat.market_code = market.code) AND (cirrus_reservation_stat.organization_id = market.org_id)
GROUP BY cirrus_reservation_stat.business_date, cirrus_reservation_stat.resv_name_id
```

## CTE Analysis

- **CTEs:** 3

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | cirrus_reservation_stat | cirrus_reservation_stat | datamart | |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 3 | market | Market | vp_prod_pms_rate | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| cirrus_reservation_stat | datamart | cirrus_reservation_stat |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| market | vp_prod_pms_rate | Market |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | cirrus_reservation_stat | pro_hotel | INNER | cirrus_reservation_stat.property_id = pro_hotel.id | YES |
| 2 | cirrus_reservation_stat | market | LEFT | cirrus_reservation_stat.market_code = market.code AND cirrus_reservation_stat.organization_id = market.org_id | YES |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 1
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2
- **Max Chain Depth:** 1

## Special Patterns

- **Composite Key JOIN:** JOIN 2 (2-col: market_code + organization_id)
- **Multi-Database:** 3 databases involved (datamart, vp_prod_pms_property, vp_prod_pms_rate)
- **Aggregation in SELECT:** sum(), any(), multiIf(), coalesce()
- **GROUP BY:** 2 columns (business_date, resv_name_id)
- **Room type filtering:** multiIf excludes 'PM', 'PF' room types from stay_rooms/stay_persons

## Validation Queries

```sql
-- JOIN 1: cirrus_reservation_stat INNER JOIN pro_hotel
SELECT crs.property_id, h.id FROM datamart.cirrus_reservation_stat crs INNER JOIN vp_prod_pms_property.pro_hotel h ON crs.property_id = h.id LIMIT 100;

-- JOIN 2: cirrus_reservation_stat LEFT JOIN market (composite key)
SELECT crs.market_code, crs.organization_id, m.code, m.org_id FROM datamart.cirrus_reservation_stat crs LEFT JOIN vp_prod_pms_rate.Market m ON crs.market_code = m.code AND crs.organization_id = m.org_id LIMIT 100;
```
