# View: v_master_data_fb_category

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_fb_category UUID '848ad9f1-ae42-468c-ab38-4ef1d389637b'
(
    `code` Nullable(String),
    `name` Nullable(String),
    `created_date` DateTime64(6),
    `property_id` Nullable(String),
    `level_tree` Nullable(String),
    `transaction_code` Nullable(String)
)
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

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:35
