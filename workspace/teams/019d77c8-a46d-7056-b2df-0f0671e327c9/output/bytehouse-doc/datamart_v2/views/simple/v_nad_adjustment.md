# View: v_nad_adjustment

## DDL

```sql
CREATE VIEW datamart_v2.v_nad_adjustment UUID '40833ffe-612d-4de8-a7a9-8d0da8e42d94'
(
    `property_code` Nullable(String),
    `business_date` Nullable(Date),
    `original_room_number` Nullable(String),
    `room_number` Nullable(String),
    `main_guest` Nullable(String),
    `transaction_account_code` String,
    `posting_text` Nullable(String),
    `amount` Nullable(Decimal(17, 2)),
    `currency` Nullable(String),
    `reference_text` Nullable(String),
    `card_number` Nullable(String),
    `original_confirmation_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `check_no` Nullable(String),
    `cashier_code` Nullable(String),
    `cashier_name` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `posting_source` Nullable(String),
    `itinerary_number` Nullable(String),
    `generate_type` Nullable(String),
    `category_code` Nullable(String),
    `parent_id` Nullable(String),
    `type` String,
    `id` String,
    `reference_id` Nullable(String),
    `transaction_date` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `transaction_reference_type` Nullable(String),
    `include_exclude` Nullable(Int32),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    post_transaction AS
    (
        SELECT
            Id AS id,
            ReferenceId AS reference_id,
            BusinessDate AS business_date,
            TransactionReferenceType AS transaction_reference_type,
            CategoryCode AS category_code,
            IncludeExclude AS include_exclude,
            Amount AS amount,
            OriginalRoomNumber AS original_room_number,
            RoomNumber AS room_number,
            TransactionAccountCode AS transaction_account_code,
            PostingText AS posting_text,
            Currency AS currency,
            ReferenceText AS reference_text,
            CardNumber AS card_number,
            OriginalConfirmationNumber AS original_confirmation_number,
            ConfirmationNumber AS confirmation_number,
            CheckNo AS check_no,
            CashierCode AS cashier_code,
            CashierName AS cashier_name,
            PostTransactionNo AS post_transaction_no,
            PostingSource AS posting_source,
            GenerateType AS generate_type,
            ParentId AS parent_id,
            CreatedAt AS created_at,
            PropertyId AS property_id,
            OrganizationId AS organization_id
        FROM vp_prod_ops_transaction_account.PostTransaction
        WHERE (Amount != 0) AND (State = 1) AND (excludeProperty(PropertyId) = 1) AND (BusinessDate >= getPreviousYear(today()))
    ),
    post_transaction2 AS
    (
        SELECT
            id,
            business_date,
            category_code,
            include_exclude
        FROM post_transaction
    ),
    post_transaction_type AS
    (
        SELECT
            post_transaction.id AS id,
            post_transaction.reference_id AS reference_id,
            multiIf((post_transaction.business_date = post_transaction2.business_date) AND (lower(post_transaction.transaction_reference_type) != 'adjustment'), 'Correction', 'Adjustment') AS type
        FROM post_transaction
        INNER JOIN post_transaction2 ON post_transaction.reference_id = post_transaction2.id
        WHERE 1 AND (lower(post_transaction.category_code) IN ('revenue', 'nonrevenue', 'wrapper', 'paidout')) AND (bitAnd(post_transaction2.include_exclude, 1) = 1)
    ),
    unioned AS
    (
        SELECT
            id,
            type
        FROM post_transaction_type
        UNION ALL
        SELECT
            reference_id AS id,
            type
        FROM post_transaction_type
        UNION ALL
        SELECT
            post_transaction.id,
            'Adjustment' AS type
        FROM post_transaction
        WHERE (post_transaction.amount < 0) AND (lower(post_transaction.category_code) IN ('revenue', 'nonrevenue', 'wrapper', 'paidout')) AND (bitAnd(post_transaction.include_exclude, 1) = 1)
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_property.pro_hotel
        WHERE 1 AND (excludeProperty(id) = 1)
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            ItineraryNumber AS itinerary_number,
            mainGuestProfileId AS main_guest_profile_id
        FROM vp_prod_ops_front_office.Reservation
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            getFullName(LastName, FirstName) AS full_name
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    unioned_row_num AS
    (
        SELECT
            unioned.*,
            row_number() OVER (PARTITION BY unioned.id ORDER BY unioned.type DESC) AS row_num
        FROM unioned
    ),
    unioned_dedupe AS
    (
        SELECT
            id,
            type
        FROM unioned_row_num
        WHERE row_num = 1
    )
SELECT
    pro_hotel.code AS property_code,
    toDate(post_transaction.business_date) AS business_date,
    post_transaction.original_room_number AS original_room_number,
    post_transaction.room_number AS room_number,
    pms_profile.full_name AS main_guest,
    post_transaction.transaction_account_code AS transaction_account_code,
    post_transaction.posting_text AS posting_text,
    post_transaction.amount AS amount,
    post_transaction.currency AS currency,
    post_transaction.reference_text AS reference_text,
    post_transaction.card_number AS card_number,
    post_transaction.original_confirmation_number AS original_confirmation_number,
    post_transaction.confirmation_number AS confirmation_number,
    post_transaction.check_no AS check_no,
    post_transaction.cashier_code AS cashier_code,
    post_transaction.cashier_name AS cashier_name,
    post_transaction.post_transaction_no AS post_transaction_no,
    post_transaction.posting_source AS posting_source,
    reservation.itinerary_number AS itinerary_number,
    post_transaction.generate_type AS generate_type,
    post_transaction.category_code AS category_code,
    post_transaction.parent_id AS parent_id,
    unioned_dedupe.type AS type,
    post_transaction.id AS id,
    post_transaction.reference_id AS reference_id,
    toTimezone(post_transaction.created_at, 'Asia/Bangkok') AS transaction_date,
    post_transaction.transaction_reference_type AS transaction_reference_type,
    post_transaction.include_exclude AS include_exclude,
    post_transaction.property_id AS property_id,
    post_transaction.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM post_transaction
INNER JOIN unioned_dedupe ON post_transaction.id = unioned_dedupe.id
INNER JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
LEFT JOIN reservation ON post_transaction.confirmation_number = reservation.confirmation_number
LEFT JOIN pms_profile ON reservation.main_guest_profile_id = pms_profile.id
```

## Metadata

- **Engine:** View
- **Columns:** 31
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:42
