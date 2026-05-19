# View: v_master_data_pms_bed

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_bed UUID '4916e573-caaf-485b-b737-68c6de81b12e'
AS SELECT
    c.code AS code,
    c.name AS name,
    c.description AS description,
    c.type AS type,
    c.createdAt AS created_at,
    p.id AS property_id
FROM vp_prod_pms_property.pro_code AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS p ON c.organizationId = p.organizationId
WHERE c.status = 1 AND c.type = 'bed'
```

## CTE Analysis

- **CTEs:** 0

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | Main SELECT | pro_code + pro_hotel | vp_prod_pms_property | LEFT JOIN on organizationId, filter status=1, type='bed' |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| c | vp_prod_pms_property | pro_code |
| p | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | pro_code | pro_hotel | LEFT | c.organizationId = p.organizationId | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Single database:** Cả 2 tables cùng trong vp_prod_pms_property
- **Simple 1-table → 1-table:** Chỉ 1 JOIN duy nhất
- **Filter:** status=1 AND type='bed'

## Validation Queries

```sql
-- JOIN 1: pro_code LEFT JOIN pro_hotel
SELECT c.organizationId, p.organizationId FROM vp_prod_pms_property.pro_code c LEFT JOIN vp_prod_pms_property.pro_hotel p ON c.organizationId = p.organizationId WHERE c.status = 1 AND c.type = 'bed' LIMIT 100;
```
