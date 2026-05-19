# View: v_master_data_pms_source_code

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_source_code UUID '41c40f01-c466-4ec1-928e-0383638ee08d'
AS SELECT
    s.id AS id,
    s.code AS code,
    s.name AS name,
    s.description AS description,
    s.createdAt AS created_at,
    binToString_1(p.id) AS property_id
FROM vp_prod_pms_rate.Source AS s
LEFT JOIN vp_prod_pms_rate.Property AS p ON s.orgId = binToString_1(p.orgId)
WHERE s.status = 1
```

## CTE Analysis

- **CTEs:** 0

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | Main SELECT | Source + Property | vp_prod_pms_rate | LEFT JOIN on orgId = binToString_1(p.orgId), filter status=1 |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| s | vp_prod_pms_rate | Source |
| p | vp_prod_pms_rate | Property |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Source | Property | LEFT | s.orgId = binToString_1(p.orgId) | NO |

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
- **Identical structure:** Giống hệt v_master_data_pms_market_code (chỉ khác source table)

## Validation Queries

```sql
-- JOIN 1: Source LEFT JOIN Property
SELECT s.orgId, p.orgId FROM vp_prod_pms_rate.Source s LEFT JOIN vp_prod_pms_rate.Property p ON s.orgId = binToString_1(p.orgId) WHERE s.status = 1 LIMIT 100;
```
