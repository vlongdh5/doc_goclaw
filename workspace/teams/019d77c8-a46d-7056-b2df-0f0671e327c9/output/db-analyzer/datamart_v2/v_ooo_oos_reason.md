# View: v_ooo_oos_reason

## DDL

```sql
CREATE VIEW datamart_v2.v_ooo_oos_reason UUID '2b3c4680-6274-496c-9c64-4af9c56c1211'
AS SELECT
    Code AS code,
    Description AS description,
    binToString(PropertyId) AS property_id
FROM vp_prod_ops_front_office.BlockReasonConfig
WHERE (1 = 1) AND (IsDeleted = 0) AND isNotNull(PropertyId)
UNION ALL
SELECT
    c.Code AS code,
    c.Description AS description,
    h.id AS property_id
FROM vp_prod_ops_front_office.BlockReasonConfig AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(c.OrganizationId) = h.organizationId
WHERE (1 = 1) AND (c.IsDeleted = 0) AND isNotNull(c.OrganizationId)
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| BlockReasonConfig | vp_prod_ops_front_office | BlockReasonConfig |
| h | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB | Notes |
|---|-------------|-------------|-----------|-----------|----------|-------|
| 1 | BlockReasonConfig (alias c) | pro_hotel (alias h) | LEFT | binToString(c.OrganizationId) = h.organizationId | YES | Only in UNION ALL branch 2 |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1
- **Max Chain Depth:** 1 (BlockReasonConfig → pro_hotel)
- **binToString():** JOIN 1
- **UNION ALL:** 2 branches (branch 1: no JOINs, direct from BlockReasonConfig; branch 2: LEFT JOIN pro_hotel)
- **Multi-Database:** 2 databases involved

## Special Patterns

- **UNION ALL structure:**
  - **Branch 1:** Direct SELECT from BlockReasonConfig WHERE isNotNull(PropertyId) — maps PropertyId directly
  - **Branch 2:** LEFT JOIN BlockReasonConfig → pro_hotel via OrganizationId → maps hotel id
- **Different mapping strategies:** Branch 1 uses PropertyId (binary → string), Branch 2 uses OrganizationId (binary → string) to lookup hotel id
- **Same filter:** Both branches use IsDeleted = 0
- **Simple view:** Only 3 output columns (code, description, property_id)
- **Cross-DB:** BlockReasonConfig (vp_prod_ops_front_office) → pro_hotel (vp_prod_pms_property)

## Validation Queries

```sql
-- JOIN 1: BlockReasonConfig LEFT JOIN pro_hotel (UNION ALL branch 2)
SELECT c.OrganizationId, h.id FROM vp_prod_ops_front_office.BlockReasonConfig c LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(c.OrganizationId) = h.organizationId WHERE c.IsDeleted = 0 AND isNotNull(c.OrganizationId) LIMIT 100;
```
