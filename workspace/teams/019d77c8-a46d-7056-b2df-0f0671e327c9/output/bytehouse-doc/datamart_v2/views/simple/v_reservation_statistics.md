# View: v_reservation_statistics

## DDL

```sql
CREATE VIEW datamart_v2.v_reservation_statistics UUID '70d577af-7f4b-449d-bd5d-96d7ca515a58'
(
    `id` String,
    `organization_id` Nullable(String),
    `property_id` String,
    `code` Nullable(String),
    `staying_date` Nullable(Date32),
    `market_code` String,
    `total_rooms` Nullable(Int64),
    `stay_rooms` UInt64,
    `person` UInt64,
    `adults` UInt64,
    `children` UInt64,
    `infants` Int64,
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `adr` Float64,
    `stay_rooms_single` UInt64,
    `stay_rooms_multiple` UInt64,
    `occ` Nullable(Float64),
    `single_occ` Nullable(Float64),
    `multi_occ` Nullable(Float64),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    cirrus_reservation_stat AS
    (
        SELECT
            resv_name_id,
            property_id,
            business_date,
            market_code,
            sum(stay_rooms) AS stay_rooms,
            sum(stay_persons) AS stay_persons,
            sum(stay_adults) AS stay_adults,
            sum(stay_children) AS stay_children,
            sum(room_revenue) AS room_revenue,
            sum(food_revenue) AS food_revenue,
            sum(other_revenue) AS other_revenue,
            sum(single_occupancy) AS single_occupancy,
            sum(multi_occupancies) AS multi_occupancies
        FROM datamart.cirrus_reservation_stat
        GROUP BY
            resv_name_id,
            property_id,
            business_date,
            market_code
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    ),
    pro_room_type AS
    (
        SELECT
            propertyId AS property_id,
            numberOfRoom AS number_of_room
        FROM vp_prod_pms_room_management.pro_room_type
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            binToString(PropertyId) AS property_id,
            numberOfInfant AS number_of_infant
        FROM vp_prod_ops_front_office.Reservation
    ),
    hotel_room_type AS
    (
        SELECT
            pro_hotel.id AS id,
            pro_hotel.code AS code,
            pro_hotel.organization_id AS organization_id,
            sum(pro_room_type.number_of_room) AS total_rooms
        FROM pro_hotel
        INNER JOIN pro_room_type ON pro_room_type.property_id = pro_hotel.id
        GROUP BY
            1,
            2,
            3
    ),
    final AS
    (
        SELECT
            hotel_room_type.organization_id AS organization_id,
            reservation.property_id AS property_id,
            hotel_room_type.code AS code,
            cirrus_reservation_stat.business_date AS staying_date,
            coalesce(cirrus_reservation_stat.market_code, '') AS market_code,
            hotel_room_type.total_rooms AS total_rooms,
            sum(cirrus_reservation_stat.stay_rooms) AS stay_rooms,
            sum(cirrus_reservation_stat.stay_persons) AS person,
            sum(cirrus_reservation_stat.stay_adults) AS adults,
            sum(cirrus_reservation_stat.stay_children) AS children,
            sum(coalesce(reservation.number_of_infant, 0)) AS infants,
            sum(cirrus_reservation_stat.room_revenue) AS room_revenue,
            sum(cirrus_reservation_stat.food_revenue) AS food_revenue,
            sum(cirrus_reservation_stat.other_revenue) AS other_revenue,
            0. AS adr,
            sum(cirrus_reservation_stat.single_occupancy) AS stay_rooms_single,
            sum(cirrus_reservation_stat.multi_occupancies) AS stay_rooms_multiple
        FROM cirrus_reservation_stat
        INNER JOIN hotel_room_type ON hotel_room_type.id = cirrus_reservation_stat.property_id
        INNER JOIN reservation ON cirrus_reservation_stat.resv_name_id = reservation.confirmation_number
        GROUP BY
            1,
            2,
            3,
            4,
            5,
            6
    )
SELECT
    concat(coalesce(organization_id, ''), coalesce(property_id, ''), coalesce(code, ''), coalesce(toString(staying_date), '0001-01-01'), market_code, coalesce(total_rooms, 0)) AS id,
    organization_id AS organization_id,
    property_id AS property_id,
    code AS code,
    staying_date AS staying_date,
    market_code AS market_code,
    total_rooms AS total_rooms,
    stay_rooms AS stay_rooms,
    person AS person,
    adults AS adults,
    children AS children,
    infants AS infants,
    room_revenue AS room_revenue,
    food_revenue AS food_revenue,
    other_revenue AS other_revenue,
    adr AS adr,
    stay_rooms_single AS stay_rooms_single,
    stay_rooms_multiple AS stay_rooms_multiple,
    (stay_rooms * 100.) / total_rooms AS occ,
    (stay_rooms_single * 100.) / total_rooms AS single_occ,
    (stay_rooms_multiple * 100.) / total_rooms AS multi_occ,
    now('Asia/Bangkok') AS processing_time
FROM final
```

## Metadata

- **Engine:** View
- **Columns:** 22
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:45
