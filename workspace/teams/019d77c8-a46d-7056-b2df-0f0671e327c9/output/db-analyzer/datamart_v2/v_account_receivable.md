# View: v_account_receivable

## DDL

```sql
CREATE VIEW datamart_v2.v_account_receivable UUID 'ba309516-8865-4cfb-b206-ac730ba8be01'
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

## CTE Analysis

- **CTEs:** 0
- **Direct FROM:** Yes — query sử dụng base tables trực tiếp, không qua CTE

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| a | vp_prod_ops_accounts_receivable | AccountsReceivable |
| l | vp_prod_ops_accounts_receivable | ARCreditLimit |

## JOIN Operations

| # | Source Table | Target Table | Join Type | Condition |
|---|-------------|-------------|-----------|-----------|
| 1 | AccountsReceivable (a) | ARCreditLimit (l) | LEFT | a.Id = l.ARId |

## Join Patterns

- **Total JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## WHERE Filters

- `a.Status = 1` — Chỉ lấy AccountsReceivable có status active
- `isNotNull(l.PropertyId)` — Loại bỏ records không có PropertyId (sau LEFT JOIN, điều kiện này biến LEFT JOIN thành de facto INNER JOIN)

## Column Mapping

| View Column | Source Expression |
|-------------|------------------|
| ar_type | a.ARType |
| account_number | a.AccountNumber |
| account_name | a.AccountName |
| credit_limit | coalesce(l.CreditLimit, 0) |
| property_id | l.PropertyId |
| date_updated | l.DateUpdated |

## Validation Queries

```sql
-- JOIN 1: AccountsReceivable LEFT JOIN ARCreditLimit
SELECT * FROM vp_prod_ops_accounts_receivable.AccountsReceivable a LEFT JOIN vp_prod_ops_accounts_receivable.ARCreditLimit l ON a.Id = l.ARId LIMIT 100;
```
