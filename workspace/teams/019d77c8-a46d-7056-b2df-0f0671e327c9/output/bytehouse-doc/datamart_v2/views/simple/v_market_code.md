# View: v_market_code

## DDL

```sql
CREATE VIEW datamart_v2.v_market_code UUID '9fb47135-b0b1-4378-bdab-eaff1830c280'
(
    `id` String,
    `code` Nullable(String),
    `name` Nullable(String),
    `description` Nullable(String),
    `created_at` DateTime64(3),
    `property_id` Nullable(FixedString(16))
)
AS SELECT
    m.id AS id,
    m.code AS code,
    m.name AS name,
    m.description AS description,
    m.createdAt AS created_at,
    p.id AS property_id
FROM vp_prod_pms_rate.Market AS m
LEFT JOIN vp_prod_pms_rate.Property AS p ON m.orgId = p.orgId
WHERE 1 AND (m.status = 1)
```

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:35
