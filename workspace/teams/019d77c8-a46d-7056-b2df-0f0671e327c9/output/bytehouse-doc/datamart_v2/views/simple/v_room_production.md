# View: v_room_production

## DDL

```sql
CREATE VIEW datamart_v2.v_room_production UUID 'c4bf276c-cd8e-4021-93c2-53554bc42518'
(
    `company_first_name` Nullable(String),
    `company_full_name` Nullable(String),
    `company_last_name` Nullable(String),
    `folio_no` Nullable(Int64),
    `invoice_no` Nullable(String),
    `profile_type` Nullable(Int32),
    `main_guest_first_name` Nullable(String),
    `guest_full_name` Nullable(String),
    `main_guest_last_name` Nullable(String),
    `nationality` Nullable(String),
    `business_date` Nullable(Date),
    `category_code` Nullable(String),
    `category_type` Nullable(String),
    `confirmation_number` Nullable(String),
    `currency` Nullable(String),
    `gross_amount` Nullable(Decimal(18, 2)),
    `transaction_id` String,
    `net_amount` Nullable(Decimal(17, 2)),
    `original_confirmation_number` Nullable(String),
    `original_room_number` Nullable(String),
    `product` Nullable(String),
    `post_transaction_no` Nullable(Int64),
    `description` Nullable(String),
    `quantity` Nullable(Int32),
    `rate_code` Nullable(String),
    `reference_text` Nullable(String),
    `room_code` Nullable(String),
    `room_number` Nullable(String),
    `transaction_account_code` String,
    `transaction_date` Nullable(DateTime64(3)),
    `transaction_type` Nullable(String),
    `code` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `room_type_code` Nullable(String),
    `org_room_class` Nullable(String),
    `room_class` Nullable(String),
    `arrival_date` Nullable(Date),
    `group_code` Nullable(String),
    `departure_date` Nullable(Date),
    `first_name` Nullable(String),
    `itinerary_number` Nullable(String),
    `last_name` Nullable(String),
    `market` Nullable(String),
    `number_of_adult` Int32,
    `number_of_child` Int32,
    `number_of_infant` Int32,
    `travel_agent_first_name` Nullable(String),
    `travel_agent_full_name` Nullable(String),
    `travel_agent_last_name` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    post_transaction_base AS
    (
        SELECT
            BusinessDate AS business_date,
            CategoryCode AS category_code,
            CategoryType AS category_type,
            ConfirmationNumber AS confirmation_number,
            Currency AS currency,
            FolioId AS folio_id,
            Id AS id,
            OriginalConfirmationNumber AS original_confirmation_number,
            OriginalRoomNumber AS original_room_number,
            PackageInRateCode AS package_in_rate_code,
            PostTransactionNo AS post_transaction_no,
            PostingText AS posting_text,
            PropertyId AS property_id,
            Quantity AS quantity,
            RateCode AS rate_code,
            ReferenceText AS reference_text,
            RoomCode AS room_code,
            RoomNumber AS room_number,
            RoomTypeCode AS room_type_code,
            RoomTypeId AS room_type_id,
            TransactionAccountCode AS transaction_account_code,
            TransactionDate AS transaction_date,
            TransactionType AS transaction_type,
            ReservationId AS reservation_id,
            Amount AS amount,
            TransactionChildType AS transaction_child_type,
            GenerateType AS generate_type,
            ParentId AS parent_id,
            State AS state,
            TransactionReferenceType AS transaction_reference_type,
            IncludeExclude AS include_exclude
        FROM vp_prod_ops_transaction_account.PostTransaction
        WHERE (excludeProperty(PropertyId) = 1) AND ((BusinessDate >= toDate(getPreviousYear(today()))) OR ((PropertyId IN ('ea0d3a6b-c707-44e4-b628-62a83adb8170')) AND (BusinessDate >= toDate(getPreviousYear('2025-01-01')))))
    ),
    post_transaction AS
    (
        SELECT
            pt.business_date,
            pt.category_code,
            pt.category_type,
            pt.confirmation_number,
            pt.currency,
            pt.folio_id,
            pt.id,
            pt.original_confirmation_number,
            pt.original_room_number,
            pt.package_in_rate_code,
            pt.post_transaction_no,
            pt.posting_text,
            pt.property_id,
            pt.quantity,
            pt.rate_code,
            pt.reference_text,
            pt.room_code,
            pt.room_number,
            pt.room_type_code,
            pt.room_type_id,
            pt.transaction_account_code,
            pt.transaction_date,
            pt.transaction_type,
            pt.reservation_id,
            multiIf((pt.transaction_account_code LIKE '9%') AND (pt.original_room_number = 'AR'), -pt.amount, pt.amount) AS net_amount,
            multiIf((pt.transaction_account_code LIKE '9%') AND (pt.original_room_number = 'AR'), -1, 1) * multiIf(pt.transaction_child_type = 'NET', parent.amount, pt.generate_type IN ('FEE', 'TAX', 'TAX20', 'TAX30'), 0, pt.amount) AS gross_amount
        FROM post_transaction_base AS pt
        LEFT JOIN post_transaction_base AS parent ON pt.parent_id = parent.id
        WHERE 1 AND (((pt.state = 1) AND (pt.transaction_account_code != '9980')) OR ((pt.state = 5) AND (pt.transaction_reference_type = 'ORIGINAL_DP'))) AND (bitAnd(pt.include_exclude, 1) = 1)
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE 1 AND (excludeProperty(id) = 1)
    ),
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            ArrivalDate AS arrival_date,
            BlockBookingV2Code AS block_booking_v2_code,
            DepartureDate AS departure_date,
            FirstName AS first_name,
            ItineraryNumber AS itinerary_number,
            LastName AS last_name,
            MarketCode AS market_code,
            mainGuestProfileId AS main_guest_profile_id,
            CompanyProfileId AS company_profile_id,
            TravelAgentProfileId AS travel_agent_profile_id
        FROM vp_prod_ops_front_office.Reservation
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    reservation_snapshot AS
    (
        SELECT
            ReservationId AS reservation_id,
            BizDateSnapshotAt AS biz_date_snapshot_at,
            numberOfAdult AS number_of_adult,
            numberOfChild AS number_of_child,
            numberOfInfant AS number_of_infant
        FROM vp_prod_ops_front_office.ReservationSnapshot
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            FirstName AS first_name,
            trimBoth(concat(coalesce(trimBoth(LastName), ''), ' ', coalesce(trimBoth(FirstName), ''))) AS full_name,
            LastName AS last_name,
            Nationality AS nationality
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    folio AS
    (
        SELECT
            Id AS id,
            FolioNo AS folio_no,
            InvoiceNo AS invoice_no,
            ProfileType AS profile_type
        FROM vp_prod_ops_transaction_account.Folio
        WHERE 1 AND (excludeProperty(PropertyId) = 1)
    ),
    pro_room AS
    (
        SELECT
            hotelId AS hotel_id,
            roomNumber AS room_number,
            roomTypeId AS room_type_id
        FROM vp_prod_pms_property.pro_room
        WHERE (excludeProperty(hotelId) = 1) AND (isDeleted = 0)
    ),
    pro_room_type AS
    (
        SELECT
            id,
            code,
            typeOfRoom AS type_of_room
        FROM vp_prod_pms_room_management.pro_room_type
        WHERE (excludeProperty(propertyId) = 1) AND (isDeleted = 0)
    )
SELECT
    company_profile.first_name AS company_first_name,
    company_profile.full_name AS company_full_name,
    company_profile.last_name AS company_last_name,
    folio.folio_no AS folio_no,
    folio.invoice_no AS invoice_no,
    folio.profile_type AS profile_type,
    main_guest_profile.first_name AS main_guest_first_name,
    main_guest_profile.full_name AS guest_full_name,
    main_guest_profile.last_name AS main_guest_last_name,
    main_guest_profile.nationality AS nationality,
    toDate(post_transaction.business_date) AS business_date,
    post_transaction.category_code AS category_code,
    post_transaction.category_type AS category_type,
    post_transaction.confirmation_number AS confirmation_number,
    post_transaction.currency AS currency,
    post_transaction.gross_amount AS gross_amount,
    post_transaction.id AS transaction_id,
    post_transaction.net_amount AS net_amount,
    post_transaction.original_confirmation_number AS original_confirmation_number,
    post_transaction.original_room_number AS original_room_number,
    post_transaction.package_in_rate_code AS product,
    post_transaction.post_transaction_no AS post_transaction_no,
    post_transaction.posting_text AS description,
    post_transaction.quantity AS quantity,
    post_transaction.rate_code AS rate_code,
    post_transaction.reference_text AS reference_text,
    post_transaction.room_code AS room_code,
    post_transaction.room_number AS room_number,
    post_transaction.transaction_account_code AS transaction_account_code,
    post_transaction.transaction_date AS transaction_date,
    post_transaction.transaction_type AS transaction_type,
    pro_hotel.code AS code,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    pro_room_type.code AS room_type_code,
    pro_room_type.type_of_room AS org_room_class,
    pro_room_type.type_of_room AS room_class,
    reservation.arrival_date AS arrival_date,
    reservation.block_booking_v2_code AS group_code,
    reservation.departure_date AS departure_date,
    reservation.first_name AS first_name,
    reservation.itinerary_number AS itinerary_number,
    reservation.last_name AS last_name,
    reservation.market_code AS market,
    coalesce(reservation_snapshot.number_of_adult, 0) AS number_of_adult,
    coalesce(reservation_snapshot.number_of_child, 0) AS number_of_child,
    coalesce(reservation_snapshot.number_of_infant, 0) AS number_of_infant,
    travel_agent_profile.first_name AS travel_agent_first_name,
    travel_agent_profile.full_name AS travel_agent_full_name,
    travel_agent_profile.last_name AS travel_agent_last_name,
    now('Asia/Bangkok') AS processing_time
FROM post_transaction
LEFT JOIN pro_hotel ON post_transaction.property_id = pro_hotel.id
LEFT JOIN reservation ON post_transaction.reservation_id = binToString(reservation.reservation_id)
LEFT JOIN reservation_snapshot ON (post_transaction.reservation_id = binToString(reservation_snapshot.reservation_id)) AND (post_transaction.business_date = reservation_snapshot.biz_date_snapshot_at)
LEFT JOIN pms_profile AS main_guest_profile ON reservation.main_guest_profile_id = main_guest_profile.id
LEFT JOIN folio ON post_transaction.folio_id = folio.id
LEFT JOIN pro_room ON (post_transaction.property_id = pro_room.hotel_id) AND (post_transaction.room_number = pro_room.room_number)
LEFT JOIN pro_room_type ON pro_room.room_type_id = pro_room_type.id
LEFT JOIN pms_profile AS company_profile ON reservation.company_profile_id = company_profile.id
LEFT JOIN pms_profile AS travel_agent_profile ON reservation.travel_agent_profile_id = travel_agent_profile.id
```

## Metadata

- **Engine:** View
- **Columns:** 51
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:47
