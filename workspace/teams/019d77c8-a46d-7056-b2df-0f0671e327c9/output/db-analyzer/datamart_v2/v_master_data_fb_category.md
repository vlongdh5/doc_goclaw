# View: v_master_data_fb_category

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_fb_category UUID '848ad9f1-ae42-468c-ab38-4ef1d389637b'
AS SELECT
    c.Code AS code,
    c.Name AS name,
    c.CreatedDate AS created_date,
    binToString_35(p.Id) AS property_id,
    c.LevelTree AS level_tree,
    c.TransactionCode AS transaction_code
FROM vp_prod_pms_fnb.Categories AS c
LEFT JOIN vp_prod_pms_fnb.Properties AS p ON c.OrganizationId = p.OrganizationId
WHERE 1 AND (c.IsDelete = 0) AND (c.Status = 1)
ORDER BY 5 ASC
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| c | vp_prod_pms_fnb | Categories |
| p | vp_prod_pms_fnb | Properties |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Categories (c) | Properties (p) | LEFT | c.OrganizationId = p.OrganizationId | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Simple Join:** Single LEFT JOIN via OrganizationId
- **Filter:** IsDelete = 0, Status = 1
- **Single Database:** vp_prod_pms_fnb
- **ORDER BY:** LevelTree ASC

## Validation Queries

```sql
-- JOIN 1: Categories LEFT JOIN Properties
SELECT c.OrganizationId, p.OrganizationId FROM vp_prod_pms_fnb.Categories c LEFT JOIN vp_prod_pms_fnb.Properties p ON c.OrganizationId = p.OrganizationId WHERE c.IsDelete = 0 AND c.Status = 1 LIMIT 100;
```
