# View: v_market_code

## DDL

```sql
CREATE VIEW datamart_v2.v_market_code UUID '9fb47135-b0b1-4378-bdab-eaff1830c280'
AS SELECT
    m.id AS id,
    m.code AS code,
    m.name AS name,
    m.description AS description,
    m.createdAt AS created_at,
    p.id AS property_id
FROM vp_prod_pms_rate.Market AS m
LEFT JOIN vp_prod_pms_rate.Property AS p ON m.orgId = p.orgId
WHERE 1 AND (m.status = 1)
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| m | vp_prod_pms_rate | Market |
| p | vp_prod_pms_rate | Property |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Market (m) | Property (p) | LEFT | m.orgId = p.orgId | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Simple Join:** Single LEFT JOIN via orgId
- **Filter:** m.status = 1
- **Single Database:** vp_prod_pms_rate

## Validation Queries

```sql
-- JOIN 1: Market LEFT JOIN Property
SELECT m.orgId, p.orgId FROM vp_prod_pms_rate.Market m LEFT JOIN vp_prod_pms_rate.Property p ON m.orgId = p.orgId WHERE m.status = 1 LIMIT 100;
```
