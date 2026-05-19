# View: v_manager_flash_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_manager_flash_detail UUID '002e7479-2612-44bb-95ed-e0fc76af8632'
(
    `id` String,
    `company_name` Nullable(String),
    `company_alias_name` Nullable(String),
    `agent_name` Nullable(String),
    `agent_alias_name` Nullable(String),
    `complimentary` UInt8,
    `business_date` Nullable(Date32),
    `resort` Nullable(String),
    `stayed_id` Nullable(String),
    `rate_code` Nullable(String),
    `source_code` Nullable(String),
    `market_code` Nullable(String),
    `room_type` Nullable(String),
    `company_id` Nullable(String),
    `agent_id` Nullable(String),
    `group_id` Nullable(String),
    `source_prof_id` Nullable(String),
    `resv_name_id` Nullable(String),
    `booked_id` Nullable(String),
    `allotment_header_id` Nullable(String),
    `allotment_code` Nullable(String),
    `resv_status` Nullable(String),
    `room_resv_status` String,
    `trunc_begin_date` Nullable(Date),
    `trunc_end_date` Nullable(Date),
    `insert_date` Nullable(DateTime64(3)),
    `cancel_date` Nullable(DateTime64(3)),
    `orig_end_date` Nullable(Date),
    `reservation_date` Nullable(Date),
    `quantity` UInt8,
    `physical_quantity` UInt8,
    `reservation_nights` UInt8,
    `nights` UInt8,
    `reservation_arrivals` UInt8,
    `day_use_reservations` UInt8,
    `cancelled_reservations` UInt8,
    `no_show_reservations` UInt8,
    `adults` Int32,
    `children` Int32,
    `room_adults` Int32,
    `room_children` Int32,
    `room` String,
    `room_class` String,
    `room_category` String,
    `vip_status` String,
    `channel` String,
    `country` String,
    `nationality` String,
    `currency_code` Nullable(String),
    `membership_id` String,
    `booked_room_category` String,
    `psuedo_room_yn` String,
    `house_use_yn` String,
    `due_out_yn` String,
    `primary_yn` String,
    `walkin_yn` String,
    `rate_amount` Decimal(38, 4),
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `package_room_revenue` Decimal(38, 2),
    `package_food_revenue` Decimal(38, 2),
    `total_room_tax` Decimal(38, 2),
    `total_food_tax` Decimal(38, 2),
    `package_total_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `total_tax` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `package_other_revenue` Decimal(38, 2),
    `total_other_tax` Decimal(38, 2),
    `non_revenue` Decimal(38, 2),
    `package_non_revenue` Decimal(38, 2),
    `total_non_revenue_tax` Decimal(38, 2),
    `arr_rooms` UInt8,
    `arr_persons` UInt16,
    `dep_rooms` UInt8,
    `dep_persons` UInt16,
    `day_use_rooms` UInt8,
    `day_use_persons` Int64,
    `canceled_rooms` UInt8,
    `cancelled_persons` Int64,
    `no_show_rooms` UInt8,
    `no_show_persons` Int64,
    `single_occupancy` UInt8,
    `multi_occupancies` UInt8,
    `stay_rooms` UInt8,
    `stay_adults` UInt8,
    `stay_persons` UInt16,
    `stay_children` UInt8,
    `main_guest_profile_id` Nullable(String),
    `main_guest_profile_no` Nullable(Int64),
    `company_no` Nullable(Int64),
    `agent_no` Nullable(Int64),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `stay_rooms_converted` Int64,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    pms_profile AS
    (
        SELECT
            binToString(Id) AS id,
            ReferenceId AS reference_id,
            getFullName(LastName, FirstName) AS full_name_vn
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    profile AS
    (
        SELECT
            Id AS id,
            AliasName AS alias_name,
            State AS state,
            ProfileType AS profile_type
        FROM vp_prod_ops_pms_profile.Profile
    ),
    pro_hotel AS
    (
        SELECT
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    ),
    room_conversion AS
    (
        SELECT
            resort,
            room_type,
            room_class,
            conversion_rate
        FROM datamart_v2.room_conversion
    ),
    cirrus_reservation_stat AS
    (
        SELECT *
        FROM datamart.cirrus_reservation_stat
    ),
    r2 AS
    (
        SELECT
            resv_name_id,
            max(business_date) AS business_date
        FROM cirrus_reservation_stat
        GROUP BY resv_name_id
    ),
    s AS
    (
        SELECT
            cirrus_reservation_stat.resv_name_id AS resv_name_id,
            cirrus_reservation_stat.company_id AS company_id,
            cirrus_reservation_stat.agent_id AS agent_id,
            cirrus_reservation_stat.company_id AS company_id_1,
            cirrus_reservation_stat.agent_id AS agent_id_1
        FROM cirrus_reservation_stat
        LEFT JOIN r2 ON cirrus_reservation_stat.resv_name_id = r2.resv_name_id
        WHERE cirrus_reservation_stat.business_date = r2.business_date
        GROUP BY
            1,
            2,
            3,
            4,
            5
    )
SELECT DISTINCT
    lower(hex(MD5(concat(coalesce(toString(cirrus_reservation_stat.business_date), ''), '-', coalesce(toString(cirrus_reservation_stat.stayed_id), ''), '-', coalesce(toString(cirrus_reservation_stat.room), ''), '-', coalesce(toString(cirrus_reservation_stat.cancel_date), ''))))) AS id,
    e.full_name_vn AS company_name,
    p2.alias_name AS company_alias_name,
    d.full_name_vn AS agent_name,
    p1.alias_name AS agent_alias_name,
    multiIf(cirrus_reservation_stat.complimentary_yn = 'Y', 1, 0) AS complimentary,
    cirrus_reservation_stat.business_date AS business_date,
    cirrus_reservation_stat.resort AS resort,
    cirrus_reservation_stat.stayed_id AS stayed_id,
    cirrus_reservation_stat.rate_code AS rate_code,
    cirrus_reservation_stat.source_code AS source_code,
    cirrus_reservation_stat.market_code AS market_code,
    cirrus_reservation_stat.room_type AS room_type,
    cirrus_reservation_stat.company_id AS company_id,
    cirrus_reservation_stat.agent_id AS agent_id,
    cirrus_reservation_stat.group_id AS group_id,
    cirrus_reservation_stat.source_prof_id AS source_prof_id,
    cirrus_reservation_stat.resv_name_id AS resv_name_id,
    cirrus_reservation_stat.booked_id AS booked_id,
    cirrus_reservation_stat.allotment_header_id AS allotment_header_id,
    cirrus_reservation_stat.allotment_code AS allotment_code,
    cirrus_reservation_stat.resv_status AS resv_status,
    cirrus_reservation_stat.room_resv_status AS room_resv_status,
    cirrus_reservation_stat.trunc_begin_date AS trunc_begin_date,
    cirrus_reservation_stat.trunc_end_date AS trunc_end_date,
    cirrus_reservation_stat.insert_date AS insert_date,
    cirrus_reservation_stat.cancel_date AS cancel_date,
    cirrus_reservation_stat.orig_end_date AS orig_end_date,
    cirrus_reservation_stat.reservation_date AS reservation_date,
    cirrus_reservation_stat.quantity AS quantity,
    cirrus_reservation_stat.physical_quantity AS physical_quantity,
    cirrus_reservation_stat.reservation_nights AS reservation_nights,
    cirrus_reservation_stat.nights AS nights,
    cirrus_reservation_stat.reservation_arrivals AS reservation_arrivals,
    cirrus_reservation_stat.day_use_reservations AS day_use_reservations,
    cirrus_reservation_stat.cancelled_reservations AS cancelled_reservations,
    cirrus_reservation_stat.no_show_reservations AS no_show_reservations,
    cirrus_reservation_stat.adults AS adults,
    cirrus_reservation_stat.children AS children,
    cirrus_reservation_stat.room_adults AS room_adults,
    cirrus_reservation_stat.room_children AS room_children,
    cirrus_reservation_stat.room AS room,
    cirrus_reservation_stat.room_class AS room_class,
    cirrus_reservation_stat.room_category AS room_category,
    cirrus_reservation_stat.vip_status AS vip_status,
    cirrus_reservation_stat.channel AS channel,
    cirrus_reservation_stat.country AS country,
    cirrus_reservation_stat.nationality AS nationality,
    cirrus_reservation_stat.currency_code AS currency_code,
    cirrus_reservation_stat.membership_id AS membership_id,
    cirrus_reservation_stat.booked_room_category AS booked_room_category,
    cirrus_reservation_stat.psuedo_room_yn AS psuedo_room_yn,
    cirrus_reservation_stat.house_use_yn AS house_use_yn,
    cirrus_reservation_stat.due_out_yn AS due_out_yn,
    cirrus_reservation_stat.primary_yn AS primary_yn,
    cirrus_reservation_stat.walkin_yn AS walkin_yn,
    cirrus_reservation_stat.rate_amount AS rate_amount,
    cirrus_reservation_stat.room_revenue AS room_revenue,
    cirrus_reservation_stat.food_revenue AS food_revenue,
    cirrus_reservation_stat.package_room_revenue AS package_room_revenue,
    cirrus_reservation_stat.package_food_revenue AS package_food_revenue,
    cirrus_reservation_stat.total_room_tax AS total_room_tax,
    cirrus_reservation_stat.total_food_tax AS total_food_tax,
    cirrus_reservation_stat.package_total_revenue AS package_total_revenue,
    cirrus_reservation_stat.total_revenue AS total_revenue,
    cirrus_reservation_stat.total_tax AS total_tax,
    cirrus_reservation_stat.other_revenue AS other_revenue,
    cirrus_reservation_stat.package_other_revenue AS package_other_revenue,
    cirrus_reservation_stat.total_other_tax AS total_other_tax,
    cirrus_reservation_stat.non_revenue AS non_revenue,
    cirrus_reservation_stat.package_non_revenue AS package_non_revenue,
    cirrus_reservation_stat.total_non_revenue_tax AS total_non_revenue_tax,
    cirrus_reservation_stat.arr_rooms AS arr_rooms,
    cirrus_reservation_stat.arr_persons AS arr_persons,
    cirrus_reservation_stat.dep_rooms AS dep_rooms,
    cirrus_reservation_stat.dep_persons AS dep_persons,
    cirrus_reservation_stat.day_use_rooms AS day_use_rooms,
    cirrus_reservation_stat.day_use_persons AS day_use_persons,
    cirrus_reservation_stat.canceled_rooms AS canceled_rooms,
    cirrus_reservation_stat.cancelled_persons AS cancelled_persons,
    cirrus_reservation_stat.no_show_rooms AS no_show_rooms,
    cirrus_reservation_stat.no_show_persons AS no_show_persons,
    cirrus_reservation_stat.single_occupancy AS single_occupancy,
    cirrus_reservation_stat.multi_occupancies AS multi_occupancies,
    cirrus_reservation_stat.stay_rooms AS stay_rooms,
    cirrus_reservation_stat.stay_adults AS stay_adults,
    cirrus_reservation_stat.stay_persons AS stay_persons,
    cirrus_reservation_stat.stay_children AS stay_children,
    cirrus_reservation_stat.main_guest_profile_id AS main_guest_profile_id,
    cirrus_reservation_stat.main_guest_profile_no AS main_guest_profile_no,
    cirrus_reservation_stat.company_no AS company_no,
    cirrus_reservation_stat.agent_no AS agent_no,
    cirrus_reservation_stat.property_id AS property_id,
    cirrus_reservation_stat.organization_id AS organization_id,
    cirrus_reservation_stat.stay_rooms * coalesce(room_conversion.conversion_rate, 0) AS stay_rooms_converted,
    now('Asia/Bangkok') AS processing_time
FROM cirrus_reservation_stat
LEFT JOIN s ON cirrus_reservation_stat.resv_name_id = s.resv_name_id
LEFT JOIN pms_profile AS e ON s.company_id_1 = e.id
LEFT JOIN profile AS p2 ON (e.reference_id = p2.id) AND (p2.state = 'ACTIVE') AND (p2.profile_type = 'Company')
LEFT JOIN pms_profile AS d ON s.agent_id_1 = d.id
LEFT JOIN profile AS p1 ON (d.reference_id = p1.id) AND (p1.state = 'ACTIVE') AND (p1.profile_type = 'TravelAgent')
LEFT JOIN pro_hotel ON (cirrus_reservation_stat.resort = pro_hotel.code) AND (pro_hotel.organization_id = '00000001-0000-0000-0000-000000000000')
LEFT JOIN room_conversion ON (cirrus_reservation_stat.resort = room_conversion.resort) AND (cirrus_reservation_stat.room_type = room_conversion.room_type) AND (cirrus_reservation_stat.room_class = room_conversion.room_class)
```

## Metadata

- **Engine:** View
- **Columns:** 96
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:35
