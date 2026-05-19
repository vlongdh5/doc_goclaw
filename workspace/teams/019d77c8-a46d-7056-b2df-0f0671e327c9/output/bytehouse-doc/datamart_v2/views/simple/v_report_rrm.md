# View: v_report_rrm

## DDL

```sql
CREATE VIEW datamart_v2.v_report_rrm UUID 'b112cb05-92ed-401f-a8ca-19d45c818e29'
(
    `type` String,
    `property_id` Nullable(String),
    `property_code` Nullable(String),
    `room_class` Nullable(String),
    `room_type_code` Nullable(String),
    `staying_date` Nullable(Date),
    `booking` Nullable(String),
    `booking_status` Nullable(String),
    `adults` Int64,
    `children` Int64,
    `allotment_code` Nullable(String),
    `market_code` Nullable(String),
    `market_segment` Nullable(String),
    `nationality` Nullable(String),
    `geo_nationality` Nullable(String),
    `rate_code` Nullable(String),
    `agent_name` Nullable(String),
    `company_name` Nullable(String),
    `room_night` Int64,
    `room_revenue` Decimal(38, 2),
    `fb_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `promotion_code` Nullable(String),
    `sub_promotion_code` Nullable(String),
    `created_at` Nullable(DateTime64(3)),
    `room_number` String,
    `itinerary_number` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    market_segment AS
    (
        SELECT
            market_code,
            market_group
        FROM datamart_v2.market_segment
    ),
    nationality AS
    (
        SELECT
            nation_code,
            nation_group,
            org_id
        FROM datamart_v2.nationality_mapping
    ),
    pro_room_class AS
    (
        SELECT
            id,
            code,
            status,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_room_class
        WHERE 1 AND (isDeleted = 0) AND (status = 1)
    ),
    room_type AS
    (
        SELECT
            id,
            code,
            hotelId AS hotel_id,
            roomClassId AS room_class_id,
            status,
            isDeleted AS is_deleted,
            typeOfRoom AS type_of_room
        FROM vp_prod_pms_property.pro_room_type
        WHERE isDeleted = 0
    ),
    pro_room_type AS
    (
        SELECT
            id,
            code,
            hotel_id,
            room_class_id,
            status,
            is_deleted,
            type_of_room
        FROM room_type
        WHERE 1 AND (is_deleted = 0) AND (status = 1)
    ),
    room_class AS
    (
        SELECT
            pro_room_type.code AS room_type_code,
            pro_room_type.hotel_id AS property_id,
            pro_room_class.code AS room_class_code
        FROM pro_room_type
        LEFT JOIN pro_room_class ON pro_room_type.room_class_id = pro_room_class.id
    ),
    reservation_stat AS
    (
        SELECT
            insert_date,
            resort,
            multiIf(booked_room_category IN ('hotel_room', ''), 'Hotel', 'Villa') AS class,
            business_date AS staying_date,
            resv_name_id AS booking,
            resv_status AS booking_status,
            sum(stay_adults) AS adults,
            sum(stay_children) AS children,
            room_type AS room_type,
            market_code AS market_code,
            any(if(primary_yn = 'Y', nationality, NULL)) AS nationality,
            any(if(primary_yn = 'Y', country, NULL)) AS country,
            rate_code AS rate_code,
            agent_id AS agent_id,
            company_id AS company_id,
            sum(stay_rooms) AS quantity,
            sum(room_revenue) AS room_revenue,
            sum(food_revenue) AS fb_revenue,
            sum(total_revenue) AS total_revenue,
            property_id AS property_id,
            room AS room_number,
            organization_id AS organization_id
        FROM datamart.cirrus_reservation_stat
        WHERE (business_date >= '2022-01-01') AND (isNotNull(resv_name_id) AND (trimBoth(resv_name_id) != ''))
        GROUP BY
            insert_date,
            resort,
            booked_room_category,
            business_date,
            resv_name_id,
            resv_status,
            room_type,
            market_code,
            rate_code,
            agent_id,
            company_id,
            property_id,
            room,
            organization_id
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            binToString(ReservationId) AS reservation_id,
            ItineraryNumber AS itinerary_number
        FROM vp_prod_ops_front_office.Reservation
        WHERE isNotNull(ConfirmationNumber) AND (ConfirmationNumber != '') AND (binToString(ReservationId) != '7ef2072a-2acc-4eed-8aad-429cbd3e2c81')
    ),
    res_booking AS
    (
        SELECT
            binToString_35(ID) AS id,
            RoomConfirmationNumber AS room_confirmation_number,
            binToString_35(OrganizationId) AS organization_id
        FROM vp_prod_res_booking.Reservation
        WHERE isNotNull(room_confirmation_number) AND (room_confirmation_number != '') AND (id != '7ef2072a-2acc-4eed-8aad-429cbd3e2c81')
    ),
    res_booking_room_rate AS
    (
        SELECT
            binToString_35(ReservationID) AS reservation_id,
            StayDate AS stay_date,
            RatePlanCode AS rate_plan_code,
            AllotmentId AS allotment_id
        FROM vp_prod_res_booking.ReservationRoomRate
    ),
    allotment AS
    (
        SELECT
            binToString_1(id) AS id,
            code
        FROM vp_prod_pms_rate.Allotment
    ),
    booking_info AS
    (
        SELECT
            res_booking.room_confirmation_number AS confirmation_number,
            CAST(res_booking_room_rate.stay_date, 'Nullable(date)') AS staying_date,
            res_booking_room_rate.rate_plan_code AS rate_code,
            res_booking_room_rate.allotment_id AS allotment_id,
            allotment.code AS allotment_code
        FROM res_booking
        LEFT JOIN res_booking_room_rate ON res_booking.id = res_booking_room_rate.reservation_id
        LEFT JOIN allotment ON res_booking_room_rate.allotment_id = allotment.id
    ),
    booking_info_2 AS
    (
        SELECT DISTINCT
            confirmation_number,
            allotment_id,
            allotment_code
        FROM
        (
            SELECT
                booking_info.confirmation_number AS confirmation_number,
                booking_info.allotment_id AS allotment_id,
                booking_info.allotment_code AS allotment_code,
                row_number() OVER (PARTITION BY booking_info.confirmation_number ORDER BY booking_info.staying_date DESC) AS _row_num
            FROM booking_info
        )
        WHERE _row_num = 1
    ),
    property AS
    (
        SELECT
            id,
            code,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_hotel
        WHERE isDeleted = 0
    ),
    profile_pms AS
    (
        SELECT
            Id AS id,
            AliasName AS alias_name,
            ProfileType AS profile_type
        FROM vp_prod_ops_pms_profile.Profile
    ),
    profile_ta AS
    (
        SELECT
            id,
            alias_name,
            profile_type
        FROM profile_pms
        WHERE profile_type = 'TravelAgent'
    ),
    profile_com AS
    (
        SELECT
            id,
            alias_name,
            profile_type
        FROM profile_pms
        WHERE profile_type = 'Company'
    ),
    actual AS
    (
        SELECT DISTINCT
            reservation_stat.insert_date AS created_at,
            reservation_stat.property_id AS property_id,
            reservation_stat.resort AS property_code,
            reservation_stat.class AS class,
            reservation_stat.room_type AS room_type_code,
            reservation_stat.staying_date AS staying_date,
            reservation_stat.booking AS booking,
            reservation_stat.booking_status AS booking_status,
            CAST(coalesce(reservation_stat.adults, 0), 'Int64') AS adults,
            CAST(coalesce(reservation_stat.children, 0), 'Int64') AS children,
            coalesce(booking_info.allotment_code, booking_info_2.allotment_code) AS allotment_code,
            reservation_stat.market_code AS market_code,
            multiIf(length(reservation_stat.nationality) > 2, reservation_stat.country, reservation_stat.nationality) AS nationality,
            multiIf(isNull(reservation_stat.rate_code) OR (reservation_stat.rate_code = ''), booking_info.rate_code, reservation_stat.rate_code) AS rate_code,
            profile_ta.alias_name AS agent_name,
            profile_com.alias_name AS company_name,
            CAST(coalesce(reservation_stat.quantity, 0), 'Int64') AS quantity,
            CAST(coalesce(reservation_stat.room_revenue, 0), 'Decimal(38, 2)') AS room_revenue,
            CAST(coalesce(reservation_stat.fb_revenue, 0), 'Decimal(38, 2)') AS fb_revenue,
            CAST(coalesce(reservation_stat.total_revenue, 0), 'Decimal(38, 2)') AS total_revenue,
            reservation_stat.room_number AS room_number,
            reservation_stat.organization_id AS organization_id
        FROM reservation_stat
        LEFT JOIN profile_ta ON reservation_stat.agent_id = profile_ta.id
        LEFT JOIN profile_com ON reservation_stat.company_id = profile_com.id
        LEFT JOIN booking_info ON (booking_info.confirmation_number = reservation_stat.booking) AND (booking_info.staying_date = reservation_stat.staying_date)
        LEFT JOIN booking_info_2 ON booking_info_2.confirmation_number = reservation_stat.booking
    ),
    otb_r AS
    (
        SELECT
            created_at,
            property_id,
            room_type_code,
            staying_date,
            confirmation_number,
            reservation_status,
            number_of_adults,
            number_of_children,
            allotment_code,
            market_code,
            nationality,
            rate_code,
            agent_name,
            company_name,
            number_of_room,
            room_revenue,
            food_revenue,
            total_revenue,
            organization_id
        FROM datamart_v2.v_stg__rrm_otb_r_v2
    ),
    otb_b AS
    (
        SELECT
            created_at,
            property_id,
            property_code,
            zone,
            room_type_code,
            allotment_date,
            allotment_code,
            booking_status,
            number_of_adults,
            number_of_children,
            market_code,
            rate_code_primary,
            agent_code,
            company_code,
            remaining,
            room_rev,
            fb_rev,
            total_rev,
            organization_id
        FROM datamart_v2.v_stg__rrm_otb_b_v2
    ),
    otb AS
    (
        SELECT
            otb_r.created_at AS created_at,
            otb_r.property_id AS property_id,
            property.code AS property_code,
            multiIf((room_type.type_of_room = 'hotel_room') OR isNull(room_type.type_of_room) OR (trimBoth(room_type.type_of_room) = ''), 'Hotel', 'Villa') AS class,
            otb_r.room_type_code AS room_type_code,
            otb_r.staying_date AS staying_date,
            otb_r.confirmation_number AS booking,
            otb_r.reservation_status AS booking_status,
            CAST(coalesce(otb_r.number_of_adults, 0), 'Int64') AS adults,
            CAST(coalesce(otb_r.number_of_children, 0), 'Int64') AS children,
            otb_r.allotment_code AS allotment_code,
            otb_r.market_code AS market_code,
            otb_r.nationality AS nationality,
            otb_r.rate_code AS rate_code,
            otb_r.agent_name AS agent_name,
            otb_r.company_name AS company_name,
            CAST(coalesce(otb_r.number_of_room, 0), 'Int64') AS quantity,
            CAST(coalesce(otb_r.room_revenue, 0), 'Decimal(38, 2)') AS room_revenue,
            CAST(coalesce(otb_r.food_revenue, 0), 'Decimal(38, 2)') AS fb_revenue,
            CAST(coalesce(otb_r.total_revenue, 0), 'Decimal(38, 2)') AS total_revenue,
            '' AS room_number,
            otb_r.organization_id AS organization_id
        FROM otb_r
        LEFT JOIN room_type ON (otb_r.property_id = room_type.hotel_id) AND (otb_r.room_type_code = room_type.code)
        INNER JOIN property ON otb_r.property_id = property.id
        UNION ALL
        SELECT
            otb_b.created_at AS created_at,
            otb_b.property_id AS property_id,
            otb_b.property_code AS property_code,
            otb_b.zone AS class,
            otb_b.room_type_code AS room_type_code,
            otb_b.allotment_date AS staying_date,
            otb_b.allotment_code AS booking,
            otb_b.booking_status AS booking_status,
            CAST(coalesce(otb_b.number_of_adults, 0), 'Int64') AS adults,
            CAST(coalesce(otb_b.number_of_children, 0), 'Int64') AS children,
            otb_b.allotment_code AS allotment_code,
            otb_b.market_code AS market_code,
            '' AS nationality,
            otb_b.rate_code_primary AS rate_code,
            otb_b.agent_code AS agent_name,
            otb_b.company_code AS company_name,
            CAST(coalesce(otb_b.remaining, 0), 'Int64') AS quantity,
            CAST(coalesce(otb_b.remaining * otb_b.room_rev, 0), 'Decimal(38, 2)') AS room_revenue,
            CAST(coalesce(otb_b.remaining * otb_b.fb_rev, 0), 'Decimal(38, 2)') AS fb_revenue,
            CAST(coalesce(otb_b.remaining * otb_b.total_rev, 0), 'Decimal(38, 2)') AS total_revenue,
            '' AS room_number,
            otb_b.organization_id AS organization_id
        FROM otb_b
    ),
    unioned AS
    (
        SELECT
            *,
            'OTB' AS type
        FROM otb
        UNION ALL
        SELECT
            *,
            'Actual' AS type
        FROM actual
    ),
    rate_plan AS
    (
        SELECT
            rateCode AS rate_code,
            binToString_1(propertyId) AS property_id,
            binToString_1(promotionId) AS promotion_id,
            binToString_1(subPromotionId) AS sub_promotion_id
        FROM vp_prod_pms_rate.RatePlan
    ),
    promotion AS
    (
        SELECT
            binToString_1(id) AS id,
            code
        FROM vp_prod_pms_rate.Promotion
    ),
    sub_promotion AS
    (
        SELECT
            id,
            code
        FROM promotion
    ),
    rate_promo AS
    (
        SELECT
            rate_plan.rate_code AS rate_code,
            rate_plan.property_id AS property_id,
            promotion.code AS promotion_code,
            sub_promotion.code AS sub_promotion_code
        FROM rate_plan
        LEFT JOIN promotion ON rate_plan.promotion_id = promotion.id
        LEFT JOIN sub_promotion ON rate_plan.sub_promotion_id = sub_promotion.id
    )
SELECT DISTINCT
    unioned.type AS type,
    unioned.property_id AS property_id,
    unioned.property_code AS property_code,
    room_class.room_class_code AS room_class,
    unioned.room_type_code AS room_type_code,
    toDate(unioned.staying_date) AS staying_date,
    unioned.booking AS booking,
    unioned.booking_status AS booking_status,
    unioned.adults AS adults,
    unioned.children AS children,
    unioned.allotment_code AS allotment_code,
    unioned.market_code AS market_code,
    market_segment.market_group AS market_segment,
    unioned.nationality AS nationality,
    nationality.nation_group AS geo_nationality,
    unioned.rate_code AS rate_code,
    unioned.agent_name AS agent_name,
    unioned.company_name AS company_name,
    coalesce(unioned.quantity, CAST(0, 'Int64')) AS room_night,
    coalesce(unioned.room_revenue, CAST(0, 'Decimal(38, 2)')) AS room_revenue,
    coalesce(unioned.fb_revenue, CAST(0, 'Decimal(38, 2)')) AS fb_revenue,
    coalesce(unioned.total_revenue, CAST(0, 'Decimal(38, 2)')) AS total_revenue,
    rate_promo.promotion_code AS promotion_code,
    rate_promo.sub_promotion_code AS sub_promotion_code,
    unioned.created_at AS created_at,
    unioned.room_number AS room_number,
    reservation.itinerary_number AS itinerary_number,
    now('Asia/Bangkok') AS processing_time
FROM unioned
LEFT JOIN market_segment ON unioned.market_code = market_segment.market_code
LEFT JOIN nationality ON (unioned.nationality = nationality.nation_code) AND (unioned.organization_id = nationality.org_id)
LEFT JOIN rate_promo ON (unioned.rate_code = rate_promo.rate_code) AND (unioned.property_id = rate_promo.property_id)
LEFT JOIN reservation ON unioned.booking = reservation.confirmation_number
LEFT JOIN room_class ON (unioned.room_type_code = room_class.room_type_code) AND (unioned.property_id = room_class.property_id)
```

## Metadata

- **Engine:** View
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:44
