# View: v_master_data_pms_cancellation_reason

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_cancellation_reason UUID 'ea2f9066-51f7-42dc-99b5-9739d53cddb3'
(
    `code` String,
    `description` String,
    `property_id` Nullable(String)
)
AS SELECT
    Code AS code,
    Description AS description,
    binToString(PropertyId) AS property_id
FROM vp_prod_ops_front_office.CancellationConfig
WHERE (1 = 1) AND (IsDeleted = 0) AND isNotNull(PropertyId)
UNION ALL
SELECT
    c.Code AS code,
    c.Description AS description,
    h.id AS property_id
FROM vp_prod_ops_front_office.CancellationConfig AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(c.OrganizationId) = h.organizationId
WHERE (1 = 1) AND (c.IsDeleted = 0) AND isNotNull(c.OrganizationId)
```

## Metadata

- **Engine:** View
- **Columns:** 3
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:37
