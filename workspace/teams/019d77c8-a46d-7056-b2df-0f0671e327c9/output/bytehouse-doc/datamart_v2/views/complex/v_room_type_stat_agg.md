# View: v_room_type_stat_agg

## DDL

```sql
CREATE VIEW datamart_v2.v_room_type_stat_agg UUID 'de941edb-0fb5-402d-92f5-21d25aa6c129'
(
    `business_date` Nullable(Date),
    `room_type` Nullable(String),
    `room_type_desc` Nullable(String),
    `number_of_room` Nullable(Int32),
    `property_id` String,
    `organization_id` Nullable(String),
    `resort` Nullable(String),
    `room_revenue` Decimal(38, 2),
    `stay_rooms` UInt64,
    `stay_persons` UInt64,
    `stay_adults` UInt64,
    `stay_children` UInt64,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    cirrus_reservation_stat AS
    (
        SELECT
            business_date,
            resort,
            room_type,
            sum(room_revenue) AS room_revenue,
            sum(multiIf(room_type IN ('PM', 'PF'), 0, stay_rooms)) AS stay_rooms,
            sum(multiIf(room_type IN ('PM', 'PF'), 0, stay_persons)) AS stay_persons,
            sum(multiIf(room_type IN ('PM', 'PF'), 0, stay_adults)) AS stay_adults,
            sum(multiIf(room_type IN ('PM', 'PF'), 0, stay_children)) AS stay_children
        FROM datamart.cirrus_reservation_stat
        GROUP BY
            business_date,
            resort,
            room_type
    ),
    pro_room_type AS
    (
        SELECT
            hotelId AS hotel_id,
            code,
            name,
            numberOfRoom AS number_of_room,
            status,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_room_type
        WHERE (status = 1) AND (is_deleted = 0)
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    ),
    room_type_stat AS
    (
        SELECT
            toDate(cirrus_reservation_stat.business_date) AS business_date,
            cirrus_reservation_stat.resort AS resort,
            cirrus_reservation_stat.room_type AS room_type,
            pro_room_type.name AS room_type_desc,
            cirrus_reservation_stat.room_revenue AS room_revenue,
            pro_room_type.number_of_room AS number_of_room,
            cirrus_reservation_stat.stay_rooms AS stay_rooms,
            cirrus_reservation_stat.stay_persons AS stay_persons,
            cirrus_reservation_stat.stay_adults AS stay_adults,
            cirrus_reservation_stat.stay_children AS stay_children,
            pro_hotel.id AS property_id,
            pro_hotel.organization_id AS organization_id
        FROM cirrus_reservation_stat
        INNER JOIN pro_hotel ON cirrus_reservation_stat.resort = pro_hotel.code
        LEFT JOIN pro_room_type ON (pro_room_type.hotel_id = pro_hotel.id) AND (cirrus_reservation_stat.room_type = pro_room_type.code)
    )
SELECT
    business_date,
    room_type,
    room_type_desc,
    number_of_room,
    property_id,
    organization_id,
    resort,
    sum(room_revenue) AS room_revenue,
    sum(stay_rooms) AS stay_rooms,
    sum(stay_persons) AS stay_persons,
    sum(stay_adults) AS stay_adults,
    sum(stay_children) AS stay_children,
    now('Asia/Bangkok') AS processing_time
FROM room_type_stat
GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7
```

## Metadata

- **Engine:** View
- **Columns:** 13
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:47
