# View: v_duplicate_booking

## DDL

```sql
CREATE VIEW datamart_v2.v_duplicate_booking UUID '817ee7e1-2bab-4716-8632-58a86971044c'
(
    `count1` UInt64,
    `arrival_date` Nullable(Date),
    `assigned_room_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `departure_date` Nullable(Date),
    `itinerary_number` Nullable(String),
    `organization_id` Nullable(String),
    `property_id` Nullable(String),
    `rate_code` Nullable(String),
    `room_type_code` Nullable(String),
    `source_code` Nullable(String),
    `status` Nullable(String),
    `ta_rec_loc` Nullable(String),
    `check2` Nullable(String),
    `full_name` Nullable(String),
    `resort` Nullable(String),
    `ta_com_name` Nullable(String),
    `reservation_room_rate_id` Nullable(String),
    `note` String,
    `id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation_room_rate AS
    (
        SELECT
            ReservationId AS reservation_id,
            StayingDate AS staying_date,
            IsDeleted AS is_deleted
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE (StayingDate >= today()) AND (IsDeleted = 0)
    ),
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            ArrivalDate AS arrival_date,
            AssignedRoomNumber AS assigned_room_number,
            ConfirmationNumber AS confirmation_number,
            DepartureDate AS departure_date,
            ItineraryNumber AS itinerary_number,
            OrganizationId AS organization_id,
            PropertyId AS property_id,
            RateCode AS rate_code,
            RoomTypeCode AS room_type_code,
            SourceCode AS source_code,
            Status AS status,
            TaRecLoc AS ta_rec_loc,
            Id AS id,
            mainGuestProfileId AS main_guest_profile_id,
            TravelAgentProfileId AS travel_agent_profile_id,
            CompanyProfileId AS company_profile_id
        FROM vp_prod_ops_front_office.Reservation
        WHERE (Status = 'Reserved') AND isNotNull(ArrivalDate)
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            getFullName(LastName, FirstName) AS full_name,
            Dob AS dob,
            IdCardNumber AS id_card_number
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_property.pro_hotel
    ),
    main_guest_reservation AS
    (
        SELECT
            reservation.arrival_date AS arrival_date,
            reservation.assigned_room_number AS assigned_room_number,
            reservation.confirmation_number AS confirmation_number,
            reservation.departure_date AS departure_date,
            reservation.itinerary_number AS itinerary_number,
            reservation.organization_id AS organization_id,
            reservation.property_id AS property_id,
            reservation.rate_code AS rate_code,
            reservation.room_type_code AS room_type_code,
            reservation.source_code AS source_code,
            reservation.status AS status,
            reservation.ta_rec_loc AS ta_rec_loc,
            reservation.id AS id,
            concat(coalesce(toString(reservation_room_rate.staying_date), ''), coalesce(guest_profile.full_name, ' '), coalesce(toString(guest_profile.dob), '')) AS key_type_1,
            concat(coalesce(toString(reservation_room_rate.staying_date), ''), coalesce(guest_profile.full_name, ' '), coalesce(guest_profile.id_card_number, '')) AS key_type_2,
            pro_hotel.code AS resort,
            guest_profile.full_name AS guest_full_name,
            multiIf(isNull(reservation.travel_agent_profile_id) AND isNotNull(reservation.company_profile_id), coalesce(company_profile.full_name, ' '), isNotNull(reservation.travel_agent_profile_id) AND isNull(reservation.company_profile_id), coalesce(travel_agent_profile.full_name, ' '), isNotNull(reservation.travel_agent_profile_id) AND isNotNull(reservation.company_profile_id), concat(coalesce(company_profile.full_name, ' '), '/', coalesce(travel_agent_profile.full_name, ' ')), NULL) AS ta_com_name
        FROM reservation
        INNER JOIN reservation_room_rate ON reservation_room_rate.reservation_id = reservation.reservation_id
        LEFT JOIN pms_profile AS guest_profile ON (reservation.reservation_id = guest_profile.reservation_id) AND (reservation.main_guest_profile_id = guest_profile.id)
        LEFT JOIN pms_profile AS company_profile ON (reservation.reservation_id = company_profile.reservation_id) AND (company_profile.id = reservation.company_profile_id)
        LEFT JOIN pms_profile AS travel_agent_profile ON (reservation.reservation_id = travel_agent_profile.reservation_id) AND (travel_agent_profile.id = reservation.travel_agent_profile_id)
        LEFT JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
    ),
    main_guest_reservation_type_1 AS
    (
        SELECT
            key_type_1,
            count(*) AS cnt
        FROM main_guest_reservation
        GROUP BY 1
        HAVING cnt > 1
    ),
    main_guest_reservation_type_2 AS
    (
        SELECT
            key_type_2,
            count(*) AS cnt
        FROM main_guest_reservation
        GROUP BY 1
        HAVING cnt > 1
    ),
    unioned AS
    (
        SELECT DISTINCT
            main_guest_reservation_type_1.cnt AS count1,
            main_guest_reservation.arrival_date AS arrival_date,
            main_guest_reservation.assigned_room_number AS assigned_room_number,
            main_guest_reservation.confirmation_number AS confirmation_number,
            main_guest_reservation.departure_date AS departure_date,
            main_guest_reservation.itinerary_number AS itinerary_number,
            main_guest_reservation.organization_id AS organization_id,
            main_guest_reservation.property_id AS property_id,
            main_guest_reservation.rate_code AS rate_code,
            main_guest_reservation.room_type_code AS room_type_code,
            main_guest_reservation.source_code AS source_code,
            main_guest_reservation.status AS status,
            main_guest_reservation.ta_rec_loc AS ta_rec_loc,
            main_guest_reservation.key_type_1 AS check2,
            main_guest_reservation.guest_full_name AS full_name,
            main_guest_reservation.resort AS resort,
            main_guest_reservation.ta_com_name AS ta_com_name,
            main_guest_reservation.id AS reservation_room_rate_id,
            'Duplicate Stayingdate-Name-DOB' AS note
        FROM main_guest_reservation_type_1
        LEFT JOIN main_guest_reservation ON main_guest_reservation.key_type_1 = main_guest_reservation_type_1.key_type_1
        UNION ALL
        SELECT DISTINCT
            main_guest_reservation_type_2.cnt AS count1,
            main_guest_reservation.arrival_date AS arrival_date,
            main_guest_reservation.assigned_room_number AS assigned_room_number,
            main_guest_reservation.confirmation_number AS confirmation_number,
            main_guest_reservation.departure_date AS departure_date,
            main_guest_reservation.itinerary_number AS itinerary_number,
            main_guest_reservation.organization_id AS organization_id,
            main_guest_reservation.property_id AS property_id,
            main_guest_reservation.rate_code AS rate_code,
            main_guest_reservation.room_type_code AS room_type_code,
            main_guest_reservation.source_code AS source_code,
            main_guest_reservation.status AS status,
            main_guest_reservation.ta_rec_loc AS ta_rec_loc,
            main_guest_reservation.key_type_2 AS check2,
            main_guest_reservation.guest_full_name AS full_name,
            main_guest_reservation.resort AS resort,
            main_guest_reservation.ta_com_name AS ta_com_name,
            main_guest_reservation.id AS reservation_room_rate_id,
            'Duplicate Stayingdate-Name-ID' AS note
        FROM main_guest_reservation_type_2
        LEFT JOIN main_guest_reservation ON main_guest_reservation.key_type_2 = main_guest_reservation_type_2.key_type_2
    )
SELECT
    count1,
    toDate(arrival_date) AS arrival_date,
    assigned_room_number,
    confirmation_number,
    departure_date,
    itinerary_number,
    binToString(organization_id) AS organization_id,
    binToString(property_id) AS property_id,
    rate_code,
    room_type_code,
    source_code,
    status,
    ta_rec_loc,
    check2,
    full_name,
    resort,
    ta_com_name,
    binToString(reservation_room_rate_id) AS reservation_room_rate_id,
    note,
    lower(hex(MD5(concat(toString(coalesce(check2, '')), '-', toString(coalesce(reservation_room_rate_id, '')), '-', toString(coalesce(note, '')))))) AS id,
    now('Asia/Bangkok') AS processing_time
FROM unioned
```

## Metadata

- **Engine:** View
- **Columns:** 21
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:31
