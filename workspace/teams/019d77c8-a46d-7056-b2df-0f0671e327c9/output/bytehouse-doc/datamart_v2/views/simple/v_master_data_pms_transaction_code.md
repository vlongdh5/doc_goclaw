# View: v_master_data_pms_transaction_code

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_transaction_code UUID 'b88b23e9-ec03-4f72-8a24-9544b798c75f'
(
    `code` String,
    `text` Nullable(String),
    `price` Nullable(Decimal(15, 2)),
    `currency` Nullable(String),
    `category_code` Nullable(String),
    `type` Nullable(String),
    `ar_no` Nullable(String),
    `generate_type` Nullable(String),
    `created_at` Nullable(DateTime64(3)),
    `property_id` Nullable(String),
    `group_code` Nullable(String),
    `group_name` Nullable(String)
)
AS SELECT
    A.Code AS code,
    A.Text AS text,
    A.Price AS price,
    A.Currency AS currency,
    A.CategoryCode AS category_code,
    A.Type AS type,
    A.ArNo AS ar_no,
    A.GenerateType AS generate_type,
    A.CreatedAt AS created_at,
    A.PropertyId AS property_id,
    G.Code AS group_code,
    G.Name AS group_name
FROM vp_prod_ops_transaction_account.TransactionAccount AS A
LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup AS G ON A.TransactionGroupId = G.Id
WHERE (1 = 1) AND (A.State = 1) AND isNotNull(A.PropertyId)
```

## Metadata

- **Engine:** View
- **Columns:** 12
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:41
