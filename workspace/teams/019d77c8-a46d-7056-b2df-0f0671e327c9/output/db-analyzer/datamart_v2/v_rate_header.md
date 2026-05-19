# View: v_rate_header

## DDL

```sql
CREATE VIEW datamart_v2.v_rate_header UUID '0e20d422-980d-453b-a4e3-bc60701c8827'
AS SELECT
    P.code AS property_code,
    RP.rateCode AS rate_code,
    binToString_1(RP.propertyId) AS property_id,
    RP.name AS rate_name,
    multiIf(RP.isAdvDailyBaseRate = 1, 'Base Rate', RP.isAdvDailyRate = 1, 'Advanced Daily Rate', 'Normal Rate') AS rate_type,
    RP.lastGenerateTime + toIntervalHour(7) AS last_generate_time,
    RP.beginSellDate AS begin_sell_date,
    RP.endSellDate AS end_sell_date,
    multiIf(RP.dayUse = 1, 'TRUE', RP.dayUse = 0, 'FALSE', NULL) AS day_use,
    coalesce(M.code, '') AS market_code,
    coalesce(S.code, '') AS source_code,
    RP.minLos AS min_los,
    RP.maxLos AS max_los,
    RP.minAdvanceBooking AS min_adv,
    RP.maxAdvanceBooking AS max_adv,
    coalesce(CP.code, '') AS cancellation_policy,
    coalesce(PRP.rateCode, '') AS parent_rate,
    coalesce(pkg.package_codes, '') AS package_codes,
    arrayStringConcat(groupArray(RT.roomTypeCode), ',') AS room_types
FROM vp_prod_pms_rate.RatePlan AS RP
LEFT JOIN vp_prod_pms_rate.Market AS M ON RP.uuid_marketId = M.id
LEFT JOIN vp_prod_pms_rate.Source AS S ON RP.uuid_sourceId = S.id
LEFT JOIN vp_prod_pms_rate.CancelPolicy AS CP ON RP.cancelPolicyId = CP.id
LEFT JOIN vp_prod_pms_rate.RatePlan AS PRP ON RP.parentId = PRP.ratePlanId
LEFT JOIN vp_prod_pms_rate.RatePlanRoomTypeAssignment AS RPRTA ON RP.ratePlanId = RPRTA.ratePlanId
LEFT JOIN vp_prod_pms_rate.RoomType AS RT ON RPRTA.roomTypeId = RT.id
LEFT JOIN (SELECT pra.ratePlanId, arrayStringConcat(groupArray(p.code), ',') AS package_codes FROM vp_prod_pms_rate.PackageRatePlanAssignment AS pra INNER JOIN vp_prod_pms_rate.Package AS p ON p.id = pra.packageId GROUP BY 1) AS pkg ON RP.ratePlanId = pkg.ratePlanId
LEFT JOIN vp_prod_pms_rate.Property AS P ON RP.propertyId = P.id
WHERE 1 = 1
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18
ORDER BY 1 ASC, 2 ASC
```

## CTE Analysis

- **CTEs:** 0 (subquery inline: pkg)

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| RP | vp_prod_pms_rate | RatePlan |
| M | vp_prod_pms_rate | Market |
| S | vp_prod_pms_rate | Source |
| CP | vp_prod_pms_rate | CancelPolicy |
| PRP | vp_prod_pms_rate | RatePlan (self-join) |
| RPRTA | vp_prod_pms_rate | RatePlanRoomTypeAssignment |
| RT | vp_prod_pms_rate | RoomType |
| pkg (pra + p) | vp_prod_pms_rate | PackageRatePlanAssignment, Package |
| P | vp_prod_pms_rate | Property |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | RatePlan (RP) | Market (M) | LEFT | RP.uuid_marketId = M.id | NO |
| 2 | RatePlan (RP) | Source (S) | LEFT | RP.uuid_sourceId = S.id | NO |
| 3 | RatePlan (RP) | CancelPolicy (CP) | LEFT | RP.cancelPolicyId = CP.id | NO |
| 4 | RatePlan (RP) | RatePlan (PRP) | LEFT | RP.parentId = PRP.ratePlanId | NO |
| 5 | RatePlan (RP) | RatePlanRoomTypeAssignment (RPRTA) | LEFT | RP.ratePlanId = RPRTA.ratePlanId | NO |
| 6 | RatePlanRoomTypeAssignment (RPRTA) | RoomType (RT) | LEFT | RPRTA.roomTypeId = RT.id | NO |
| 7 | RatePlan (RP) | pkg (subquery) | LEFT | RP.ratePlanId = pkg.ratePlanId | NO |
| 8 | RatePlan (RP) | Property (P) | LEFT | RP.propertyId = P.id | NO |

## Subquery JOINs (pkg)

| # | Source Table | Target Table | Join Type | Condition |
|---|-------------|-------------|-----------|-----------|
| — | PackageRatePlanAssignment (pra) | Package (p) | INNER | p.id = pra.packageId |

## Join Patterns

- **Total Main Query JOINs:** 8
- **Subquery INNER JOINs:** 1
- **INNER:** 0
- **LEFT:** 8
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 2 (RatePlan → RatePlanRoomTypeAssignment → RoomType)

## Special Patterns

- **Self-JOIN:** JOIN 4 — RatePlan LEFT JOIN RatePlan (parent rate: RP.parentId = PRP.ratePlanId)
- **Subquery with aggregation:** pkg subquery sử dụng arrayStringConcat(groupArray(p.code), ',') để gom package codes
- **Subquery INNER JOIN:** PackageRatePlanAssignment INNER JOIN Package
- **GROUP BY:** 18 columns
- **ORDER BY:** property_code, rate_code
- **Computed columns:** rate_type (multiIf), day_use (multiIf), last_generate_time (+ toIntervalHour)
- **All same database:** vp_prod_pms_rate
- **All LEFT JOINs:** Không có INNER JOINs trong main query
- **Star pattern:** RatePlan → {Market, Source, CancelPolicy, RatePlan(parent), RatePlanRoomTypeAssignment, pkg, Property}

## Validation Queries

```sql
-- JOIN 1: RatePlan LEFT JOIN Market
SELECT RP.uuid_marketId, M.id FROM vp_prod_pms_rate.RatePlan RP LEFT JOIN vp_prod_pms_rate.Market M ON RP.uuid_marketId = M.id LIMIT 100;

-- JOIN 2: RatePlan LEFT JOIN Source
SELECT RP.uuid_sourceId, S.id FROM vp_prod_pms_rate.RatePlan RP LEFT JOIN vp_prod_pms_rate.Source S ON RP.uuid_sourceId = S.id LIMIT 100;

-- JOIN 3: RatePlan LEFT JOIN CancelPolicy
SELECT RP.cancelPolicyId, CP.id FROM vp_prod_pms_rate.RatePlan RP LEFT JOIN vp_prod_pms_rate.CancelPolicy CP ON RP.cancelPolicyId = CP.id LIMIT 100;

-- JOIN 4: RatePlan LEFT JOIN RatePlan (self-join, parent)
SELECT RP.parentId, PRP.ratePlanId FROM vp_prod_pms_rate.RatePlan RP LEFT JOIN vp_prod_pms_rate.RatePlan PRP ON RP.parentId = PRP.ratePlanId LIMIT 100;

-- JOIN 5: RatePlan LEFT JOIN RatePlanRoomTypeAssignment
SELECT RP.ratePlanId, RPRTA.ratePlanId FROM vp_prod_pms_rate.RatePlan RP LEFT JOIN vp_prod_pms_rate.RatePlanRoomTypeAssignment RPRTA ON RP.ratePlanId = RPRTA.ratePlanId LIMIT 100;

-- JOIN 6: RatePlanRoomTypeAssignment LEFT JOIN RoomType
SELECT RPRTA.roomTypeId, RT.id FROM vp_prod_pms_rate.RatePlanRoomTypeAssignment RPRTA LEFT JOIN vp_prod_pms_rate.RoomType RT ON RPRTA.roomTypeId = RT.id LIMIT 100;

-- JOIN 7: RatePlan LEFT JOIN pkg (via PackageRatePlanAssignment)
SELECT RP.ratePlanId, pra.ratePlanId FROM vp_prod_pms_rate.RatePlan RP LEFT JOIN vp_prod_pms_rate.PackageRatePlanAssignment pra ON RP.ratePlanId = pra.ratePlanId LIMIT 100;

-- JOIN 8: RatePlan LEFT JOIN Property
SELECT RP.propertyId, P.id FROM vp_prod_pms_rate.RatePlan RP LEFT JOIN vp_prod_pms_rate.Property P ON RP.propertyId = P.id LIMIT 100;

-- Subquery INNER JOIN: PackageRatePlanAssignment INNER JOIN Package
SELECT pra.packageId, p.id FROM vp_prod_pms_rate.PackageRatePlanAssignment pra INNER JOIN vp_prod_pms_rate.Package p ON p.id = pra.packageId LIMIT 100;
```
