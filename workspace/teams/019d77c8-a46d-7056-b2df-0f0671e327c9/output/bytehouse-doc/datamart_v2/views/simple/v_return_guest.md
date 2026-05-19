# View: v_return_guest

## DDL

```sql
CREATE VIEW datamart_v2.v_return_guest UUID '1d044cdb-c81e-4a4d-b10a-3837649ad942'
(
    `reservation_id` String,
    `reference_id` Nullable(String),
    `property_id` String,
    `confirmation_number` String,
    `arrival_date` Date,
    `departure_date` Date,
    `assigned_room_number` Nullable(String),
    `room_type_code` String,
    `status` String,
    `guest` String,
    `country_code` Nullable(String),
    `nationality` Nullable(String),
    `dob` Nullable(Date32),
    `history_booking` String,
    `history_special_request` Nullable(String)
)
AS WITH
    res AS
    (
        SELECT
            ReservationId AS reservation_id,
            OrganizationId AS organization_id,
            RoomTypeId AS room_type_id,
            PropertyId AS property_id,
            ConfirmationNumber AS confirmation_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            AssignedRoomNumber AS assigned_room_number,
            Status AS status,
            RoomTypeCode AS room_type_code
        FROM vp_prod_ops_front_office.Reservation
        WHERE 1 AND (binToString(OrganizationId) = '206e6567-5056-452e-b791-b0da17a28441') AND (Status NOT IN ('Noshow', 'Canceled'))
    ),
    room_type AS
    (
        SELECT id
        FROM vp_prod_pms_property.pro_room_type
        WHERE 1 AND (isDeleted = 0) AND (isPseudo = 0)
    ),
    reservation AS
    (
        SELECT
            res.reservation_id AS reservation_id,
            res.organization_id AS organization_id,
            res.room_type_id AS room_type_id,
            res.property_id AS property_id,
            res.confirmation_number AS confirmation_number,
            res.arrival_date AS arrival_date,
            res.departure_date AS departure_date,
            res.assigned_room_number AS assigned_room_number,
            res.status AS status,
            res.room_type_code AS room_type_code
        FROM res
        INNER JOIN room_type ON binToString(res.room_type_id) = room_type.id
    ),
    special_request AS
    (
        SELECT
            ReservationId AS reservation_id,
            Name AS spec
        FROM vp_prod_ops_front_office.SpecialRequest
    ),
    pms_profile AS
    (
        SELECT
            ReservationId AS reservation_id,
            ReferenceId AS reference_id,
            ProfileType AS profile_type,
            FirstName AS first_name,
            LastName AS last_name,
            CountryCode AS country_code,
            Nationality AS nationality,
            Dob AS dob
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE 1 AND isNotNull(ReferenceId) AND (ProfileType IN ('MainGuest', 'AccompanyGuest')) AND (IsVerified = 1) AND (OrganizationId = '206e6567-5056-452e-b791-b0da17a28441')
    ),
    return_guest AS
    (
        SELECT
            reference_id,
            count(reservation_id) AS _c
        FROM pms_profile
        GROUP BY 1
        HAVING _c > 1
    ),
    return_info AS
    (
        SELECT
            return_guest.reference_id AS reference_id,
            arrayStringConcat(groupUniqArray(special_request.spec), ',\n') AS history_special_request,
            arrayStringConcat(groupUniqArray(reservation.confirmation_number), ',\n') AS history_booking
        FROM return_guest
        LEFT JOIN pms_profile ON pms_profile.reference_id = return_guest.reference_id
        LEFT JOIN reservation ON reservation.reservation_id = pms_profile.reservation_id
        LEFT JOIN special_request ON reservation.reservation_id = special_request.reservation_id
        WHERE 1 AND (reservation.arrival_date < today())
        GROUP BY return_guest.reference_id
    ),
    return AS
    (
        SELECT DISTINCT
            reservation.reservation_id AS reservation_id,
            pms_profile.reference_id AS reference_id,
            reservation.property_id AS property_id,
            reservation.confirmation_number AS confirmation_number,
            reservation.arrival_date AS arrival_date,
            reservation.departure_date AS departure_date,
            reservation.assigned_room_number AS assigned_room_number,
            reservation.room_type_code AS room_type_code,
            reservation.status AS status,
            trimBoth(concat(coalesce(pms_profile.last_name, ''), ' ', coalesce(pms_profile.first_name, ''))) AS guest,
            pms_profile.country_code AS country_code,
            pms_profile.nationality AS nationality,
            pms_profile.dob AS dob,
            return_info.history_booking AS history_booking,
            return_info.history_special_request AS history_special_request
        FROM reservation
        LEFT JOIN pms_profile ON reservation.reservation_id = pms_profile.reservation_id
        INNER JOIN return_info ON pms_profile.reference_id = return_info.reference_id
        WHERE 1
    )
SELECT
    binToString(reservation_id) AS reservation_id,
    reference_id,
    binToString(property_id) AS property_id,
    confirmation_number,
    arrival_date,
    departure_date,
    assigned_room_number,
    room_type_code,
    status,
    guest,
    country_code,
    nationality,
    dob,
    history_booking,
    history_special_request
FROM return
```

## Metadata

- **Engine:** View
- **Columns:** 15
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:46
