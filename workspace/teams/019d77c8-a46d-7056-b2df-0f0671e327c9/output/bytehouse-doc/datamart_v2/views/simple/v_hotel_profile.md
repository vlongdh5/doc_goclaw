# View: v_hotel_profile

## DDL

```sql
CREATE VIEW datamart_v2.v_hotel_profile UUID 'ef1991cf-e59f-43e5-aead-9a50e6e20686'
(
    `id` String,
    `guest_id` Nullable(String),
    `first_name` Nullable(String),
    `last_name` Nullable(String),
    `full_name` Nullable(String),
    `card_type` Nullable(String),
    `address` String,
    `address1` String,
    `title` String,
    `confirmation_number` String,
    `arrival_date` Date,
    `departure_date` Date,
    `staying_status` String,
    `rate_amount` Nullable(Decimal(19, 4)),
    `purpose_of_stay` Nullable(String),
    `room_no` String,
    `nationality` Nullable(String),
    `email` String,
    `phone_number` String,
    `id_card_passpord_no` String,
    `card_issued_date` Nullable(Date32),
    `card_issued_place` String,
    `card_expired_date` Nullable(Date32),
    `dateof_birth` Nullable(Date32),
    `gender` Nullable(String),
    `country` Nullable(String),
    `vip_code` Nullable(String),
    `type` Nullable(String),
    `iti_no` String,
    `block_code` Nullable(String),
    `reservation_status` String,
    `property` Nullable(String),
    `pearl_club_id` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `mcr_id` String,
    `loyalty_id` Nullable(String)
)
AS WITH
    tmp_profile AS
    (
        SELECT
            id,
            profile_no,
            first_name,
            last_name,
            id_card_type,
            address,
            address1,
            title,
            nationality,
            email,
            phone_number,
            id_card_number,
            id_card_issued_date,
            id_card_issued_place,
            id_card_expired_date,
            dob,
            gender,
            country_code,
            vip_level,
            pearl_club_id
        FROM datamart_v2.v_stg__profile_total_tmp
    ),
    mapping_loyalty AS
    (
        SELECT
            profile_id,
            groupConcat(membership_profile_id) AS membership_profile_id
        FROM vp_prod_ops_pms_profile.membership_profile_mapping
        WHERE 1 AND (provider_code = 'MCR') AND (membership_id_type = 'per_id') AND (is_deleted = 0)
        GROUP BY 1
    ),
    staying AS
    (
        SELECT
            ReservationId AS reservation_id,
            ProfileId AS profile_id,
            PropertyId AS property_id,
            Status AS status,
            PlanArrivalDate AS plan_arrival_date,
            PlanDepartureDate AS plan_departure_date
        FROM vp_prod_ops_front_office.Staying
    ),
    pro_hotel AS
    (
        SELECT
            code,
            id
        FROM vp_prod_pms_property.pro_hotel
    ),
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            ConfirmationNumber AS confirmation_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            Total AS total,
            AssignedRoomNumber AS assigned_room_number,
            ItineraryNumber AS itinerary_number,
            BlockBookingV2Code AS block_booking_v2_code,
            Status AS status,
            PurposeOfStayId AS purpose_of_stay_id,
            OrganizationId AS organization_id
        FROM vp_prod_ops_front_office.Reservation
        WHERE (lower(Status) NOT IN ('noshow', 'canceled')) AND (RoomTypeCode NOT IN ('PM', 'PF'))
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            ReferenceId AS reference_id,
            ProfileNo AS profile_no,
            FirstName AS first_name,
            LastName AS last_name,
            Address AS address,
            Address1 AS address1,
            Title AS title,
            Nationality AS nationality,
            Email AS email,
            Phone AS phone,
            IdCardNumber AS id_card_number,
            IdDateOfIssue AS id_date_of_issue,
            IdCardExpires AS id_card_expires,
            Dob AS dob,
            Gender AS gender,
            CountryCode AS country_code,
            VipLevel AS vip_level,
            ProfileType AS profile_type,
            PearlClubId AS pearl_club_id
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE lower(ProfileType) NOT IN ('company', 'travelagent', 'booker')
    ),
    purpose_of_stay AS
    (
        SELECT
            Id AS id,
            Description AS description
        FROM vp_prod_ops_front_office.PurposeOfStay
    ),
    pro_country AS
    (
        SELECT
            code,
            nationality
        FROM vp_prod_pms_property.pro_country
    ),
    final_data AS
    (
        SELECT
            binToString(pms_profile.id) AS id,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.profile_no, NULL), coalesce(pms_profile.profile_no, '')) AS guest_id,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), tmp_profile.first_name, pms_profile.first_name) AS first_name,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), tmp_profile.last_name, pms_profile.last_name) AS last_name,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), concat(tmp_profile.last_name, ' ', tmp_profile.first_name), concat(pms_profile.last_name, ' ', pms_profile.first_name)) AS full_name,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), tmp_profile.id_card_type, '') AS card_type,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.address, ''), coalesce(pms_profile.address, '')) AS address,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.address1, ''), coalesce(pms_profile.address1, '')) AS address1,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.title, ''), coalesce(pms_profile.title, '')) AS title,
            coalesce(reservation.confirmation_number, '') AS confirmation_number,
            toDate(staying.plan_arrival_date) AS arrival_date,
            toDate(staying.plan_departure_date) AS departure_date,
            staying.status AS staying_status,
            multiIf(dateDiff('day', reservation.arrival_date, reservation.departure_date) = 0, reservation.total, round(reservation.total / nullIf(dateDiff('day', reservation.arrival_date, reservation.departure_date), 0), 2)) AS rate_amount,
            purpose_of_stay.description AS purpose_of_stay,
            coalesce(reservation.assigned_room_number, '') AS room_no,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), tmp_profile.nationality, pro_country.nationality) AS nationality,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.email, ''), coalesce(pms_profile.email, '')) AS email,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.phone_number, ''), coalesce(pms_profile.phone, '')) AS phone_number,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.id_card_number, ''), coalesce(pms_profile.id_card_number, '')) AS id_card_passpord_no,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), tmp_profile.id_card_issued_date, pms_profile.id_date_of_issue) AS card_issued_date,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.id_card_issued_place, ''), '') AS card_issued_place,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), tmp_profile.id_card_expired_date, pms_profile.id_card_expires) AS card_expired_date,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), tmp_profile.dob, pms_profile.dob) AS dateof_birth,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.gender, ''), pms_profile.gender) AS gender,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.country_code, ''), pms_profile.country_code) AS country,
            multiIf((coalesce(pms_profile.reference_id, '') != '') AND isNotNull(tmp_profile.id), coalesce(tmp_profile.vip_level, ''), pms_profile.vip_level) AS vip_code,
            pms_profile.profile_type AS type,
            reservation.itinerary_number AS iti_no,
            reservation.block_booking_v2_code AS block_code,
            reservation.status AS reservation_status,
            pro_hotel.code AS property,
            multiIf((coalesce(trimBoth(pms_profile.reference_id), '') != '') AND isNotNull(tmp_profile.id), coalesce(trimBoth(tmp_profile.pearl_club_id), ''), trimBoth(pms_profile.pearl_club_id)) AS pearl_club_id,
            pro_hotel.id AS property_id,
            binToString(reservation.organization_id) AS organization_id,
            now('Asia/Bangkok') AS processing_time,
            coalesce(mapping_loyalty.membership_profile_id, '') AS mcr_id
        FROM staying
        INNER JOIN pro_hotel ON binToString(staying.property_id) = pro_hotel.id
        INNER JOIN reservation ON staying.reservation_id = reservation.reservation_id
        INNER JOIN pms_profile ON (staying.reservation_id = pms_profile.reservation_id) AND (staying.profile_id = pms_profile.id)
        LEFT JOIN tmp_profile ON pms_profile.reference_id = tmp_profile.id
        LEFT JOIN pro_country ON pms_profile.nationality = pro_country.code
        LEFT JOIN purpose_of_stay ON reservation.purpose_of_stay_id = purpose_of_stay.id
        LEFT JOIN mapping_loyalty ON mapping_loyalty.profile_id = pms_profile.reference_id
        LIMIT 1 BY binToString(pms_profile.id)
    )
SELECT
    *,
    multiIf(organization_id = '206e6567-5056-452e-b791-b0da17a28441', mcr_id, pearl_club_id) AS loyalty_id
FROM final_data
```

## Metadata

- **Engine:** View
- **Columns:** 38
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:33
