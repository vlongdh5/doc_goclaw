# View: v_mvp_departure_list_with_mcr

## DDL

```sql
CREATE VIEW datamart_v2.v_mvp_departure_list_with_mcr UUID '5e37a737-072b-4075-95be-212d00a8f634'
(
    `id` String,
    `itinerary_number` String,
    `confirmation_number` String,
    `assigned_room_number` Nullable(String),
    `room_type_code` String,
    `name` Nullable(String),
    `company` Nullable(String),
    `agent` Nullable(String),
    `vip_code` Nullable(String),
    `nationality` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `actual_check_out_date` Nullable(DateTime64(3)),
    `number_of_adult` Nullable(Int32),
    `number_of_child` Nullable(Int32),
    `number_of_infant` Nullable(Int32),
    `status` String,
    `rate_code` Nullable(String),
    `block_booking_code` Nullable(String),
    `payment` String,
    `profile_type` Nullable(String),
    `comment` Nullable(String),
    `internal_comment` Nullable(String),
    `property_id` String,
    `email` Nullable(String),
    `phone` Nullable(String),
    `mcr_id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            ItineraryNumber AS itinerary_number,
            ConfirmationNumber AS confirmation_number,
            AssignedRoomNumber AS assigned_room_number,
            RoomTypeId AS room_type_id,
            RoomTypeCode AS room_type_code,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            numberOfAdult AS number_of_adult,
            numberOfChild AS number_of_child,
            numberOfInfant AS number_of_infant,
            Status AS status,
            RateCode AS rate_code,
            BlockBookingCode AS block_booking_code,
            Comment AS comment,
            internalComment AS internal_comment,
            PropertyId AS property_id,
            TravelAgentProfileId AS travel_agent_profile_id,
            CompanyProfileId AS company_profile_id
        FROM vp_prod_ops_front_office.Reservation
        WHERE lower(Status) NOT IN ('canceled', 'noshow')
    ),
    room_type AS
    (
        SELECT
            id AS id,
            isPseudo AS is_pseudo
        FROM vp_prod_pms_property.pro_room_type
    ),
    check_in AS
    (
        SELECT
            ReservationId AS reservation_id,
            ActualCheckoutDate AS actual_checkout_date
        FROM vp_prod_ops_front_office.CheckIn
    ),
    profile_guest AS
    (
        SELECT
            ReservationId AS reservation_id,
            ReferenceId AS reference_id,
            getFullName(LastName, FirstName) AS full_name,
            VipCode AS vip_code,
            Nationality AS nationality,
            ProfileType AS profile_type,
            Email AS email,
            Phone AS phone
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    mapping_loyalty AS
    (
        SELECT
            profile_id,
            membership_profile_id
        FROM vp_prod_ops_pms_profile.membership_profile_mapping
        WHERE 1 AND (provider_code = 'MCR') AND (membership_id_type = 'per_id') AND (is_deleted = 0)
    ),
    profile AS
    (
        SELECT
            Id AS id,
            FullName AS full_name,
            NationalityCode AS nationality_code,
            Email AS email,
            PhoneNumber AS phone_number
        FROM vp_prod_ops_pms_profile.Profile
    ),
    profile_agent AS
    (
        SELECT
            id,
            reservation_id,
            full_name
        FROM datamart_v2.stg__profile_alias
    ),
    profile_company AS
    (
        SELECT
            id,
            reservation_id,
            full_name
        FROM profile_agent
    )
SELECT
    binToString(reservation.id) AS id,
    reservation.itinerary_number AS itinerary_number,
    reservation.confirmation_number AS confirmation_number,
    reservation.assigned_room_number AS assigned_room_number,
    reservation.room_type_code AS room_type_code,
    groupConcat('\n')(multiIf(isNotNull(profile_guest.reference_id) AND isNotNull(profile.id), profile.full_name, profile_guest.full_name)) AS name,
    profile_company.full_name AS company,
    profile_agent.full_name AS agent,
    groupConcat('\n')(profile_guest.vip_code) AS vip_code,
    groupConcat('\n')(multiIf(isNotNull(profile_guest.reference_id) AND isNotNull(profile.nationality_code), profile.nationality_code, profile_guest.nationality)) AS nationality,
    reservation.arrival_date AS arrival_date,
    reservation.departure_date AS departure_date,
    check_in.actual_checkout_date AS actual_check_out_date,
    reservation.number_of_adult AS number_of_adult,
    reservation.number_of_child AS number_of_child,
    reservation.number_of_infant AS number_of_infant,
    reservation.status AS status,
    reservation.rate_code AS rate_code,
    reservation.block_booking_code AS block_booking_code,
    '' AS payment,
    groupConcat('\n')(profile_guest.profile_type) AS profile_type,
    reservation.comment AS comment,
    reservation.internal_comment AS internal_comment,
    binToString(reservation.property_id) AS property_id,
    groupConcat('\n')(multiIf(isNotNull(profile_guest.reference_id) AND isNotNull(profile.email), profile.email, profile_guest.email)) AS email,
    groupConcat('\n')(multiIf(isNotNull(profile_guest.reference_id) AND isNotNull(profile.phone_number), profile.phone_number, profile_guest.phone)) AS phone,
    groupConcat('\n')(coalesce(mapping_loyalty.membership_profile_id, '')) AS mcr_id,
    now('Asia/Bangkok') AS processing_time
FROM reservation
LEFT JOIN room_type ON binToString(reservation.room_type_id) = room_type.id
LEFT JOIN check_in ON reservation.reservation_id = check_in.reservation_id
LEFT JOIN profile_guest ON reservation.reservation_id = profile_guest.reservation_id
LEFT JOIN profile ON profile_guest.reference_id = profile.id
LEFT JOIN mapping_loyalty ON profile_guest.reference_id = mapping_loyalty.profile_id
LEFT JOIN profile_agent ON (binToString(reservation.travel_agent_profile_id) = profile_agent.id) AND (binToString(reservation.reservation_id) = profile_agent.reservation_id)
LEFT JOIN profile_company ON (binToString(reservation.company_profile_id) = profile_company.id) AND (binToString(reservation.reservation_id) = profile_company.reservation_id)
WHERE (lower(profile_guest.profile_type) IN ('mainguest', 'accompanyguest')) AND ((room_type.is_pseudo = 0) OR isNull(room_type.is_pseudo))
GROUP BY
    1,
    2,
    3,
    4,
    5,
    7,
    8,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    22,
    23,
    24
```

## Metadata

- **Engine:** View
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:42
