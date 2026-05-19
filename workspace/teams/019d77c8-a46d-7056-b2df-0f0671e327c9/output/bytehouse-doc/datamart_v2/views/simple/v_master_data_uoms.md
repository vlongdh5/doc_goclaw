# View: v_master_data_uoms

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_uoms UUID 'b0162771-d391-41e9-bf5b-0376d42ce0f3'
(
    `code` Nullable(String),
    `name` Nullable(String),
    `created_date` DateTime64(6),
    `property_id` String
)
AS SELECT
    c.Code AS code,
    c.Name AS name,
    c.CreatedDate AS created_date,
    binToString_35(p.Id) AS property_id
FROM vp_prod_pms_fnb.Uoms AS c
LEFT JOIN vp_prod_pms_fnb.Properties AS p ON c.OrganizationId = p.OrganizationId
WHERE 1 AND (c.IsDelete = 0) AND (c.Status = 1) AND isNotNull(p.Id)
```

## Metadata

- **Engine:** View
- **Columns:** 4
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:41
