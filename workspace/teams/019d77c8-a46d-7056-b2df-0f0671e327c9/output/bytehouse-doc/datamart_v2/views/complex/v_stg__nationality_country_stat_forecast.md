# View: v_stg__nationality_country_stat_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__nationality_country_stat_forecast UUID '6a89615a-2585-46b1-9f07-fa1fcdb6bf8d'
(
    `resort` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `business_date` Date,
    `trunc_begin_date` Date,
    `resv_name_id` String,
    `trunc_end_date` Date,
    `room_type` String,
    `full_name` Nullable(String),
    `country` Nullable(String),
    `nationality` Nullable(String),
    `primary_yn` String,
    `arr_rooms` UInt8,
    `arr_persons` UInt8,
    `stay_rooms` UInt8,
    `stay_persons` UInt8,
    `id` String
)
AS WITH
    staying AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            ProfileId AS profile_id,
            Status AS status
        FROM vp_prod_ops_front_office.Staying
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            Id AS id,
            PropertyId AS property_id,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            ConfirmationNumber AS confirmation_number,
            RoomTypeCode AS room_type_code,
            Status AS status
        FROM vp_prod_ops_front_office.Reservation
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    reservation_room_rate AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            StayingDate AS staying_date
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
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
    pms_profile AS
    (
        SELECT
            Id AS id,
            ReferenceId AS reference_id,
            trimBoth(concat(coalesce(trimBoth(LastName), ''), ' ', coalesce(trimBoth(FirstName), ''))) AS full_name,
            Title AS title,
            ProfileType AS profile_type,
            coalesce(CountryCode, '') AS country_code,
            coalesce(Nationality, '') AS nationality_code,
            upper(Title) AS title_upper
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE 1 AND (excludeProperty(PropertyId) = 1)
    ),
    profile AS
    (
        SELECT
            Id AS id,
            coalesce(CountryCode, '') AS country_code,
            coalesce(NationalityCode, '') AS nationality_code
        FROM vp_prod_ops_pms_profile.Profile
        WHERE 1 AND (excludeProperty(PropertyId) = 1)
    )
SELECT
    pro_hotel.code AS resort,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    reservation_room_rate.staying_date AS business_date,
    reservation.arrival_date AS trunc_begin_date,
    reservation.confirmation_number AS resv_name_id,
    reservation.departure_date AS trunc_end_date,
    reservation.room_type_code AS room_type,
    pms_profile.full_name AS full_name,
    multiIf(isNotNull(pms_profile.reference_id), profile.country_code, pms_profile.country_code) AS country,
    multiIf(isNotNull(pms_profile.reference_id), profile.nationality_code, pms_profile.nationality_code) AS nationality,
    multiIf(pms_profile.profile_type = 'MainGuest', 'Y', 'N') AS primary_yn,
    multiIf((pms_profile.profile_type = 'MainGuest') AND (reservation.arrival_date = reservation_room_rate.staying_date) AND (reservation.room_type_code NOT IN ('PM', 'PF')), 1, 0) AS arr_rooms,
    multiIf((isNull(pms_profile.title) OR (pms_profile.title_upper != 'BA')) AND (reservation.room_type_code NOT IN ('PM', 'PF')) AND (staying.status IN ('Inhouse', 'Checkout', 'Reserved')) AND (reservation.arrival_date = reservation_room_rate.staying_date), 1, 0) AS arr_persons,
    multiIf((pms_profile.profile_type = 'MainGuest') AND (reservation.room_type_code NOT IN ('PM', 'PF')), 1, 0) AS stay_rooms,
    multiIf((isNull(pms_profile.title) OR (pms_profile.title_upper != 'BA')) AND (reservation.room_type_code NOT IN ('PM', 'PF')), 1, 0) AS stay_persons,
    lower(hex(MD5(concat(toString(coalesce(staying.id, '')), '-', toString(coalesce(reservation.id, '')), '-', toString(coalesce(reservation_room_rate.id, '')), '-', toString(coalesce(pro_hotel.id, '')), '-', toString(coalesce(pms_profile.id, '')), '-', toString(coalesce(profile.id, '')))))) AS id
FROM staying
LEFT JOIN reservation ON staying.reservation_id = reservation.reservation_id
LEFT JOIN reservation_room_rate ON reservation.reservation_id = reservation_room_rate.reservation_id
LEFT JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
LEFT JOIN pms_profile ON staying.profile_id = pms_profile.id
LEFT JOIN profile ON pms_profile.reference_id = profile.id
WHERE (reservation.status NOT IN ('Canceled', 'Noshow', 'Checkout')) AND (reservation_room_rate.staying_date >= today())
```

## Metadata

- **Engine:** View
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:48
