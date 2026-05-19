# View: v_master_data_fb_product_list

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_fb_product_list UUID '2ee45e67-3130-4e6e-81ec-abb167b6ace0'
(
    `code` Nullable(String),
    `name` Nullable(String),
    `created_date` DateTime64(6),
    `property_id` Nullable(String),
    `category_code` Nullable(String),
    `category_name` Nullable(String)
)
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

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:36
