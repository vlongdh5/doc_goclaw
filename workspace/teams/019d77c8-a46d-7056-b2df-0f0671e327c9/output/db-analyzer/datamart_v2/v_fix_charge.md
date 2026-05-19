# View: v_fix_charge

## DDL

```sql
CREATE VIEW datamart_v2.v_fix_charge UUID '2b240d52-a184-4106-a54e-ce4214da0e60'
AS WITH
    user AS (SELECT * FROM vp_prod_cts_customer.user),
    fixed_charge AS (SELECT * FROM vp_prod_ops_transaction_account.FixedCharge),
    transaction_account AS (SELECT * FROM vp_prod_ops_transaction_account.TransactionAccount),
    reservation AS (SELECT * FROM vp_prod_ops_transaction_account.Reservation)
SELECT ...
FROM fixed_charge
LEFT JOIN reservation ON fixed_charge.ReservationId = reservation.Id
LEFT JOIN transaction_account ON fixed_charge.TransactionAccountId = transaction_account.Id
LEFT JOIN user ON fixed_charge.CreatedBy = user.id
WHERE 1 AND (fixed_charge.State = 1) AND (reservation.Status != 'Noshow')
```

## CTE Analysis

- **CTEs:** 4

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | user | user | vp_prod_cts_customer | |
| 2 | fixed_charge | FixedCharge | vp_prod_ops_transaction_account | |
| 3 | transaction_account | TransactionAccount | vp_prod_ops_transaction_account | |
| 4 | reservation | Reservation | vp_prod_ops_transaction_account | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| fixed_charge | vp_prod_ops_transaction_account | FixedCharge |
| reservation | vp_prod_ops_transaction_account | Reservation |
| transaction_account | vp_prod_ops_transaction_account | TransactionAccount |
| user | vp_prod_cts_customer | user |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | fixed_charge | reservation | LEFT | fixed_charge.ReservationId = reservation.Id | NO |
| 2 | fixed_charge | transaction_account | LEFT | fixed_charge.TransactionAccountId = transaction_account.Id | NO |
| 3 | fixed_charge | user | LEFT | fixed_charge.CreatedBy = user.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 3
- **INNER:** 0
- **LEFT:** 3
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 3)
- **Max Chain Depth:** 1

## Special Patterns

- **Star Pattern:** fixed_charge → reservation, transaction_account, user
- **Filter:** fixed_charge.State = 1, reservation.Status != 'Noshow'
- **Computed Columns:** created_by (trimBoth + concat + coalesce), processing_time (now)

## Validation Queries

```sql
-- JOIN 1: fixed_charge LEFT JOIN reservation
SELECT fc.ReservationId, r.Id FROM vp_prod_ops_transaction_account.FixedCharge fc LEFT JOIN vp_prod_ops_transaction_account.Reservation r ON fc.ReservationId = r.Id WHERE fc.State = 1 LIMIT 100;

-- JOIN 2: fixed_charge LEFT JOIN transaction_account
SELECT fc.TransactionAccountId, ta.Id FROM vp_prod_ops_transaction_account.FixedCharge fc LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount ta ON fc.TransactionAccountId = ta.Id WHERE fc.State = 1 LIMIT 100;

-- JOIN 3: fixed_charge LEFT JOIN user
SELECT fc.CreatedBy, u.id FROM vp_prod_ops_transaction_account.FixedCharge fc LEFT JOIN vp_prod_cts_customer.user u ON fc.CreatedBy = u.id WHERE fc.State = 1 LIMIT 100;
```
