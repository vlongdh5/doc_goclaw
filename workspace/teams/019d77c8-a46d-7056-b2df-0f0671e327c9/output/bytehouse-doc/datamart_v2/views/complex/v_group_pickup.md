# View: v_group_pickup

## DDL

```sql
CREATE VIEW datamart_v2.v_group_pickup UUID '35f1367d-cb60-4f53-a134-77e0e9d4e208'
(
    `allotment_id` Nullable(String),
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
    `allotted` Nullable(Float64),
    `property_id` String,
    `organization_id` Nullable(String),
    `pickup` Int64,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    calendar AS
    (
        SELECT arrayJoin(arrayMap(x -> (subtractMonths(today(), 3) + toIntervalDay(x)), range(0, dateDiff('day', subtractMonths(today(), 3), addMonths(today(), 9)) + 1))) AS a_date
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
    distribution_channel AS
    (
        SELECT
            uuid_id,
            code
        FROM vp_prod_pms_rate.DistributionChannel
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
        WHERE excludeProperty(id) = 1
    ),
    pro_room_type AS
    (
        SELECT
            id,
            hotelId AS hotel_id,
            typeOfRoom AS type_of_room
        FROM vp_prod_pms_property.pro_room_type
    ),
    zone_filter AS
    (
        SELECT DISTINCT
            pro_hotel.code AS code,
            pro_room_type.type_of_room AS zone
        FROM pro_hotel
        INNER JOIN pro_room_type ON pro_hotel.id = pro_room_type.hotel_id
    ),
    pms AS
    (
        SELECT
            binToString(bb.Id) AS bb_id,
            coalesce(ta.AliasName, '') AS agent_code,
            coalesce(co.AliasName, '') AS company_code,
            coalesce(ta.Id, '') AS agent_id,
            coalesce(co.Id, '') AS company_id
        FROM vp_prod_ops_front_office.BlockBookingV2 AS bb
        LEFT JOIN vp_prod_ops_pms_profile.Profile AS ta ON (binToString(bb.TravelAgentId) = ta.Id) AND (ta.ProfileType = 'TravelAgent')
        LEFT JOIN vp_prod_ops_pms_profile.Profile AS co ON (binToString(bb.CompanyId) = co.Id) AND (co.ProfileType = 'Company')
    ),
    room_type AS
    (
        SELECT
            id,
            uuid_id,
            propertyId AS property_id,
            uuid_propertyId AS uuid_property_id,
            quantity,
            isPseudo AS is_pseudo,
            isVilla AS is_villa
        FROM vp_prod_pms_rate.RoomType
        WHERE isPseudo = 0
    ),
    allotment AS
    (
        SELECT DISTINCT
            allotment.uuid_id AS uuid_id,
            allotment.code AS code,
            allotment.name AS name,
            allotment.allotmentType AS allotment_type,
            allotment.status AS status,
            allotment.fromDate AS from_date,
            allotment.toDate AS to_date,
            allotment.cutOffDay AS cut_off_day,
            allotment.cutOffDate AS cut_off_date,
            allotment.limitHotelRoomPerDay AS limit_hotel_room_per_day,
            allotment.limitVillaPerDay AS limit_villa_per_day,
            allotment.uuid_propertyId AS uuid_property_id,
            allotment.uuid_dcId AS uuid_dc_id,
            allotment.uuid_groupId AS uuid_group_id,
            allotment.market AS market,
            allotment.source AS source
        FROM vp_prod_pms_rate.Allotment AS allotment
        INNER JOIN calendar ON (calendar.a_date >= allotment.fromDate) AND (calendar.a_date <= allotment.toDate)
        INNER JOIN pro_hotel ON allotment.uuid_propertyId = pro_hotel.id
    ),
    allotment_date_limit AS
    (
        SELECT
            uuid_allotmentId AS allotment_id,
            date,
            coalesce(maxHotelNumber, 0) AS max_hotel_number,
            coalesce(maxVillaNumber, 0) AS max_villa_number
        FROM vp_prod_pms_rate.AllotmentDateLimit
        WHERE (uuid_allotmentId IN (
            SELECT uuid_id
            FROM allotment
        )) AND (date IN (
            SELECT a_date
            FROM calendar
        ))
    ),
    allotment_detail AS
    (
        SELECT
            uuid_allotmentId AS allotment_id,
            date,
            cutOffDate AS cut_off_date,
            maxNumOfRoom AS max_num_of_room,
            uuid_roomTypeId AS room_type_id
        FROM vp_prod_pms_rate.AllotmentDetail
        WHERE (uuid_allotmentId IN (
            SELECT uuid_id
            FROM allotment
        )) AND (date IN (
            SELECT a_date
            FROM calendar
        )) AND (uuid_roomTypeId IN (
            SELECT uuid_id
            FROM room_type
        ))
    ),
    allotment_group AS
    (
        SELECT
            id,
            uuid_id,
            code,
            name,
            fromDate AS from_date,
            toDate AS to_date,
            uuid_propertyId AS property_id,
            limitHotelRoomPerDay AS limit_hotel_room_per_day,
            limitVillaPerDay AS limit_villa_per_day
        FROM vp_prod_pms_rate.AllotmentGroup
        WHERE uuid_propertyId IN (
            SELECT id
            FROM pro_hotel
        )
    ),
    allotment_group_date_limit AS
    (
        SELECT
            allotmentGroupId AS allotment_group_id,
            date,
            maxHotelNumber AS max_hotel_number,
            maxVillaNumber AS max_villa_number
        FROM vp_prod_pms_rate.AllotmentGroupDateLimit
        WHERE (allotmentGroupId IN (
            SELECT uuid_id
            FROM allotment_group
        )) AND (date IN (
            SELECT a_date
            FROM calendar
        ))
    ),
    allotment_group_detail AS
    (
        SELECT
            uuid_allotmentGroupId AS allotment_group_id,
            uuid_roomTypeId AS room_type_id,
            date,
            maxNumOfRoom AS max_num_of_room
        FROM vp_prod_pms_rate.AllotmentGroupDetail
        WHERE (uuid_allotmentGroupId IN (
            SELECT uuid_id
            FROM allotment_group
        )) AND (date IN (
            SELECT a_date
            FROM calendar
        ))
    ),
    allotment_rate_plan AS
    (
        SELECT
            allotmentId AS allotment_id,
            ratePlanId AS rate_plan_id
        FROM vp_prod_pms_rate.AllotmentRatePlan
        WHERE uuid_allotmentId IN (
            SELECT uuid_id
            FROM allotment
        )
    ),
    rate_plan AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            rateCode AS rate_code
        FROM vp_prod_pms_rate.RatePlan
    ),
    ar AS
    (
        SELECT
            allotment_rate_plan.allotment_id,
            replaceRegexpAll(replaceRegexpAll(groupConcat(nullIf(rate_plan.rate_code, ''), ','), ',+', ','), concat('^[', regexpQuoteMeta(','), ']*|[', regexpQuoteMeta(','), ']*$'), '') AS rate_code
        FROM allotment_rate_plan
        INNER JOIN rate_plan ON rate_plan.rate_plan_id = allotment_rate_plan.rate_plan_id
        GROUP BY 1
    ),
    property_capacity_detail AS
    (
        SELECT
            propertyId AS property_id,
            date,
            capacityHotel AS capacity_hotel
        FROM vp_prod_pms_rate.PropertyCapacityDetail
        WHERE (uuid_propertyId IN (
            SELECT id
            FROM pro_hotel
        )) AND (date IN (
            SELECT a_date
            FROM calendar
        ))
    ),
    air AS
    (
        SELECT
            allotment_inventory_record.allotmentId AS allotment_id,
            allotment_inventory_record.date AS date,
            allotment_inventory_record.isVilla AS is_villa,
            sum(allotment_inventory_record.quantity) AS quantity
        FROM vp_prod_pms_rate.AllotmentInventoryRecord AS allotment_inventory_record
        WHERE (allotmentId IN (
            SELECT uuid_id
            FROM allotment
        )) AND (date IN (
            SELECT a_date
            FROM calendar
        )) AND (roomTypeId IN (
            SELECT uuid_id
            FROM room_type
        ))
        GROUP BY
            1,
            2,
            3
        HAVING sum(allotment_inventory_record.quantity) > 0
    ),
    adt AS
    (
        SELECT
            allotment_detail.allotment_id AS id,
            allotment_detail.date AS date,
            room_type.is_villa AS is_villa,
            min(coalesce(allotment_detail.cut_off_date, allotment.cut_off_day)) AS cutoff_days,
            min(allotment.cut_off_date) AS cutoff_dates,
            sum(multiIf(allotment.allotment_type = 0, room_type.quantity - coalesce(allotment_detail.max_num_of_room, 0), coalesce(allotment_detail.max_num_of_room, 0))) AS room_limit
        FROM allotment_detail
        INNER JOIN allotment ON allotment.uuid_id = allotment_detail.allotment_id
        INNER JOIN room_type ON room_type.uuid_id = allotment_detail.room_type_id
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
            sum(room_type.quantity) AS total_room
        FROM room_type
        CROSS JOIN calendar
        WHERE room_type.is_pseudo = 0
        GROUP BY
            1,
            2,
            3
    ),
    agdt AS
    (
        SELECT
            allotment_group_detail.allotment_group_id AS id,
            allotment_group_detail.date AS a_date,
            room_type.is_villa AS is_villa,
            sum(coalesce(allotment_group_detail.max_num_of_room, room_type.quantity, 0)) AS room_limit
        FROM allotment_group_detail
        INNER JOIN room_type ON allotment_group_detail.room_type_id = room_type.uuid_id
        GROUP BY
            1,
            2,
            3
    ),
    zc AS
    (
        SELECT
            room_type.uuid_property_id AS uuid_property_id,
            CAST(property_capacity_detail.date, 'date') AS date,
            room_type.is_villa AS is_villa,
            floor((sum(room_type.quantity) * coalesce(property_capacity_detail.capacity_hotel, 100)) / 100) AS zone_cap
        FROM room_type
        LEFT JOIN property_capacity_detail ON property_capacity_detail.property_id = room_type.property_id
        INNER JOIN calendar ON CAST(property_capacity_detail.date, 'date') = calendar.a_date
        WHERE isNotNull(property_capacity_detail.date)
        GROUP BY
            uuid_property_id,
            date,
            is_villa,
            capacity_hotel
    ),
    villa_types AS
    (
        SELECT
            0 AS is_villa,
            'Hotel' AS zone
        UNION ALL
        SELECT
            1 AS is_villa,
            'Villa' AS zone
    ),
    combined_data AS
    (
        SELECT
            allotment.uuid_id AS allotment_id,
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
            villa_types.zone AS zone,
            least(toFloat64(coalesce(multiIf(villa_types.is_villa = 0, allotment_date_limit.max_hotel_number, allotment_date_limit.max_villa_number), multiIf(villa_types.is_villa = 0, allotment.limit_hotel_room_per_day, allotment.limit_villa_per_day), 9999999)), toFloat64(multiIf(allotment.allotment_type = 0, rtlm.total_room - coalesce(adt.room_limit, 0), coalesce(adt.room_limit, 0))), toFloat64(coalesce(zc.zone_cap, 9999999)), toFloat64(coalesce(multiIf(villa_types.is_villa = 0, allotment_group_date_limit.max_hotel_number, allotment_group_date_limit.max_villa_number), multiIf(villa_types.is_villa = 0, allotment_group.limit_hotel_room_per_day, allotment_group.limit_villa_per_day), 9999999)), toFloat64(coalesce(agdt.room_limit, 9999999)), toFloat64(pro_hotel.number_of_rooms)) AS allotted,
            pro_hotel.id AS property_id,
            pro_hotel.organization_id AS organization_id,
            coalesce(sum(air.quantity), 0) AS pickup,
            now('Asia/Bangkok') AS processing_time
        FROM allotment
        CROSS JOIN villa_types
        INNER JOIN pro_hotel ON allotment.uuid_property_id = pro_hotel.id
        INNER JOIN calendar ON (calendar.a_date >= allotment.from_date) AND (calendar.a_date <= multiIf(allotment.allotment_type IN (0, 1), allotment.to_date, allotment.to_date - 1))
        INNER JOIN zone_filter ON (pro_hotel.code = zone_filter.code) AND (((villa_types.is_villa = 0) AND ((zone_filter.zone != 'villa') OR isNull(zone_filter.zone))) OR ((villa_types.is_villa = 1) AND (zone_filter.zone = 'villa')))
        LEFT JOIN distribution_channel ON distribution_channel.uuid_id = allotment.uuid_dc_id
        LEFT JOIN ar ON ar.allotment_id = allotment.uuid_id
        LEFT JOIN allotment_date_limit ON (allotment_date_limit.allotment_id = allotment.uuid_id) AND (allotment_date_limit.date = calendar.a_date)
        LEFT JOIN adt ON (adt.id = allotment.uuid_id) AND (adt.date = calendar.a_date) AND (adt.is_villa = villa_types.is_villa)
        LEFT JOIN rtlm ON (rtlm.uuid_property_id = allotment.uuid_property_id) AND (rtlm.a_date = calendar.a_date) AND (rtlm.is_villa = villa_types.is_villa)
        LEFT JOIN allotment_group ON allotment_group.uuid_id = allotment.uuid_group_id
        LEFT JOIN allotment_group_date_limit ON (allotment_group_date_limit.allotment_group_id = allotment.uuid_group_id) AND (allotment_group_date_limit.date = calendar.a_date)
        LEFT JOIN agdt ON (agdt.id = allotment.uuid_group_id) AND (agdt.a_date = calendar.a_date) AND (agdt.is_villa = villa_types.is_villa)
        LEFT JOIN zc ON (zc.date = calendar.a_date) AND (zc.uuid_property_id = allotment.uuid_property_id) AND (zc.is_villa = villa_types.is_villa)
        LEFT JOIN air ON (air.allotment_id = allotment.uuid_id) AND (air.date = calendar.a_date) AND (air.is_villa = villa_types.is_villa)
        LEFT JOIN market ON market.id = allotment.market
        LEFT JOIN source ON source.id = allotment.source
        LEFT JOIN pms ON (allotment.uuid_id = pms.bb_id) AND (allotment.allotment_type = 2)
        WHERE pro_hotel.is_deleted = 0
        GROUP BY
            allotment_id,
            property_code,
            allotment_code,
            allotment_name,
            agent_code,
            agent_id,
            company_code,
            company_id,
            rate_code,
            guarantee_code,
            description,
            booking_status,
            begin_date,
            end_date,
            market_code,
            channel,
            source_code,
            owner,
            cutoff_days,
            cutoff_date,
            allotment_date,
            week_day,
            villa_types.zone,
            allotted,
            property_id,
            organization_id
    )
SELECT *
FROM combined_data
WHERE (allotted + pickup) > 0
SETTINGS max_execution_time = 1080000, receive_timeout = 1080000, send_timeout = 1080000, virtual_warehouse = 'vw-3000550035-vinhms', bsp_mode = 1, max_memory_usage = 32000000000, distributed_max_parallel_size = 4, max_bytes_before_external_group_by = 100000000, enable_optimize_aggregate_memory_efficient = 1, exchange_queue_bytes = 1073741824, type_convert_coalesce = 1
```

## Metadata

- **Engine:** View
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:32
