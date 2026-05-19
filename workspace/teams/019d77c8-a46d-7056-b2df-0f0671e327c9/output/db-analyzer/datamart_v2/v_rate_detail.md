# View: v_rate_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_rate_detail UUID '5fe5b7e6-85e8-4f73-a875-88fc7f2743b0'
AS WITH
    property AS (...), rate_plan AS (...), rate_detail_config AS (...), rate_detail_config_room_type_assignment AS (...),
    room_type AS (...), rate_detail_amount_config AS (...), package_rate_plan_assignment AS (...),
    package AS (...), package_detail AS (...),
    r AS (SELECT ... FROM property INNER JOIN rate_plan ... INNER JOIN rate_detail_config ... WHERE rate_detail_config.to >= today()),
    r2 AS (SELECT ... FROM property INNER JOIN rate_plan ... INNER JOIN rate_detail_config ... WHERE rate_detail_config.to >= today()),
    rdac AS (SELECT ... FROM rate_detail_amount_config GROUP BY 1),
    pkg AS (SELECT ... FROM package_rate_plan_assignment INNER JOIN package ON package.id = package_rate_plan_assignment.package_id AND package.package_type = 'INCLUDE' INNER JOIN package_detail ON package_detail.package_id = package.id),
    f1 AS (SELECT ... FROM r INNER JOIN rate_detail_config_room_type_assignment ... INNER JOIN room_type ... INNER JOIN rdac ... LEFT JOIN pkg ON (r.rate_plan_id = pkg.rate_plan_id) AND (pkg.pkg_begin_date <= r.to) AND (pkg.pkg_end_date >= r.from)),
    f2 AS (SELECT ... FROM r2 INNER JOIN rate_detail_config_room_type_assignment ... INNER JOIN rate_plan ON r2.parent_id = rate_plan.rate_plan_id INNER JOIN room_type ... LEFT JOIN pkg ON (r2.rate_plan_id = pkg.rate_plan_id) AND (pkg.pkg_begin_date <= r2.to) AND (pkg.pkg_end_date >= r2.from))
SELECT * FROM f1 UNION ALL SELECT * FROM f2
```

## CTE Analysis

- **CTEs:** 14 (trong đó 2 có JOINs: r, r2; 2 có JOINs: pkg; 2 có JOINs: f1, f2)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | property | Property | vp_prod_pms_rate | |
| 2 | rate_plan | RatePlan | vp_prod_pms_rate | |
| 3 | rate_detail_config | RateDetailConfig | vp_prod_pms_rate | |
| 4 | rate_detail_config_room_type_assignment | RateDetailConfigRoomTypeAssignment | vp_prod_pms_rate | |
| 5 | room_type | RoomType | vp_prod_pms_rate | |
| 6 | rate_detail_amount_config | RateDetailAmountConfig | vp_prod_pms_rate | |
| 7 | package_rate_plan_assignment | PackageRatePlanAssignment | vp_prod_pms_rate | |
| 8 | package | Package | vp_prod_pms_rate | |
| 9 | package_detail | PackageDetail | vp_prod_pms_rate | |
| 10 | r | property + rate_plan + rate_detail_config | vp_prod_pms_rate | 2 INNER JOINs, row_number() |
| 11 | r2 | property + rate_plan + rate_detail_config | vp_prod_pms_rate | 2 INNER JOINs, row_number() |
| 12 | rdac | rate_detail_amount_config | vp_prod_pms_rate | Aggregated: 24 multiIf columns |
| 13 | pkg | package_rate_plan_assignment + package + package_detail | vp_prod_pms_rate | 2 INNER JOINs, concat dow |
| 14 | f1 | r + rate_detail_config_room_type_assignment + room_type + rdac + pkg | vp_prod_pms_rate | 3 INNER + 1 LEFT |
| 15 | f2 | r2 + rate_detail_config_room_type_assignment + rate_plan + room_type + pkg | vp_prod_pms_rate | 3 INNER + 1 LEFT |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| r, r2, f1, f2 | vp_prod_pms_rate | Property, RatePlan, RateDetailConfig |
| rdac | vp_prod_pms_rate | RateDetailAmountConfig |
| pkg | vp_prod_pms_rate | PackageRatePlanAssignment, Package, PackageDetail |
| f1, f2 | vp_prod_pms_rate | RateDetailConfigRoomTypeAssignment, RoomType |

## Main Query JOIN Operations (f1 branch)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | r | RateDetailConfigRoomTypeAssignment | INNER | rate_detail_config_room_type_assignment.rate_detail_config_id = r.id | NO |
| 2 | RateDetailConfigRoomTypeAssignment | RoomType | INNER | rate_detail_config_room_type_assignment.room_type_id = room_type.id | NO |
| 3 | r | rdac (CTE) | INNER | rdac.rate_detail_config_id = r.id | NO |
| 4 | r | pkg (CTE) | LEFT | r.rate_plan_id = pkg.rate_plan_id AND pkg.pkg_begin_date <= r.to AND pkg.pkg_end_date >= r.from | NO |

## Main Query JOIN Operations (f2 branch)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 5 | r2 | RateDetailConfigRoomTypeAssignment | INNER | rate_detail_config_room_type_assignment.rate_detail_config_id = r2.id | NO |
| 6 | RateDetailConfigRoomTypeAssignment | RoomType | INNER | rate_detail_config_room_type_assignment.room_type_id = room_type.id | NO |
| 7 | r2 | RatePlan (parent) | INNER | r2.parent_id = rate_plan.rate_plan_id | NO |
| 8 | r2 | pkg (CTE) | LEFT | r2.rate_plan_id = pkg.rate_plan_id AND pkg.pkg_begin_date <= r2.to AND pkg.pkg_end_date >= r2.from | NO |

## Internal CTE JOINs (not counted in main query)

| # | CTE | Join Type | Condition |
|---|-----|-----------|-----------|
| — | r | INNER | rate_plan.property_id = property.id AND rate_plan.is_adv_daily_rate != 1 |
| — | r | INNER | rate_detail_config.rate_plan_id = rate_plan.rate_plan_id |
| — | r2 | INNER | rate_plan.property_id = property.id AND rate_plan.is_adv_daily_rate != 1 |
| — | r2 | INNER | rate_detail_config.rate_plan_id = rate_plan.rate_plan_id |
| — | pkg | INNER | package.id = package_rate_plan_assignment.package_id AND package.package_type = 'INCLUDE' |
| — | pkg | INNER | package_detail.package_id = package.id |

## Join Patterns

- **Total Main Query JOINs:** 8 (4 in f1 + 4 in f2)
- **INNER:** 6
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 4 (property → rate_plan → rate_detail_config → rate_detail_config_room_type_assignment → room_type)

## Special Patterns

- **UNION ALL:** 2 branches (f1 + f2) với cấu trúc JOINs tương tự
- **Date-range JOINs:** 2 LEFT JOINs (f1 JOIN 4, f2 JOIN 8) với pkg_begin_date <= to AND pkg_end_date >= from
- **Self-reference:** f2 JOIN 7: r2.parent_id = rate_plan.rate_plan_id (parent rate plan)
- **Row-number dedup:** r và r2 CTEs sử dụng row_number() OVER (PARTITION BY ... ORDER BY updated_at DESC, created_at DESC)
- **Aggregated CTE:** rdac với 24 multiIf columns pivot từ (apply_for, number_of_people) → adult_1..6, child_1..4, etc.
- **All same database:** Tất cả tables cùng vp_prod_pms_rate
- **Filter:** rate_detail_config.to >= today(), rate_plan.is_adv_daily_rate != 1, package.package_type = 'INCLUDE'

## Validation Queries

```sql
-- f1 JOIN 1: r INNER JOIN rate_detail_config_room_type_assignment
SELECT rdc.rate_plan_id, rdcrta.rateDetailConfigId FROM vp_prod_pms_rate.RateDetailConfig rdc INNER JOIN vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcrta ON rdcrta.rateDetailConfigId = rdc.id WHERE rdc.to >= today() LIMIT 100;

-- f1 JOIN 2: rate_detail_config_room_type_assignment INNER JOIN room_type
SELECT rdcrta.roomTypeId, rt.id FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcrta INNER JOIN vp_prod_pms_rate.RoomType rt ON rdcrta.roomTypeId = rt.id LIMIT 100;

-- f1 JOIN 3: r INNER JOIN rdac (rate_detail_amount_config)
SELECT rdc.id, rdac.rateDetailConfigId FROM vp_prod_pms_rate.RateDetailConfig rdc INNER JOIN vp_prod_pms_rate.RateDetailAmountConfig rdac ON rdac.rateDetailConfigId = rdc.id WHERE rdc.to >= today() LIMIT 100;

-- f1 JOIN 4: r LEFT JOIN pkg (package_rate_plan_assignment + package + package_detail)
SELECT rp.ratePlanId, prpa.ratePlanId FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.PackageRatePlanAssignment prpa ON rp.ratePlanId = prpa.ratePlanId LEFT JOIN vp_prod_pms_rate.Package p ON p.id = prpa.packageId AND p.packageType = 'INCLUDE' WHERE rp.isAdvDailyRate != 1 LIMIT 100;

-- f2 JOIN 5: r2 INNER JOIN rate_detail_config_room_type_assignment (same as f1 JOIN 1)
SELECT rdc.rate_plan_id, rdcrta.rateDetailConfigId FROM vp_prod_pms_rate.RateDetailConfig rdc INNER JOIN vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcrta ON rdcrta.rateDetailConfigId = rdc.id WHERE rdc.to >= today() LIMIT 100;

-- f2 JOIN 6: rate_detail_config_room_type_assignment INNER JOIN room_type (same as f1 JOIN 2)
SELECT rdcrta.roomTypeId, rt.id FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcrta INNER JOIN vp_prod_pms_rate.RoomType rt ON rdcrta.roomTypeId = rt.id LIMIT 100;

-- f2 JOIN 7: r2 INNER JOIN rate_plan (parent)
SELECT rdc.parentId, rp.ratePlanId FROM vp_prod_pms_rate.RateDetailConfig rdc INNER JOIN vp_prod_pms_rate.RatePlan rp ON rdc.parentId = rp.ratePlanId WHERE rdc.to >= today() AND isNotNull(rdc.parentId) LIMIT 100;

-- f2 JOIN 8: r2 LEFT JOIN pkg (same pattern as f1 JOIN 4)
SELECT rp.ratePlanId, prpa.ratePlanId FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.PackageRatePlanAssignment prpa ON rp.ratePlanId = prpa.ratePlanId LEFT JOIN vp_prod_pms_rate.Package p ON p.id = prpa.packageId AND p.packageType = 'INCLUDE' WHERE rp.isAdvDailyRate != 1 LIMIT 100;
```
