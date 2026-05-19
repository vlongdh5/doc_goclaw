# View: v_rate_change

## DDL

```sql
CREATE VIEW datamart_v2.v_rate_change UUID '4c76f7f0-8b0c-40f5-a983-e2af107082b5'
(
    `id` String,
    `resort` Nullable(String),
    `reservation_id` Nullable(String),
    `confirmation_number` Nullable(String),
    `room_number` Nullable(String),
    `status` Nullable(String),
    `source_code` Nullable(String),
    `market_code` Nullable(String),
    `company_name` Nullable(String),
    `travel_agent_name` Nullable(String),
    `itinerary_number` Nullable(String),
    `from_arrival_departure` Nullable(String),
    `to_arrival_departure` Nullable(String),
    `from_nights` Nullable(Int64),
    `to_nights` Nullable(Int64),
    `from_rate_plan_code` Nullable(String),
    `to_rate_plan_code` Nullable(String),
    `from_amount` Nullable(Float64),
    `to_amount` Nullable(Float64),
    `from_arrival_date` Nullable(String),
    `to_arrival_date` Nullable(String),
    `from_departure_date` Nullable(String),
    `to_departure_date` Nullable(String),
    `user` Nullable(String),
    `date` Date,
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            OrganizationId AS organization_id,
            ConfirmationNumber AS confirmation_number,
            AssignedRoomNumber AS assigned_room_number,
            SourceCode AS source_code,
            MarketCode AS market_code,
            PropertyId AS property_id,
            BlockBookingV2Code AS block_booking_v2_code,
            RatePlanId AS rate_plan_id,
            Total AS total,
            Status AS status
        FROM vp_prod_ops_front_office.Reservation
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_property.pro_hotel
        WHERE isDeleted = 0
    ),
    pmsprofile AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            ProfileType AS profile_type,
            ReferenceId AS reference_id,
            OrganizationId AS organization_id
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    profile AS
    (
        SELECT
            Id AS id,
            ProfileType AS profile_type,
            State AS state,
            AliasName AS alias_name,
            CompanyName AS company_name
        FROM vp_prod_ops_pms_profile.Profile
    ),
    prof AS
    (
        SELECT
            pmsprofile.reservation_id AS resv_id,
            multiIf(lower(pmsprofile.profile_type) = 'company', pmsprofile.id, NULL) AS company_id,
            multiIf(lower(pmsprofile.profile_type) = 'travelagent', pmsprofile.id, NULL) AS travel_agent_id,
            multiIf(lower(pmsprofile.profile_type) = 'company', coalesce(profile.alias_name, profile.company_name), NULL) AS company_name,
            multiIf(lower(pmsprofile.profile_type) = 'travelagent', coalesce(profile.alias_name, profile.company_name), NULL) AS travel_agent_name,
            pmsprofile.organization_id AS organization_id
        FROM pmsprofile
        LEFT JOIN profile ON pmsprofile.reference_id = profile.id
        WHERE (lower(profile.profile_type) IN ('travelagent', 'company')) AND (lower(profile.state) = 'active')
        LIMIT 1 BY
            resv_id,
            company_id,
            travel_agent_id
    ),
    resv AS
    (
        SELECT
            reservation.reservation_id AS reservation_id,
            reservation.organization_id AS organization_id,
            reservation.confirmation_number AS confirmation_number,
            reservation.assigned_room_number AS assigned_room_number,
            reservation.source_code AS source_code,
            reservation.market_code AS market_code,
            reservation.property_id AS property_id,
            pro_hotel.code AS resort,
            reservation.block_booking_v2_code AS block_code,
            reservation.rate_plan_id AS rate_plan_id,
            reservation.total AS resv_amount,
            reservation.status AS status
        FROM reservation
        LEFT JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
    ),
    log AS
    (
        SELECT
            id,
            reservation_id,
            confirmation_number,
            itinerary_number,
            from_arrival_date,
            from_departure_date,
            to_arrival_date,
            to_departure_date,
            from_rate,
            to_rate,
            from_amount,
            to_amount,
            user,
            created_at
        FROM datamart_v2.v_stg__activity_log_type12
    )
SELECT
    log.id AS id,
    resv.resort AS resort,
    log.reservation_id AS reservation_id,
    log.confirmation_number AS confirmation_number,
    resv.assigned_room_number AS room_number,
    resv.status AS status,
    resv.source_code AS source_code,
    resv.market_code AS market_code,
    prof.company_name AS company_name,
    prof.travel_agent_name AS travel_agent_name,
    log.itinerary_number AS itinerary_number,
    concat(log.from_arrival_date, ';', log.from_departure_date) AS from_arrival_departure,
    concat(log.to_arrival_date, ';', log.to_departure_date) AS to_arrival_departure,
    dateDiff('day', toDate(parseDateTimeBestEffortOrNull(log.from_arrival_date)), toDate(parseDateTimeBestEffortOrNull(log.from_departure_date))) AS from_nights,
    dateDiff('day', toDate(parseDateTimeBestEffortOrNull(log.to_arrival_date)), toDate(parseDateTimeBestEffortOrNull(log.to_departure_date))) AS to_nights,
    log.from_rate AS from_rate_plan_code,
    log.to_rate AS to_rate_plan_code,
    log.from_amount AS from_amount,
    log.to_amount AS to_amount,
    log.from_arrival_date AS from_arrival_date,
    log.to_arrival_date AS to_arrival_date,
    log.from_departure_date AS from_departure_date,
    log.to_departure_date AS to_departure_date,
    log.user AS user,
    toDate(log.created_at) AS date,
    binToString(resv.property_id) AS property_id,
    binToString(resv.organization_id) AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM log
LEFT JOIN resv ON log.reservation_id = binToString(resv.reservation_id)
LEFT JOIN prof ON log.reservation_id = binToString(prof.resv_id)
WHERE (length(log.from_rate) + length(log.to_rate)) > 0
LIMIT 1 BY
    log.id,
    prof.company_name,
    prof.travel_agent_name
```

## Metadata

- **Engine:** View
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:44
