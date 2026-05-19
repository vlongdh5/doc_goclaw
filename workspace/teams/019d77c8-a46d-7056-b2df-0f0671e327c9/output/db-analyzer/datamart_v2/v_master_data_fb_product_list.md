# View: v_master_data_fb_product_list

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_fb_product_list UUID '2ee45e67-3130-4e6e-81ec-abb167b6ace0'
AS SELECT
    pr.Code AS code,
    pr.Name AS name,
    pr.CreatedDate AS created_date,
    binToString_35(pr.PropertyId) AS property_id,
    c.Code AS category_code,
    c.Name AS category_name
FROM vp_prod_pms_fnb.Products AS pr
LEFT JOIN vp_prod_pms_fnb.Categories AS c ON pr.CategoryId = c.Id
WHERE 1 AND (pr.IsDelete = 0) AND (pr.Status = 1)
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| pr | vp_prod_pms_fnb | Products |
| c | vp_prod_pms_fnb | Categories |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Products (pr) | Categories (c) | LEFT | pr.CategoryId = c.Id | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Simple Join:** Single LEFT JOIN via CategoryId → Id
- **Filter:** pr.IsDelete = 0, pr.Status = 1
- **Single Database:** vp_prod_pms_fnb
- **binToString_35():** Used on property_id output

## Validation Queries

```sql
-- JOIN 1: Products LEFT JOIN Categories
SELECT pr.CategoryId, c.Id FROM vp_prod_pms_fnb.Products pr LEFT JOIN vp_prod_pms_fnb.Categories c ON pr.CategoryId = c.Id WHERE pr.IsDelete = 0 AND pr.Status = 1 LIMIT 100;
```
