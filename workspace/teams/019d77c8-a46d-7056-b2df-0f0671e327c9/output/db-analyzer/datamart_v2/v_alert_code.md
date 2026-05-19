# View: v_alert_code

## DDL

```sql
CREATE VIEW datamart_v2.v_alert_code UUID '318dc96a-ff10-4dca-ac8a-d552ee6a29a4'
AS SELECT
    a.Code AS code,
    a.Description AS description,
    a.IsSystemDefault AS is_system_default,
    a.Seq AS seq,
    a.CreatedAt AS created_at,
    h.id AS property_id
FROM vp_prod_ops_front_office.AlertConfig AS a
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(a.OrganizationId) = h.organizationId
WHERE (1 = 1) AND (a.IsDeleted = 0) AND isNotNull(a.OrganizationId)
UNION ALL
SELECT
    a.Code AS code,
    a.Description AS description,
    a.IsSystemDefault AS is_system_default,
    a.Seq AS seq,
    a.CreatedAt AS created_at,
    binToString(a.PropertyId) AS property_id
FROM vp_prod_ops_front_office.AlertConfig AS a
WHERE (1 = 1) AND (a.IsDeleted = 0) AND isNotNull(a.PropertyId)
```

## CTE Analysis

- **CTEs:** 0
- **Structure:** UNION ALL với 2 branches — không sử dụng CTE

## Base Tables

| Alias | Database | Table | Branch |
|-------|----------|-------|--------|
| a | vp_prod_ops_front_office | AlertConfig | Both (1 & 2) |
| h | vp_prod_pms_property | pro_hotel | Branch 1 only |

## JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Branch |
|---|-------------|-------------|-----------|-----------|--------|
| 1 | AlertConfig (a) | pro_hotel (h) | LEFT | binToString(a.OrganizationId) = h.organizationId | 1 |

- **Branch 2:** Không có JOIN — SELECT trực tiếp từ AlertConfig, property_id = binToString(a.PropertyId)

## Join Patterns

- **Total JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (vp_prod_ops_front_office → vp_prod_pms_property)
- **Max Chain Depth:** 1

## Special Patterns

- **UNION ALL:** View gồm 2 branches kết hợp bằng UNION ALL
  - Branch 1: AlertConfig JOIN pro_hotel qua OrganizationId → lấy property_id từ hotel.id
  - Branch 2: AlertConfig standalone → lấy property_id từ binToString(PropertyId)
- **binToString():** Cross-DB join sử dụng binToString() để convert binary OrganizationId sang string
- **WHERE Filters:**
  - Branch 1: `a.IsDeleted = 0` AND `isNotNull(a.OrganizationId)`
  - Branch 2: `a.IsDeleted = 0` AND `isNotNull(a.PropertyId)`

## Column Mapping

| View Column | Branch 1 Source | Branch 2 Source |
|-------------|----------------|----------------|
| code | a.Code | a.Code |
| description | a.Description | a.Description |
| is_system_default | a.IsSystemDefault | a.IsSystemDefault |
| seq | a.Seq | a.Seq |
| created_at | a.CreatedAt | a.CreatedAt |
| property_id | h.id | binToString(a.PropertyId) |

## Validation Queries

```sql
-- JOIN 1: AlertConfig LEFT JOIN pro_hotel (branch 1)
SELECT * FROM vp_prod_ops_front_office.AlertConfig a LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(a.OrganizationId) = h.organizationId WHERE (1 = 1) AND (a.IsDeleted = 0) AND isNotNull(a.OrganizationId) LIMIT 100;
```
