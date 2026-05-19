# View: v_folio_without_invoice

## DDL

```sql
CREATE VIEW datamart_v2.v_folio_without_invoice UUID '7ffff454-59b6-4bec-bbf3-f414a2b297f6'
(
    `id` String,
    `arrival_date` Nullable(Date),
    `bill_no` Nullable(Int64),
    `business_date` Nullable(Date),
    `checkout_date` Nullable(Date),
    `confirmation_number` Nullable(String),
    `departure_date` Nullable(Date),
    `e_invoice_status` Nullable(Int8),
    `full_name` Nullable(String),
    `gross_amount` Nullable(Decimal(38, 2)),
    `net_amount` Nullable(Decimal(38, 2)),
    `organization_id` Nullable(String),
    `prop_id` Nullable(String),
    `property_id` Nullable(String),
    `property_name` Nullable(String),
    `room` Nullable(String),
    `service_charge` Nullable(Decimal(38, 2)),
    `tax_address` Nullable(String),
    `tax_code` Nullable(String),
    `tax_ttdb` Nullable(Decimal(38, 2)),
    `tax` Nullable(Decimal(38, 2)),
    `ttdb` String,
    `vat` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    post_transaction AS
    (
        SELECT
            FolioId AS folio_id,
            ConfirmationNumber AS confirmation_number,
            PropertyId AS property_id,
            BusinessDate AS business_date,
            EInvoiceStatus AS e_invoice_status,
            CategoryCode AS category_code,
            IsWrapper AS is_wrapper,
            TransactionAccountCode AS transaction_account_code,
            Amount AS amount,
            CategoryType AS category_type,
            GenerateType AS generate_type,
            PostingText AS posting_text,
            IncludeExclude AS include_exclude,
            PostingSource AS posting_source,
            State AS state
        FROM vp_prod_ops_transaction_account.PostTransaction
        WHERE (TransactionAccountCode != '9983') AND (BusinessDate >= getPreviousYear(today())) AND (excludeProperty(PropertyId) = 1)
    ),
    folio AS
    (
        SELECT
            Id AS id,
            FolioNo AS folio_no,
            getFullName(ProfileLastName, ProfileFirstName) AS profile_full_name
        FROM vp_prod_ops_transaction_account.Folio
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            ReservationId AS reservation_id,
            ArrivalDate AS arrival_date,
            AssignedRoomNumber AS assigned_room_number,
            DepartureDate AS departure_date,
            mainGuestProfileId AS main_guest_profile_id
        FROM vp_prod_ops_front_office.Reservation
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            name,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            TaxAddress AS tax_address,
            TaxCode AS tax_code
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    check_in AS
    (
        SELECT
            ReservationId AS reservation_id,
            multiIf(isNotNull(ActualCheckoutDate), CAST(ActualCheckoutDate, 'Date'), NULL) AS checkout_date
        FROM vp_prod_ops_front_office.CheckIn
    ),
    staging_tmp AS
    (
        SELECT
            folio.folio_no AS bill_no,
            folio.profile_full_name AS full_name,
            pms_profile.tax_address AS tax_address,
            pms_profile.tax_code AS tax_code,
            post_transaction.business_date AS business_date,
            post_transaction.confirmation_number AS confirmation_number,
            post_transaction.e_invoice_status AS e_invoice_status,
            pro_hotel.code AS property_id,
            pro_hotel.id AS prop_id,
            pro_hotel.name AS property_name,
            pro_hotel.organization_id AS organization_id,
            reservation.arrival_date AS arrival_date,
            reservation.assigned_room_number AS room,
            reservation.departure_date AS departure_date,
            check_in.checkout_date AS checkout_date,
            sum(multiIf((post_transaction.category_code = 'REVENUE') AND (isNull(post_transaction.is_wrapper) OR (post_transaction.is_wrapper = 0)) AND (post_transaction.transaction_account_code NOT LIKE '7%'), post_transaction.amount, 0)) AS net_amount,
            sum(multiIf((post_transaction.category_code = 'REVENUE') AND (post_transaction.transaction_account_code LIKE '7%'), post_transaction.amount, 0)) AS service_charge,
            sum(multiIf((post_transaction.category_code = 'NONREVENUE') AND (post_transaction.generate_type = 'TAX') AND (post_transaction.posting_text NOT LIKE '%Special%'), post_transaction.amount, 0)) AS tax,
            sum(multiIf((post_transaction.category_code = 'NONREVENUE') AND (post_transaction.generate_type IN ('TAX20', 'TAX30')), post_transaction.amount, 0)) AS tax_ttdb,
            lower(hex(MD5(concat(coalesce(toString(folio.folio_no), ''), '-', coalesce(toString(folio.profile_full_name), ''), '-', coalesce(toString(pms_profile.tax_address), ''), '-', coalesce(toString(pms_profile.tax_code), ''), '-', coalesce(toString(post_transaction.business_date), ''), '-', coalesce(toString(post_transaction.confirmation_number), ''), '-', coalesce(toString(post_transaction.e_invoice_status), ''), '-', coalesce(toString(pro_hotel.code), ''), '-', coalesce(toString(pro_hotel.id), ''), '-', coalesce(toString(pro_hotel.name), ''), '-', coalesce(toString(pro_hotel.organization_id), ''), '-', coalesce(toString(reservation.arrival_date), ''), '-', coalesce(toString(reservation.assigned_room_number), ''), '-', coalesce(toString(reservation.departure_date), ''), '-', coalesce(toString(check_in.checkout_date), ''))))) AS id
        FROM post_transaction
        LEFT JOIN folio ON post_transaction.folio_id = folio.id
        LEFT JOIN reservation ON post_transaction.confirmation_number = reservation.confirmation_number
        LEFT JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
        LEFT JOIN pms_profile ON reservation.main_guest_profile_id = pms_profile.id
        LEFT JOIN check_in ON check_in.reservation_id = reservation.reservation_id
        WHERE (bitAnd(post_transaction.include_exclude, 1) = 1) AND (post_transaction.category_type = 'SERVICE') AND (post_transaction.category_code != 'PAIDOUT') AND (post_transaction.posting_source NOT IN ('VINID', 'VINPEARL_CLUB')) AND (post_transaction.state = 1) AND (isNull(post_transaction.e_invoice_status) OR (post_transaction.e_invoice_status = 0))
        GROUP BY
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            9,
            10,
            11,
            12,
            13,
            14,
            15
        HAVING (((net_amount + service_charge) + tax) + tax_ttdb) != 0
    ),
    staging AS
    (
        SELECT
            id,
            bill_no,
            full_name,
            tax_address,
            tax_code,
            business_date,
            confirmation_number,
            e_invoice_status,
            property_id,
            prop_id,
            property_name,
            organization_id,
            arrival_date,
            room,
            departure_date,
            checkout_date,
            net_amount,
            service_charge,
            tax,
            tax_ttdb,
            multiIf(tax != 0, '10%', '0') AS vat,
            multiIf(tax_ttdb != 0, '30%', '0') AS ttdb,
            ((net_amount + service_charge) + tax) + tax_ttdb AS gross_amount
        FROM staging_tmp
    )
SELECT
    staging.id,
    staging.arrival_date AS arrival_date,
    staging.bill_no AS bill_no,
    toDate(staging.business_date) AS business_date,
    staging.checkout_date AS checkout_date,
    staging.confirmation_number AS confirmation_number,
    staging.departure_date AS departure_date,
    staging.e_invoice_status AS e_invoice_status,
    staging.full_name AS full_name,
    staging.gross_amount AS gross_amount,
    staging.net_amount AS net_amount,
    staging.organization_id AS organization_id,
    staging.prop_id AS prop_id,
    staging.property_id AS property_id,
    staging.property_name AS property_name,
    staging.room AS room,
    staging.service_charge AS service_charge,
    staging.tax_address AS tax_address,
    staging.tax_code AS tax_code,
    staging.tax_ttdb AS tax_ttdb,
    staging.tax AS tax,
    staging.ttdb AS ttdb,
    staging.vat AS vat,
    now('Asia/Bangkok') AS processing_time
FROM staging
```

## Metadata

- **Engine:** View
- **Columns:** 24
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:32
