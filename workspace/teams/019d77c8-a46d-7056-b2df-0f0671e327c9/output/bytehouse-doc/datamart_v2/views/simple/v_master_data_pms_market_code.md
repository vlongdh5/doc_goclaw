# View: v_master_data_pms_market_code

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_market_code UUID '06d46e59-2d51-4252-8d0a-cffe3d2332df'
(
    `id` String,
    `code` Nullable(String),
    `name` Nullable(String),
    `description` Nullable(String),
    `created_at` DateTime64(3),
    `property_id` Nullable(String)
)
AS SELECT
    m.id AS id,
    m.code AS code,
    m.name AS name,
    m.description AS description,
    m.createdAt AS created_at,
    binToString_1(p.id) AS property_id
FROM vp_prod_pms_rate.Market AS m
LEFT JOIN vp_prod_pms_rate.Property AS p ON m.orgId = binToString_1(p.orgId)
WHERE 1 AND (m.status = 1)
```

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:39
