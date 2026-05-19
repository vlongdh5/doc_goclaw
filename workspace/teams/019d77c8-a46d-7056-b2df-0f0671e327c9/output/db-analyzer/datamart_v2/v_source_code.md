# View: v_source_code

## DDL

```sql
CREATE VIEW datamart_v2.v_source_code UUID 'f135e325-bc56-4446-8cbe-15f56bcd48de'
AS SELECT
    s.id AS id,
    s.code AS code,
    s.name AS name,
    s.description AS description,
    s.createdAt AS created_at,
    p.id AS property_id
FROM vp_prod_pms_rate.Source AS s
LEFT JOIN vp_prod_pms_rate.Property AS p ON s.orgId = p.orgId
WHERE 1 AND (s.status = 1)
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| s | vp_prod_pms_rate | Source |
| p | vp_prod_pms_rate | Property |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Source (s) | Property (p) | LEFT | s.orgId = p.orgId | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Simple view:** Không CTEs, 1 JOIN duy nhất
- **Single JOIN:** Source → Property qua orgId
- **Filter:** s.status = 1
- **Same database:** Cả 2 tables cùng vp_prod_pms_rate

## Validation Queries

```sql
-- JOIN 1: Source LEFT JOIN Property
SELECT s.orgId, p.orgId FROM vp_prod_pms_rate.Source s LEFT JOIN vp_prod_pms_rate.Property p ON s.orgId = p.orgId WHERE s.status = 1 LIMIT 100;
```
