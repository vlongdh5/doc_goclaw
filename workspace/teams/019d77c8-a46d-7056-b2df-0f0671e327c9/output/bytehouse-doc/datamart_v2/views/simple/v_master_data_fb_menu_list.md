# View: v_master_data_fb_menu_list

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_fb_menu_list UUID 'dc4f2a0a-fb0d-49fd-98b1-1567ed642f33'
(
    `menu_code_lv1` Nullable(String),
    `menu_name_lv1` Nullable(String),
    `menu_code_lv2` Nullable(String),
    `menu_name_lv2` Nullable(String),
    `menu_code_lv3` Nullable(String),
    `menu_name_lv3` Nullable(String),
    `created_date` DateTime64(6),
    `property_id` Nullable(String)
)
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

## Metadata

- **Engine:** View
- **Columns:** 8
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:36
