# View: v_master_data_pms_routing

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_routing UUID 'f1889862-d18e-47c7-b0df-499a3bccf256'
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
- **Extracted:** 2026-04-19 13:04:40
