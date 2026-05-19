# View: v_bed

## DDL

```sql
CREATE VIEW datamart_v2.v_bed UUID 'ea631f86-374e-4305-ad77-d63243823e14'
AS SELECT
    c.code AS code,
    c.name AS name,
    c.description AS description,
    c.type AS type,
    c.createdAt AS created_at,
    p.id AS property_id
FROM vp_prod_pms_property.pro_code AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS p ON c.organizationId = p.organizationId
WHERE 1 AND (c.status = 1) AND (c.type = 'bed')
```

## CTE Analysis

- **CTEs:** 0
- **Direct FROM:** Yes — query sử dụng base tables trực tiếp, không qua CTE

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| c | vp_prod_pms_property | pro_code |
| p | vp_prod_pms_property | pro_hotel |

## JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | pro_code (c) | pro_hotel (p) | LEFT | c.organizationId = p.organizationId | NO |

## Join Patterns

- **Total JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## WHERE Filters

- `c.status = 1` — Chỉ lấy pro_code có status active
- `c.type = 'bed'` — Chỉ lấy records loại 'bed'

## Column Mapping

| View Column | Source Expression |
|-------------|------------------|
| code | c.code |
| name | c.name |
| description | c.description |
| type | c.type |
| created_at | c.createdAt |
| property_id | p.id |

## Validation Queries

```sql
-- JOIN 1: pro_code LEFT JOIN pro_hotel
SELECT * FROM vp_prod_pms_property.pro_code c LEFT JOIN vp_prod_pms_property.pro_hotel p ON c.organizationId = p.organizationId WHERE c.status = 1 AND c.type = 'bed' LIMIT 100;
```
