# View: v_special_request

## DDL

```sql
CREATE VIEW datamart_v2.v_special_request UUID '22fc55b4-3e07-41d6-8794-72c987e290ca'
(
    `id` String,
    `confirmation` String,
    `name` String,
    `room_no` Nullable(String),
    `room_type` String,
    `adults` Int64,
    `children` Int64,
    `nights` Int64,
    `company` Nullable(String),
    `travel_agent` Nullable(String),
    `arr_date` Date,
    `dep_date` Date,
    `specials_code` Nullable(String),
    `special_description` Nullable(String),
    `property` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    special_request AS
    (
        SELECT
            id,
            ReservationId AS reservation_id,
            Code AS code,
            Name AS name
        FROM vp_prod_ops_front_office.SpecialRequest
    ),
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            ConfirmationNumber AS confirmation_number,
            AssignedRoomNumber AS assigned_room_number,
            RoomTypeCode AS room_type_code,
            numberOfAdult AS number_of_adult,
            numberOfChild AS number_of_child,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            PropertyId AS property_id,
            mainGuestProfileId AS main_guest_profile_id,
            TravelAgentProfileId AS travel_agent_profile_id,
            CompanyProfileId AS company_profile_id,
            Status AS status
        FROM vp_prod_ops_front_office.Reservation
        WHERE lower(status) NOT LIKE 'canceled'
    ),
    mg_profile AS
    (
        SELECT
            Id AS id,
            ProfileType AS profile_type,
            getFullName(LastName, FirstName) AS full_name,
            FirstName AS first_name
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    ta_profile AS
    (
        SELECT
            id,
            first_name
        FROM mg_profile
        WHERE profile_type = 'TravelAgent'
    ),
    company_profile AS
    (
        SELECT
            id,
            first_name
        FROM mg_profile
        WHERE profile_type = 'Company'
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    )
SELECT
    lower(hex(MD5(concat(coalesce(toString(reservation.reservation_id), ''), '-', coalesce(toString(special_request.id), ''))))) AS id,
    reservation.confirmation_number AS confirmation,
    mg_profile.full_name AS name,
    reservation.assigned_room_number AS room_no,
    reservation.room_type_code AS room_type,
    toInt64(coalesce(reservation.number_of_adult, toInt64(0))) AS adults,
    toInt64(coalesce(reservation.number_of_child, toInt64(0))) AS children,
    dateDiff('day', reservation.arrival_date, reservation.departure_date) AS nights,
    company_profile.first_name AS company,
    ta_profile.first_name AS travel_agent,
    reservation.arrival_date AS arr_date,
    reservation.departure_date AS dep_date,
    special_request.code AS specials_code,
    special_request.name AS special_description,
    pro_hotel.code AS property,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM special_request
INNER JOIN reservation ON special_request.reservation_id = reservation.reservation_id
INNER JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
INNER JOIN mg_profile ON mg_profile.id = reservation.main_guest_profile_id
LEFT JOIN ta_profile ON ta_profile.id = reservation.travel_agent_profile_id
LEFT JOIN company_profile ON company_profile.id = reservation.company_profile_id
```

## Metadata

- **Engine:** View
- **Columns:** 18
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:48
