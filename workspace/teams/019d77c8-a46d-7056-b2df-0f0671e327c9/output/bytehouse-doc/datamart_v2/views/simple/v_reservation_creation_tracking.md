# View: v_reservation_creation_tracking

## DDL

```sql
CREATE VIEW datamart_v2.v_reservation_creation_tracking UUID 'b2c2bc65-09b9-441d-a222-10818d52d323'
(
    `room_type_code` String,
    `room_type_to_charge` Nullable(String),
    `room_class` Nullable(String),
    `confirmation_number` String,
    `itinerary_number` String,
    `ta_rec_loc` Nullable(String),
    `ref_number` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `status` String,
    `booking_date` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `number_of_adult` Nullable(Int32),
    `number_of_child` Nullable(Int32),
    `source_code` Nullable(String),
    `market_code` Nullable(String),
    `rate_code` Nullable(String),
    `created_at` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `created_at_date` Nullable(Date),
    `created_by` Nullable(FixedString(16)),
    `created_by_name` Nullable(String),
    `modified_at` Nullable(DateTime64(3, 'Asia/Bangkok')),
    `modified_by` Nullable(String),
    `modified_by_name` Nullable(String),
    `business_date` Nullable(Date),
    `booker_full_name` Nullable(String),
    `booker_phone` Nullable(String),
    `booker_email` Nullable(String),
    `guest_full_name` Nullable(String),
    `ta_full_name` Nullable(String),
    `ta_alias_name` Nullable(String),
    `comp_full_name` Nullable(String),
    `comp_alias_name` Nullable(String),
    `group_code` String,
    `group_name` String,
    `property_code` Nullable(String),
    `property_name` Nullable(String),
    `comment` Nullable(String),
    `internal_comment` Nullable(String),
    `rate_amount` Nullable(Decimal(19, 4)),
    `country` Nullable(String),
    `nationality` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `reservation_id` String,
    `processing_time` DateTime('Asia/Bangkok'),
    `payment_due_date` Nullable(DateTime64(3)),
    `payment_status` Nullable(String),
    `guarantee_type` Nullable(String),
    `settled_amount` Nullable(Decimal(13, 4)),
    `request_amount` Nullable(Decimal(13, 4)),
    `assigned_room_number` Nullable(String),
    `total_room_rate` Nullable(Decimal(38, 2)),
    `balance` Nullable(Decimal(19, 5))
)
AS WITH
    reservation AS
    (
        SELECT
            binToString(ReservationId) AS reservation_id,
            binToString(PropertyId) AS property_id,
            binToString(RoomTypeId) AS room_type_id,
            RoomTypeCode AS room_type_code,
            RoomClassCode AS room_class_code,
            ConfirmationNumber AS confirmation_number,
            ItineraryNumber AS itinerary_number,
            TaRecLoc AS ta_rec_loc,
            RefNumber AS ref_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            Status AS status,
            CreatedAt AS created_at,
            numberOfAdult AS number_of_adult,
            numberOfChild AS number_of_child,
            SourceCode AS source_code,
            MarketCode AS market_code,
            RateCode AS rate_code,
            CreatedBy AS created_by,
            CreatedByName AS created_by_name,
            ModifiedAt AS modified_at,
            hex(ModifiedBy) AS modified_by,
            ModifiedByName AS modified_by_name,
            BizDateCreated AS biz_date_created,
            binToString(BookerProfileId) AS booker_profile_id,
            binToString(mainGuestProfileId) AS main_guest_profile_id,
            binToString(TravelAgentProfileId) AS travel_agent_profile_id,
            binToString(CompanyProfileId) AS company_profile_id,
            binToString(BlockBookingId) AS block_booking_id,
            binToString(PurposeOfStayId) AS purpose_of_stay_id,
            Comment AS comment,
            internalComment AS internal_comment,
            Total AS total,
            AssignedRoomNumber AS assigned_room_number,
            Balance AS balance
        FROM vp_prod_ops_front_office.Reservation
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            name,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE 1 AND (excludeProperty(id) = 1)
    ),
    pms_profile AS
    (
        SELECT
            binToString(Id) AS id,
            ReferenceId AS reference_id,
            trimBoth(concat(coalesce(trimBoth(LastName), ''), ' ', coalesce(trimBoth(FirstName), ''))) AS full_name,
            Phone AS phone,
            Email AS email
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    profile AS
    (
        SELECT
            Id AS id,
            AliasName AS alias_name,
            CountryCode AS country_code,
            NationalityCode AS nationality_code,
            State AS state
        FROM vp_prod_ops_pms_profile.Profile
        WHERE 1 AND (excludeProperty(PropertyId) = 1)
    ),
    block_booking AS
    (
        SELECT
            binToString(Id) AS id,
            binToString(GroupId) AS group_id,
            Code AS code,
            Name AS name
        FROM vp_prod_ops_front_office.BlockBookingV2
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    fo_reservation_room_rate AS
    (
        SELECT
            binToString(ReservationId) AS reservation_id,
            StayingDate AS staying_date,
            RoomTypeToCharge AS room_type_to_charge,
            EffectiveRateAmount AS effective_rate_amount,
            IsDeleted AS is_deleted
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE (IsDeleted = 0) AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    booking_reservation_room_rate AS
    (
        SELECT
            binToString_35(ReservationID) AS reservation_id,
            StayDate AS stay_date,
            AllotmentId AS allotment_id
        FROM vp_prod_res_booking.ReservationRoomRate
    ),
    pms_rate_allotment AS
    (
        SELECT
            uuid_id,
            code,
            name
        FROM vp_prod_pms_rate.Allotment
        WHERE 1 AND (excludeProperty(binToString_35(propertyId)) = 1)
    ),
    purpose_of_stay AS
    (
        SELECT
            binToString(Id) AS id,
            Description AS description
        FROM vp_prod_ops_front_office.PurposeOfStay
        WHERE 1 AND (excludeProperty(binToString(property_id)) = 1)
    ),
    booking_reservation AS
    (
        SELECT
            binToString_35(ID) AS id,
            PaymentDueDate AS payment_due_date,
            PaymentStatus AS payment_status,
            GuaranteeType AS guarantee_type,
            SettledAmount AS settled_amount,
            RequestAmount AS request_amount
        FROM vp_prod_res_booking.Reservation
        WHERE 1 AND (excludeProperty(PropertyID) = 1)
    ),
    automation_posting_activity AS
    (
        SELECT
            ReservationId AS reservation_id,
            sum(Price * Quantity) AS total_room_rate
        FROM vp_prod_ops_transaction_account.AutomationPostingActivity
        WHERE 1 AND (excludeProperty(PropertyId) = 1)
        GROUP BY 1
    ),
    room_type AS
    (
        SELECT
            id,
            isPseudo AS is_pseudo
        FROM vp_prod_pms_property.pro_room_type
        WHERE isDeleted = 0
    ),
    final AS
    (
        SELECT
            reservation.room_type_code AS room_type_code,
            fo_reservation_room_rate.room_type_to_charge AS room_type_to_charge,
            reservation.room_class_code AS room_class,
            reservation.confirmation_number AS confirmation_number,
            reservation.itinerary_number AS itinerary_number,
            reservation.ta_rec_loc AS ta_rec_loc,
            reservation.ref_number AS ref_number,
            reservation.arrival_date AS arrival_date,
            reservation.departure_date AS departure_date,
            reservation.status AS status,
            toTimezone(reservation.created_at, 'Asia/Bangkok') AS booking_date,
            coalesce(reservation.number_of_adult, 0) AS number_of_adult,
            coalesce(reservation.number_of_child, 0) AS number_of_child,
            reservation.source_code AS source_code,
            reservation.market_code AS market_code,
            reservation.rate_code AS rate_code,
            toTimezone(reservation.created_at, 'Asia/Bangkok') AS created_at,
            DATE(toTimezone(reservation.created_at, 'Asia/Bangkok')) AS created_at_date,
            reservation.created_by AS created_by,
            reservation.created_by_name AS created_by_name,
            toTimezone(reservation.modified_at, 'Asia/Bangkok') AS modified_at,
            reservation.modified_by AS modified_by,
            reservation.modified_by_name AS modified_by_name,
            reservation.biz_date_created AS business_date,
            pp_booker.full_name AS booker_full_name,
            pp_booker.phone AS booker_phone,
            pp_booker.email AS booker_email,
            pp_mainguest.full_name AS guest_full_name,
            pp_travelagent.full_name AS ta_full_name,
            pf_travelagent.alias_name AS ta_alias_name,
            pp_company.full_name AS comp_full_name,
            pf_company.alias_name AS comp_alias_name,
            block_booking.group_id AS group_id,
            booking_reservation_room_rate.allotment_id AS allotment_id,
            coalesce(block_booking.code, pms_rate_allotment.code, '') AS group_code,
            coalesce(block_booking.name, pms_rate_allotment.name, '') AS group_name,
            pro_hotel.code AS property_code,
            pro_hotel.name AS property_name,
            reservation.comment AS comment,
            reservation.internal_comment AS internal_comment,
            coalesce(fo_reservation_room_rate.effective_rate_amount, CAST(0, 'Decimal(19, 4)')) AS rate_amount,
            pf_mainguest.country_code AS country,
            pf_mainguest.nationality_code AS nationality,
            pro_hotel.id AS property_id,
            pro_hotel.organization_id AS organization_id,
            fo_reservation_room_rate.is_deleted AS is_deleted,
            dateDiff('day', reservation.arrival_date, reservation.departure_date) AS night,
            reservation.reservation_id AS reservation_id,
            reservation.assigned_room_number AS assigned_room_number,
            purpose_of_stay.description AS purpose_of_stay_description,
            reservation.total AS total,
            booking_reservation.payment_due_date AS payment_due_date,
            caseWithExpression(booking_reservation.payment_status, 0, 'NotSpecific', 1, 'Complete', 2, 'Partial', 3, 'No', NULL) AS payment_status,
            caseWithExpression(booking_reservation.guarantee_type, 0, 'NotSpecific', 1, 'Payment', 2, 'Profile', 3, 'OTA', 4, 'Group', 5, 'No', 6, 'Hold', NULL) AS guarantee_type,
            booking_reservation.settled_amount AS settled_amount,
            booking_reservation.request_amount AS request_amount,
            automation_posting_activity.total_room_rate AS total_room_rate,
            reservation.balance AS balance,
            room_type.is_pseudo AS room_type_is_pseudo
        FROM reservation
        INNER JOIN pro_hotel ON reservation.property_id = pro_hotel.id
        LEFT JOIN pms_profile AS pp_booker ON reservation.booker_profile_id = pp_booker.id
        LEFT JOIN pms_profile AS pp_mainguest ON reservation.main_guest_profile_id = pp_mainguest.id
        LEFT JOIN profile AS pf_mainguest ON pp_mainguest.reference_id = pf_mainguest.id
        LEFT JOIN pms_profile AS pp_travelagent ON reservation.travel_agent_profile_id = pp_travelagent.id
        LEFT JOIN pms_profile AS pp_company ON reservation.company_profile_id = pp_company.id
        LEFT JOIN profile AS pf_travelagent ON (pp_travelagent.reference_id = pf_travelagent.id) AND (pf_travelagent.state = 'ACTIVE')
        LEFT JOIN profile AS pf_company ON (pp_company.reference_id = pf_company.id) AND (pf_company.state = 'ACTIVE')
        LEFT JOIN block_booking ON reservation.block_booking_id = block_booking.id
        LEFT JOIN fo_reservation_room_rate ON (reservation.reservation_id = fo_reservation_room_rate.reservation_id) AND (reservation.arrival_date = fo_reservation_room_rate.staying_date)
        LEFT JOIN booking_reservation_room_rate ON (booking_reservation_room_rate.reservation_id = reservation.reservation_id) AND (DATE(booking_reservation_room_rate.stay_date) = reservation.arrival_date)
        LEFT JOIN pms_rate_allotment ON booking_reservation_room_rate.allotment_id = pms_rate_allotment.uuid_id
        LEFT JOIN purpose_of_stay ON reservation.purpose_of_stay_id = purpose_of_stay.id
        LEFT JOIN booking_reservation ON reservation.reservation_id = booking_reservation.id
        LEFT JOIN automation_posting_activity ON reservation.reservation_id = automation_posting_activity.reservation_id
        LEFT JOIN room_type ON reservation.room_type_id = room_type.id
        LIMIT 1 BY reservation.reservation_id
    )
SELECT
    room_type_code AS room_type_code,
    room_type_to_charge AS room_type_to_charge,
    room_class AS room_class,
    confirmation_number AS confirmation_number,
    itinerary_number AS itinerary_number,
    ta_rec_loc AS ta_rec_loc,
    ref_number AS ref_number,
    arrival_date AS arrival_date,
    departure_date AS departure_date,
    status AS status,
    booking_date AS booking_date,
    number_of_adult AS number_of_adult,
    number_of_child AS number_of_child,
    source_code AS source_code,
    market_code AS market_code,
    rate_code AS rate_code,
    created_at AS created_at,
    created_at_date AS created_at_date,
    created_by AS created_by,
    created_by_name AS created_by_name,
    modified_at AS modified_at,
    modified_by AS modified_by,
    modified_by_name AS modified_by_name,
    toDate(business_date) AS business_date,
    booker_full_name AS booker_full_name,
    booker_phone AS booker_phone,
    booker_email AS booker_email,
    guest_full_name AS guest_full_name,
    ta_full_name AS ta_full_name,
    ta_alias_name AS ta_alias_name,
    comp_full_name AS comp_full_name,
    comp_alias_name AS comp_alias_name,
    group_code AS group_code,
    group_name AS group_name,
    property_code AS property_code,
    property_name AS property_name,
    comment AS comment,
    internal_comment AS internal_comment,
    rate_amount AS rate_amount,
    country AS country,
    nationality AS nationality,
    property_id AS property_id,
    organization_id AS organization_id,
    reservation_id AS reservation_id,
    now('Asia/Bangkok') AS processing_time,
    payment_due_date AS payment_due_date,
    payment_status AS payment_status,
    guarantee_type AS guarantee_type,
    settled_amount AS settled_amount,
    request_amount AS request_amount,
    assigned_room_number AS assigned_room_number,
    total_room_rate AS total_room_rate,
    balance AS balance
FROM final
WHERE (1 AND ((is_deleted = 0) OR isNull(is_deleted))) AND ((room_type_is_pseudo = 0) OR ((room_type_is_pseudo = 1) AND (room_type_code = 'PM')))
```

## Metadata

- **Engine:** View
- **Columns:** 53
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:45
