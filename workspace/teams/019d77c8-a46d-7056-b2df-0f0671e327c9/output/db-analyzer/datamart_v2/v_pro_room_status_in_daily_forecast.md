# View: v_pro_room_status_in_daily_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_pro_room_status_in_daily_forecast UUID '87c13f75-94e7-4df3-803e-55cafa7f2145'
AS SELECT
    prs.organizationId AS organizationId,
    prs.propertyId AS propertyId,
    prs.roomClassId AS roomClassId,
    prc.code AS roomclasscode,
    countDistinct(prs.id) AS room_total,
    countDistinct(multiIf(roomStatus = 'OUT_OF_ORDER', prs.id, NULL)) AS room_OOO,
    countDistinct(multiIf(roomStatus = 'OUT_OF_SERVICE', prs.id, NULL)) AS room_OOS,
    countDistinct(multiIf(roomStatus = 'DIRTY', prs.id, NULL)) AS room_dirty,
    countDistinct(multiIf(roomStatus = 'CLEAN', prs.id, NULL)) AS room_clean,
    countDistinct(multiIf(roomStatus = 'PICK_UP', prs.id, NULL)) AS room_pickup,
    countDistinct(multiIf(roomStatus = 'INSPECTED', prs.id, NULL)) AS room_inspected
FROM vp_prod_pms_room_management.pro_room_status AS prs
LEFT JOIN vp_prod_pms_property.pro_room_class AS prc ON (prs.propertyId = prc.hotelId) AND (prs.roomClassId = prc.id) AND (prs.isPseudo = 0) AND (prs.isDeleted = 0) AND (prc.isDeleted = 0)
WHERE (prs.isPseudo = 0) AND (prs.isDeleted = 0) AND isNotNull(prs.roomClassId) AND (excludeProperty(prs.propertyId) = 1)
GROUP BY 1, 2, 3, 4
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| prs | vp_prod_pms_room_management | pro_room_status |
| prc | vp_prod_pms_property | pro_room_class |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | pro_room_status (prs) | pro_room_class (prc) | LEFT | prs.propertyId = prc.hotelId AND prs.roomClassId = prc.id AND prs.isPseudo = 0 AND prs.isDeleted = 0 AND prc.isDeleted = 0 | YES |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1
- **Max Chain Depth:** 1

## Special Patterns

- **Composite Key JOIN:** 5 conditions in JOIN (2 FK columns + 3 filter conditions embedded in ON clause)
- **Cross-DB JOIN:** vp_prod_pms_room_management → vp_prod_pms_property
- **Aggregation:** GROUP BY 1-4 with countDistinct + multiIf for room status counts
- **Filter:** isPseudo = 0, isDeleted = 0, isNotNull(roomClassId), excludeProperty(propertyId) = 1
- **Multi-Database:** 2 databases (vp_prod_pms_room_management, vp_prod_pms_property)

## Validation Queries

```sql
-- JOIN 1: pro_room_status LEFT JOIN pro_room_class (4-col composite key)
SELECT prs.propertyId, prc.hotelId, prs.roomClassId, prc.id FROM vp_prod_pms_room_management.pro_room_status prs LEFT JOIN vp_prod_pms_property.pro_room_class prc ON prs.propertyId = prc.hotelId AND prs.roomClassId = prc.id WHERE prs.isPseudo = 0 AND prs.isDeleted = 0 AND isNotNull(prs.roomClassId) AND excludeProperty(prs.propertyId) = 1 LIMIT 100;
```
