# View: v_master_data_menu_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_menu_detail UUID '9b7ac3c2-4a04-4e49-beb5-db540fac0324'
AS SELECT
    o.Name AS outlet_name,
    m1.Name AS menu_group_name,
    m.Code AS menu_code,
    m.Name AS menu_name,
    pd.Code AS item_code,
    pd.Name AS item_name,
    mi.CreatedDate AS created_date,
    binToString_35(m.PropertyId) AS property_id,
    sum(multiIf(p.Type = 2, p.Value, NULL)) AS price,
    sum(multiIf(p.Type = 5, p.Value / 100, NULL)) AS svc,
    sum(multiIf(p.Type = 4, p.Value / 100, NULL)) AS sct,
    sum(multiIf(p.Type = 3, p.Value / 100, NULL)) AS vat
FROM vp_prod_pms_fnb.MenuItems AS mi
LEFT JOIN vp_prod_pms_fnb.Menus AS m ON m.Id = mi.MenuId
LEFT JOIN vp_prod_pms_fnb.MenuAvailables AS ma ON m.RootId = ma.MenuId
LEFT JOIN vp_prod_pms_fnb.Menus AS m1 ON ma.MenuId = m1.Id
LEFT JOIN vp_prod_pms_fnb.Outlets AS o ON ma.OutletId = o.Id
LEFT JOIN vp_prod_pms_fnb.Products AS pd ON mi.ItemId = pd.Id
LEFT JOIN vp_prod_pms_fnb.Prices AS p ON mi.ItemId = p.ItemId
WHERE 1 AND (mi.IsDelete = 0) AND (p.Type IN (2, 3, 4, 5))
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8
```

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| mi | vp_prod_pms_fnb | MenuItems |
| m | vp_prod_pms_fnb | Menus |
| ma | vp_prod_pms_fnb | MenuAvailables |
| m1 | vp_prod_pms_fnb | Menus |
| o | vp_prod_pms_fnb | Outlets |
| pd | vp_prod_pms_fnb | Products |
| p | vp_prod_pms_fnb | Prices |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | MenuItems (mi) | Menus (m) | LEFT | m.Id = mi.MenuId | NO |
| 2 | Menus (m) | MenuAvailables (ma) | LEFT | m.RootId = ma.MenuId | NO |
| 3 | MenuAvailables (ma) | Menus (m1) | LEFT | ma.MenuId = m1.Id | NO |
| 4 | MenuAvailables (ma) | Outlets (o) | LEFT | ma.OutletId = o.Id | NO |
| 5 | MenuItems (mi) | Products (pd) | LEFT | mi.ItemId = pd.Id | NO |
| 6 | MenuItems (mi) | Prices (p) | LEFT | mi.ItemId = p.ItemId | NO |

## Join Patterns

- **Total Main Query JOINs:** 6
- **INNER:** 0
- **LEFT:** 6
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 3 (MenuItems → Menus → MenuAvailables → Menus(m1)/Outlets)

## Special Patterns

- **Self-JOIN (multi-alias):** Menus table used twice (m, m1)
- **Star Pattern:** MenuItems → Menus(m), Products(pd), Prices(p); MenuAvailables → Menus(m1), Outlets(o)
- **Chain Pattern:** MenuItems → Menus → MenuAvailables → Menus(m1)/Outlets
- **Aggregation:** GROUP BY 1-8 with sum(multiIf()) for price, svc, sct, vat
- **Filter:** mi.IsDelete = 0, p.Type IN (2, 3, 4, 5)
- **Single Database:** vp_prod_pms_fnb
- **binToString_35():** Used on property_id output

## Validation Queries

```sql
-- JOIN 1: MenuItems LEFT JOIN Menus
SELECT mi.MenuId, m.Id FROM vp_prod_pms_fnb.MenuItems mi LEFT JOIN vp_prod_pms_fnb.Menus m ON m.Id = mi.MenuId WHERE mi.IsDelete = 0 LIMIT 100;

-- JOIN 2: Menus LEFT JOIN MenuAvailables
SELECT m.RootId, ma.MenuId FROM vp_prod_pms_fnb.Menus m LEFT JOIN vp_prod_pms_fnb.MenuAvailables ma ON m.RootId = ma.MenuId LIMIT 100;

-- JOIN 3: MenuAvailables LEFT JOIN Menus (m1)
SELECT ma.MenuId, m1.Id FROM vp_prod_pms_fnb.MenuAvailables ma LEFT JOIN vp_prod_pms_fnb.Menus m1 ON ma.MenuId = m1.Id LIMIT 100;

-- JOIN 4: MenuAvailables LEFT JOIN Outlets
SELECT ma.OutletId, o.Id FROM vp_prod_pms_fnb.MenuAvailables ma LEFT JOIN vp_prod_pms_fnb.Outlets o ON ma.OutletId = o.Id LIMIT 100;

-- JOIN 5: MenuItems LEFT JOIN Products
SELECT mi.ItemId, pd.Id FROM vp_prod_pms_fnb.MenuItems mi LEFT JOIN vp_prod_pms_fnb.Products pd ON mi.ItemId = pd.Id WHERE mi.IsDelete = 0 LIMIT 100;

-- JOIN 6: MenuItems LEFT JOIN Prices
SELECT mi.ItemId, p.ItemId FROM vp_prod_pms_fnb.MenuItems mi LEFT JOIN vp_prod_pms_fnb.Prices p ON mi.ItemId = p.ItemId WHERE mi.IsDelete = 0 AND p.Type IN (2, 3, 4, 5) LIMIT 100;
```
