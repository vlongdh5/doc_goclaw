# View: v_profile_production_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_profile_production_forecast UUID '9ad7c932-5cc7-414a-9523-e00f4d2c2a62'
(
    `resort` Nullable(String),
    `event_type` String,
    `event_id` String,
    `considered_date` Nullable(Date),
    `allotment_header_id` Nullable(String),
    `market_code` Nullable(String),
    `source_code` Nullable(String),
    `rate_code` Nullable(String),
    `arr_rooms` UInt8,
    `adults` Nullable(Int64),
    `children` Int32,
    `dep_rooms` UInt8,
    `no_rooms` Nullable(Int32),
    `gross_rate` Nullable(Decimal(19, 4)),
    `arr_persons` Int64,
    `dep_persons` Int64,
    `resv_status` Nullable(String),
    `net_room_revenue` Decimal(38, 2),
    `extra_revenue` Decimal(38, 2),
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `quantity` UInt8,
    `trunc_begin_date` Nullable(Date32),
    `trunc_end_date` Nullable(Date32),
    `room_type` Nullable(String),
    `rm_type_charge` Nullable(String),
    `room_class` Nullable(String),
    `agent_alias_name` Nullable(String),
    `company_alias_name` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    cirrus_otb AS
    (
        SELECT
            resort,
            resv_inv_type,
            business_date,
            event_type,
            event_id,
            considered_date,
            allotment_header_id,
            market_code,
            source_code,
            rate_code,
            arr_rooms,
            adults,
            children,
            dep_rooms,
            no_rooms,
            gross_rate,
            arr_persons,
            dep_persons,
            resv_status,
            net_room_revenue,
            extra_revenue,
            room_revenue,
            food_revenue,
            other_revenue,
            total_revenue,
            quantity,
            trunc_begin_date,
            trunc_end_date,
            room_type,
            rm_type_charge,
            room_class,
            agent_id,
            company_id
        FROM datamart_v2.cirrus_otb_today
        WHERE (resv_inv_type = 'D') AND (business_date = today())
    ),
    profile AS
    (
        SELECT
            Id AS id,
            State AS state,
            ProfileType AS profile_type,
            AliasName AS alias_name
        FROM vp_prod_ops_pms_profile.Profile
    ),
    profile1 AS
    (
        SELECT
            id,
            alias_name
        FROM profile
        WHERE (state = 'ACTIVE') AND (profile_type = 'TravelAgent')
    ),
    profile2 AS
    (
        SELECT
            id,
            alias_name
        FROM profile
        WHERE (state = 'ACTIVE') AND (profile_type = 'Company')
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
    cirrus_otb.resort AS resort,
    cirrus_otb.event_type AS event_type,
    cirrus_otb.event_id AS event_id,
    toDate(cirrus_otb.considered_date) AS considered_date,
    cirrus_otb.allotment_header_id AS allotment_header_id,
    cirrus_otb.market_code AS market_code,
    cirrus_otb.source_code AS source_code,
    cirrus_otb.rate_code AS rate_code,
    cirrus_otb.arr_rooms AS arr_rooms,
    cirrus_otb.adults AS adults,
    cirrus_otb.children AS children,
    cirrus_otb.dep_rooms AS dep_rooms,
    cirrus_otb.no_rooms AS no_rooms,
    cirrus_otb.gross_rate AS gross_rate,
    cirrus_otb.arr_persons AS arr_persons,
    cirrus_otb.dep_persons AS dep_persons,
    cirrus_otb.resv_status AS resv_status,
    cirrus_otb.net_room_revenue AS net_room_revenue,
    cirrus_otb.extra_revenue AS extra_revenue,
    cirrus_otb.room_revenue AS room_revenue,
    cirrus_otb.food_revenue AS food_revenue,
    cirrus_otb.other_revenue AS other_revenue,
    cirrus_otb.total_revenue AS total_revenue,
    cirrus_otb.quantity AS quantity,
    cirrus_otb.trunc_begin_date AS trunc_begin_date,
    cirrus_otb.trunc_end_date AS trunc_end_date,
    cirrus_otb.room_type AS room_type,
    cirrus_otb.rm_type_charge AS rm_type_charge,
    cirrus_otb.room_class AS room_class,
    profile1.alias_name AS agent_alias_name,
    profile2.alias_name AS company_alias_name,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM cirrus_otb
LEFT JOIN profile1 ON cirrus_otb.agent_id = profile1.id
LEFT JOIN profile2 ON cirrus_otb.company_id = profile2.id
LEFT JOIN pro_hotel ON pro_hotel.code = cirrus_otb.resort
```

## Metadata

- **Engine:** View
- **Columns:** 34
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:44
