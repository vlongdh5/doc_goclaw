# View: v_master_data_pms_account_receivable

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_account_receivable UUID '0f3fe4d7-a715-4d8e-a9c1-e0a21ddc47b7'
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

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| a | vp_prod_ops_accounts_receivable | AccountsReceivable |
| l | vp_prod_ops_accounts_receivable | ARCreditLimit |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | AccountsReceivable (a) | ARCreditLimit (l) | LEFT | a.Id = l.ARId | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Simple Join:** Single LEFT JOIN via Id → ARId
- **Filter:** a.Status = 1, isNotNull(l.PropertyId)
- **Single Database:** vp_prod_ops_accounts_receivable
- **coalesce():** credit_limit = coalesce(l.CreditLimit, 0)

## Validation Queries

```sql
-- JOIN 1: AccountsReceivable LEFT JOIN ARCreditLimit
SELECT a.Id, l.ARId FROM vp_prod_ops_accounts_receivable.AccountsReceivable a LEFT JOIN vp_prod_ops_accounts_receivable.ARCreditLimit l ON a.Id = l.ARId WHERE a.Status = 1 AND isNotNull(l.PropertyId) LIMIT 100;
```
