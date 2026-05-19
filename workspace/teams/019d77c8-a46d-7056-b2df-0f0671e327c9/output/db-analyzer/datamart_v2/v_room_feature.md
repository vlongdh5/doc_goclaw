# View: v_room_feature

## DDL

```sql
CREATE VIEW datamart_v2.v_room_feature UUID '2eaa916a-8571-4095-aaee-3e7cb881a367'
AS SELECT
    c.code AS code,
    c.name AS name,
    c.description AS description,
    c.type AS type,
    c.createdAt AS created_at,
    p.id AS property_id
FROM vp_prod_pms_property.pro_code AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS p ON c.organizationId = p.organizationId
WHERE 1 AND (c.status = 1) AND (c.type = 'room-features')
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| c | vp_prod_pms_property | pro_code |
| p | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | pro_code (c) | pro_hotel (p) | LEFT | c.organizationId = p.organizationId | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Simple view:** Không CTEs, không aggregated tables
- **Single JOIN:** pro_code → pro_hotel qua organizationId
- **Filter:** c.status = 1 AND c.type = 'room-features'
- **Same database:** Cả 2 tables cùng vp_prod_pms_property

## Validation Queries

```sql
-- JOIN 1: pro_code LEFT JOIN pro_hotel
SELECT c.organizationId, p.organizationId FROM vp_prod_pms_property.pro_code c LEFT JOIN vp_prod_pms_property.pro_hotel p ON c.organizationId = p.organizationId WHERE c.status = 1 AND c.type = 'room-features' LIMIT 100;
```
