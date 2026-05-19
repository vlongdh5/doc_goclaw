# View: v_room_type_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_room_type_forecast UUID 'bedfa49c-6075-4b61-8dc6-61ad845d5916'
(
    `property_code` Nullable(String),
    `staying_date` Date,
    `code` Nullable(String),
    `name` Nullable(String),
    `number_of_room` Nullable(Int32),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `no_rooms` Int64,
    `ooo` UInt64,
    `oos` UInt64,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    ),
    dim_date AS
    (
        SELECT date_series AS business_date
        FROM
        (
            SELECT arrayJoin(arrayMap(x -> (today() + x), range(toUInt64((today() + 186) - today())))) AS date_series
        )
    ),
    t1 AS
    (
        SELECT
            pro_hotel.code AS property_code,
            dim_date.business_date AS staying_date,
            pro_hotel.id AS id
        FROM dim_date, pro_hotel
    ),
    pro_room_type AS
    (
        SELECT
            id,
            code,
            name,
            numberOfRoom AS number_of_room,
            hotelId AS hotel_id,
            organizationId AS organization_id,
            status,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_room_type
    ),
    cirrus_otb AS
    (
        SELECT
            resort,
            considered_date,
            room_type,
            resv_inv_type,
            business_date,
            resv_status,
            no_rooms
        FROM datamart_v2.cirrus_otb_today
        WHERE (resv_inv_type = 'D') AND (business_date = today())
    ),
    base AS
    (
        SELECT
            t1.property_code AS property_code,
            t1.staying_date AS staying_date,
            pro_room_type.code AS code,
            pro_room_type.name AS name,
            pro_room_type.number_of_room AS number_of_room,
            pro_room_type.hotel_id AS property_id,
            pro_room_type.organization_id AS organization_id
        FROM t1
        LEFT JOIN pro_room_type ON (t1.id = pro_room_type.hotel_id) AND (pro_room_type.status = 1) AND (pro_room_type.is_deleted = 0)
    ),
    pro_room_blocking_history AS
    (
        SELECT
            id,
            roomId AS room_id,
            reason,
            description,
            currentStatus AS current_status,
            returnRoomStatus AS return_room_status,
            blockBeginAt AS block_begin_at,
            blockEndAt AS block_end_at,
            isDeleted AS is_deleted,
            isResolved AS is_resolved,
            isApplied AS is_applied
        FROM vp_prod_pms_room_management.pro_room_blocking_history
        WHERE (isDeleted = 0) AND (isResolved = 0) AND (isApplied = 1)
    ),
    pro_room AS
    (
        SELECT
            id,
            roomNumber AS room_number,
            roomTypeId AS room_type_id,
            hotelId AS hotel_id
        FROM vp_prod_pms_property.pro_room
    ),
    ooo AS
    (
        SELECT
            pro_room_blocking_history.reason AS reason,
            pro_room_blocking_history.description AS description,
            pro_room.room_number AS room_number,
            pro_room_type.code AS room_type,
            pro_room_blocking_history.current_status AS current_status,
            pro_room_blocking_history.return_room_status AS return_status,
            pro_room_blocking_history.block_begin_at AS block_begin_date,
            pro_room_blocking_history.block_end_at AS block_end_date,
            pro_hotel.code AS property_id
        FROM pro_room_blocking_history
        INNER JOIN pro_room ON pro_room_blocking_history.room_id = pro_room.id
        LEFT JOIN pro_room_type ON pro_room.room_type_id = pro_room_type.id
        LEFT JOIN pro_hotel ON pro_room.hotel_id = pro_hotel.id
    ),
    a AS
    (
        SELECT
            base.property_code AS property_code,
            base.staying_date AS staying_date,
            base.code AS code,
            multiIf((base.staying_date >= CAST(ooo.block_begin_date, 'Nullable(date)')) AND (base.staying_date < CAST(ooo.block_end_date, 'Nullable(date)')) AND (lower(ooo.current_status) = 'out_of_order'), 1, 0) AS ooo,
            multiIf((base.staying_date >= CAST(ooo.block_begin_date, 'Nullable(date)')) AND (base.staying_date < CAST(ooo.block_end_date, 'Nullable(date)')) AND (lower(ooo.current_status) = 'out_of_service'), 1, 0) AS oos
        FROM base
        LEFT JOIN ooo ON (base.property_code = ooo.property_id) AND (base.code = ooo.room_type)
    ),
    t2 AS
    (
        SELECT
            *,
            sum_ooo AS ooo,
            sum_oos AS oos
        FROM
        (
            SELECT
                property_code,
                staying_date,
                code AS code,
                sum(ooo) AS sum_ooo,
                sum(oos) AS sum_oos
            FROM a
            WHERE (code NOT IN ('PM', 'PF')) AND ((ooo != 0) OR (oos != 0))
            GROUP BY
                1,
                2,
                3
        )
    ),
    t3 AS
    (
        SELECT
            resort,
            considered_date,
            room_type,
            sum(no_rooms) AS no_rooms
        FROM cirrus_otb
        WHERE lower(resv_status) NOT IN ('canceled', 'inquiry', 'refused', 'waitlist', 'cancelled')
        GROUP BY
            1,
            2,
            3
    )
SELECT
    base.property_code AS property_code,
    base.staying_date AS staying_date,
    base.code AS code,
    base.name AS name,
    base.number_of_room AS number_of_room,
    base.property_id AS property_id,
    base.organization_id AS organization_id,
    coalesce(t3.no_rooms, 0) AS no_rooms,
    coalesce(t2.ooo, 0) AS ooo,
    coalesce(t2.oos, 0) AS oos,
    now('Asia/Bangkok') AS processing_time
FROM base
LEFT JOIN t2 ON (base.property_code = t2.property_code) AND (base.staying_date = t2.staying_date) AND (base.code = t2.code)
LEFT JOIN t3 ON (base.property_code = t3.resort) AND (base.staying_date = t3.considered_date) AND (base.code = t3.room_type)
WHERE lower(base.code) NOT IN ('pm', 'pf')
```

## Metadata

- **Engine:** View
- **Columns:** 11
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:47
