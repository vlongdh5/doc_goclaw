# View: v_dmy_statistics

## DDL

```sql
CREATE VIEW datamart_v2.v_dmy_statistics UUID '6394eec4-c269-428e-8355-2d54d77531eb'
AS WITH
    v_reservation_stat AS (SELECT organization_id, property_id, resort, market_code, market_description, business_date, total_rooms, room_revenue, stay_rooms, stay_persons FROM datamart_v2.v_reservation_stat),
    v_reservation_stat_1 AS (SELECT DISTINCT organization_id, property_id, resort, coalesce(market_code, '') AS market_code, coalesce(market_description, '') AS market_description FROM v_reservation_stat),
    dim AS (SELECT dates.day AS business_date, v.organization_id, v.property_id, v.resort, v.market_code, v.market_description FROM (SELECT toDate('2022-01-01') + number AS day FROM numbers(dateDiff('day', toDate('2022-01-01'), today()) + 1)) AS dates CROSS JOIN v_reservation_stat_1 AS v),
    day AS (SELECT organization_id, property_id, resort, business_date, market_code, market_description, total_rooms, sum(room_revenue) AS day_room_revenue, sum(stay_rooms) AS day_stay_rooms, sum(stay_persons) AS day_stay_persons FROM v_reservation_stat GROUP BY 1,2,3,4,5,6,7),
    v_reservation_stat_2 AS (SELECT DISTINCT business_date, property_id, total_rooms FROM v_reservation_stat),
    fact AS (SELECT dim.*, t.total_rooms, day.day_stay_rooms, sum(day.day_stay_rooms) OVER (PARTITION BY dim.property_id, dim.market_code, toYear(dim.business_date), toMonth(dim.business_date) ORDER BY dim.business_date) AS mtd_stay_rooms, sum(day.day_stay_rooms) OVER (PARTITION BY dim.property_id, dim.market_code, toYear(dim.business_date)) AS ytd_stay_rooms, ... FROM dim LEFT JOIN day ON dim.business_date = day.business_date AND dim.market_code = day.market_code AND dim.property_id = day.property_id LEFT JOIN v_reservation_stat_2 AS t ON dim.business_date = t.business_date AND dim.property_id = t.property_id)
SELECT business_date, market_code, market_description, property_id, organization_id, resort, total_rooms, day_stay_rooms, mtd_stay_rooms, ytd_stay_rooms, day_room_revenue, mtd_room_revenue, ytd_room_revenue, day_prs, mtd_prs, ytd_prs, day_room_revenue/nullIf(day_stay_rooms,0) AS day_adr, mtd_room_revenue/nullIf(mtd_stay_rooms,0) AS mtd_adr, ytd_room_revenue/nullIf(ytd_stay_rooms,0) AS ytd_adr, day_stay_rooms/nullIf(total_rooms,0) AS day_occ_rate, mtd_stay_rooms/nullIf(total_rooms*toDayOfMonth(business_date),0) AS mtd_occ_rate, ytd_stay_rooms/nullIf(total_rooms*toDayOfYear(business_date),0) AS ytd_occ_rate, now() AS processing_time FROM fact
```

## CTE Analysis

- **CTEs:** 6

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | v_reservation_stat | v_reservation_stat (view) | datamart_v2 | Source view for all statistics |
| 2 | v_reservation_stat_1 | v_reservation_stat (CTE 1) | — | Derived: DISTINCT on org+property+resort+market_code+market_description; coalesce for nulls |
| 3 | dim | dates (generated) + v_reservation_stat_1 | — | Derived: numbers() date generation from 2022-01-01 to today() + CROSS JOIN v_reservation_stat_1 |
| 4 | day | v_reservation_stat (CTE 1) | — | Derived: GROUP BY 7 columns with sum() aggregations |
| 5 | v_reservation_stat_2 | v_reservation_stat (CTE 1) | — | Derived: DISTINCT on business_date+property_id+total_rooms |
| 6 | fact | dim + day + v_reservation_stat_2 | — | Derived: 2 LEFT JOINs + 8 window functions for MTD/YTD rolling sums |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| v_reservation_stat | datamart_v2 | v_reservation_stat (view) |

## All JOIN Operations (across CTEs + main query)

### CTE-level JOINs (1)
| # | Source | Target | Type | Condition | Cross-DB | Location |
|---|--------|--------|------|-----------|----------|----------|
| C1 | dates (generated) | v_reservation_stat_1 | CROSS | (implicit cartesian) | NO | CTE dim |

### fact CTE JOINs (2)
| # | Source | Target | Type | Condition | Cross-DB |
|---|--------|--------|------|-----------|----------|
| M1 | dim | day | LEFT | dim.business_date = day.business_date AND dim.market_code = day.market_code AND dim.property_id = day.property_id | NO |
| M2 | dim | v_reservation_stat_2 | LEFT | dim.business_date = t.business_date AND dim.property_id = t.property_id | NO |

## Join Patterns

- **Total JOINs:** 3
- **INNER:** 0
- **LEFT:** 2
- **CROSS:** 1
- **RIGHT:** 0
- **Cross-DB JOINs:** 0 (all reference datamart_v2.v_reservation_stat view)
- **Max Chain Depth:** 3 (v_reservation_stat → dim → fact)
- **Composite Key JOINs:** M1 (3-col: business_date + market_code + property_id), M2 (2-col: business_date + property_id)
- **Multi-Database:** 1 database (datamart_v2) + generated dates

## Special Patterns

- **Date series generation:** dim CTE uses `toDate('2022-01-01') + number FROM numbers(dateDiff('day', '2022-01-01', today()) + 1)` — generates daily calendar from 2022-01-01 to today (~1500+ days)
- **CROSS JOIN cartesian:** dim = dates × v_reservation_stat_1 — creates all date×property×market combinations
- **Window functions (8 total):**
  - **mtd_stay_rooms:** SUM(day_stay_rooms) OVER (PARTITION BY property_id, market_code, year, month ORDER BY date) — monthly rolling sum
  - **ytd_stay_rooms:** SUM(day_stay_rooms) OVER (PARTITION BY property_id, market_code, year ORDER BY date) — yearly rolling sum
  - **mtd_room_revenue:** Same pattern for revenue
  - **ytd_room_revenue:** Same pattern for revenue
  - **mtd_prs:** Same pattern for persons
  - **ytd_prs:** Same pattern for persons
- **ADR calculation:** day_adr = day_room_revenue / nullIf(day_stay_rooms, 0); mtd_adr = mtd_room_revenue / nullIf(mtd_stay_rooms, 0); ytd_adr = ytd_room_revenue / nullIf(ytd_stay_rooms, 0)
- **Occupancy rate calculation:** day_occ_rate = day_stay_rooms / nullIf(total_rooms, 0); mtd_occ_rate = mtd_stay_rooms / nullIf(total_rooms × toDayOfMonth(business_date), 0); ytd_occ_rate = ytd_stay_rooms / nullIf(total_rooms × toDayOfYear(business_date), 0)
- **DMY pattern:** Day/Month/Year statistics — all metrics computed at day level with MTD/YTD rolling aggregations
- **coalesce for null markets:** v_reservation_stat_1 uses coalesce(market_code, '') and coalesce(market_description, '')
- **Source view dependency:** Entire view built on datamart_v2.v_reservation_stat — no direct table joins

## Validation Queries

```sql
-- C1: dates CROSS JOIN v_reservation_stat_1 (structural — cartesian product, no validation needed)

-- M1: dim LEFT JOIN day (3-col composite key) — validated via underlying view
-- dim = dates × v_reservation_stat_1; day = aggregated v_reservation_stat
-- Join: dim.business_date = day.business_date AND dim.market_code = day.market_code AND dim.property_id = day.property_id
SELECT vrs.business_date, vrs.market_code, vrs.property_id FROM datamart_v2.v_reservation_stat vrs GROUP BY vrs.business_date, vrs.market_code, vrs.property_id LIMIT 100;

-- M2: dim LEFT JOIN v_reservation_stat_2 (2-col composite key) — validated via underlying view
-- Join: dim.business_date = t.business_date AND dim.property_id = t.property_id
SELECT DISTINCT vrs.business_date, vrs.property_id, vrs.total_rooms FROM datamart_v2.v_reservation_stat vrs LIMIT 100;
```
