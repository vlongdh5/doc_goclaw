# View: v_routing

## DDL

```sql
CREATE VIEW datamart_v2.v_routing UUID '1d148eef-c1eb-4fcd-abc3-c0e8489107e0'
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

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| (none) | vp_prod_ops_transaction_account | RoutingTransactionGroup |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB | Notes |
|---|-------------|-------------|-----------|-----------|----------|-------|
| — | N/A | N/A | N/A | N/A | N/A | Không có relational JOINs |

## Join Patterns

- **Total Main Query JOINs:** 0
- **INNER:** 0
- **LEFT:** 0
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 0

## Special Patterns

- **ARRAY JOIN:** ClickHouse-specific construct để explode array `JSONExtractArrayRaw(TransactionAccounts)` thành các row riêng biệt
- **JSON extraction:** `JSONExtractString(json, 'code')` để lấy field 'code' từ JSON array elements
- **Aggregation:** `arrayStringConcat(groupArray(...), ',')` để gom các code thành comma-separated string
- **GROUP BY:** 5 columns
- **Filter:** State = 1
- **Single table:** Không có JOINs giữa các bảng khác nhau

## Validation Queries

```sql
-- Không có relational JOINs để validate.
-- ARRAY JOIN là intra-row construct, không phải inter-table JOIN.
-- Verify view hoạt động:
SELECT code, text, transaction_accounts, created_at, property_id, trx_code FROM datamart_v2.v_routing LIMIT 10;
```
