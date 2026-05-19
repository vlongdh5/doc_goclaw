# View: v_block_listing

## DDL

```sql
CREATE VIEW datamart_v2.v_block_listing UUID '8fe40abc-6f8e-48dc-86ad-0eb6e4572f48'
(
    `id` String,
    `property` Nullable(String),
    `created_date` Date,
    `creator` String,
    `block_code` String,
    `block_name` Nullable(String),
    `block_status` Nullable(String),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `market` Nullable(String),
    `rate` Nullable(String),
    `room` Int64,
    `available_rooms` Int64,
    `avg` Nullable(Float64),
    `total_amount` Nullable(Float64),
    `cut_off_date` Nullable(Date32),
    `agent_name` Nullable(String),
    `agent_code` Nullable(Int64),
    `company_name` Nullable(String),
    `company_code` Nullable(Int64),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    block_booking_v2 AS
    (
        SELECT
            Id AS id,
            PropertyId AS property_id,
            CreatedAt AS created_at,
            CreatedBy AS created_by,
            Code AS code,
            Name AS name,
            Status AS status,
            FromDate AS from_date,
            ToDate AS to_date,
            MarketCode AS market_code,
            CutOffDate AS cut_off_date,
            TravelAgentId AS travel_agent_id,
            CompanyId AS company_id
        FROM vp_prod_ops_front_office.BlockBookingV2
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    pro_hotel AS
    (
        SELECT
            id AS id,
            code AS code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE excludeProperty(id) = 1
    ),
    user AS
    (
        SELECT
            id,
            getFullName(lastname, firstname) AS full_name
        FROM vp_prod_cts_customer.user
    ),
    allotment AS
    (
        SELECT
            id,
            uuid_id,
            allotmentType AS allotment_type,
            if(JSONHas(metadata, 'totalAmount'), JSONExtractFloat(metadata, 'totalAmount'), 0) AS total_amount
        FROM vp_prod_pms_rate.Allotment
        WHERE excludeProperty(binToString_1(propertyId)) = 1
    ),
    allotment_rate_plan AS
    (
        SELECT
            allotmentId AS allotment_id,
            ratePlanId AS rate_plan_id,
            isPrimaryRate AS is_primary_rate
        FROM vp_prod_pms_rate.AllotmentRatePlan
        WHERE excludeProperty(binToString_1(propertyId)) = 1
    ),
    rate_plan AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            rateCode AS rate_code
        FROM vp_prod_pms_rate.RatePlan
        WHERE excludeProperty(binToString_1(propertyId)) = 1
    ),
    allotment_detail AS
    (
        SELECT
            allotmentId AS allotment_id,
            roomTypeId AS room_type_id,
            maxNumOfRoom AS max_num_of_room
        FROM vp_prod_pms_rate.AllotmentDetail
    ),
    room_type AS
    (
        SELECT
            id,
            uuid_id,
            isPseudo AS is_pseudo
        FROM vp_prod_pms_rate.RoomType
        WHERE excludeProperty(binToString_1(propertyId)) = 1
    ),
    allotment_inventory_record AS
    (
        SELECT
            allotmentId AS allotment_id,
            roomTypeId AS room_type_id,
            quantity AS quantity
        FROM vp_prod_pms_rate.AllotmentInventoryRecord
    ),
    profile AS
    (
        SELECT
            Id AS id,
            ProfileType AS profile_type,
            FullName AS full_name,
            ProfileNo AS profile_no
        FROM vp_prod_ops_pms_profile.Profile
        WHERE excludeProperty(PropertyId) = 1
    ),
    adt_r AS
    (
        SELECT
            allotment.id AS id,
            sum(allotment_detail.max_num_of_room) AS room
        FROM allotment
        INNER JOIN allotment_detail ON allotment.id = allotment_detail.allotment_id
        INNER JOIN room_type ON (allotment_detail.room_type_id = room_type.id) AND (room_type.is_pseudo = 0)
        WHERE allotment.allotment_type = 2
        GROUP BY allotment.id
    ),
    rmr AS
    (
        SELECT
            allotment.id AS id,
            sum(allotment_inventory_record.quantity) AS pickup_room
        FROM allotment
        INNER JOIN allotment_inventory_record ON allotment.uuid_id = allotment_inventory_record.allotment_id
        INNER JOIN room_type ON (allotment_inventory_record.room_type_id = room_type.uuid_id) AND (room_type.is_pseudo = 0)
        WHERE allotment.allotment_type = 2
        GROUP BY allotment.id
    )
SELECT
    binToString(block_booking_v2.id) AS id,
    pro_hotel.code AS property,
    toDate(block_booking_v2.created_at) AS created_date,
    user.full_name AS creator,
    block_booking_v2.code AS block_code,
    block_booking_v2.name AS block_name,
    block_booking_v2.status AS block_status,
    block_booking_v2.from_date AS start_date,
    block_booking_v2.to_date AS end_date,
    block_booking_v2.market_code AS market,
    rate_plan.rate_code AS rate,
    coalesce(adt_r.room, 0) AS room,
    multiIf(block_booking_v2.status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(adt_r.room, 0) - coalesce(rmr.pickup_room, 0), 0) AS available_rooms,
    multiIf(allotment.total_amount > 0, allotment.total_amount / multiIf(adt_r.room = 0, 1, adt_r.room), 0) AS avg,
    allotment.total_amount AS total_amount,
    block_booking_v2.cut_off_date AS cut_off_date,
    tp.full_name AS agent_name,
    tp.profile_no AS agent_code,
    cp.full_name AS company_name,
    cp.profile_no AS company_code,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM block_booking_v2
INNER JOIN pro_hotel ON binToString(block_booking_v2.property_id) = pro_hotel.id
INNER JOIN user ON binToString(block_booking_v2.created_by) = user.id
INNER JOIN allotment ON binToString(block_booking_v2.id) = allotment.uuid_id
LEFT JOIN allotment_rate_plan ON (allotment.id = allotment_rate_plan.allotment_id) AND (allotment_rate_plan.is_primary_rate = 1)
LEFT JOIN rate_plan ON allotment_rate_plan.rate_plan_id = rate_plan.rate_plan_id
LEFT JOIN adt_r ON allotment.id = adt_r.id
LEFT JOIN rmr ON allotment.id = rmr.id
LEFT JOIN profile AS tp ON (tp.profile_type = 'TravelAgent') AND (tp.id = binToString(block_booking_v2.travel_agent_id))
LEFT JOIN profile AS cp ON (cp.profile_type = 'Company') AND (cp.id = binToString(block_booking_v2.company_id))
```

## Metadata

- **Engine:** View
- **Columns:** 23
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:29
