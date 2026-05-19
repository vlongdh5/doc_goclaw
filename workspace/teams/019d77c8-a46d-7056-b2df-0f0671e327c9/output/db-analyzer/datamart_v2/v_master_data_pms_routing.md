# View: v_master_data_pms_routing

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_routing UUID 'f1889862-d18e-47c7-b0df-499a3bccf256'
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
GROUP BY code, text, transaction_accounts, created_at, property_id
```

## CTE Analysis

- **CTEs:** 0

| # | SELECT | Base Table(s) | Database | Notes |
|---|--------|--------------|----------|-------|
| 1 | Main SELECT | RoutingTransactionGroup | vp_prod_ops_transaction_account | ARRAY JOIN + GROUP BY, filter State=1 |

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| (none) | vp_prod_ops_transaction_account | RoutingTransactionGroup |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| — | No JOINs | — | — | — | — |

## Join Patterns

- **Total Main Query JOINs:** 0
- **INNER:** 0
- **LEFT:** 0
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 0

## Special Patterns

- **ARRAY JOIN:** JSON array column được explode bằng ARRAY JOIN
- **JSON functions:** JSONExtractArrayRaw(), JSONExtractString()
- **GROUP BY + aggregation:** arrayStringConcat(groupArray(...)) để concatenate codes
- **Single table:** Không có JOIN nào, chỉ 1 table duy nhất
- **Filter:** State = 1

## Validation Queries

```sql
-- No JOINs to validate. Single table query with ARRAY JOIN.
SELECT Code, Text, TransactionAccounts, CreatedAt, PropertyId FROM vp_prod_ops_transaction_account.RoutingTransactionGroup WHERE State = 1 LIMIT 10;
```
