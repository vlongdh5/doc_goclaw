# View: v_folio_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_folio_detail UUID '45dfdf27-cd79-45e5-9ed8-bb8f04555541'
(
    `gen_date` Date,
    `folio_no` Nullable(Int64),
    `business_date` Date,
    `room_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `ta_rec_loc` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `status` String,
    `guestname` Nullable(String),
    `folio_name` Nullable(String),
    `profile_type` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `transaction_account_code` Nullable(String),
    `debit` Decimal(18, 2),
    `credit` Decimal(18, 2),
    `sum_debit` Decimal(38, 2),
    `sum_credit` Decimal(38, 2),
    `posting_text` Nullable(String),
    `itinerary_number` String,
    `alias_name` String,
    `ar_number` String,
    `code` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.Reservation
        WHERE Status IN ('Checkout', 'Canceled', 'Noshow')
    ),
    check_in AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.CheckIn
    ),
    reservation1 AS
    (
        SELECT
            reservation.TaRecLoc AS ta_rec_loc,
            reservation.ArrivalDate AS arrival_date,
            reservation.DepartureDate AS departure_date,
            reservation.Status AS status,
            reservation.ItineraryNumber AS itinerary_number,
            reservation.ReservationId AS reservation_id,
            reservation.ConfirmationNumber AS ConfirmationNumber,
            reservation.mainGuestProfileId AS mainGuestProfileId,
            coalesce(multiIf(reservation.Status = 'Checkout', toDate(check_in.ActualCheckoutDate), reservation.Status IN ('Canceled', 'Noshow'), toDate(reservation.DepartureDate), NULL), toDate('1970-01-01')) AS gen_date
        FROM reservation
        LEFT JOIN check_in ON reservation.ReservationId = check_in.ReservationId
        WHERE (1 AND (gen_date >= getPreviousYear(today()))) OR ((binToString(reservation.PropertyId) IN ('24386cea-907e-93d5-0755-b4b1d8f5858a')) AND (gen_date >= getPreviousYear('2024-01-01')))
    ),
    post_transaction AS
    (
        SELECT
            *,
            multiIf((CategoryType = 'SERVICE') OR (CategoryType = 'WRAPPER'), Amount, 0) AS debit,
            multiIf(CategoryType = 'PAYMENT', Amount, 0) AS credit
        FROM vp_prod_ops_transaction_account.PostTransaction
        WHERE (((1 AND (excludeProperty(PropertyId) = 1)) AND (State = 1)) AND (bitAnd(IncludeExclude, 4) = 4)) AND (Amount != 0) AND (ConfirmationNumber IN (
            SELECT ConfirmationNumber
            FROM reservation1
        ))
    ),
    post_transaction1 AS
    (
        SELECT
            FolioId,
            sum(debit) AS sum_debit,
            sum(credit) AS sum_credit
        FROM post_transaction
        GROUP BY 1
    ),
    pro_hotel AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_hotel
    ),
    folio AS
    (
        SELECT *
        FROM vp_prod_ops_transaction_account.Folio
        WHERE Balance = 0
    ),
    profile AS
    (
        SELECT *
        FROM vp_prod_ops_pms_profile.Profile
    ),
    pms_profile AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    folio_profile AS
    (
        SELECT
            folio.Id AS id,
            folio.FolioNo AS folio_no,
            profile.AliasName AS alias_name,
            multiIf(isNotNull(folio.ProfileReferenceId), trimBoth(concat(coalesce(profile.LastName, ''), ' ', coalesce(profile.FirstName))), trimBoth(concat(coalesce(folio.ProfileLastName, ''), ' ', coalesce(folio.ProfileFirstName)))) AS folio_name,
            multiIf(isNotNull(folio.ProfileReferenceId), profile.ProfileType, 'Guest') AS profile_type
        FROM folio
        LEFT JOIN profile ON folio.ProfileReferenceId = profile.Id
    )
SELECT DISTINCT
    toDate(reservation1.gen_date) AS gen_date,
    folio_profile.folio_no AS folio_no,
    toDate(coalesce(post_transaction.BusinessDate, toDate('1970-01-01'))) AS business_date,
    post_transaction.RoomNumber AS room_number,
    post_transaction.ConfirmationNumber AS confirmation_number,
    reservation1.ta_rec_loc AS ta_rec_loc,
    reservation1.arrival_date AS arrival_date,
    reservation1.departure_date AS departure_date,
    reservation1.status AS status,
    trimBoth(concat(coalesce(pms_profile.LastName, ''), ' ', coalesce(pms_profile.FirstName))) AS guestname,
    folio_profile.folio_name AS folio_name,
    folio_profile.profile_type AS profile_type,
    post_transaction.PostTransactionNo AS post_transaction_no,
    post_transaction.TransactionAccountCode AS transaction_account_code,
    coalesce(post_transaction.debit, toDecimal64(0., 2)) AS debit,
    coalesce(post_transaction.credit * -1, toDecimal64(0., 2)) AS credit,
    coalesce(post_transaction1.sum_debit, toDecimal64(0., 2)) AS sum_debit,
    coalesce(post_transaction1.sum_credit, toDecimal64(0., 2)) AS sum_credit,
    post_transaction.PostingText AS posting_text,
    reservation1.itinerary_number AS itinerary_number,
    coalesce(folio_profile.alias_name, '') AS alias_name,
    coalesce(post_transaction.ArNumber, '') AS ar_number,
    pro_hotel.code AS code,
    pro_hotel.id AS property_id,
    pro_hotel.organizationId AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM reservation1
LEFT JOIN post_transaction ON reservation1.ConfirmationNumber = post_transaction.ConfirmationNumber
LEFT JOIN pro_hotel ON post_transaction.PropertyId = pro_hotel.id
LEFT JOIN folio_profile ON post_transaction.FolioId = folio_profile.id
LEFT JOIN pms_profile ON (reservation1.reservation_id = pms_profile.ReservationId) AND (reservation1.mainGuestProfileId = pms_profile.Id)
LEFT JOIN post_transaction1 ON post_transaction.FolioId = post_transaction1.FolioId
```

## Metadata

- **Engine:** View
- **Columns:** 26
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:31
