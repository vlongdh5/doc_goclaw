# View: v_master_data_pms_transaction_code

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_transaction_code UUID 'b88b23e9-ec03-4f72-8a24-9544b798c75f'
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
WHERE A.State = 1 AND isNotNull(A.PropertyId)
```

## CTE Analysis

- **CTEs:** 0

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | Main SELECT | TransactionAccount + TransactionGroup | vp_prod_ops_transaction_account | LEFT JOIN on TransactionGroupId = Id, filter State=1, isNotNull(PropertyId) |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| A | vp_prod_ops_transaction_account | TransactionAccount |
| G | vp_prod_ops_transaction_account | TransactionGroup |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | TransactionAccount | TransactionGroup | LEFT | A.TransactionGroupId = G.Id | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Single database:** Cả 2 tables cùng trong vp_prod_ops_transaction_account
- **Simple 1-table → 1-table:** Chỉ 1 JOIN duy nhất
- **Filter:** State=1 AND isNotNull(PropertyId)
- **Parent-child relationship:** TransactionAccount → TransactionGroup (FK-style join)

## Validation Queries

```sql
-- JOIN 1: TransactionAccount LEFT JOIN TransactionGroup
SELECT A.TransactionGroupId, G.Id FROM vp_prod_ops_transaction_account.TransactionAccount A LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup G ON A.TransactionGroupId = G.Id WHERE A.State = 1 AND isNotNull(A.PropertyId) LIMIT 100;
```
