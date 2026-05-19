# View: v_ooo_oos_reason

## DDL

```sql
CREATE VIEW datamart_v2.v_ooo_oos_reason UUID '2b3c4680-6274-496c-9c64-4af9c56c1211'
(
    `code` String,
    `description` String,
    `property_id` Nullable(String)
)
AS SELECT
    Code AS code,
    Description AS description,
    binToString(PropertyId) AS property_id
FROM vp_prod_ops_front_office.BlockReasonConfig
WHERE (1 = 1) AND (IsDeleted = 0) AND isNotNull(PropertyId)
UNION ALL
SELECT
    c.Code AS code,
    c.Description AS description,
    h.id AS property_id
FROM vp_prod_ops_front_office.BlockReasonConfig AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(c.OrganizationId) = h.organizationId
WHERE (1 = 1) AND (c.IsDeleted = 0) AND isNotNull(c.OrganizationId)
```

## Metadata

- **Engine:** View
- **Columns:** 3
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:43
