# View: v_master_data_pms_alert_code

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_alert_code UUID '5fcd6061-1586-403f-a671-999a96c0c344'
AS SELECT
    a.Code AS code,
    a.Description AS description,
    a.IsSystemDefault AS is_system_default,
    a.Seq AS seq,
    a.CreatedAt AS created_at,
    h.id AS property_id
FROM vp_prod_ops_front_office.AlertConfig AS a
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(a.OrganizationId) = h.organizationId
WHERE a.IsDeleted = 0 AND isNotNull(a.OrganizationId)
UNION ALL
SELECT
    a.Code AS code,
    a.Description AS description,
    a.IsSystemDefault AS is_system_default,
    a.Seq AS seq,
    a.CreatedAt AS created_at,
    binToString(a.PropertyId) AS property_id
FROM vp_prod_ops_front_office.AlertConfig AS a
WHERE a.IsDeleted = 0 AND isNotNull(a.PropertyId)
```

## CTE Analysis

- **CTEs:** 0
- **UNION ALL:** 2 SELECT statements

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | SELECT 1 | AlertConfig + pro_hotel | vp_prod_ops_front_office, vp_prod_pms_property | LEFT JOIN on OrganizationId, filter IsDeleted=0, isNotNull(OrganizationId) |
| 2 | SELECT 2 | AlertConfig | vp_prod_ops_front_office | No JOIN, filter IsDeleted=0, isNotNull(PropertyId) |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| a | vp_prod_ops_front_office | AlertConfig |
| h | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | AlertConfig | pro_hotel | LEFT | binToString(a.OrganizationId) = h.organizationId | YES |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1
- **Max Chain Depth:** 1
- **UNION ALL:** 2 branches (1 có JOIN, 1 standalone)

## Special Patterns

- **binToString():** 1 JOIN sử dụng binToString()
- **UNION ALL:** View ghép 2 SELECT với UNION ALL
- **Filter patterns:** IsDeleted = 0, isNotNull() trên cả 2 branches
- **Simple 1-table → 1-table:** Chỉ 1 JOIN duy nhất

## Validation Queries

```sql
-- JOIN 1: AlertConfig LEFT JOIN pro_hotel
SELECT a.OrganizationId, h.organizationId FROM vp_prod_ops_front_office.AlertConfig a LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(a.OrganizationId) = h.organizationId WHERE a.IsDeleted = 0 AND isNotNull(a.OrganizationId) LIMIT 100;
```
