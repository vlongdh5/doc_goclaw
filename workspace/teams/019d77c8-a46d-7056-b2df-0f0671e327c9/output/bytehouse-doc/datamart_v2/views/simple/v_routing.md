# View: v_routing

## DDL

```sql
CREATE VIEW datamart_v2.v_routing UUID '1d148eef-c1eb-4fcd-abc3-c0e8489107e0'
(
    `code` Nullable(String),
    `text` Nullable(String),
    `transaction_accounts` Nullable(String),
    `created_at` Nullable(DateTime64(3)),
    `property_id` String,
    `trx_code` String
)
AS SELECT
    Code AS code,
    Text AS text,
    TransactionAccounts AS transaction_accounts,
    CreatedAt AS created_at,
    PropertyId AS property_id,
    arrayStringConcat(groupArray(JSONExtractString(json, 'code')), ',') AS trx_code
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup
ARRAY JOIN JSONExtractArrayRaw(TransactionAccounts) AS json
WHERE State = 1
GROUP BY
    code,
    text,
    transaction_accounts,
    created_at,
    property_id
```

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:47
