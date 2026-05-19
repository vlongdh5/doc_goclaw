# View: v_fix_charge

## DDL

```sql
CREATE VIEW datamart_v2.v_fix_charge UUID '2b240d52-a184-4106-a54e-ce4214da0e60'
(
    `confirmation_number` Nullable(String),
    `arrival_date` Nullable(DateTime64(3)),
    `departure_date` Nullable(DateTime64(3)),
    `status` Nullable(String),
    `price` Decimal(11, 2),
    `quantity` Int32,
    `from_date` Date,
    `to_date` Date,
    `frequency` String,
    `reference_text` Nullable(String),
    `transaction_code` Nullable(String),
    `description` Nullable(String),
    `created_at` Nullable(DateTime64(3)),
    `created_by` String,
    `property_id` String,
    `id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    user AS
    (
        SELECT *
        FROM vp_prod_cts_customer.user
    ),
    fixed_charge AS
    (
        SELECT *
        FROM vp_prod_ops_transaction_account.FixedCharge
    ),
    transaction_account AS
    (
        SELECT *
        FROM vp_prod_ops_transaction_account.TransactionAccount
    ),
    reservation AS
    (
        SELECT *
        FROM vp_prod_ops_transaction_account.Reservation
    )
SELECT
    reservation.ConfirmationNumber AS confirmation_number,
    reservation.ArrivalDate AS arrival_date,
    reservation.DepartureDate AS departure_date,
    reservation.Status AS status,
    fixed_charge.Price AS price,
    fixed_charge.Quantity AS quantity,
    fixed_charge.FromDate AS from_date,
    fixed_charge.ToDate AS to_date,
    fixed_charge.Frequency AS frequency,
    fixed_charge.ReferenceText AS reference_text,
    transaction_account.Code AS transaction_code,
    transaction_account.PostingText AS description,
    fixed_charge.CreatedAt AS created_at,
    trimBoth(concat(coalesce(user.lastname, ''), ' ', coalesce(user.firstname, ''))) AS created_by,
    fixed_charge.PropertyId AS property_id,
    fixed_charge.Id AS id,
    now('Asia/Bangkok') AS processing_time
FROM fixed_charge
LEFT JOIN reservation ON fixed_charge.ReservationId = reservation.Id
LEFT JOIN transaction_account ON fixed_charge.TransactionAccountId = transaction_account.Id
LEFT JOIN user ON fixed_charge.CreatedBy = user.id
WHERE 1 AND (fixed_charge.State = 1) AND (reservation.Status != 'Noshow')
```

## Metadata

- **Engine:** View
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:31
