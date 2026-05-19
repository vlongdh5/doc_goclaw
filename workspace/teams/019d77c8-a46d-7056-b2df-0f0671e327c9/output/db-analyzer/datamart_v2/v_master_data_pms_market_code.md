# View: v_master_data_pms_market_code

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_market_code UUID '06d46e59-2d51-4252-8d0a-cffe3d2332df'
AS SELECT
    m.id AS id,
    m.code AS code,
    m.name AS name,
    m.description AS description,
    m.createdAt AS created_at,
    binToString_1(p.id) AS property_id
FROM vp_prod_pms_rate.Market AS m
LEFT JOIN vp_prod_pms_rate.Property AS p ON m.orgId = binToString_1(p.orgId)
WHERE m.status = 1
```

## CTE Analysis

- **CTEs:** 0

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | Main SELECT | Market + Property | vp_prod_pms_rate | LEFT JOIN on orgId = binToString_1(p.orgId), filter status=1 |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| m | vp_prod_pms_rate | Market |
| p | vp_prod_pms_rate | Property |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Market | Property | LEFT | m.orgId = binToString_1(p.orgId) | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Single database:** Cả 2 tables cùng trong vp_prod_pms_rate
- **binToString_1():** 1 JOIN sử dụng binToString_1() (khác binToString thường)
- **Filter:** status=1

## Validation Queries

```sql
-- JOIN 1: Market LEFT JOIN Property
SELECT m.orgId, p.orgId FROM vp_prod_pms_rate.Market m LEFT JOIN vp_prod_pms_rate.Property p ON m.orgId = binToString_1(p.orgId) WHERE m.status = 1 LIMIT 100;
```
