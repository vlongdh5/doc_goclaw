# View: v_cancellation_reason

## DDL

```sql
CREATE VIEW datamart_v2.v_cancellation_reason UUID '745330de-f0ae-400f-859f-2a969d324626'
AS SELECT
    Code AS code,
    Description AS description,
    binToString(PropertyId) AS property_id
FROM vp_prod_ops_front_office.CancellationConfig
WHERE (1 = 1) AND (IsDeleted = 0) AND isNotNull(PropertyId)
UNION ALL
SELECT
    c.Code AS code,
    c.Description AS description,
    h.id AS property_id
FROM vp_prod_ops_front_office.CancellationConfig AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(c.OrganizationId) = h.organizationId
WHERE (1 = 1) AND (c.IsDeleted = 0) AND isNotNull(c.OrganizationId)
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| c | vp_prod_ops_front_office | CancellationConfig |
| h | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | CancellationConfig (c) | pro_hotel (h) | LEFT | binToString(c.OrganizationId) = h.organizationId | YES |

**Note:** View sử dụng UNION ALL với 2 SELECT. SELECT 1 không có JOINs. SELECT 2 có 1 LEFT JOIN.

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 1)
- **Max Chain Depth:** 1

## Special Patterns

- **UNION ALL:** View gồm 2 SELECT statements
- **binToString():** 1 JOIN sử dụng binToString()
- **Organization-level JOIN:** JOIN qua organizationId thay vì propertyId
- **Filter:** IsDeleted = 0, isNotNull(PropertyId/OrganizationId)

## Validation Queries

```sql
-- JOIN 1: CancellationConfig LEFT JOIN pro_hotel (via OrganizationId)
SELECT c.OrganizationId, h.organizationId FROM vp_prod_ops_front_office.CancellationConfig c LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(c.OrganizationId) = h.organizationId WHERE c.IsDeleted = 0 AND isNotNull(c.OrganizationId) LIMIT 100;
```
