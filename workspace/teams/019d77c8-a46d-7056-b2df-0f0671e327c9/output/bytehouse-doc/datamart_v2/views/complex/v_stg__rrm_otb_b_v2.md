# View: v_stg__rrm_otb_b_v2

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__rrm_otb_b_v2 UUID 'c2b5aeb8-c3fb-4f24-a3c7-b4903ff712ae'
(
    `created_at` DateTime64(3),
    `property_code` Nullable(String),
    `allotment_id` String,
    `allotment_code` Nullable(String),
    `agent_code` Nullable(String),
    `company_code` String,
    `rate_code_primary` Nullable(String),
    `begin_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `market_code` String,
    `source_code` String,
    `allotment_date` Date,
    `week_day` String,
    `zone` String,
    `room_type_code` Nullable(String),
    `booking_status` Nullable(String),
    `number_of_children` UInt8,
    `total_rev` Nullable(Float64),
    `room_rev` Nullable(Float64),
    `fb_rev` Nullable(Float64),
    `property_id` String,
    `organization_id` Nullable(String),
    `remaining` Int64,
    `allotted` Nullable(Int64),
    `pickup` Int64,
    `number_of_adults` Nullable(Int32)
)
AS WITH
    hotel AS
    (
        SELECT
            property_id,
            organization_id,
            property_code,
            allotment_id,
            allotment_code,
            agent_code,
            company_code,
            begin_date,
            end_date,
            market_code,
            source_code,
            allotment_date,
            week_day,
            zone,
            room_type_code,
            booking_status,
            allotted,
            pickup,
            created_at
        FROM datamart_v2.v_group_v3
        WHERE (allotment_date >= today()) AND (booking_status IN ('HARDBLOCK', 'TENTATIVE', 'DEFINITE', 'ACTUAL'))
    ),
    villa AS
    (
        SELECT
            property_id,
            organization_id,
            property_code,
            allotment_id,
            allotment_code,
            agent_code,
            company_code,
            begin_date,
            end_date,
            market_code,
            source_code,
            allotment_date,
            week_day,
            zone,
            room_type_code,
            booking_status,
            allotted,
            pickup,
            created_at
        FROM datamart_v2.v_group_v3_villa
        WHERE (allotment_date >= today()) AND (booking_status IN ('HARDBLOCK', 'TENTATIVE', 'DEFINITE', 'ACTUAL'))
    ),
    unioned AS
    (
        SELECT *
        FROM hotel
        UNION ALL
        SELECT *
        FROM villa
    ),
    allotment_rate_plan AS
    (
        SELECT
            binToString_1(allotmentId) AS allotment_id,
            binToString_1(ratePlanId) AS rate_plan_id,
            isPrimaryRate AS is_primary_rate
        FROM vp_prod_pms_rate.AllotmentRatePlan
    ),
    rate_plan AS
    (
        SELECT
            binToString_1(ratePlanId) AS rate_plan_id,
            rateCode AS rate_code
        FROM vp_prod_pms_rate.RatePlan
    ),
    room_type AS
    (
        SELECT
            hotelId AS hotel_id,
            code,
            defaultOccupancy AS default_occupancy
        FROM vp_prod_pms_property.pro_room_type
        WHERE (isDeleted = 0) AND (isPseudo = 0)
    ),
    ar AS
    (
        SELECT
            allotment_rate_plan.allotment_id,
            rate_plan.rate_code AS rate_code
        FROM allotment_rate_plan
        INNER JOIN rate_plan ON rate_plan.rate_plan_id = allotment_rate_plan.rate_plan_id
        WHERE allotment_rate_plan.is_primary_rate = 1
    ),
    rate_detail AS
    (
        SELECT
            property_id,
            rate_code,
            zone,
            allotment_id,
            date,
            room_type_code,
            total_rev,
            room_rev,
            fb_rev
        FROM datamart_v2.v_stg__rrm_otb_rate_amount
    )
SELECT
    unioned.created_at AS created_at,
    unioned.property_code AS property_code,
    unioned.allotment_id AS allotment_id,
    unioned.allotment_code AS allotment_code,
    unioned.agent_code AS agent_code,
    unioned.company_code AS company_code,
    ar.rate_code AS rate_code_primary,
    unioned.begin_date AS begin_date,
    unioned.end_date AS end_date,
    unioned.market_code AS market_code,
    unioned.source_code AS source_code,
    unioned.allotment_date AS allotment_date,
    unioned.week_day AS week_day,
    unioned.zone AS zone,
    unioned.room_type_code AS room_type_code,
    unioned.booking_status AS booking_status,
    0 AS number_of_children,
    rate_detail.total_rev AS total_rev,
    rate_detail.room_rev AS room_rev,
    rate_detail.fb_rev AS fb_rev,
    unioned.property_id AS property_id,
    unioned.organization_id AS organization_id,
    coalesce(unioned.allotted, 0) - coalesce(unioned.pickup, 0) AS remaining,
    unioned.allotted AS allotted,
    unioned.pickup AS pickup,
    room_type.default_occupancy AS number_of_adults
FROM unioned
LEFT JOIN ar ON unioned.allotment_id = ar.allotment_id
LEFT JOIN rate_detail ON (unioned.property_id = rate_detail.property_id) AND (ar.rate_code = rate_detail.rate_code) AND (unioned.zone = rate_detail.zone) AND (rate_detail.allotment_id = unioned.allotment_id) AND (rate_detail.date = unioned.allotment_date) AND (rate_detail.room_type_code = unioned.room_type_code)
LEFT JOIN room_type ON (unioned.property_id = room_type.hotel_id) AND (unioned.room_type_code = room_type.code)
WHERE (coalesce(unioned.allotted, 0) - coalesce(unioned.pickup, 0)) > 0
```

## Metadata

- **Engine:** View
- **Columns:** 26
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:49
