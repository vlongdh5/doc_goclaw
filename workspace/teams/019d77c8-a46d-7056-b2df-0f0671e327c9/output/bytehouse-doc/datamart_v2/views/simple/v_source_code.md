# View: v_source_code

## DDL

```sql
CREATE VIEW datamart_v2.v_source_code UUID 'f135e325-bc56-4446-8cbe-15f56bcd48de'
(
    `id` String,
    `code` Nullable(String),
    `name` Nullable(String),
    `description` Nullable(String),
    `created_at` DateTime64(3),
    `property_id` Nullable(FixedString(16))
)
AS SELECT
    s.id AS id,
    s.code AS code,
    s.name AS name,
    s.description AS description,
    s.createdAt AS created_at,
    p.id AS property_id
FROM vp_prod_pms_rate.Source AS s
LEFT JOIN vp_prod_pms_rate.Property AS p ON s.orgId = p.orgId
WHERE 1 AND (s.status = 1)
```

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:48
