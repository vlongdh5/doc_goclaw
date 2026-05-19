# View: v_master_data_fb_table

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_fb_table UUID '306ed5d7-fa58-43d6-a39d-48b30d885ece'
(
    `outlet_name` Nullable(String),
    `floor_name` Nullable(String),
    `area_name` Nullable(String),
    `property_id` Nullable(String),
    `table_list` Nullable(String)
)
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
GROUP BY
    1,
    2,
    3,
    4
```

## Metadata

- **Engine:** View
- **Columns:** 5
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:36
