# View: v_guest_status

## DDL

```sql
CREATE VIEW datamart_v2.v_guest_status UUID 'fd05650b-04cd-4216-9e7b-e67c4b8de834'
(
    `staying_id` String,
    `room_number` Nullable(String),
    `room_type_code` Nullable(String),
    `last_name` Nullable(String),
    `first_name` Nullable(String),
    `full_name` Nullable(String),
    `vip_level` Nullable(String),
    `nationality` Nullable(String),
    `guest_status` String,
    `arrival_date` Date,
    `departure_date` Date,
    `actual_checkin` Nullable(DateTime64(6)),
    `actual_checkout` Nullable(DateTime64(6)),
    `confirmation_number` Nullable(String),
    `itinerary_number` Nullable(String),
    `resv_status` Nullable(String),
    `property` Nullable(String),
    `travel_agent` Nullable(String),
    `company` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    staying AS
    (
        SELECT
            Id AS id,
            PropertyId AS property_id,
            Code AS code,
            ReservationId AS reservation_id,
            RoomAssignmentId AS room_assignment_id,
            ProfileId AS profile_id,
            Status AS status,
            PlanArrivalDate AS plan_arrival_date,
            PlanDepartureDate AS plan_departure_date,
            CheckinAt AS checkin_at,
            CheckoutAt AS checkout_at
        FROM vp_prod_ops_front_office.Staying
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_property.pro_hotel
    ),
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            ConfirmationNumber AS confirmation_number,
            ItineraryNumber AS itinerary_number,
            Status AS status,
            TravelAgentProfileId AS travel_agent_profile_id,
            CompanyProfileId AS company_profile_id
        FROM vp_prod_ops_front_office.Reservation
    ),
    room_assignment AS
    (
        SELECT
            Id AS id,
            RoomNumber AS room_number,
            RoomTypeCode AS room_type_code
        FROM vp_prod_ops_front_office.RoomAssignment
        WHERE coalesce(RoomTypeCode, '') NOT IN ('PM', 'PF')
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            LastName AS last_name,
            FirstName AS first_name,
            getFullName(LastName, FirstName) AS full_name,
            VipLevel AS vip_level,
            Nationality AS nationality,
            OrganizationId AS organization_id
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    travel_agent_profile AS
    (
        SELECT
            id,
            full_name
        FROM pms_profile
    ),
    company_profile AS
    (
        SELECT
            id,
            full_name
        FROM pms_profile
    )
SELECT
    binToString(staying.id) AS staying_id,
    room_assignment.room_number AS room_number,
    room_assignment.room_type_code AS room_type_code,
    pms_profile.last_name AS last_name,
    pms_profile.first_name AS first_name,
    pms_profile.full_name AS full_name,
    pms_profile.vip_level AS vip_level,
    pms_profile.nationality AS nationality,
    staying.status AS guest_status,
    staying.plan_arrival_date AS arrival_date,
    staying.plan_departure_date AS departure_date,
    multiIf(isNotNull(staying.checkin_at), timestamp(concat(DATE(staying.checkin_at), ' ', toString(TIME(toDateTime(staying.checkin_at, 'Asia/Bangkok'))))), staying.checkin_at) AS actual_checkin,
    multiIf(isNotNull(staying.checkout_at), timestamp(concat(DATE(staying.checkout_at), ' ', toString(TIME(toDateTime(staying.checkout_at, 'Asia/Bangkok'))))), staying.checkout_at) AS actual_checkout,
    reservation.confirmation_number AS confirmation_number,
    reservation.itinerary_number AS itinerary_number,
    reservation.status AS resv_status,
    pro_hotel.code AS property,
    travel_agent_profile.full_name AS travel_agent,
    company_profile.full_name AS company,
    pro_hotel.id AS property_id,
    pms_profile.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM staying
INNER JOIN pro_hotel ON (binToString(staying.property_id) = pro_hotel.id) AND isNotNull(staying.code)
LEFT JOIN reservation ON staying.reservation_id = reservation.reservation_id
INNER JOIN room_assignment ON staying.room_assignment_id = room_assignment.id
LEFT JOIN pms_profile ON staying.profile_id = pms_profile.id
LEFT JOIN travel_agent_profile ON reservation.travel_agent_profile_id = travel_agent_profile.id
LEFT JOIN company_profile ON reservation.company_profile_id = company_profile.id
```

## Metadata

- **Engine:** View
- **Columns:** 22
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:33
