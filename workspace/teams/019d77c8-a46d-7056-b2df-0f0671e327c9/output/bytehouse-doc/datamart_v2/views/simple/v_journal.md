# View: v_journal

## DDL

```sql
CREATE VIEW datamart_v2.v_journal UUID '6a38895f-dace-42da-ab95-bf094d822184'
(
    `id` String,
    `business_date` Nullable(Date),
    `original_room_number` Nullable(String),
    `original_confirmation_number` Nullable(String),
    `room_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `main_guest` Nullable(String),
    `card_number` Nullable(String),
    `reference_text` Nullable(String),
    `transaction_account_code` String,
    `posting_text` Nullable(String),
    `check_no` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `currency` Nullable(String),
    `property` Nullable(String),
    `credit` Nullable(Decimal(18, 2)),
    `debit` Nullable(Decimal(18, 2)),
    `cashier_code` Nullable(String),
    `cashier_name` Nullable(String),
    `state` Nullable(Int32),
    `base_currency` Nullable(String),
    `base_currency_amount` Decimal(18, 2),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    post_transaction AS
    (
        SELECT
            *,
            multiIf(CategoryType = 'SERVICE', Amount, 0) AS debit,
            multiIf(CategoryType = 'PAYMENT', Amount, 0) AS credit
        FROM vp_prod_ops_transaction_account.PostTransaction
        WHERE (((bitAnd(IncludeExclude, 1) = 1) AND (((State = 1) AND (TransactionAccountCode != '9980')) OR ((State = 5) AND (TransactionReferenceType = 'ORIGINAL_DP')))) AND ((BusinessDate >= '2024-01-01') OR ((PropertyId = '24386cea-907e-93d5-0755-b4b1d8f5858a') AND (BusinessDate >= '2020-07-01')))) AND (excludeProperty(PropertyId) = 1)
    ),
    pro_hotel AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_hotel
    ),
    reservation AS
    (
        SELECT
            Id AS ReservationId,
            trimBoth(concat(coalesce(MainGuestLastName, ''), ' ', coalesce(MainGuestFirstName, ''))) AS main_guest
        FROM vp_prod_ops_transaction_account.Reservation
        WHERE excludeProperty(PropertyId) = 1
    )
SELECT
    post_transaction.Id AS id,
    toDate(post_transaction.BusinessDate) AS business_date,
    post_transaction.OriginalRoomNumber AS original_room_number,
    post_transaction.OriginalConfirmationNumber AS original_confirmation_number,
    post_transaction.RoomNumber AS room_number,
    post_transaction.ConfirmationNumber AS confirmation_number,
    reservation.main_guest AS main_guest,
    post_transaction.CardNumber AS card_number,
    substring(post_transaction.ReferenceText, 1, 32000) AS reference_text,
    post_transaction.TransactionAccountCode AS transaction_account_code,
    post_transaction.PostingText AS posting_text,
    post_transaction.CheckNo AS check_no,
    post_transaction.PostTransactionNo AS post_transaction_no,
    post_transaction.Currency AS currency,
    pro_hotel.code AS property,
    post_transaction.credit * -1 AS credit,
    post_transaction.debit AS debit,
    post_transaction.CashierCode AS cashier_code,
    post_transaction.CashierName AS cashier_name,
    post_transaction.State AS state,
    post_transaction.OriginalCurrency AS base_currency,
    coalesce(-1 * post_transaction.OriginalAmount, 0) AS base_currency_amount,
    post_transaction.PropertyId AS property_id,
    post_transaction.OrganizationId AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM post_transaction
LEFT JOIN pro_hotel ON post_transaction.PropertyId = pro_hotel.id
LEFT JOIN reservation ON post_transaction.ReservationId = reservation.ReservationId
```

## Metadata

- **Engine:** View
- **Columns:** 25
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:34
