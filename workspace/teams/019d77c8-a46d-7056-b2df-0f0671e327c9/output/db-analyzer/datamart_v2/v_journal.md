# View: v_journal

## DDL

```sql
CREATE VIEW datamart_v2.v_journal UUID '6a38895f-dace-42da-ab95-bf094d822184'
AS WITH
    post_transaction AS (SELECT *, multiIf(CategoryType = 'SERVICE', Amount, 0) AS debit, multiIf(CategoryType = 'PAYMENT', Amount, 0) AS credit FROM vp_prod_ops_transaction_account.PostTransaction WHERE bitAnd(IncludeExclude, 1) = 1 AND ((State = 1 AND TransactionAccountCode != '9980') OR (State = 5 AND TransactionReferenceType = 'ORIGINAL_DP')) AND (BusinessDate >= '2024-01-01' OR (PropertyId = '24386cea-...' AND BusinessDate >= '2020-07-01')) AND excludeProperty(PropertyId) = 1),
    pro_hotel AS (SELECT * FROM vp_prod_pms_property.pro_hotel),
    reservation AS (SELECT Id AS ReservationId, trimBoth(concat(coalesce(MainGuestLastName, ''), ' ', coalesce(MainGuestFirstName, ''))) AS main_guest FROM vp_prod_ops_transaction_account.Reservation WHERE excludeProperty(PropertyId) = 1)
SELECT ...
FROM post_transaction
LEFT JOIN pro_hotel ON post_transaction.PropertyId = pro_hotel.id
LEFT JOIN reservation ON post_transaction.ReservationId = reservation.ReservationId
```

## CTE Analysis

- **CTEs:** 3

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | post_transaction | PostTransaction | vp_prod_ops_transaction_account | Computed: debit (multiIf), credit (multiIf); Complex filter: bitAnd, State, TransactionAccountCode, BusinessDate |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 3 | reservation | Reservation | vp_prod_ops_transaction_account | Computed: main_guest (trimBoth + concat); Filter: excludeProperty |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| post_transaction | vp_prod_ops_transaction_account | PostTransaction |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| reservation | vp_prod_ops_transaction_account | Reservation |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | post_transaction | pro_hotel | LEFT | post_transaction.PropertyId = pro_hotel.id | YES |
| 2 | post_transaction | reservation | LEFT | post_transaction.ReservationId = reservation.ReservationId | NO |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 0
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 1)
- **Max Chain Depth:** 1

## Special Patterns

- **Star Pattern:** post_transaction → pro_hotel, reservation
- **Computed Columns:** debit (multiIf), credit (multiIf), main_guest (trimBoth + concat), reference_text (substring), credit output (* -1), base_currency_amount (coalesce + *-1)
- **Complex Filter:** bitAnd(IncludeExclude, 1) = 1, State IN (1, 5), TransactionAccountCode != '9980', TransactionReferenceType = 'ORIGINAL_DP', BusinessDate conditional
- **substring():** reference_text truncated to 32000 chars

## Validation Queries

```sql
-- JOIN 1: post_transaction LEFT JOIN pro_hotel
SELECT pt.PropertyId, h.id FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_pms_property.pro_hotel h ON pt.PropertyId = h.id WHERE bitAnd(pt.IncludeExclude, 1) = 1 AND pt.excludeProperty(pt.PropertyId) = 1 LIMIT 100;

-- JOIN 2: post_transaction LEFT JOIN reservation
SELECT pt.ReservationId, r.ReservationId FROM vp_prod_ops_transaction_account.PostTransaction pt LEFT JOIN vp_prod_ops_transaction_account.Reservation r ON pt.ReservationId = r.ReservationId WHERE bitAnd(pt.IncludeExclude, 1) = 1 AND pt.TransactionAccountCode != '9980' AND pt.State = 1 LIMIT 100;
```
