# View: v_master_data_pms_ooo_oos_reason

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_ooo_oos_reason UUID 'bef99973-b866-4afa-988c-0b06b1657b3f'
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
- **Extracted:** 2026-04-19 13:04:39
