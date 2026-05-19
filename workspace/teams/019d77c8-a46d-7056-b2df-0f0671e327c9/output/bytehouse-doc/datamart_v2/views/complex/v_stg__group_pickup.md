# View: v_stg__group_pickup

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__group_pickup UUID 'cd481824-33db-4b53-a19d-0cea7ff4d2f2'
(
    `id` String,
    `allotment_id` FixedString(16),
    `property_code` Nullable(String),
    `allotment_code` Nullable(String),
    `allotment_name` Nullable(String),
    `agent_code` Nullable(String),
    `agent_id` Nullable(String),
    `company_code` String,
    `company_id` String,
    `rate_code` Nullable(String),
    `guarantee_code` String,
    `description` Nullable(String),
    `booking_status` Nullable(String),
    `begin_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `market_code` String,
    `channel` String,
    `source_code` String,
    `owner` String,
    `cutoff_days` Nullable(Int16),
    `cutoff_date` Nullable(Date32),
    `allotment_date` Date,
    `week_day` String,
    `zone` Nullable(String),
    `allotted` Nullable(Float64),
    `property_id` String,
    `organization_id` Nullable(String),
    `pickup` Int64
)
AS WITH
    calendar AS
    (
        SELECT arrayJoin(arrayMap(x -> (toDate('2024-01-01') + toIntervalDay(x)), range(0, dateDiff('day', toDate('2024-01-01'), today() + toIntervalDay(366)) + 1))) AS a_date
    ),
    allotment AS
    (
        SELECT
            id,
            uuid_id AS uuid_id,
            code,
            name,
            allotmentType AS allotment_type,
            status,
            fromDate AS from_date,
            toDate AS to_date,
            cutOffDay AS cut_off_day,
            cutOffDate AS cut_off_date,
            limitHotelRoomPerDay AS limit_hotel_room_per_day,
            limitVillaPerDay AS limit_villa_per_day,
            uuid_propertyId AS uuid_property_id,
            uuid_dcId AS uuid_dc_id,
            uuid_groupId AS uuid_group_id,
            groupId AS group_id,
            market,
            source
        FROM vp_prod_pms_rate.Allotment
        INNER JOIN calendar ON (calendar.a_date >= fromDate) AND (calendar.a_date <= toDate)
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            numberOfRooms AS number_of_rooms,
            organizationId AS organization_id,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_hotel
    ),
    pro_room_type AS
    (
        SELECT
            id,
            hotelId AS hotel_id,
            typeOfRoom AS type_of_room
        FROM vp_prod_pms_property.pro_room_type
    ),
    distribution_channel AS
    (
        SELECT
            uuid_id AS uuid_id,
            code
        FROM vp_prod_pms_rate.DistributionChannel
    ),
    allotment_date_limit AS
    (
        SELECT
            allotmentId AS allotment_id,
            date,
            maxHotelNumber AS max_hotel_number,
            maxVillaNumber AS max_villa_number
        FROM vp_prod_pms_rate.AllotmentDateLimit
    ),
    allotment_group AS
    (
        SELECT
            id,
            uuid_id AS uuid_id,
            code,
            name,
            fromDate AS from_date,
            toDate AS to_date,
            propertyId AS property_id,
            limitHotelRoomPerDay AS limit_hotel_room_per_day
        FROM vp_prod_pms_rate.AllotmentGroup
    ),
    allotment_group_date_limit AS
    (
        SELECT
            allotmentGroupId AS allotment_group_id,
            date,
            maxHotelNumber AS max_hotel_number
        FROM vp_prod_pms_rate.AllotmentGroupDateLimit
    ),
    market AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_rate.Market
    ),
    source AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_rate.Source
    ),
    allotment_rate_plan AS
    (
        SELECT
            allotmentId AS allotment_id,
            ratePlanId AS rate_plan_id
        FROM vp_prod_pms_rate.AllotmentRatePlan
    ),
    rate_plan AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            rateCode AS rate_code
        FROM vp_prod_pms_rate.RatePlan
    ),
    allotment_detail AS
    (
        SELECT
            allotmentId AS allotment_id,
            date,
            cutOffDate AS cut_off_date,
            maxNumOfRoom AS max_num_of_room,
            roomTypeId AS room_type_id
        FROM vp_prod_pms_rate.AllotmentDetail
    ),
    room_type AS
    (
        SELECT
            id,
            uuid_id AS uuid_id,
            propertyId AS property_id,
            uuid_propertyId AS uuid_property_id,
            quantity,
            isPseudo AS is_pseudo,
            isVilla AS is_villa
        FROM vp_prod_pms_rate.RoomType
        WHERE isPseudo = 0
    ),
    allotment_group_detail AS
    (
        SELECT
            allotmentGroupId AS allotment_group_id,
            roomTypeId AS room_type_id,
            date,
            maxNumOfRoom AS max_num_of_room
        FROM vp_prod_pms_rate.AllotmentGroupDetail
    ),
    property_capacity_detail AS
    (
        SELECT
            propertyId AS property_id,
            date,
            capacityHotel AS capacity_hotel
        FROM vp_prod_pms_rate.PropertyCapacityDetail
    ),
    allotment_inventory_record AS
    (
        SELECT
            allotmentId AS allotment_id,
            date,
            quantity,
            roomTypeId AS room_type_id,
            isVilla AS is_villa
        FROM vp_prod_pms_rate.AllotmentInventoryRecord
    ),
    profile AS
    (
        SELECT
            Id AS id,
            AliasName AS alias_name,
            ProfileType AS profile_type
        FROM vp_prod_ops_pms_profile.Profile
    ),
    block_booking_v2 AS
    (
        SELECT
            Id AS id,
            TravelAgentId AS travel_agent_id,
            CompanyId AS company_id
        FROM vp_prod_ops_front_office.BlockBookingV2
    ),
    zone_filter AS
    (
        SELECT DISTINCT
            pro_hotel.code AS code,
            pro_room_type.type_of_room AS zone
        FROM pro_hotel
        INNER JOIN pro_room_type ON pro_hotel.id = pro_room_type.hotel_id
        WHERE 1
    ),
    ar AS
    (
        SELECT
            allotment_rate_plan.allotment_id,
            groupConcat(rate_plan.rate_code, ',') AS rate_code
        FROM allotment_rate_plan
        INNER JOIN rate_plan ON rate_plan.rate_plan_id = allotment_rate_plan.rate_plan_id
        GROUP BY 1
    ),
    adt AS
    (
        SELECT
            allotment_detail.allotment_id AS id,
            allotment_detail.date AS a_date,
            room_type.is_villa AS is_villa,
            min(coalesce(allotment_detail.cut_off_date, allotment.cut_off_day)) AS cutoff_days,
            min(allotment.cut_off_date) AS cutoff_dates,
            sum(multiIf(allotment.allotment_type = 0, coalesce(room_type.quantity, 0) - coalesce(allotment_detail.max_num_of_room, 0), coalesce(allotment_detail.max_num_of_room, 0))) AS room_limit
        FROM allotment_detail
        INNER JOIN room_type ON room_type.id = allotment_detail.room_type_id
        INNER JOIN allotment ON allotment.id = allotment_detail.allotment_id
        WHERE (allotment_detail.date <= (toDate(now('Asia/Bangkok')) + 366)) AND (room_type.is_pseudo = 0)
        GROUP BY
            1,
            2,
            3
    ),
    rtlm AS
    (
        SELECT
            calendar.a_date AS a_date,
            room_type.uuid_property_id AS uuid_property_id,
            room_type.is_villa AS is_villa,
            coalesce(sum(room_type.quantity), 0) AS total_room
        FROM room_type
        INNER JOIN calendar ON calendar.a_date <= (toDate(now('Asia/Bangkok')) + toIntervalDay(366))
        WHERE room_type.is_pseudo = 0
        GROUP BY
            1,
            2,
            3
    ),
    agdt AS
    (
        SELECT
            room_type.uuid_property_id AS uuid_property_id,
            allotment_group.id AS id,
            calendar.a_date AS a_date,
            room_type.is_villa AS is_villa,
            coalesce(sum(coalesce(allotment_group_detail.max_num_of_room, room_type.quantity)), 0) AS room_limit
        FROM allotment_group
        INNER JOIN calendar ON (calendar.a_date >= allotment_group.from_date) AND (calendar.a_date <= allotment_group.to_date)
        INNER JOIN room_type ON room_type.property_id = allotment_group.property_id
        LEFT JOIN allotment_group_detail ON (allotment_group_detail.allotment_group_id = allotment_group.id) AND (allotment_group_detail.room_type_id = room_type.id) AND (allotment_group_detail.date = calendar.a_date)
        WHERE (1 = 1) AND (room_type.is_pseudo = 0) AND (calendar.a_date <= (toDate(now('Asia/Bangkok')) + toIntervalDay(366)))
        GROUP BY
            1,
            2,
            3,
            4
    ),
    capa AS
    (
        SELECT
            room_type.uuid_property_id AS uuid_property_id,
            CAST(property_capacity_detail.date, 'date') AS date,
            coalesce(property_capacity_detail.capacity_hotel, 100) AS capacity,
            room_type.is_villa AS is_villa,
            coalesce(sum(room_type.quantity), 0) AS sum_qty
        FROM room_type
        LEFT JOIN property_capacity_detail ON property_capacity_detail.property_id = room_type.property_id
        WHERE (room_type.is_pseudo = 0) AND isNotNull(property_capacity_detail.date) AND (CAST(property_capacity_detail.date, 'date') <= (toDate(now('Asia/Bangkok')) + toIntervalDay(366)))
        GROUP BY
            1,
            2,
            3,
            4
    ),
    zc AS
    (
        SELECT DISTINCT
            uuid_property_id,
            date,
            floor((sum_qty * capacity) / 100) AS zone_cap,
            is_villa
        FROM capa
    ),
    air AS
    (
        SELECT
            allotment_inventory_record.allotment_id AS allotment_id,
            allotment_inventory_record.date AS date,
            allotment_inventory_record.is_villa AS is_villa,
            coalesce(sum(allotment_inventory_record.quantity), 0) AS quantity
        FROM allotment_inventory_record
        INNER JOIN room_type ON allotment_inventory_record.room_type_id = room_type.uuid_id
        WHERE (room_type.is_pseudo = 0) AND (allotment_inventory_record.date <= (toDate(now('Asia/Bangkok')) + toIntervalDay(366)))
        GROUP BY
            1,
            2,
            3
        HAVING coalesce(sum(allotment_inventory_record.quantity), 0) > 0
    ),
    bb AS
    (
        SELECT
            id,
            travel_agent_id,
            company_id,
            travel_agent_id AS bin_travel_agent,
            company_id AS bin_company
        FROM block_booking_v2
    ),
    pms AS
    (
        SELECT
            bb.id AS bb_id,
            coalesce(ta.alias_name, '') AS agent_code,
            coalesce(co.alias_name, '') AS company_code,
            coalesce(ta.id, '') AS agent_id,
            coalesce(co.id, '') AS company_id
        FROM bb
        LEFT JOIN profile AS ta ON (bb.bin_travel_agent = ta.id) AND (ta.profile_type = 'TravelAgent')
        LEFT JOIN profile AS co ON (bb.bin_company = co.id) AND (co.profile_type = 'Company')
    )
SELECT
    lower(hex(MD5(toString(concat(coalesce(toString(pro_hotel.id), ''), '-', coalesce(toString(coalesce(allotment_group.code, allotment.code)), ''), '-', coalesce(toString(calendar.a_date), '')))))) AS id,
    allotment.id AS allotment_id,
    pro_hotel.code AS property_code,
    coalesce(allotment_group.code, allotment.code) AS allotment_code,
    coalesce(allotment_group.name, allotment.name) AS allotment_name,
    multiIf(allotment.allotment_type IN (0, 1), distribution_channel.code, coalesce(pms.agent_code, '')) AS agent_code,
    multiIf(allotment.allotment_type IN (0, 1), distribution_channel.uuid_id, coalesce(pms.agent_id, '')) AS agent_id,
    coalesce(pms.company_code, '') AS company_code,
    coalesce(pms.company_id, '') AS company_id,
    ar.rate_code AS rate_code,
    'ALL' AS guarantee_code,
    allotment.name AS description,
    multiIf(allotment.allotment_type = 0, 'ALLOTMENT', allotment.allotment_type = 1, 'HARDBLOCK', allotment.status = 0, 'WAITLIST', allotment.status = 1, 'INQUIRY', allotment.status = 2, 'TENTATIVE', allotment.status = 3, 'DEFINITE', allotment.status = 4, 'REFUSED', allotment.status = 5, 'CANCELLED', allotment.status = 6, 'ACTUAL', NULL) AS booking_status,
    allotment.from_date AS begin_date,
    allotment.to_date AS end_date,
    coalesce(market.code, '') AS market_code,
    '' AS channel,
    coalesce(source.code, '') AS source_code,
    'ALL' AS owner,
    coalesce(adt.cutoff_days, allotment.cut_off_day) AS cutoff_days,
    coalesce(adt.cutoff_dates, allotment.cut_off_date) AS cutoff_date,
    calendar.a_date AS allotment_date,
    formatDateTime(calendar.a_date, '%a') AS week_day,
    multiIf(air.is_villa = 0, 'Hotel', air.is_villa = 1, 'Villa', NULL) AS zone,
    multiIf(air.is_villa = 0, least(toFloat64(coalesce(allotment_date_limit.max_hotel_number, allotment.limit_hotel_room_per_day, 9999999)), toFloat64(multiIf(allotment.allotment_type = 0, rtlm.total_room - coalesce(adt.room_limit, 0), coalesce(adt.room_limit, 0))), toFloat64(coalesce(zc.zone_cap, 9999999)), toFloat64(coalesce(allotment_group_date_limit.max_hotel_number, allotment_group.limit_hotel_room_per_day, 9999999)), toFloat64(coalesce(agdt.room_limit, 9999999)), toFloat64(pro_hotel.number_of_rooms)), air.is_villa = 1, least(toFloat64(coalesce(allotment_date_limit.max_villa_number, allotment.limit_villa_per_day, 9999999)), toFloat64(multiIf(allotment.allotment_type = 0, rtlm.total_room - coalesce(adt.room_limit, 0), coalesce(adt.room_limit, 0))), toFloat64(coalesce(zc.zone_cap, 9999999)), toFloat64(coalesce(allotment_group_date_limit.max_villa_number, allotment_group.limit_villa_per_day, 9999999)), toFloat64(coalesce(agdt.room_limit, 9999999)), toFloat64(pro_hotel.number_of_rooms)), NULL) AS allotted,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    coalesce(sum(air.quantity), 0) AS pickup
FROM allotment
INNER JOIN pro_hotel ON allotment.uuid_property_id = pro_hotel.id
INNER JOIN calendar ON (calendar.a_date >= allotment.from_date) AND (calendar.a_date <= multiIf(allotment.allotment_type IN (0, 1), allotment.to_date, allotment.to_date - 1))
INNER JOIN zone_filter ON pro_hotel.code = zone_filter.code
LEFT JOIN distribution_channel ON distribution_channel.uuid_id = allotment.uuid_dc_id
LEFT JOIN ar ON ar.allotment_id = allotment.id
LEFT JOIN allotment_date_limit ON (allotment_date_limit.allotment_id = allotment.id) AND (allotment_date_limit.date = calendar.a_date)
LEFT JOIN adt ON (adt.id = allotment.id) AND (adt.a_date = calendar.a_date)
LEFT JOIN rtlm ON (rtlm.uuid_property_id = allotment.uuid_property_id) AND (rtlm.a_date = calendar.a_date)
LEFT JOIN allotment_group ON allotment_group.uuid_id = allotment.uuid_group_id
LEFT JOIN allotment_group_date_limit ON (allotment_group_date_limit.allotment_group_id = allotment.uuid_group_id) AND (allotment_group_date_limit.date = calendar.a_date)
LEFT JOIN agdt ON (agdt.id = allotment.group_id) AND (agdt.a_date = calendar.a_date) AND (agdt.uuid_property_id = allotment.uuid_property_id)
LEFT JOIN zc ON (zc.date = calendar.a_date) AND (zc.uuid_property_id = allotment.uuid_property_id)
LEFT JOIN air ON (air.allotment_id = allotment.uuid_id) AND (air.date = calendar.a_date)
LEFT JOIN market ON market.id = allotment.market
LEFT JOIN source ON source.id = allotment.source
LEFT JOIN pms ON (allotment.uuid_id = pms.bb_id) AND (allotment.allotment_type = 2)
WHERE (pro_hotel.is_deleted = 0) AND (calendar.a_date <= (toDate(now('Asia/Bangkok')) + toIntervalDay(366)))
GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27
```

## Metadata

- **Engine:** View
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:48
