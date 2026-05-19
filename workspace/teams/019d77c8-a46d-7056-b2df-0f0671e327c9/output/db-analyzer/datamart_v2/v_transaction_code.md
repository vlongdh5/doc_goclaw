# View: v_transaction_code

## DDL

```sql
CREATE VIEW datamart_v2.v_transaction_code UUID '74d68df3-e8fd-482b-849c-c72aa539c2a7'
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

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| A | vp_prod_ops_transaction_account | TransactionAccount |
| G | vp_prod_ops_transaction_account | TransactionGroup |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | TransactionAccount (A) | TransactionGroup (G) | LEFT | A.TransactionGroupId = G.Id | NO |

## Join Patterns

- **Total Main Query JOINs:** 1
- **INNER:** 0
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Simple view:** Không CTEs, 1 JOIN duy nhất
- **Single JOIN:** TransactionAccount → TransactionGroup qua TransactionGroupId = Id
- **Filter:** A.State = 1 AND isNotNull(A.PropertyId)
- **Same database:** Cả 2 tables cùng vp_prod_ops_transaction_account

## Validation Queries

```sql
-- JOIN 1: TransactionAccount LEFT JOIN TransactionGroup
SELECT A.TransactionGroupId, G.Id FROM vp_prod_ops_transaction_account.TransactionAccount A LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup G ON A.TransactionGroupId = G.Id WHERE A.State = 1 AND isNotNull(A.PropertyId) LIMIT 100;
```
