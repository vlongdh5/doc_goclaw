# View: v_master_data_menu_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_menu_detail UUID '9b7ac3c2-4a04-4e49-beb5-db540fac0324'
(
    `outlet_name` Nullable(String),
    `menu_group_name` Nullable(String),
    `menu_code` Nullable(String),
    `menu_name` Nullable(String),
    `item_code` Nullable(String),
    `item_name` Nullable(String),
    `created_date` DateTime64(6),
    `property_id` Nullable(String),
    `price` Nullable(Decimal(38, 3)),
    `svc` Nullable(Decimal(38, 3)),
    `sct` Nullable(Decimal(38, 3)),
    `vat` Nullable(Decimal(38, 3))
)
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
GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8
```

## Metadata

- **Engine:** View
- **Columns:** 12
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:36
