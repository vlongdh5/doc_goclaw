# View: v_gih_rate_check

## DDL

```sql
CREATE VIEW datamart_v2.v_gih_rate_check UUID '1744783a-bb33-43c7-9705-df0c14a7f159'
(
    `fixed_charges` Nullable(Decimal(38, 2)),
    `guest_name` Nullable(String),
    `guest_full_name` String,
    `organization_id` Nullable(String),
    `profile_type` Nullable(String),
    `property_id` Nullable(String),
    `property_code` Nullable(String),
    `origin_code` Nullable(String),
    `payment_method` Nullable(String),
    `effective_rate_code` Nullable(String),
    `original_rate_code` Nullable(String),
    `packages` Nullable(String),
    `booked_room_category_label` Nullable(String),
    `room_category_label` Nullable(String),
    `staying_date` Nullable(Date),
    `arrival_date` Date,
    `block_code` Nullable(String),
    `block_booking_id` Nullable(String),
    `comment` Nullable(String),
    `confirmation_number` String,
    `currency` Nullable(String),
    `departure_date` Date,
    `itinerary_number` String,
    `main_guest_id` Nullable(String),
    `market_code` Nullable(String),
    `reservation_id` String,
    `source_code` Nullable(String),
    `room_number` Nullable(String),
    `status` Nullable(String),
    `adults` Nullable(Int32),
    `children` Nullable(Int32),
    `infant` Nullable(Int32),
    `person` Nullable(Int64),
    `original_rate_code_amt` Nullable(Decimal(38, 4)),
    `effective_rate_code_amt` Nullable(Decimal(38, 4)),
    `effective_rate_original_code_amt` Nullable(Decimal(38, 4)),
    `rate_amount_variance` Nullable(Decimal(38, 4)),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            PropertyId AS property_id,
            OrganizationId AS organization_id,
            OriginId AS origin_id,
            ConfirmationNumber AS confirmation_number,
            ItineraryNumber AS itinerary_number,
            mainGuestProfileId AS main_guest_profile_id,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            BookingDate AS booking_date,
            Status AS status,
            numberOfAdult AS number_of_adult,
            numberOfChild AS number_of_child,
            numberOfInfant AS number_of_infant,
            BlockBookingCode AS block_booking_code,
            BlockBookingId AS block_booking_id,
            Comment AS comment,
            CurrencyCode AS currency_code,
            MarketCode AS market_code,
            SourceCode AS source_code
        FROM vp_prod_ops_front_office.Reservation
    ),
    reservation_room_rate AS
    (
        SELECT
            ReservationId AS reservation_id,
            StayingDate AS staying_date,
            RoomTypeCode AS room_type_code,
            RoomTypeToCharge AS room_type_to_charge,
            OriginalRatePlanCode AS original_rate_plan_code,
            OriginalRateAmount AS original_rate_amount,
            EffectiveRatePlanCode AS effective_rate_plan_code,
            EffectiveRateAmount AS effective_rate_amount,
            EffectiveRateOriginalAmount AS effective_rate_original_amount,
            Packages AS packages
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE IsDeleted = 0
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_property.pro_hotel
    ),
    reservation_origin AS
    (
        SELECT
            Id AS id,
            Code AS code
        FROM vp_prod_ops_front_office.ReservationOrigin
    ),
    room_assignment AS
    (
        SELECT
            Id AS id,
            RoomTypeId AS room_type_id,
            RoomTypeCode AS room_type_code,
            RoomId AS room_id,
            RoomNumber AS room_number,
            State AS state,
            CreatedAt AS created_at,
            CreatedBy AS created_by,
            ModifiedAt AS modified_at,
            ModifiedBy AS modified_by,
            PropertyId AS property_id,
            OrganizationId AS organization_id,
            FromDate AS from_date,
            ToDate AS to_date,
            ReservationId AS reservation_id
        FROM vp_prod_ops_front_office.RoomAssignment
        WHERE State = 'ACTIVE'
    ),
    fixed_charge AS
    (
        SELECT
            ReservationId AS reservation_id,
            sum(Price * Quantity) AS fixed_charges
        FROM vp_prod_ops_transaction_account.FixedCharge
        GROUP BY 1
    ),
    reservation_payment AS
    (
        SELECT
            PaymentMethodId AS payment_method_id,
            ReservationId AS reservation_id
        FROM vp_prod_ops_front_office.ReservationPayment
    ),
    payment_method_config AS
    (
        SELECT
            Id AS id,
            Code AS code,
            Type AS type,
            Description AS description
        FROM vp_prod_ops_front_office.PaymentMethodConfig
    ),
    reservation_payment_details AS
    (
        SELECT
            reservation_payment.reservation_id AS reservation_id,
            payment_method_config.code AS code,
            payment_method_config.type AS type,
            payment_method_config.description AS description
        FROM reservation_payment
        LEFT JOIN payment_method_config ON reservation_payment.payment_method_id = binToString(payment_method_config.id)
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            FirstName AS first_name,
            LastName AS last_name,
            OrganizationId AS organization_id,
            PropertyId AS property_id,
            ProfileType AS profile_type,
            concat(coalesce(FirstName, ''), ' - ', coalesce(LastName, '')) AS guest_full_name
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    staying AS
    (
        SELECT
            ProfileId AS profile_id,
            Status AS status
        FROM vp_prod_ops_front_office.Staying
    )
SELECT
    fixed_charge.fixed_charges AS fixed_charges,
    pms_profile.first_name AS guest_name,
    pms_profile.guest_full_name AS guest_full_name,
    pms_profile.organization_id AS organization_id,
    pms_profile.profile_type AS profile_type,
    pms_profile.property_id AS property_id,
    pro_hotel.code AS property_code,
    reservation_origin.code AS origin_code,
    reservation_payment_details.description AS payment_method,
    reservation_room_rate.effective_rate_plan_code AS effective_rate_code,
    reservation_room_rate.original_rate_plan_code AS original_rate_code,
    reservation_room_rate.packages AS packages,
    reservation_room_rate.room_type_code AS booked_room_category_label,
    reservation_room_rate.room_type_to_charge AS room_category_label,
    toDate(reservation_room_rate.staying_date) AS staying_date,
    reservation.arrival_date AS arrival_date,
    reservation.block_booking_code AS block_code,
    hex(reservation.block_booking_id) AS block_booking_id,
    reservation.comment AS comment,
    reservation.confirmation_number AS confirmation_number,
    reservation.currency_code AS currency,
    reservation.departure_date AS departure_date,
    reservation.itinerary_number AS itinerary_number,
    hex(reservation.main_guest_profile_id) AS main_guest_id,
    reservation.market_code AS market_code,
    hex(reservation.reservation_id) AS reservation_id,
    reservation.source_code AS source_code,
    room_assignment.room_number AS room_number,
    staying.status AS status,
    multiIf(pms_profile.profile_type != 'MainGuest', 0, reservation.number_of_adult) AS adults,
    multiIf(pms_profile.profile_type != 'MainGuest', 0, reservation.number_of_child) AS children,
    multiIf(pms_profile.profile_type != 'MainGuest', 0, reservation.number_of_infant) AS infant,
    multiIf(pms_profile.profile_type != 'MainGuest', 0, (reservation.number_of_adult + reservation.number_of_child) + reservation.number_of_infant) AS person,
    multiIf(pms_profile.profile_type != 'MainGuest', 0, reservation_room_rate.original_rate_amount) AS original_rate_code_amt,
    multiIf(pms_profile.profile_type != 'MainGuest', 0, reservation_room_rate.effective_rate_amount) AS effective_rate_code_amt,
    multiIf(pms_profile.profile_type != 'MainGuest', 0, reservation_room_rate.effective_rate_original_amount) AS effective_rate_original_code_amt,
    multiIf(pms_profile.profile_type != 'MainGuest', 0, reservation_room_rate.original_rate_amount - reservation_room_rate.effective_rate_amount) AS rate_amount_variance,
    now('Asia/Bangkok') AS processing_time
FROM reservation
LEFT JOIN reservation_room_rate ON reservation.reservation_id = reservation_room_rate.reservation_id
LEFT JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
LEFT JOIN reservation_origin ON reservation.origin_id = reservation_origin.id
LEFT JOIN room_assignment ON reservation.reservation_id = room_assignment.reservation_id
LEFT JOIN fixed_charge ON binToString(reservation.reservation_id) = fixed_charge.reservation_id
LEFT JOIN reservation_payment_details ON reservation.reservation_id = reservation_payment_details.reservation_id
INNER JOIN pms_profile ON reservation.reservation_id = pms_profile.reservation_id
LEFT JOIN staying ON pms_profile.id = staying.profile_id
WHERE (reservation.booking_date != timestamp('0001-01-01 00:00:00')) AND (reservation.status IN ('Inhouse', 'Checkout')) AND (pms_profile.profile_type IN ('MainGuest', 'AccompanyGuest'))
```

## Metadata

- **Engine:** View
- **Columns:** 38
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:32
