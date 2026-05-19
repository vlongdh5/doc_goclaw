# View: v_stg__nationality_country_stat_history

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__nationality_country_stat_history UUID 'b8ba6ed8-1f20-43ba-b12b-240f3b77fc5c'
(
    `business_date` Nullable(Date32),
    `resort` Nullable(String),
    `room_type` String,
    `resv_name_id` String,
    `trunc_begin_date` Date,
    `full_name` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `trunc_end_date` Nullable(Date),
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
    staying_snapshot AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            ProfileId AS profile_id,
            BizDateSnapshotAt AS biz_date_snapshot_at,
            Status AS status,
            ProfProfileType AS prof_profile_type,
            ProfTitle AS prof_title,
            DATE(CheckoutAt) AS checkout_at,
            DATE(CheckinAt) AS checkin_at,
            upper(ProfTitle) AS prof_title_upper
        FROM vp_prod_ops_front_office.StayingSnapshot
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    reservation_snapshot AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            PropertyId AS property_id,
            BizDateSnapshotAt AS biz_date_snapshot_at,
            RoomTypeCode AS room_type_code,
            ConfirmationNumber AS confirmation_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            Status AS status,
            RIsPsuedo AS r_is_psuedo,
            RRoomNumber AS r_room_number,
            DATE(CiActualCheckoutDate) AS ci_actual_checkout_date,
            DATE(CiActualCheckInDate) AS ci_actual_check_in_date
        FROM vp_prod_ops_front_office.ReservationSnapshot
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
            coalesce(CountryCode, '') AS country_code,
            coalesce(Nationality, '') AS nationality_code,
            upper(Title) AS title_upper
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    profile AS
    (
        SELECT
            Id AS id,
            coalesce(CountryCode, '') AS country_code,
            coalesce(NationalityCode, '') AS nationality_code
        FROM vp_prod_ops_pms_profile.Profile
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    )
SELECT
    staying_snapshot.biz_date_snapshot_at AS business_date,
    pro_hotel.code AS resort,
    reservation_snapshot.room_type_code AS room_type,
    reservation_snapshot.confirmation_number AS resv_name_id,
    reservation_snapshot.arrival_date AS trunc_begin_date,
    pms_profile.full_name AS full_name,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    multiIf(staying_snapshot.status = 'Checkout', staying_snapshot.checkout_at, reservation_snapshot.departure_date) AS trunc_end_date,
    multiIf(isNotNull(pms_profile.reference_id), profile.country_code, pms_profile.country_code) AS country,
    multiIf(isNotNull(pms_profile.reference_id), profile.nationality_code, pms_profile.nationality_code) AS nationality,
    multiIf(staying_snapshot.prof_profile_type = 'MainGuest', 'Y', 'N') AS primary_yn,
    multiIf((staying_snapshot.prof_profile_type = 'MainGuest') AND (reservation_snapshot.status IN ('Inhouse', 'Checkout')) AND (reservation_snapshot.ci_actual_check_in_date = staying_snapshot.biz_date_snapshot_at) AND (reservation_snapshot.room_type_code NOT IN ('PM', 'PF')) AND (reservation_snapshot.r_is_psuedo = 0), 1, 0) AS arr_rooms,
    multiIf((isNull(staying_snapshot.prof_title) OR (staying_snapshot.prof_title_upper != 'BA')) AND (reservation_snapshot.room_type_code NOT IN ('PM', 'PF')) AND (reservation_snapshot.r_is_psuedo = 0) AND (staying_snapshot.status IN ('Inhouse', 'Checkout')) AND (staying_snapshot.checkin_at = staying_snapshot.biz_date_snapshot_at), 1, 0) AS arr_persons,
    multiIf((staying_snapshot.prof_profile_type = 'MainGuest') AND (reservation_snapshot.status NOT IN ('Canceled', 'Noshow')) AND (reservation_snapshot.room_type_code NOT IN ('PM', 'PF')) AND (reservation_snapshot.r_is_psuedo = 0) AND (((reservation_snapshot.ci_actual_checkout_date != staying_snapshot.biz_date_snapshot_at) AND (staying_snapshot.status = 'Checkout')) OR (staying_snapshot.status IN ('Inhouse', 'Reserved'))) AND isNotNull(reservation_snapshot.r_room_number), 1, 0) AS stay_rooms,
    multiIf((isNull(staying_snapshot.prof_title) OR (staying_snapshot.prof_title_upper != 'BA')) AND (staying_snapshot.status = 'Inhouse') AND (reservation_snapshot.room_type_code NOT IN ('PM', 'PF')) AND (reservation_snapshot.r_is_psuedo = 0) AND (isNull(staying_snapshot.checkout_at) OR (staying_snapshot.checkout_at > staying_snapshot.biz_date_snapshot_at)), 1, 0) AS stay_persons,
    lower(hex(MD5(toString(concat(coalesce(toString(staying_snapshot.id), ''), '-', coalesce(toString(reservation_snapshot.id), ''), '-', coalesce(toString(pro_hotel.id), ''), '-', coalesce(toString(pms_profile.id), ''), '-', coalesce(toString(profile.id), '')))))) AS id
FROM staying_snapshot
LEFT JOIN reservation_snapshot ON (staying_snapshot.reservation_id = reservation_snapshot.reservation_id) AND (staying_snapshot.biz_date_snapshot_at = reservation_snapshot.biz_date_snapshot_at)
LEFT JOIN pro_hotel ON binToString(reservation_snapshot.property_id) = pro_hotel.id
LEFT JOIN pms_profile ON staying_snapshot.profile_id = pms_profile.id
LEFT JOIN profile ON pms_profile.reference_id = profile.id
WHERE (reservation_snapshot.status NOT IN ('Canceled', 'Noshow')) AND (((reservation_snapshot.ci_actual_checkout_date >= staying_snapshot.biz_date_snapshot_at) OR isNull(reservation_snapshot.ci_actual_checkout_date)) OR (reservation_snapshot.status = 'Canceled') OR ((reservation_snapshot.status = 'Noshow') AND (reservation_snapshot.arrival_date = staying_snapshot.biz_date_snapshot_at)))
```

## Metadata

- **Engine:** View
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:48
