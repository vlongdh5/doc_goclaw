# View: v_alert_code

## DDL

```sql
CREATE VIEW datamart_v2.v_alert_code UUID '318dc96a-ff10-4dca-ac8a-d552ee6a29a4'
(
    `code` String,
    `description` String,
    `is_system_default` Nullable(Int8),
    `seq` Int32,
    `created_at` DateTime64(3),
    `property_id` Nullable(String)
)
AS SELECT
    a.Code AS code,
    a.Description AS description,
    a.IsSystemDefault AS is_system_default,
    a.Seq AS seq,
    a.CreatedAt AS created_at,
    h.id AS property_id
FROM vp_prod_ops_front_office.AlertConfig AS a
LEFT JOIN vp_prod_pms_property.pro_hotel AS h ON binToString(a.OrganizationId) = h.organizationId
WHERE (1 = 1) AND (a.IsDeleted = 0) AND isNotNull(a.OrganizationId)
UNION ALL
SELECT
    a.Code AS code,
    a.Description AS description,
    a.IsSystemDefault AS is_system_default,
    a.Seq AS seq,
    a.CreatedAt AS created_at,
    binToString(a.PropertyId) AS property_id
FROM vp_prod_ops_front_office.AlertConfig AS a
WHERE (1 = 1) AND (a.IsDeleted = 0) AND isNotNull(a.PropertyId)
```

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:28
