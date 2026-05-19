# View: v_master_data_product_option

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_product_option UUID 'e8bf7cc6-4217-4059-8310-3dbd27f456cd'
(
    `group_name` Nullable(String),
    `code` Nullable(String),
    `name` Nullable(String),
    `created_date` DateTime64(6),
    `property_id` Nullable(String)
)
AS SELECT
    p2.Name AS group_name,
    p1.Code AS code,
    p1.Name AS name,
    p1.CreatedDate AS created_date,
    binToString_35(p1.PropertyId) AS property_id
FROM vp_prod_pms_fnb.ProductOptions AS p1
LEFT JOIN vp_prod_pms_fnb.ProductOptions AS p2 ON p1.ParentId = p2.Id
WHERE 1 AND (p1.IsDelete = 0) AND (p1.Level = 2)
```

## Metadata

- **Engine:** View
- **Columns:** 5
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:41
