# View: v_trx_with_invoice

## DDL

```sql
CREATE VIEW datamart_v2.v_trx_with_invoice UUID 'd2c52460-eb76-49a6-8c74-4af02de1dd99'
(
    `id` String,
    `bill_no` Nullable(Int64),
    `confirmation_number` Nullable(String),
    `iti_no` Nullable(String),
    `full_name` Nullable(String),
    `property_name` Nullable(String),
    `room` Nullable(String),
    `checkout_date` Nullable(Date),
    `trxid` String,
    `post_transaction_no` Nullable(Int64),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `arrival_date` Nullable(Date),
    `departure_date` Nullable(Date),
    `business_date` Nullable(Date),
    `e_invoice_status` Nullable(Int8),
    `transaction_account_code` String,
    `posting_text` Nullable(String),
    `amount` Nullable(Decimal(17, 2)),
    `invoice_no` Nullable(String),
    `invoice_date` Nullable(Date),
    `status` Nullable(String),
    `vat_info` Nullable(String),
    `confirmation_numbers` Nullable(String),
    `folio_numbers` Nullable(String),
    `include_exclude` Nullable(Int32),
    `category_type` Nullable(String),
    `category_code` Nullable(String),
    `posting_source` Nullable(String),
    `state` Nullable(Int32),
    `check_no` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `tax_percentage` Nullable(Decimal(5, 2))
)
AS WITH
    post_transaction AS
    (
        SELECT
            Id AS id,
            FolioId AS folio_id,
            ConfirmationNumber AS confirmation_number,
            PropertyId AS property_id,
            ParentId AS parent_id,
            PostTransactionNo AS post_transaction_no,
            TransactionAccountCode AS transaction_account_code,
            BusinessDate AS business_date,
            EInvoiceStatus AS e_invoice_status,
            PostingText AS posting_text,
            Amount AS amount,
            IncludeExclude AS include_exclude,
            CategoryType AS category_type,
            CategoryCode AS category_code,
            PostingSource AS posting_source,
            State AS state,
            CheckNo AS check_no
        FROM vp_prod_ops_transaction_account.PostTransaction
        WHERE (TransactionAccountCode != '9983') AND (bitAnd(IncludeExclude, 1) = 1) AND (CategoryType = 'SERVICE') AND (CategoryCode != 'PAIDOUT') AND (PostingSource NOT IN ('VINID', 'VINPEARL_CLUB')) AND (State = 1) AND (Amount != 0) AND (excludeProperty(PropertyId) = 1) AND (BusinessDate >= getPreviousYear(today()))
    ),
    gross_info AS
    (
        SELECT
            post_id,
            tax_percentage
        FROM vp_prod_ops_transaction_account.post_transaction_gross_info
        WHERE (excludeProperty(property_id) = 1) AND (post_id IN (
            SELECT parent_id
            FROM post_transaction
            WHERE isNotNull(parent_id)
        ))
    ),
    folio AS
    (
        SELECT
            Id AS id,
            FolioNo AS folio_no,
            ProfileFirstName AS profile_first_name,
            ProfileLastName AS profile_last_name,
            getFullName(ProfileLastName, ProfileFirstName) AS profile_full_name
        FROM vp_prod_ops_transaction_account.Folio
        WHERE (excludeProperty(PropertyId) = 1) AND (Id IN (
            SELECT folio_id
            FROM post_transaction
        ))
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            ReservationId AS reservation_id,
            ItineraryNumber AS itinerary_number,
            AssignedRoomNumber AS assigned_room_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date
        FROM vp_prod_ops_front_office.Reservation
        WHERE (excludeProperty(binToString(PropertyId)) = 1) AND (ConfirmationNumber IN (
            SELECT confirmation_number
            FROM post_transaction
            WHERE isNotNull(confirmation_number)
        ))
    ),
    pro_hotel AS
    (
        SELECT
            id,
            name,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE (excludeProperty(id) = 1) AND (id IN (
            SELECT property_id
            FROM post_transaction
        ))
    ),
    check_in AS
    (
        SELECT
            ReservationId AS reservation_id,
            ActualCheckoutDate AS actual_checkout_date
        FROM vp_prod_ops_front_office.CheckIn
        WHERE (excludeProperty(binToString(PropertyId)) = 1) AND (ReservationId IN (
            SELECT reservation_id
            FROM reservation
            WHERE isNotNull(reservation_id)
        ))
    ),
    einvoice_transaction_party AS
    (
        SELECT DISTINCT
            EInvoiceSummaryId AS e_invoice_summary_id,
            PostTransactionId AS post_transaction_id
        FROM vp_prod_ops_transaction_account.EInvoiceTransactionParty
        WHERE (excludeProperty(PropertyId) = 1) AND (PostTransactionId IN (
            SELECT id
            FROM post_transaction
        ))
    ),
    einvoice_summary AS
    (
        SELECT
            Id AS id,
            InvoiceNo AS invoice_no,
            InvoiceDate AS invoice_date,
            Status AS status,
            ConfirmationNumbers AS confirmation_numbers,
            FolioNumbers AS folio_numbers,
            VatInfo AS vat_info,
            EInvoiceType AS e_invoice_type,
            EInvoiceStatus AS e_invoice_status
        FROM vp_prod_ops_transaction_account.EInvoiceSummary
        WHERE (excludeProperty(PropertyId) = 1) AND (Id IN (
            SELECT e_invoice_summary_id
            FROM einvoice_transaction_party
        )) AND (Status NOT IN ('REPLACE_SUCCESS', 'CANCEL_SUCCESS'))
    ),
    einvoice AS
    (
        SELECT
            einvoice_transaction_party.post_transaction_id AS post_transaction_id,
            einvoice_summary.invoice_no AS invoice_no,
            einvoice_summary.invoice_date AS invoice_date,
            einvoice_summary.status AS status,
            einvoice_summary.confirmation_numbers AS confirmation_numbers,
            einvoice_summary.folio_numbers AS folio_numbers,
            einvoice_summary.vat_info AS vat_info
        FROM einvoice_transaction_party
        INNER JOIN einvoice_summary ON einvoice_transaction_party.e_invoice_summary_id = einvoice_summary.id
    )
SELECT
    post_transaction.id AS id,
    folio.folio_no AS bill_no,
    post_transaction.confirmation_number AS confirmation_number,
    reservation.itinerary_number AS iti_no,
    folio.profile_full_name AS full_name,
    pro_hotel.name AS property_name,
    reservation.assigned_room_number AS room,
    DATE(check_in.actual_checkout_date) AS checkout_date,
    post_transaction.id AS trxid,
    post_transaction.post_transaction_no AS post_transaction_no,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    reservation.arrival_date AS arrival_date,
    reservation.departure_date AS departure_date,
    toDate(post_transaction.business_date) AS business_date,
    post_transaction.e_invoice_status AS e_invoice_status,
    post_transaction.transaction_account_code AS transaction_account_code,
    post_transaction.posting_text AS posting_text,
    post_transaction.amount AS amount,
    einvoice.invoice_no AS invoice_no,
    einvoice.invoice_date AS invoice_date,
    einvoice.status AS status,
    einvoice.vat_info AS vat_info,
    einvoice.confirmation_numbers AS confirmation_numbers,
    einvoice.folio_numbers AS folio_numbers,
    post_transaction.include_exclude AS include_exclude,
    post_transaction.category_type AS category_type,
    post_transaction.category_code AS category_code,
    post_transaction.posting_source AS posting_source,
    post_transaction.state AS state,
    post_transaction.check_no AS check_no,
    now('Asia/Bangkok') AS processing_time,
    gross_info.tax_percentage AS tax_percentage
FROM post_transaction
LEFT JOIN gross_info ON post_transaction.parent_id = gross_info.post_id
LEFT JOIN folio ON post_transaction.folio_id = folio.id
LEFT JOIN reservation ON post_transaction.confirmation_number = reservation.confirmation_number
LEFT JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
LEFT JOIN check_in ON (check_in.reservation_id = reservation.reservation_id) AND isNotNull(check_in.actual_checkout_date)
LEFT JOIN einvoice ON post_transaction.id = einvoice.post_transaction_id
```

## Metadata

- **Engine:** View
- **Columns:** 33
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:50
