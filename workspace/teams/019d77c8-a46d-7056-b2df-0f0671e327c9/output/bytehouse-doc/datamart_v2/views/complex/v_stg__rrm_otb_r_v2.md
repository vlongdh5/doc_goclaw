# View: v_stg__rrm_otb_r_v2

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__rrm_otb_r_v2 UUID 'd5443596-0b63-480b-9690-4911a455f3ac'
(
    `created_at` Nullable(DateTime64(3)),
    `id` String,
    `business_date` Date,
    `type` String,
    `staying_date` Date,
    `reservation_id` String,
    `confirmation_number` String,
    `arrival_date` Date,
    `departure_date` Date,
    `rate_code` String,
    `rate_code_amount` Nullable(Decimal(19, 4)),
    `room_type_code` String,
    `number_of_room` UInt8,
    `number_of_adults` Int32,
    `number_of_children` Int32,
    `number_of_infants` Int32,
    `reservation_status` String,
    `pickup_room` UInt8,
    `remaining_room` UInt8,
    `allotment_id` Nullable(String),
    `allotment_code` Nullable(String),
    `source_code` Nullable(String),
    `market_code` Nullable(String),
    `property_id` String,
    `organization_id` Nullable(String),
    `guest_id` Nullable(String),
    `guest_full_name` Nullable(String),
    `nationality` Nullable(String),
    `agent_id` Nullable(String),
    `agent_name` Nullable(String),
    `company_id` Nullable(String),
    `company_name` Nullable(String),
    `day_use_room` UInt8,
    `day_use_person` Int64,
    `complimentary_room` UInt8,
    `complimentary_person` Int64,
    `house_use_room` UInt8,
    `house_use_person` Int64,
    `arrival_rooms` UInt8,
    `arrival_person` Int64,
    `departure_rooms` UInt8,
    `departure_person` Int64,
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2)
)
AS WITH
    res AS
    (
        SELECT
            ReservationId AS reservation_id,
            ConfirmationNumber AS confirmation_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            RoomTypeCode AS room_type_code,
            RoomTypeId AS room_type_id,
            Status AS status,
            MarketCode AS market_code,
            PropertyId AS property_id,
            OrganizationId AS organization_id,
            CompanyProfileId AS company_profile_id,
            TravelAgentProfileId AS travel_agent_profile_id,
            mainGuestProfileId AS main_guest_profile_id,
            IsDayUse AS is_day_use,
            CreatedAt AS created_at
        FROM vp_prod_ops_front_office.Reservation
        WHERE (Status IN ('Inhouse', 'Reserved', 'Precheckin')) AND (RoomTypeCode NOT IN ('PM', 'PF'))
    ),
    rt AS
    (
        SELECT
            id,
            isPseudo AS is_pseudo
        FROM vp_prod_pms_property.pro_room_type
        WHERE isPseudo = 0
    ),
    reservation AS
    (
        SELECT
            res.reservation_id AS reservation_id,
            res.confirmation_number AS confirmation_number,
            res.arrival_date AS arrival_date,
            res.departure_date AS departure_date,
            res.room_type_code AS room_type_code,
            res.room_type_id AS room_type_id,
            res.status AS status,
            res.market_code AS market_code,
            res.property_id AS property_id,
            res.organization_id AS organization_id,
            res.company_profile_id AS company_profile_id,
            res.travel_agent_profile_id AS travel_agent_profile_id,
            res.main_guest_profile_id AS main_guest_profile_id,
            res.is_day_use AS is_day_use,
            res.created_at AS created_at
        FROM res
        INNER JOIN rt ON binToString(res.room_type_id) = rt.id
    ),
    res_booking AS
    (
        SELECT
            ID AS id,
            SourceCode AS source_code
        FROM vp_prod_res_booking.Reservation
    ),
    res_booking_room_rate AS
    (
        SELECT
            ReservationID AS reservation_id,
            StayDate AS stay_date,
            AllotmentId AS allotment_id
        FROM vp_prod_res_booking.ReservationRoomRate
    ),
    allotment AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_rate.Allotment
    ),
    booking_info AS
    (
        SELECT
            res_booking.id AS id,
            res_booking.source_code AS source_code,
            toDateOrNull(res_booking_room_rate.stay_date) AS staying_date,
            res_booking_room_rate.allotment_id AS allotment_id,
            allotment.code AS allotment_code
        FROM res_booking
        LEFT JOIN res_booking_room_rate ON res_booking.id = res_booking_room_rate.reservation_id
        LEFT JOIN allotment ON res_booking_room_rate.allotment_id = binToString_1(allotment.id)
    ),
    reservation_room_rate AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            StayingDate AS staying_date,
            EffectiveRatePlanCode AS effective_rate_plan_code,
            EffectiveRateAmount AS effective_rate_amount,
            NumberOfAdult AS number_of_adult,
            NumberOfChild AS number_of_child,
            NumberOfInfant AS number_of_infant,
            IsDeleted AS is_deleted
        FROM vp_prod_ops_front_office.ReservationRoomRate
    ),
    profile AS
    (
        SELECT
            Id AS id,
            getFullName(LastName, FirstName) AS full_name,
            ProfileType AS profile_type,
            AliasName AS alias_name,
            NationalityCode AS nationality_code,
            CountryCode AS country_code
        FROM vp_prod_ops_pms_profile.Profile
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            ReferenceId AS reference_id,
            getFullName(LastName, FirstName) AS full_name,
            ProfileType AS profile_type,
            ReservationId AS reservation_id,
            Nationality AS nationality,
            CountryCode AS country_code
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    profile_final AS
    (
        SELECT
            pms_profile.id,
            profile.id AS profile_id,
            coalesce(profile.full_name, pms_profile.full_name) AS full_name,
            coalesce(profile.profile_type, pms_profile.profile_type) AS profile_type,
            multiIf(isNull(profile.id), 0, 1) AS is_verified,
            profile.alias_name,
            pms_profile.reservation_id,
            coalesce(profile.nationality_code, pms_profile.nationality) AS nationality,
            coalesce(profile.country_code, pms_profile.country_code) AS country
        FROM pms_profile
        LEFT JOIN profile ON pms_profile.reference_id = profile.id
    ),
    profile_ta AS
    (
        SELECT
            id,
            profile_id,
            full_name,
            profile_type,
            is_verified,
            alias_name,
            reservation_id,
            nationality,
            country
        FROM profile_final
        WHERE profile_type = 'TravelAgent'
    ),
    profile_com AS
    (
        SELECT
            id,
            profile_id,
            full_name,
            profile_type,
            is_verified,
            alias_name,
            reservation_id,
            nationality,
            country
        FROM profile_final
        WHERE profile_type = 'Company'
    ),
    profile_guest AS
    (
        SELECT
            id,
            profile_id,
            full_name,
            profile_type,
            is_verified,
            alias_name,
            reservation_id,
            nationality,
            country
        FROM profile_final
        WHERE profile_type NOT IN ('Company', 'TravelAgent', 'Booker')
    ),
    post_transaction_forecast AS
    (
        SELECT
            OriginalConfirmationNumber AS original_confirmation_number,
            BusinessDate AS business_date,
            CategoryCode AS category_code,
            TransactionType AS transaction_type,
            Amount AS amount,
            State AS state,
            IncludeExclude AS include_exclude
        FROM vp_prod_ops_transaction_account.PostTransactionForecast
        WHERE (State = 1) AND (bitAnd(IncludeExclude, 1) = 1) AND (BusinessDate >= today())
    ),
    revenue AS
    (
        SELECT
            original_confirmation_number,
            business_date,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type = 'LODGING'), coalesce(amount, 0), 0)) AS room_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type = 'FOOD_BEVERAGE'), coalesce(amount, 0), 0)) AS food_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type NOT IN ('LODGING', 'FOOD_BEVERAGE')), coalesce(amount, 0), 0)) AS other_revenue,
            sum(multiIf(category_code = 'REVENUE', coalesce(amount, 0), 0)) AS total_revenue
        FROM post_transaction_forecast
        GROUP BY
            original_confirmation_number,
            business_date
    )
SELECT DISTINCT
    reservation.created_at AS created_at,
    binToString(reservation_room_rate.id) AS id,
    today() AS business_date,
    'R' AS type,
    reservation_room_rate.staying_date AS staying_date,
    binToString(reservation.reservation_id) AS reservation_id,
    reservation.confirmation_number AS confirmation_number,
    reservation.arrival_date AS arrival_date,
    reservation.departure_date AS departure_date,
    reservation_room_rate.effective_rate_plan_code AS rate_code,
    reservation_room_rate.effective_rate_amount AS rate_code_amount,
    reservation.room_type_code AS room_type_code,
    1 AS number_of_room,
    reservation_room_rate.number_of_adult AS number_of_adults,
    reservation_room_rate.number_of_child AS number_of_children,
    reservation_room_rate.number_of_infant AS number_of_infants,
    reservation.status AS reservation_status,
    1 AS pickup_room,
    0 AS remaining_room,
    booking_info.allotment_id AS allotment_id,
    booking_info.allotment_code AS allotment_code,
    booking_info.source_code AS source_code,
    reservation.market_code AS market_code,
    binToString(reservation.property_id) AS property_id,
    binToString(reservation.organization_id) AS organization_id,
    profile_guest.profile_id AS guest_id,
    profile_guest.full_name AS guest_full_name,
    profile_guest.nationality AS nationality,
    profile_ta.profile_id AS agent_id,
    profile_ta.alias_name AS agent_name,
    profile_com.profile_id AS company_id,
    profile_com.alias_name AS company_name,
    multiIf(reservation.is_day_use != 0, 1, 0) AS day_use_room,
    multiIf(reservation.is_day_use != 0, coalesce(reservation_room_rate.number_of_adult, 0) + coalesce(reservation_room_rate.number_of_child, 0), 0) AS day_use_person,
    multiIf(match(reservation_room_rate.effective_rate_plan_code, '^(COM|ICOM|GCOM|CM|GCBB|GCBX)'), 1, 0) AS complimentary_room,
    multiIf(match(reservation_room_rate.effective_rate_plan_code, '^(COM|ICOM|GCOM|CM|GCBB|GCBX)'), coalesce(reservation_room_rate.number_of_adult, 0) + coalesce(reservation_room_rate.number_of_child, 0), 0) AS complimentary_person,
    multiIf(match(reservation_room_rate.effective_rate_plan_code, '^HUSE'), 1, 0) AS house_use_room,
    multiIf(match(reservation_room_rate.effective_rate_plan_code, '^HUSE'), coalesce(reservation_room_rate.number_of_adult, 0) + coalesce(reservation_room_rate.number_of_child, 0), 0) AS house_use_person,
    multiIf(reservation.arrival_date = today(), 1, 0) AS arrival_rooms,
    multiIf(reservation.arrival_date = today(), coalesce(reservation_room_rate.number_of_adult, 0) + coalesce(reservation_room_rate.number_of_child, 0), 0) AS arrival_person,
    multiIf(reservation.departure_date = (today() + 1), 1, 0) AS departure_rooms,
    multiIf(reservation.departure_date = (today() + 1), coalesce(reservation_room_rate.number_of_adult, 0) + coalesce(reservation_room_rate.number_of_child, 0), 0) AS departure_person,
    coalesce(revenue.room_revenue, 0) AS room_revenue,
    coalesce(revenue.food_revenue, 0) AS food_revenue,
    coalesce(revenue.other_revenue, 0) AS other_revenue,
    coalesce(revenue.total_revenue, 0) AS total_revenue
FROM reservation
INNER JOIN reservation_room_rate ON (reservation.reservation_id = reservation_room_rate.reservation_id) AND (reservation_room_rate.is_deleted = 0) AND (reservation_room_rate.staying_date >= today())
LEFT JOIN revenue ON (revenue.original_confirmation_number = reservation.confirmation_number) AND (revenue.business_date = reservation_room_rate.staying_date)
LEFT JOIN booking_info ON (binToString(reservation.reservation_id) = binToString_35(booking_info.id)) AND (reservation_room_rate.staying_date = booking_info.staying_date)
LEFT JOIN profile_com ON (reservation.company_profile_id = profile_com.id) AND (reservation.reservation_id = profile_com.reservation_id)
LEFT JOIN profile_ta ON (reservation.travel_agent_profile_id = profile_ta.id) AND (reservation.reservation_id = profile_ta.reservation_id)
LEFT JOIN profile_guest ON (reservation.main_guest_profile_id = profile_guest.id) AND (reservation.reservation_id = profile_guest.reservation_id)
```

## Metadata

- **Engine:** View
- **Columns:** 46
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:49
