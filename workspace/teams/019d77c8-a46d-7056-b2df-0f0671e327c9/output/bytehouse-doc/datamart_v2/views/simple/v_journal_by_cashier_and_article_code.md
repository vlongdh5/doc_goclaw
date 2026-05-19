# View: v_journal_by_cashier_and_article_code

## DDL

```sql
CREATE VIEW datamart_v2.v_journal_by_cashier_and_article_code UUID 'd5e1072a-c137-43f5-bc21-56484454c42f'
(
    `id` String,
    `transaction_date` Nullable(DateTime64(3)),
    `business_date` Nullable(Date),
    `created_at` Nullable(DateTime64(3)),
    `created_by` Nullable(String),
    `room_number` Nullable(String),
    `original_room_number` Nullable(String),
    `article_text` Nullable(String),
    `article_code` Nullable(String),
    `transaction_account_code` String,
    `article_description` Nullable(String),
    `folio_id` Nullable(String),
    `transaction_type` Nullable(String),
    `category_code` Nullable(String),
    `category_type` Nullable(String),
    `room_type_code` Nullable(String),
    `reference_text` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `confirmation_number` Nullable(String),
    `original_confirmation_number` Nullable(String),
    `package_in_rate_code` Nullable(String),
    `rate_code` Nullable(String),
    `debit` Nullable(Decimal(18, 2)),
    `credit` Nullable(Decimal(18, 2)),
    `property_name` Nullable(String),
    `property_code` Nullable(String),
    `cashier_name` Nullable(String),
    `cashier_code` Nullable(String),
    `guest_name` Nullable(String),
    `quantity` Nullable(Int32),
    `type_of_room` Nullable(String),
    `market_code` Nullable(String),
    `check_no` Nullable(String),
    `currency` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `cashier` Nullable(String),
    `gross_net_ind` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    post_transaction AS
    (
        SELECT
            Id AS id,
            TransactionDate AS transaction_date,
            BusinessDate AS business_date,
            CreatedAt AS created_at,
            CreatedBy AS created_by,
            RoomNumber AS room_number,
            OriginalRoomNumber AS original_room_number,
            ArticleText AS article_text,
            ArticleCode AS article_code,
            TransactionAccountCode AS transaction_account_code,
            PostingText AS posting_text,
            FolioId AS folio_id,
            TransactionType AS transaction_type,
            CategoryCode AS category_code,
            CategoryType AS category_type,
            RoomTypeCode AS room_type_code,
            ReferenceText AS reference_text,
            PostTransactionNo AS post_transaction_no,
            ConfirmationNumber AS confirmation_number,
            OriginalConfirmationNumber AS original_confirmation_number,
            PackageInRateCode AS package_in_rate_code,
            RateCode AS rate_code,
            CashierName AS cashier_name,
            CashierCode AS cashier_code,
            Quantity AS quantity,
            CheckNo AS check_no,
            Currency AS currency,
            PropertyId AS property_id,
            RoomTypeId AS room_type_id,
            TransactionChildType AS transaction_child_type,
            GenerateType AS generate_type,
            State AS state,
            Amount AS amount,
            multiIf(CategoryType != 'PAYMENT', Amount, 0) AS debit,
            multiIf(CategoryType = 'PAYMENT', Amount, 0) AS credit
        FROM vp_prod_ops_transaction_account.PostTransaction
        WHERE (State = 1) AND isNotNull(ArticleCode) AND (excludeProperty(PropertyId) = 1)
    ),
    pro_hotel AS
    (
        SELECT
            id,
            name,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE excludeProperty(id) = 1
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            mainGuestProfileId AS main_guest_profile_id,
            MarketCode AS market_code
        FROM vp_prod_ops_front_office.Reservation
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            getFullName(LastName, FirstName) AS full_name
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    pro_room_type AS
    (
        SELECT
            id,
            typeOfRoom AS type_of_room
        FROM vp_prod_pms_property.pro_room_type
    )
SELECT
    post_transaction.id AS id,
    post_transaction.transaction_date AS transaction_date,
    toDate(post_transaction.business_date) AS business_date,
    post_transaction.created_at AS created_at,
    post_transaction.created_by AS created_by,
    post_transaction.room_number AS room_number,
    post_transaction.original_room_number AS original_room_number,
    post_transaction.article_text AS article_text,
    post_transaction.article_code AS article_code,
    post_transaction.transaction_account_code AS transaction_account_code,
    post_transaction.posting_text AS article_description,
    post_transaction.folio_id AS folio_id,
    post_transaction.transaction_type AS transaction_type,
    post_transaction.category_code AS category_code,
    post_transaction.category_type AS category_type,
    post_transaction.room_type_code AS room_type_code,
    post_transaction.reference_text AS reference_text,
    post_transaction.post_transaction_no AS post_transaction_no,
    post_transaction.confirmation_number AS confirmation_number,
    post_transaction.original_confirmation_number AS original_confirmation_number,
    post_transaction.package_in_rate_code AS package_in_rate_code,
    post_transaction.rate_code AS rate_code,
    post_transaction.debit AS debit,
    post_transaction.credit AS credit,
    pro_hotel.name AS property_name,
    pro_hotel.code AS property_code,
    post_transaction.cashier_name AS cashier_name,
    post_transaction.cashier_code AS cashier_code,
    pms_profile.full_name AS guest_name,
    post_transaction.quantity AS quantity,
    pro_room_type.type_of_room AS type_of_room,
    reservation.market_code AS market_code,
    post_transaction.check_no AS check_no,
    post_transaction.currency AS currency,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    concat(post_transaction.cashier_name, '-', post_transaction.cashier_code) AS cashier,
    multiIf(post_transaction.transaction_child_type = 'NET', 'NET', post_transaction.generate_type IN ('FEE', 'TAX', 'TAX20', 'TAX30'), 'NET', 'GROSS') AS gross_net_ind,
    now('Asia/Bangkok') AS processing_time
FROM post_transaction
INNER JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
LEFT JOIN reservation ON post_transaction.original_confirmation_number = reservation.confirmation_number
LEFT JOIN pms_profile ON reservation.main_guest_profile_id = pms_profile.id
LEFT JOIN pro_room_type ON post_transaction.room_type_id = pro_room_type.id
```

## Metadata

- **Engine:** View
- **Columns:** 39
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:34
