# View: v_nationality

## DDL

```sql
CREATE VIEW datamart_v2.v_nationality UUID '36f5b0d9-1429-4c28-aa81-306859851762'
(
    `id` String,
    `arrival_date` Nullable(Date),
    `confirmation_no` String,
    `guest_full_name` Nullable(String),
    `guest_name_id` Nullable(String),
    `country` Nullable(String),
    `country_desc` Nullable(String),
    `nationality` Nullable(String),
    `nationality_desc` Nullable(String),
    `code` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            ArrivalDate AS arrival_date,
            ConfirmationNumber AS confirmation_number,
            mainGuestProfileId AS main_guest_profile_id,
            PropertyId AS property_id
        FROM vp_prod_ops_front_office.Reservation
    ),
    check_in AS
    (
        SELECT
            ReservationId AS reservation_id,
            ActualCheckInDate AS actual_check_in_date
        FROM vp_prod_ops_front_office.CheckIn
    ),
    pms_profile AS
    (
        SELECT
            ReservationId AS reservation_id,
            Id AS id,
            getFullName(LastName, FirstName) AS full_name,
            CountryCode AS country_code,
            Country AS country,
            Nationality AS nationality,
            Description AS description
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_property.pro_hotel
    )
SELECT
    binToString(reservation.id) AS id,
    toDate(multiIf(reservation.arrival_date < toDate(now('Asia/Bangkok')), DATE(check_in.actual_check_in_date), reservation.arrival_date)) AS arrival_date,
    reservation.confirmation_number AS confirmation_no,
    pms_profile.full_name AS guest_full_name,
    binToString(reservation.main_guest_profile_id) AS guest_name_id,
    pms_profile.country_code AS country,
    pms_profile.country AS country_desc,
    pms_profile.nationality AS nationality,
    pms_profile.description AS nationality_desc,
    pro_hotel.code AS code,
    now('Asia/Bangkok') AS processing_time
FROM reservation
LEFT JOIN check_in ON reservation.reservation_id = check_in.reservation_id
LEFT JOIN pms_profile ON (reservation.reservation_id = pms_profile.reservation_id) AND (reservation.main_guest_profile_id = pms_profile.id)
LEFT JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
```

## Metadata

- **Engine:** View
- **Columns:** 11
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:42
