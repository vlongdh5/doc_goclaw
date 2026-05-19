# View: v_master_data_fb_menu_list

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_fb_menu_list UUID 'dc4f2a0a-fb0d-49fd-98b1-1567ed642f33'
AS SELECT
    m1.Code AS menu_code_lv1,
    m1.Name AS menu_name_lv1,
    m2.Code AS menu_code_lv2,
    m2.Name AS menu_name_lv2,
    m3.Code AS menu_code_lv3,
    m3.Name AS menu_name_lv3,
    m1.CreatedDate AS created_date,
    binToString_35(m1.PropertyId) AS property_id
FROM vp_prod_pms_fnb.Menus AS m1
LEFT JOIN vp_prod_pms_fnb.Menus AS m2 ON m2.ParentId = m1.Id
LEFT JOIN vp_prod_pms_fnb.Menus AS m3 ON m3.ParentId = m2.Id
WHERE 1 AND (m1.IsDelete = 0) AND (m1.Level = 1)
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| m1 | vp_prod_pms_fnb | Menus |
| m2 | vp_prod_pms_fnb | Menus |
| m3 | vp_prod_pms_fnb | Menus |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Menus (m1) | Menus (m2) | LEFT | m2.ParentId = m1.Id | NO |
| 2 | Menus (m2) | Menus (m3) | LEFT | m3.ParentId = m2.Id | NO |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 0
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 3 (m1 → m2 → m3)

## Special Patterns

- **Self-JOIN (hierarchy):** Same table Menus joined 3 times (m1, m2, m3) for 3-level menu hierarchy
- **Parent-Child Pattern:** ParentId → Id for each level
- **Filter:** m1.IsDelete = 0, m1.Level = 1 (starts from root level)
- **Single Database:** vp_prod_pms_fnb
- **binToString_35():** Used on property_id output

## Validation Queries

```sql
-- JOIN 1: Menus (m1) LEFT JOIN Menus (m2) via ParentId
SELECT m1.Id, m2.ParentId FROM vp_prod_pms_fnb.Menus m1 LEFT JOIN vp_prod_pms_fnb.Menus m2 ON m2.ParentId = m1.Id WHERE m1.IsDelete = 0 AND m1.Level = 1 LIMIT 100;

-- JOIN 2: Menus (m2) LEFT JOIN Menus (m3) via ParentId
SELECT m2.Id, m3.ParentId FROM vp_prod_pms_fnb.Menus m2 LEFT JOIN vp_prod_pms_fnb.Menus m3 ON m3.ParentId = m2.Id LIMIT 100;
```
