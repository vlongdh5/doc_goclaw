# View: v_master_data_product_option

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_product_option UUID 'e8bf7cc6-4217-4059-8310-3dbd27f456cd'
AS SELECT
    p2.Name AS group_name,
    p1.Code AS code,
    p1.Name AS name,
    p1.CreatedDate AS created_date,
    binToString_35(p1.PropertyId) AS property_id
FROM vp_prod_pms_fnb.ProductOptions AS p1
LEFT JOIN vp_prod_pms_fnb.ProductOptions AS p2 ON p1.ParentId = p2.Id
WHERE p1.IsDelete = 0 AND p1.Level = 2
```

## CTE Analysis

- **CTEs:** 0

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | Main SELECT | ProductOptions (self-join) | vp_prod_pms_fnb | LEFT JOIN self on ParentId = Id, filter IsDelete=0, Level=2 |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| p1 | vp_prod_pms_fnb | ProductOptions |
| p2 | vp_prod_pms_fnb | ProductOptions (self-join alias) |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | ProductOptions (p1) | ProductOptions (p2) | LEFT | p1.ParentId = p2.Id | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Self-JOIN:** Cùng table ProductOptions join với chính nó (parent-child hierarchy)
- **Single database:** vp_prod_pms_fnb
- **binToString_35():** Sử dụng binToString_35() cho property_id
- **Filter:** IsDelete=0 AND Level=2 (chỉ lấy level 2 items)
- **Hierarchical pattern:** ParentId → Id để lấy group name từ parent record

## Validation Queries

```sql
-- JOIN 1: ProductOptions self-join (parent-child)
SELECT p1.ParentId, p2.Id FROM vp_prod_pms_fnb.ProductOptions p1 LEFT JOIN vp_prod_pms_fnb.ProductOptions p2 ON p1.ParentId = p2.Id WHERE p1.IsDelete = 0 AND p1.Level = 2 LIMIT 100;
```
