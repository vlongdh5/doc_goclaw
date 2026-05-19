# View: v_profile_production_statistic

## DDL

```sql
CREATE VIEW datamart_v2.v_profile_production_statistic UUID '245f45a4-30b9-415e-8378-2a8249d6962c'
(
    `id` String,
    `business_date` Nullable(Date32),
    `resort` Nullable(String),
    `confirmation_number` Nullable(String),
    `ref_number` Nullable(String),
    `rate_code` Nullable(String),
    `source_code` Nullable(String),
    `market_code` Nullable(String),
    `room_type_code` Nullable(String),
    `resv_status` Nullable(String),
    `arrival_date` Nullable(Date),
    `departure_date` Nullable(Date),
    `quantity` UInt64,
    `room_no` String,
    `room_class` String,
    `room_revenue_net` Decimal(38, 2),
    `food_revenue_net` Decimal(38, 2),
    `other_revenue_net` Decimal(38, 2),
    `total_revenue_net` Decimal(38, 2),
    `non_revenue_net` Decimal(38, 2),
    `arr_person` UInt64,
    `arr_room` UInt64,
    `day_use_room` UInt64,
    `canceled_room` UInt64,
    `no_show_room` UInt64,
    `stayed_room` UInt64,
    `stay_person` UInt64,
    `stay_adult` UInt64,
    `stay_child` UInt64,
    `guest_id` Nullable(String),
    `guest_name` Nullable(String),
    `company_id` Nullable(String),
    `company_name` Nullable(String),
    `ta_id` Nullable(String),
    `travel_agent_name` Nullable(String),
    `profile_type` String,
    `property_id` String,
    `organization_id` Nullable(String),
    `profile_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    cirrus_reservation_stat AS
    (
        SELECT
            business_date,
            resort,
            resv_name_id,
            stayed_id,
            rate_code,
            source_code,
            market_code,
            room_type,
            resv_status,
            trunc_begin_date,
            trunc_end_date,
            sum(quantity) AS quantity,
            room,
            room_class,
            sum(room_revenue) AS room_revenue,
            sum(food_revenue) AS food_revenue,
            sum(other_revenue) AS other_revenue,
            sum(total_revenue) AS total_revenue,
            sum(non_revenue) AS non_revenue,
            sum(arr_persons) AS arr_persons,
            sum(arr_rooms) AS arr_rooms,
            sum(day_use_rooms) AS day_use_rooms,
            sum(canceled_rooms) AS canceled_rooms,
            sum(no_show_rooms) AS no_show_rooms,
            sum(stay_rooms) AS stay_rooms,
            sum(stay_persons) AS stay_persons,
            sum(stay_adults) AS stay_adults,
            sum(stay_children) AS stay_children
        FROM datamart.cirrus_reservation_stat
        GROUP BY
            business_date,
            resort,
            resv_name_id,
            stayed_id,
            rate_code,
            source_code,
            market_code,
            room_type,
            resv_status,
            trunc_begin_date,
            trunc_end_date,
            room,
            room_class
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            RefNumber AS ref_number,
            mainGuestProfileId AS main_guest_profile_id,
            CompanyProfileId AS company_profile_id,
            TravelAgentProfileId AS travel_agent_profile_id,
            PropertyId AS property_id,
            ReservationId AS reservation_id
        FROM vp_prod_ops_front_office.Reservation
        WHERE isNotNull(ConfirmationNumber) AND (ConfirmationNumber != '') AND (ReservationId != '7ef2072a-2acc-4eed-8aad-429cbd3e2c81')
    ),
    pmsprofile AS
    (
        SELECT
            Id AS id,
            ProfileType AS profile_type,
            getFullName(LastName, FirstName) AS full_name,
            OrganizationId AS organization_id,
            ReservationId AS reservation_id
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    mg_pmsprofile AS
    (
        SELECT
            id,
            full_name,
            organization_id
        FROM pmsprofile
        WHERE profile_type = 'MainGuest'
    ),
    company_pmsprofile AS
    (
        SELECT
            id,
            profile_type,
            full_name,
            reservation_id
        FROM pmsprofile
        WHERE profile_type = 'Company'
    ),
    ta_pmsprofile AS
    (
        SELECT
            id,
            profile_type,
            full_name,
            reservation_id
        FROM pmsprofile
        WHERE profile_type = 'TravelAgent'
    )
SELECT
    lower(hex(MD5(concat(coalesce(toString(cirrus_reservation_stat.business_date), ''), '-', coalesce(toString(cirrus_reservation_stat.resv_name_id), ''), '-', coalesce(toString(cirrus_reservation_stat.stayed_id), ''))))) AS id,
    cirrus_reservation_stat.business_date AS business_date,
    cirrus_reservation_stat.resort AS resort,
    cirrus_reservation_stat.resv_name_id AS confirmation_number,
    reservation.ref_number AS ref_number,
    cirrus_reservation_stat.rate_code AS rate_code,
    cirrus_reservation_stat.source_code AS source_code,
    cirrus_reservation_stat.market_code AS market_code,
    cirrus_reservation_stat.room_type AS room_type_code,
    cirrus_reservation_stat.resv_status AS resv_status,
    cirrus_reservation_stat.trunc_begin_date AS arrival_date,
    cirrus_reservation_stat.trunc_end_date AS departure_date,
    cirrus_reservation_stat.quantity AS quantity,
    cirrus_reservation_stat.room AS room_no,
    cirrus_reservation_stat.room_class AS room_class,
    cirrus_reservation_stat.room_revenue AS room_revenue_net,
    cirrus_reservation_stat.food_revenue AS food_revenue_net,
    cirrus_reservation_stat.other_revenue AS other_revenue_net,
    cirrus_reservation_stat.total_revenue AS total_revenue_net,
    cirrus_reservation_stat.non_revenue AS non_revenue_net,
    cirrus_reservation_stat.arr_persons AS arr_person,
    cirrus_reservation_stat.arr_rooms AS arr_room,
    cirrus_reservation_stat.day_use_rooms AS day_use_room,
    cirrus_reservation_stat.canceled_rooms AS canceled_room,
    cirrus_reservation_stat.no_show_rooms AS no_show_room,
    cirrus_reservation_stat.stay_rooms AS stayed_room,
    cirrus_reservation_stat.stay_persons AS stay_person,
    cirrus_reservation_stat.stay_adults AS stay_adult,
    cirrus_reservation_stat.stay_children AS stay_child,
    binToString(reservation.main_guest_profile_id) AS guest_id,
    mg_pmsprofile.full_name AS guest_name,
    binToString(reservation.company_profile_id) AS company_id,
    company_pmsprofile.full_name AS company_name,
    binToString(reservation.travel_agent_profile_id) AS ta_id,
    ta_pmsprofile.full_name AS travel_agent_name,
    multiIf((company_pmsprofile.profile_type = 'Company') AND (ta_pmsprofile.profile_type = 'TravelAgent'), 'TACOM', company_pmsprofile.profile_type = 'Company', 'COM', ta_pmsprofile.profile_type = 'TravelAgent', 'TA', 'NONE') AS profile_type,
    binToString(reservation.property_id) AS property_id,
    mg_pmsprofile.organization_id AS organization_id,
    binToString(multiIf(reservation.company_profile_id != '', reservation.company_profile_id, (reservation.company_profile_id = '') AND (reservation.travel_agent_profile_id != ''), reservation.travel_agent_profile_id, reservation.main_guest_profile_id)) AS profile_id,
    now('Asia/Bangkok') AS processing_time
FROM cirrus_reservation_stat
INNER JOIN reservation ON cirrus_reservation_stat.resv_name_id = reservation.confirmation_number
LEFT JOIN mg_pmsprofile ON mg_pmsprofile.id = reservation.main_guest_profile_id
LEFT JOIN company_pmsprofile ON (company_pmsprofile.id = reservation.company_profile_id) AND (reservation.reservation_id = company_pmsprofile.reservation_id)
LEFT JOIN ta_pmsprofile ON (ta_pmsprofile.id = reservation.travel_agent_profile_id) AND (reservation.reservation_id = ta_pmsprofile.reservation_id)
```

## Metadata

- **Engine:** View
- **Columns:** 40
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:44
