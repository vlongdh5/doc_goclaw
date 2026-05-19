# View: v_master_data_pms_room_feature

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_room_feature UUID '3054fd2b-999f-4860-8c4a-5be36ba4489a'
(
    `code` Nullable(String),
    `name` Nullable(String),
    `description` Nullable(String),
    `type` Nullable(String),
    `created_at` Nullable(DateTime64(3)),
    `property_id` Nullable(String)
)
AS SELECT
    c.code AS code,
    c.name AS name,
    c.description AS description,
    c.type AS type,
    c.createdAt AS created_at,
    p.id AS property_id
FROM vp_prod_pms_property.pro_code AS c
LEFT JOIN vp_prod_pms_property.pro_hotel AS p ON c.organizationId = p.organizationId
WHERE 1 AND (c.status = 1) AND (c.type = 'room-features')
```

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:40
