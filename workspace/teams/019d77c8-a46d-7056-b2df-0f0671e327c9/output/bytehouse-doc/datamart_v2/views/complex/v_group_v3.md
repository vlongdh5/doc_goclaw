# View: v_group_v3

## DDL

```sql
CREATE VIEW datamart_v2.v_group_v3 UUID 'ea65e7c1-3aba-4e1f-8d1e-8801b0443f3c'
(
    `id` String,
    `created_at` DateTime64(3),
    `allotment_id` String,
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
    `zone` String,
    `room_type_code` Nullable(String),
    `allotted` Nullable(Int64),
    `property_id` String,
    `organization_id` Nullable(String),
    `pickup` Int64
)
AS WITH
    allotment AS
    (
        SELECT
            id,
            uuid_id,
            code,
            name,
            allotmentType AS allotment_type,
            status,
            uuid_propertyId AS uuid_property_id,
            uuid_dcId AS uuid_dc_id,
            uuid_groupId AS uuid_group_id,
            groupId AS group_id,
            fromDate AS from_date,
            toDate AS to_date,
            cutOffDay AS cut_off_day,
            cutOffDate AS cut_off_date,
            limitHotelRoomPerDay AS limit_hotel_room_per_day,
            market,
            source,
            createdAt AS created_at
        FROM vp_prod_pms_rate.Allotment
        WHERE (allotmentType = 1) OR ((allotmentType = 2) AND (status IN (2, 3, 6)))
    ),
    calendar AS
    (
        SELECT a_date
        FROM
        (
            SELECT arrayJoin(arrayMap(x -> (today() + x), range(toUInt64((today() + 367) - today())))) AS a_date
        )
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_hotel
    ),
    pro_room_type AS
    (
        SELECT
            id,
            hotelId AS hotel_id,
            typeOfRoom AS type_of_room,
            numberOfRoom AS number_of_room,
            isPseudo AS is_pseudo,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_room_type
    ),
    distribution_channel AS
    (
        SELECT
            uuid_id,
            code
        FROM vp_prod_pms_rate.DistributionChannel
    ),
    allotment_date_limit AS
    (
        SELECT
            allotmentId AS allotment_id,
            date,
            maxHotelNumber AS max_hotel_number
        FROM vp_prod_pms_rate.AllotmentDateLimit
    ),
    allotment_group AS
    (
        SELECT
            id,
            uuid_id,
            code,
            name,
            propertyId AS property_id,
            fromDate AS from_date,
            toDate AS to_date,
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
            roomTypeId AS room_type_id,
            date,
            maxNumOfRoom AS max_num_of_room,
            cutOffDate AS cut_off_date
        FROM vp_prod_pms_rate.AllotmentDetail
    ),
    room_type AS
    (
        SELECT
            id,
            uuid_id,
            propertyId AS property_id,
            uuid_propertyId AS uuid_property_id,
            roomTypeCode AS room_type_code,
            quantity,
            isPseudo AS is_pseudo,
            isVilla AS is_villa
        FROM vp_prod_pms_rate.RoomType
        WHERE (isPseudo = 0) AND (isVilla = 0)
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
    allotment_inventory_record AS
    (
        SELECT
            allotmentId AS allotment_id,
            roomTypeId AS room_type_id,
            date,
            quantity,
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
        SELECT
            pro_hotel.id AS id,
            pro_hotel.code AS code,
            trimBoth(coalesce(pro_room_type.type_of_room, '')) AS zone,
            sum(pro_room_type.number_of_room) AS zone_room
        FROM pro_hotel
        INNER JOIN pro_room_type ON pro_hotel.id = pro_room_type.hotel_id
        WHERE ((pro_room_type.type_of_room != 'villa') OR isNull(pro_room_type.type_of_room)) AND (pro_room_type.is_pseudo = 0) AND (pro_room_type.is_deleted = 0)
        GROUP BY
            1,
            2,
            3
    ),
    allotment_rate AS
    (
        SELECT
            allotment_rate_plan.allotment_id AS allotment_id,
            arrayStringConcat(groupArray(rate_plan.rate_code), ',') AS rate_code
        FROM allotment_rate_plan
        INNER JOIN rate_plan ON rate_plan.rate_plan_id = allotment_rate_plan.rate_plan_id
        GROUP BY 1
    ),
    adt AS
    (
        SELECT
            allotment_detail.allotment_id AS id,
            allotment_detail.date AS a_date,
            room_type.room_type_code AS room_type_code,
            min(coalesce(allotment_detail.cut_off_date, allotment.cut_off_day)) AS cutoff_days,
            min(allotment.cut_off_date) AS cutoff_dates,
            sum(multiIf(allotment.allotment_type = 0, room_type.quantity - coalesce(allotment_detail.max_num_of_room, 0), coalesce(allotment_detail.max_num_of_room, 0))) AS room_limit
        FROM allotment_detail
        INNER JOIN room_type ON room_type.id = allotment_detail.room_type_id
        INNER JOIN allotment ON allotment.id = allotment_detail.allotment_id
        WHERE (allotment_detail.date <= (now('Asia/Bangkok') + toIntervalDay(366))) AND (room_type.is_pseudo = 0) AND (room_type.is_villa = 0)
        GROUP BY
            1,
            2,
            3
    ),
    room_type_limit AS
    (
        SELECT
            calendar.a_date AS a_date,
            room_type.uuid_property_id AS uuid_property_id,
            room_type.room_type_code AS room_type_code,
            room_type.quantity AS total_room
        FROM room_type
        INNER JOIN calendar ON calendar.a_date <= (now('Asia/Bangkok') + toIntervalDay(366))
        WHERE (room_type.is_pseudo = 0) AND (room_type.is_villa = 0)
    ),
    agdt AS
    (
        SELECT
            room_type.uuid_property_id AS uuid_property_id,
            allotment_group.id AS id,
            calendar.a_date AS a_date,
            room_type.room_type_code AS room_type_code,
            sum(coalesce(allotment_group_detail.max_num_of_room, room_type.quantity)) AS room_limit
        FROM allotment_group
        INNER JOIN calendar ON (calendar.a_date >= allotment_group.from_date) AND (calendar.a_date <= allotment_group.to_date)
        INNER JOIN room_type ON room_type.property_id = allotment_group.property_id
        LEFT JOIN allotment_group_detail ON (allotment_group_detail.allotment_group_id = allotment_group.id) AND (allotment_group_detail.room_type_id = room_type.id) AND (allotment_group_detail.date = calendar.a_date)
        WHERE (1 = 1) AND (room_type.is_pseudo = 0) AND (room_type.is_villa = 0) AND (calendar.a_date <= (now('Asia/Bangkok') + toIntervalDay(366)))
        GROUP BY
            1,
            2,
            3,
            4
    ),
    air AS
    (
        SELECT
            allotment_inventory_record.allotment_id AS allotment_id,
            allotment_inventory_record.date AS date,
            room_type.room_type_code AS room_type_code,
            sum(allotment_inventory_record.quantity) AS quantity
        FROM allotment_inventory_record
        INNER JOIN room_type ON allotment_inventory_record.room_type_id = room_type.uuid_id
        WHERE (room_type.is_pseudo = 0) AND (allotment_inventory_record.is_villa = 0) AND (allotment_inventory_record.date <= (now('Asia/Bangkok') + toIntervalDay(366)))
        GROUP BY
            1,
            2,
            3
        HAVING sum(allotment_inventory_record.quantity) != 0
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
        LEFT JOIN profile AS ta ON (binToString(bb.bin_travel_agent) = ta.id) AND (ta.profile_type = 'TravelAgent')
        LEFT JOIN profile AS co ON (binToString(bb.bin_company) = co.id) AND (co.profile_type = 'Company')
    )
SELECT
    lower(hex(MD5(concat(coalesce(toString(pro_hotel.id), ''), '-', coalesce(toString(coalesce(allotment_group.code, allotment.code)), ''), '-', coalesce(toString(calendar.a_date), ''))))) AS id,
    allotment.created_at AS created_at,
    binToString_1(allotment.id) AS allotment_id,
    pro_hotel.code AS property_code,
    coalesce(allotment_group.code, allotment.code) AS allotment_code,
    coalesce(allotment_group.name, allotment.name) AS allotment_name,
    multiIf(allotment.allotment_type IN (0, 1), distribution_channel.code, coalesce(pms.agent_code, '')) AS agent_code,
    multiIf(allotment.allotment_type IN (0, 1), distribution_channel.uuid_id, coalesce(pms.agent_id, '')) AS agent_id,
    coalesce(pms.company_code, '') AS company_code,
    coalesce(pms.company_id, '') AS company_id,
    allotment_rate.rate_code AS rate_code,
    'ALL' AS guarantee_code,
    allotment.name AS description,
    multiIf(allotment.allotment_type = 1, 'HARDBLOCK', allotment.status = 2, 'TENTATIVE', allotment.status = 3, 'DEFINITE', allotment.status = 6, 'ACTUAL', NULL) AS booking_status,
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
    'Hotel' AS zone,
    adt.room_type_code AS room_type_code,
    least(coalesce(allotment_date_limit.max_hotel_number, allotment.limit_hotel_room_per_day, 9999999), multiIf(allotment.allotment_type = 0, coalesce(room_type_limit.total_room, 9999999) - coalesce(adt.room_limit, 0), coalesce(adt.room_limit, 0)), coalesce(allotment_group_date_limit.max_hotel_number, allotment_group.limit_hotel_room_per_day, 9999999), coalesce(agdt.room_limit, 9999999), zone_filter.zone_room) AS allotted,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    coalesce(air.quantity, 0) AS pickup
FROM allotment
INNER JOIN pro_hotel ON allotment.uuid_property_id = pro_hotel.id
INNER JOIN calendar ON (calendar.a_date >= allotment.from_date) AND (calendar.a_date <= multiIf(allotment.allotment_type IN (0, 1), allotment.to_date, allotment.to_date - 1))
INNER JOIN zone_filter ON pro_hotel.id = zone_filter.id
LEFT JOIN distribution_channel ON distribution_channel.uuid_id = allotment.uuid_dc_id
LEFT JOIN allotment_rate ON allotment_rate.allotment_id = allotment.id
LEFT JOIN allotment_date_limit ON (allotment_date_limit.allotment_id = allotment.id) AND (allotment_date_limit.date = calendar.a_date)
LEFT JOIN adt ON (adt.id = allotment.id) AND (adt.a_date = calendar.a_date)
LEFT JOIN room_type_limit ON (room_type_limit.uuid_property_id = allotment.uuid_property_id) AND (room_type_limit.a_date = calendar.a_date) AND (room_type_limit.room_type_code = adt.room_type_code)
LEFT JOIN allotment_group ON allotment_group.uuid_id = allotment.uuid_group_id
LEFT JOIN allotment_group_date_limit ON (allotment_group_date_limit.allotment_group_id = allotment.uuid_group_id) AND (allotment_group_date_limit.date = calendar.a_date)
LEFT JOIN agdt ON (agdt.id = allotment.group_id) AND (agdt.a_date = calendar.a_date) AND (agdt.uuid_property_id = allotment.uuid_property_id) AND (agdt.room_type_code = adt.room_type_code)
LEFT JOIN air ON (air.allotment_id = allotment.uuid_id) AND (air.date = calendar.a_date) AND (air.room_type_code = adt.room_type_code)
LEFT JOIN market ON market.id = allotment.market
LEFT JOIN source ON source.id = allotment.source
LEFT JOIN pms ON (allotment.uuid_id = binToString(pms.bb_id)) AND (allotment.allotment_type = 2)
WHERE pro_hotel.is_deleted = 0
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
    27,
    28,
    29,
    30
```

## Metadata

- **Engine:** View
- **Columns:** 30
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:33
