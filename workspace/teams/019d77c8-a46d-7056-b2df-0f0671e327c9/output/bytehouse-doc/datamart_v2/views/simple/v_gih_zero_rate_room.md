# View: v_gih_zero_rate_room

## DDL

```sql
CREATE VIEW datamart_v2.v_gih_zero_rate_room UUID '13162e70-b15f-4f29-ba3c-71b54237e2f4'
(
    `id` String,
    `reservation_id` String,
    `staying_date` Date,
    `source_code` Nullable(String),
    `status` Nullable(String),
    `first_name` Nullable(String),
    `last_name` Nullable(String),
    `rate_code` Nullable(String),
    `market_code` Nullable(String),
    `arrival_date` Nullable(Date),
    `departure_date` Nullable(Date),
    `balance` Nullable(Decimal(19, 5)),
    `room_type_code` Nullable(String),
    `room_number` Nullable(String),
    `state` Nullable(String),
    `block_booking_code` Nullable(String),
    `profile_type` Nullable(String),
    `travel_agent_last_name` Nullable(String),
    `travel_agent_first_name` Nullable(String),
    `company_agent_last_name` Nullable(String),
    `company_agent_first_name` Nullable(String),
    `opera_confirmation_number` Nullable(String),
    `confirmation_number` Nullable(String),
    `organization_id` Nullable(String),
    `property_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation_room_rate AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            StayingDate AS staying_date,
            EffectiveRateAmount AS effective_rate_amount
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE EffectiveRateAmount = 0
    ),
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            Id AS id,
            SourceCode AS source_code,
            Status AS status,
            mainGuestProfileId AS main_guest_profile_id,
            TravelAgentProfileId AS travel_agent_profile_id,
            CompanyProfileId AS company_profile_id,
            RateCode AS rate_code,
            MarketCode AS market_code,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            Balance AS balance,
            RoomTypeCode AS room_type_code,
            BlockBookingCode AS block_booking_code,
            OperaConfirmationNumber AS opera_confirmation_number,
            ConfirmationNumber AS confirmation_number,
            OrganizationId AS organization_id,
            PropertyId AS property_id
        FROM vp_prod_ops_front_office.Reservation
    ),
    room_assignment AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            RoomNumber AS room_number,
            State AS state
        FROM vp_prod_ops_front_office.RoomAssignment
        WHERE State = 'ACTIVE'
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            ProfileType AS profile_type,
            FirstName AS first_name,
            LastName AS last_name
        FROM vp_prod_ops_front_office.PmsProfile
    )
SELECT
    concat(binToString(reservation_room_rate.id), binToString(coalesce(reservation.id, '')), binToString(coalesce(room_assignment.id, ''))) AS id,
    binToString(reservation_room_rate.reservation_id) AS reservation_id,
    toDate(reservation_room_rate.staying_date) AS staying_date,
    reservation.source_code AS source_code,
    reservation.status AS status,
    pms_profile_main_guest.first_name AS first_name,
    pms_profile_main_guest.last_name AS last_name,
    reservation.rate_code AS rate_code,
    reservation.market_code AS market_code,
    reservation.arrival_date AS arrival_date,
    reservation.departure_date AS departure_date,
    reservation.balance AS balance,
    reservation.room_type_code AS room_type_code,
    room_assignment.room_number AS room_number,
    room_assignment.state AS state,
    reservation.block_booking_code AS block_booking_code,
    pms_profile_travel_agent.profile_type AS profile_type,
    pms_profile_travel_agent.last_name AS travel_agent_last_name,
    pms_profile_travel_agent.first_name AS travel_agent_first_name,
    pms_profile_company.last_name AS company_agent_last_name,
    pms_profile_company.first_name AS company_agent_first_name,
    reservation.opera_confirmation_number AS opera_confirmation_number,
    reservation.confirmation_number AS confirmation_number,
    binToString(reservation.organization_id) AS organization_id,
    binToString(reservation.property_id) AS property_id,
    now('Asia/Bangkok') AS processing_time
FROM reservation_room_rate
LEFT JOIN reservation ON reservation_room_rate.reservation_id = reservation.reservation_id
LEFT JOIN room_assignment ON reservation_room_rate.reservation_id = room_assignment.reservation_id
LEFT JOIN pms_profile AS pms_profile_main_guest ON (reservation_room_rate.reservation_id = pms_profile_main_guest.reservation_id) AND (reservation.main_guest_profile_id = pms_profile_main_guest.id)
LEFT JOIN pms_profile AS pms_profile_travel_agent ON (reservation_room_rate.reservation_id = pms_profile_travel_agent.reservation_id) AND (reservation.travel_agent_profile_id = pms_profile_travel_agent.id)
LEFT JOIN pms_profile AS pms_profile_company ON (reservation_room_rate.reservation_id = pms_profile_company.reservation_id) AND (reservation.company_profile_id = pms_profile_company.id)
```

## Metadata

- **Engine:** View
- **Columns:** 26
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:32
