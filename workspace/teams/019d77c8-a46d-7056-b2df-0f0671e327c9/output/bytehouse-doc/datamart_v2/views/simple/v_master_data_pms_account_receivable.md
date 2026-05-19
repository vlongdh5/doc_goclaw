# View: v_master_data_pms_account_receivable

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_account_receivable UUID '0f3fe4d7-a715-4d8e-a9c1-e0a21ddc47b7'
(
    `ar_type` String,
    `account_number` String,
    `account_name` Nullable(String),
    `credit_limit` Decimal(38, 2),
    `property_id` Nullable(String),
    `date_updated` Nullable(DateTime64(3))
)
AS SELECT
    a.ARType AS ar_type,
    a.AccountNumber AS account_number,
    a.AccountName AS account_name,
    coalesce(l.CreditLimit, 0) AS credit_limit,
    l.PropertyId AS property_id,
    l.DateUpdated AS date_updated
FROM vp_prod_ops_accounts_receivable.AccountsReceivable AS a
LEFT JOIN vp_prod_ops_accounts_receivable.ARCreditLimit AS l ON a.Id = l.ARId
WHERE 1 AND (a.Status = 1) AND isNotNull(l.PropertyId)
```

## Metadata

- **Engine:** View
- **Columns:** 6
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:37
