# View: v_stg__post_transaction

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__post_transaction UUID '36b1c0b0-30e4-4eb6-970d-e0ecf9caefc6'
AS WITH
    post_transaction AS (SELECT Id, Amount, ParentId, WrapperId, ReferenceId, ..., BusinessDate, ..., PostingSource, GenerateType FROM vp_prod_ops_transaction_account.PostTransaction WHERE BusinessDate >= getPreviousYear(today()) AND excludeProperty(PropertyId) = 1),
    post_transaction_2 AS (SELECT id, amount, parent_id FROM post_transaction),
    post_transaction_inhouse_info AS (SELECT PostTransactionId, RoomNumber, ConfirmationNumber, ProfileId FROM vp_prod_ops_transaction_account.PostTransactionInhouseInfo WHERE excludeProperty(ProfileId) = 1),
    final AS (SELECT post_transaction.*, multiIf(is_excluded_vat_fee=1,1,is_excluded_vat_fee=0,0,1) AS tax_inclusive, multiIf(category_code='REVENUE',amount,0) AS revenue_amt, ..., multiIf(posting_source='FOOD_BEVERAGE' AND isNull(inhouse.room_number)..., 'Y', ...) AS outsite FROM post_transaction LEFT JOIN post_transaction_2 ON post_transaction.parent_id = post_transaction_2.id LEFT JOIN post_transaction_inhouse_info ON post_transaction.id = post_transaction_inhouse_info.post_transaction_id)
SELECT * FROM final
```

## CTE Analysis

- **CTEs:** 4

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | post_transaction | PostTransaction | vp_prod_ops_transaction_account | Filter: BusinessDate >= getPreviousYear(today()), excludeProperty(PropertyId) = 1 |
| 2 | post_transaction_2 | post_transaction (CTE 1) | — | Derived: subset (id, amount, parent_id) — self-reference for parent-child relationships |
| 3 | post_transaction_inhouse_info | PostTransactionInhouseInfo | vp_prod_ops_transaction_account | Filter: excludeProperty(ProfileId) = 1 |
| 4 | final | post_transaction + post_transaction_2 + post_transaction_inhouse_info | — | Derived: 2 LEFT JOINs; 15+ multiIf computed columns |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| post_transaction, post_transaction_2 | vp_prod_ops_transaction_account | PostTransaction |
| post_transaction_inhouse_info | vp_prod_ops_transaction_account | PostTransactionInhouseInfo |

## Main Query JOIN Operations (within final CTE)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | post_transaction | post_transaction_2 | LEFT | post_transaction.parent_id = post_transaction_2.id | NO |
| 2 | post_transaction | post_transaction_inhouse_info | LEFT | post_transaction.id = post_transaction_inhouse_info.post_transaction_id | NO |

## Join Patterns

- **Total JOINs:** 2
- **INNER:** 0
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0 (same database: vp_prod_ops_transaction_account)
- **Max Chain Depth:** 1 (post_transaction → {post_transaction_2, post_transaction_inhouse_info})
- **Multi-Database:** 1 database only

## Special Patterns

- **Self-referential JOIN:** post_transaction LEFT JOINs post_transaction_2 (same base table) on parent_id = id — captures parent-child transaction relationships
- **15+ multiIf computed columns:**
  - **tax_inclusive:** Defaults to 1 if is_excluded_vat_fee is NULL
  - **revenue_amt:** amount when category_code = 'REVENUE', else 0
  - **ar_led_credit:** amount * -1 when is_payoff = 1, else 0
  - **ar_led_debit:** amount when transaction_type IN ('CREDIT_CARD', 'CITY_LEDGER'), else 0
  - **net_amount:** Complex logic — AR room → amount*-1; PAYMENT/WRAPPER/is_wrapper → 0; else amount
  - **gross_amount:** Complex logic — REVENUE+NET → parent amount; AR room → amount*-1; non-PAYMENT+no parent → amount; else 0
  - **posting_type:** 'MANUAL' if wrapper_id IS NULL, else 'RATE_CODE'
  - **outsite:** 'Y' if FOOD_BEVERAGE posting with no inhouse info; 'N' if has inhouse info; NULL otherwise
  - **posted_amount / transaction_amount:** PAYMENT → -amount; gross_amount != 0 → gross_amount; else net_amount
- **84 columns:** Largest view analyzed so far — comprehensive transaction detail
- **Simple structure for "complex" view:** Only 2 JOINs despite being in complex folder
- **excludeProperty():** Custom function used in both base CTEs
- **Date filter:** BusinessDate >= getPreviousYear(today())

## Validation Queries

```sql
-- JOIN 1: post_transaction LEFT JOIN post_transaction_2 (self-referential)
SELECT pt.Id, pt.ParentId, pt2.Id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt2 ON pt.ParentId = pt2.Id WHERE pt.BusinessDate >= getPreviousYear(today()) AND excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 2: post_transaction LEFT JOIN post_transaction_inhouse_info
SELECT pt.Id, ptii.PostTransactionId FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.PostTransactionInhouseInfo ptii ON pt.Id = ptii.PostTransactionId WHERE pt.BusinessDate >= getPreviousYear(today()) AND excludeProperty(pt.PropertyId) = 1 AND excludeProperty(ptii.ProfileId) = 1 LIMIT 100;
```
