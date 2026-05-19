# View: v_group_package_summary_by_current_date

## DDL

```sql
CREATE VIEW datamart_v2.v_group_package_summary_by_current_date UUID '2e4be098-c8e0-4b8a-b9b2-2fe022d1373d'
AS WITH
    allotment AS (SELECT id, uuid_id, uuid_propertyId AS uuid_property_id, paxRoom AS pax_room, allotmentType AS allotment_type, status FROM vp_prod_pms_rate.Allotment WHERE excludeProperty(binToString_1(propertyId)) = 1),
    allotment_detail AS (SELECT allotmentId AS allotment_id, date, uuid_roomTypeId AS uuid_room_type_id, maxNumOfRoom AS max_num_of_room FROM vp_prod_pms_rate.AllotmentDetail),
    allotment_inventory_record AS (SELECT allotmentId AS allotment_id, date, roomTypeId AS room_type_id, quantity FROM vp_prod_pms_rate.AllotmentInventoryRecord),
    room_type AS (SELECT uuid_id, roomTypeCode AS room_type_code, isPseudo AS is_pseudo FROM vp_prod_pms_rate.RoomType WHERE excludeProperty(binToString_1(propertyId)) = 1),
    allotment_rate_plan AS (SELECT allotmentId AS allotment_id, ratePlanId AS rate_plan_id, isPrimaryRate AS is_primary_rate FROM vp_prod_pms_rate.AllotmentRatePlan WHERE excludeProperty(binToString_1(propertyId)) = 1),
    package_rate_plan_assignment AS (SELECT ratePlanId AS rate_plan_id, packageId AS package_id FROM vp_prod_pms_rate.PackageRatePlanAssignment WHERE excludeProperty(binToString_1(propertyId)) = 1),
    rate_plan AS (SELECT ratePlanId AS rate_plan_id, uuid_orgId AS uuid_org_id FROM vp_prod_pms_rate.RatePlan WHERE excludeProperty(binToString_1(propertyId)) = 1),
    package AS (SELECT id, code, isBreakfast AS is_breakfast, isLunch AS is_lunch, isDinner AS is_dinner, calculationRule AS calculation_rule, status FROM vp_prod_pms_rate.Package WHERE excludeProperty(binToString_1(propertyId)) = 1),
    rmr AS (SELECT allotment_inventory_record.date, allotment.id, allotment_inventory_record.room_type_id, sum(allotment_inventory_record.quantity) AS pickup_room FROM allotment INNER JOIN allotment_inventory_record ON allotment.uuid_id = allotment_inventory_record.allotment_id INNER JOIN room_type ON allotment_inventory_record.room_type_id = room_type.uuid_id AND room_type.is_pseudo = 0 GROUP BY 1,2,3)
SELECT allotment_detail.date, allotment.id, coalesce(toInt64(allotment.pax_room), 2) AS pax_room, ..., sum(multiIf(package.is_breakfast=1 AND package.calculation_rule IN ('PER_ADULT','PER_PERSON'), coalesce(max_num_of_room,0)-coalesce(pickup_room,0), 0)) AS breakfast, ... FROM allotment
INNER JOIN allotment_detail ON allotment.id = allotment_detail.allotment_id AND (allotment.allotment_type = 1 OR (allotment.allotment_type = 2 AND coalesce(allotment.status, 0) IN (2,3,6))) AND allotment_detail.date >= today()-2
INNER JOIN room_type ON allotment_detail.uuid_room_type_id = room_type.uuid_id AND room_type.is_pseudo = 0
LEFT JOIN rmr ON allotment.id = rmr.id AND allotment_detail.uuid_room_type_id = rmr.room_type_id AND allotment_detail.date = rmr.date
LEFT JOIN allotment_rate_plan ON allotment.id = allotment_rate_plan.allotment_id AND allotment_rate_plan.is_primary_rate = 1
LEFT JOIN rate_plan ON allotment_rate_plan.rate_plan_id = rate_plan.rate_plan_id
LEFT JOIN package_rate_plan_assignment ON rate_plan.rate_plan_id = package_rate_plan_assignment.rate_plan_id
LEFT JOIN package ON package_rate_plan_assignment.package_id = package.id AND package.status = 1
GROUP BY 1..10
```

## CTE Analysis

- **CTEs:** 9

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | allotment | Allotment | vp_prod_pms_rate | Filter: excludeProperty(binToString_1(propertyId)) = 1 |
| 2 | allotment_detail | AllotmentDetail | vp_prod_pms_rate | |
| 3 | allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate | |
| 4 | room_type | RoomType | vp_prod_pms_rate | Filter: excludeProperty; is_pseudo |
| 5 | allotment_rate_plan | AllotmentRatePlan | vp_prod_pms_rate | Filter: excludeProperty; is_primary_rate |
| 6 | package_rate_plan_assignment | PackageRatePlanAssignment | vp_prod_pms_rate | Filter: excludeProperty |
| 7 | rate_plan | RatePlan | vp_prod_pms_rate | Filter: excludeProperty |
| 8 | package | Package | vp_prod_pms_rate | Filter: excludeProperty; status, code, calculation_rule |
| 9 | rmr | allotment + allotment_inventory_record + room_type | — | Derived: 2 INNER JOINs + GROUP BY; pickup_room aggregation |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| allotment | vp_prod_pms_rate | Allotment |
| allotment_detail | vp_prod_pms_rate | AllotmentDetail |
| allotment_inventory_record | vp_prod_pms_rate | AllotmentInventoryRecord |
| room_type | vp_prod_pms_rate | RoomType |
| allotment_rate_plan | vp_prod_pms_rate | AllotmentRatePlan |
| package_rate_plan_assignment | vp_prod_pms_rate | PackageRatePlanAssignment |
| rate_plan | vp_prod_pms_rate | RatePlan |
| package | vp_prod_pms_rate | Package |

## All JOIN Operations (across CTEs + main query)

### rmr CTE JOINs (2)
| # | Source | Target | Type | Condition | Cross-DB | Location |
|---|--------|--------|------|-----------|----------|----------|
| C1 | allotment | allotment_inventory_record | INNER | allotment.uuid_id = allotment_inventory_record.allotment_id | NO | CTE rmr |
| C2 | allotment_inventory_record | room_type | INNER | allotment_inventory_record.room_type_id = room_type.uuid_id AND room_type.is_pseudo = 0 | NO | CTE rmr |

### Main Query JOINs (7)
| # | Source | Target | Type | Condition | Cross-DB |
|---|--------|--------|------|-----------|----------|
| M1 | allotment | allotment_detail | INNER | allotment.id = allotment_detail.allotment_id AND (allotment_type = 1 OR (allotment_type = 2 AND status IN (2,3,6))) AND date >= today()-2 | NO |
| M2 | allotment_detail | room_type | INNER | allotment_detail.uuid_room_type_id = room_type.uuid_id AND room_type.is_pseudo = 0 | NO |
| M3 | allotment | rmr | LEFT | allotment.id = rmr.id AND allotment_detail.uuid_room_type_id = rmr.room_type_id AND allotment_detail.date = rmr.date | NO |
| M4 | allotment | allotment_rate_plan | LEFT | allotment.id = allotment_rate_plan.allotment_id AND allotment_rate_plan.is_primary_rate = 1 | NO |
| M5 | allotment_rate_plan | rate_plan | LEFT | allotment_rate_plan.rate_plan_id = rate_plan.rate_plan_id | NO |
| M6 | rate_plan | package_rate_plan_assignment | LEFT | rate_plan.rate_plan_id = package_rate_plan_assignment.rate_plan_id | NO |
| M7 | package_rate_plan_assignment | package | LEFT | package_rate_plan_assignment.package_id = package.id AND package.status = 1 | NO |

## Join Patterns

- **Total JOINs:** 9 (2 CTE-level + 7 main query)
- **INNER:** 4
- **LEFT:** 5
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0 (all same database: vp_prod_pms_rate)
- **Max Chain Depth:** 5 (allotment → allotment_detail → rmr; allotment → allotment_rate_plan → rate_plan → package_rate_plan_assignment → package)
- **Composite Key JOINs:** M1 (3-condition: id + allotment_type/status + date), M3 (3-col: id + room_type_id + date)
- **Multi-Database:** 1 database only

## Special Patterns

- **Allotment type filter in JOIN:** M1 filters on allotment_type = 1 (hard block) OR (allotment_type = 2 (group) AND status IN (2,3,6)) — complex business logic embedded in JOIN condition
- **Date filter in JOIN:** M1 filters allotment_detail.date >= today()-2 — recent data only
- **Primary rate plan pattern:** M4 filters is_primary_rate = 1 — only primary rate plans
- **Rate plan → Package chain:** M5→M6→M7 forms a 4-table chain: allotment_rate_plan → rate_plan → package_rate_plan_assignment → package — maps allotments to packages via rate plans
- **Package meal flags:** breakfast/lunch/dinner computed via sum(multiIf(package.is_breakfast=1 AND calculation_rule IN ('PER_ADULT','PER_PERSON'), max_num_of_room - pickup_room, 0))
- **Package code patterns:** VAP% (VAP package), SAF% (SAF package) — special package types
- **pickup_room calculation:** rmr CTE aggregates sum(quantity) from allotment_inventory_record grouped by date+allotment+room_type
- **binToString_1():** Custom function variant used in excludeProperty filters across 6 CTEs
- **GROUP BY 10 columns:** Main query aggregates on date, id, pax_room, uuid_id, property_id, uuid_room_type_id, room_type_code, quantity, pickup, organization_id
- **Single database:** All 8 base tables in vp_prod_pms_rate — rate/allotment management domain

## Validation Queries

```sql
-- C1: allotment INNER JOIN allotment_inventory_record (rmr CTE)
SELECT a.uuid_id, air.allotmentId FROM vp_prod_pms_rate.Allotment a INNER JOIN vp_prod_pms_rate.AllotmentInventoryRecord air ON a.uuid_id = air.allotmentId WHERE excludeProperty(binToString_1(a.propertyId)) = 1 LIMIT 100;

-- C2: allotment_inventory_record INNER JOIN room_type (rmr CTE)
SELECT air.roomTypeId, rt.uuid_id FROM vp_prod_pms_rate.AllotmentInventoryRecord air INNER JOIN vp_prod_pms_rate.RoomType rt ON air.roomTypeId = rt.uuid_id WHERE rt.isPseudo = 0 LIMIT 100;

-- M1: allotment INNER JOIN allotment_detail (with type/status/date filters)
SELECT a.id, ad.allotmentId FROM vp_prod_pms_rate.Allotment a INNER JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId WHERE a.allotmentType IN (1, 2) AND ad.date >= (today() - toIntervalDay(2)) LIMIT 100;

-- M2: allotment_detail INNER JOIN room_type
SELECT ad.uuid_roomTypeId, rt.uuid_id FROM vp_prod_pms_rate.AllotmentDetail ad INNER JOIN vp_prod_pms_rate.RoomType rt ON ad.uuid_roomTypeId = rt.uuid_id WHERE rt.isPseudo = 0 LIMIT 100;

-- M3: allotment LEFT JOIN rmr (3-col composite) — validated via underlying tables
SELECT a.id, ad.uuid_roomTypeId, ad.date, air.allotmentId, air.roomTypeId, air.date FROM vp_prod_pms_rate.Allotment a INNER JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord air ON a.uuid_id = air.allotmentId AND ad.uuid_roomTypeId = air.roomTypeId AND ad.date = air.date LIMIT 100;

-- M4: allotment LEFT JOIN allotment_rate_plan (primary rate)
SELECT a.id, arp.allotmentId FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentRatePlan arp ON a.id = arp.allotmentId AND arp.isPrimaryRate = 1 LIMIT 100;

-- M5: allotment_rate_plan LEFT JOIN rate_plan
SELECT arp.ratePlanId, rp.ratePlanId FROM vp_prod_pms_rate.AllotmentRatePlan arp LEFT JOIN vp_prod_pms_rate.RatePlan rp ON arp.ratePlanId = rp.ratePlanId LIMIT 100;

-- M6: rate_plan LEFT JOIN package_rate_plan_assignment
SELECT rp.ratePlanId, prpa.ratePlanId FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.PackageRatePlanAssignment prpa ON rp.ratePlanId = prpa.ratePlanId LIMIT 100;

-- M7: package_rate_plan_assignment LEFT JOIN package (status filter)
SELECT prpa.packageId, p.id FROM vp_prod_pms_rate.PackageRatePlanAssignment prpa LEFT JOIN vp_prod_pms_rate.Package p ON prpa.packageId = p.id AND p.status = 1 LIMIT 100;
```
