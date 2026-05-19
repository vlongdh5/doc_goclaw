# View: v_master_data_fb_table

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_fb_table UUID '306ed5d7-fa58-43d6-a39d-48b30d885ece'
AS SELECT
    o.Name AS outlet_name,
    f.Name AS floor_name,
    a.Name AS area_name,
    binToString_35(o.PropertyId) AS property_id,
    arrayStringConcat(groupArray(t.Name), ',') AS table_list
FROM vp_prod_pms_fnb.Tables AS t
LEFT JOIN vp_prod_pms_fnb.Areas AS a ON t.AreaId = a.Id
LEFT JOIN vp_prod_pms_fnb.Floors AS f ON a.FloorId = f.Id
LEFT JOIN vp_prod_pms_fnb.Outlets AS o ON f.OutletId = o.Id
WHERE 1 AND (t.IsDelete = 0) AND (t.Status = 1)
GROUP BY 1, 2, 3, 4
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| t | vp_prod_pms_fnb | Tables |
| a | vp_prod_pms_fnb | Areas |
| f | vp_prod_pms_fnb | Floors |
| o | vp_prod_pms_fnb | Outlets |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Tables (t) | Areas (a) | LEFT | t.AreaId = a.Id | NO |
| 2 | Areas (a) | Floors (f) | LEFT | a.FloorId = f.Id | NO |
| 3 | Floors (f) | Outlets (o) | LEFT | f.OutletId = o.Id | NO |

## Join Patterns

- **Total Main Query JOINs:** 3
- **INNER:** 0
- **LEFT:** 3
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 4 (Tables → Areas → Floors → Outlets)

## Special Patterns

- **Chain Pattern:** Tables → Areas → Floors → Outlets (4-level hierarchy)
- **Aggregation:** GROUP BY 1,2,3,4 with arrayStringConcat(groupArray(t.Name))
- **Filter:** t.IsDelete = 0, t.Status = 1
- **Single Database:** vp_prod_pms_fnb
- **binToString_35():** Used on property_id output

## Validation Queries

```sql
-- JOIN 1: Tables LEFT JOIN Areas
SELECT t.AreaId, a.Id FROM vp_prod_pms_fnb.Tables t LEFT JOIN vp_prod_pms_fnb.Areas a ON t.AreaId = a.Id WHERE t.IsDelete = 0 AND t.Status = 1 LIMIT 100;

-- JOIN 2: Areas LEFT JOIN Floors
SELECT a.FloorId, f.Id FROM vp_prod_pms_fnb.Areas a LEFT JOIN vp_prod_pms_fnb.Floors f ON a.FloorId = f.Id LIMIT 100;

-- JOIN 3: Floors LEFT JOIN Outlets
SELECT f.OutletId, o.Id FROM vp_prod_pms_fnb.Floors f LEFT JOIN vp_prod_pms_fnb.Outlets o ON f.OutletId = o.Id LIMIT 100;
```
