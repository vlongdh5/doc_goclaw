# View: v_block_info

## DDL

```sql
CREATE VIEW datamart_v2.v_block_info UUID '65862b34-2c6a-4792-8308-f7a7a3c986f9'
(
    `id` String,
    `property` Nullable(String),
    `block_code` String,
    `block_name` Nullable(String),
    `rate_code` Nullable(String),
    `agent_name` Nullable(String),
    `agent_code` Nullable(Int64),
    `company_name` String,
    `company_code` Nullable(Int64),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `market` Nullable(String),
    `source` Nullable(String),
    `block_status` Nullable(String),
    `allotment_date` Nullable(Date),
    `room_type` Nullable(String),
    `original` Int64,
    `current` Int64,
    `pickup` Int64,
    `available` Int64,
    `rate1` Decimal(38, 4),
    `rate2` Nullable(Decimal(38, 6)),
    `rate3` Nullable(Decimal(38, 6)),
    `rate4` Nullable(Decimal(38, 6)),
    `room_revenue` Decimal(38, 4),
    `total_revenue` Decimal(38, 4),
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    report_on_the_book AS
    (
        SELECT
            allotmentId AS allotment_id,
            date AS date,
            bizDate AS biz_date,
            allotmentType AS allotment_type,
            roomTypeCode AS room_type_code,
            totalAmount AS total_amount,
            roomRateAmount AS room_rate_amount,
            remainNumber AS remain_number,
            paxRoom AS pax_room,
            t1Amount1A AS t1_amount1_a,
            t1Amount2A AS t1_amount2_a,
            t1Amount3A AS t1_amount3_a,
            t1Amount4A AS t1_amount4_a,
            t1AmountExtraA AS t1_amount_extra_a
        FROM vp_prod_pms_rate.ReportOnTheBook
    ),
    block_booking_v2 AS
    (
        SELECT
            Id AS id,
            PropertyId AS property_id,
            Code AS code,
            Name AS name,
            Status AS status,
            FromDate AS from_date,
            ToDate AS to_date,
            CutOffDate AS cut_off_date,
            CutOffDay AS cut_off_day,
            MarketCode AS market_code,
            SourceCode AS source_code,
            TravelAgentId AS travel_agent_id,
            CompanyId AS company_id,
            PaxRoom AS pax_room
        FROM vp_prod_ops_front_office.BlockBookingV2
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    ),
    allotment AS
    (
        SELECT
            id,
            uuid_id,
            code,
            allotmentType AS allotment_type,
            uuid_propertyId AS uuid_property_id,
            uuid_orgId AS uuid_org_id
        FROM vp_prod_pms_rate.Allotment
    ),
    allotment_rate_plan AS
    (
        SELECT
            allotmentId AS allotment_id,
            uuid_ratePlanId AS uuid_rate_plan_id,
            isPrimaryRate AS is_primary_rate
        FROM vp_prod_pms_rate.AllotmentRatePlan
    ),
    rate_plan AS
    (
        SELECT
            uuid_ratePlanId AS uuid_rate_plan_id,
            rateCode AS rate_code
        FROM vp_prod_pms_rate.RatePlan
    ),
    allotment_detail AS
    (
        SELECT
            allotmentId AS allotment_id,
            date AS date,
            uuid_roomTypeId AS uuid_room_type_id,
            roomTypeId AS room_type_id,
            maxNumOfRoom AS max_num_of_room,
            originalMaxNumOfRoom AS original_max_num_of_room
        FROM vp_prod_pms_rate.AllotmentDetail
    ),
    room_type AS
    (
        SELECT
            id AS id,
            uuid_id,
            roomTypeCode AS room_type_code,
            isPseudo AS is_pseudo
        FROM vp_prod_pms_rate.RoomType
    ),
    allotment_inventory_record AS
    (
        SELECT
            allotmentId AS allotment_id,
            date AS date,
            roomTypeId AS room_type_id,
            quantity AS quantity
        FROM vp_prod_pms_rate.AllotmentInventoryRecord
    ),
    profile AS
    (
        SELECT
            Id AS id,
            ProfileType AS profile_type,
            getFullName(LastName, FirstName) AS full_name,
            ProfileNo AS profile_no
        FROM vp_prod_ops_pms_profile.Profile
    ),
    max_biz_date AS
    (
        SELECT
            allotment_id,
            date,
            max(biz_date) AS max_biz_date
        FROM report_on_the_book
        WHERE allotment_type = 2
        GROUP BY
            1,
            2
    ),
    report_on_the_book_block_max AS
    (
        SELECT
            report_on_the_book.allotment_id AS allotment_id,
            report_on_the_book.date AS date,
            report_on_the_book.room_type_code AS room_type_code,
            report_on_the_book.total_amount AS total_amount,
            report_on_the_book.room_rate_amount AS room_rate_amount,
            report_on_the_book.remain_number AS remain_number,
            report_on_the_book.pax_room AS pax_room,
            multiIf(report_on_the_book.t1_amount1_a > 0, report_on_the_book.t1_amount1_a, (report_on_the_book.room_rate_amount / multiIf(report_on_the_book.remain_number = 0, 1, report_on_the_book.remain_number)) / multiIf(report_on_the_book.pax_room = 0, 1, report_on_the_book.pax_room)) AS rate1,
            multiIf(report_on_the_book.t1_amount2_a > 0, report_on_the_book.t1_amount2_a, 0) AS rate2,
            multiIf(report_on_the_book.t1_amount3_a > 0, report_on_the_book.t1_amount3_a, 0) AS rate3,
            multiIf(report_on_the_book.t1_amount4_a > 0, report_on_the_book.t1_amount4_a, 0) AS rate4,
            multiIf(report_on_the_book.t1_amount_extra_a > 0, report_on_the_book.t1_amount_extra_a, 0) AS extra
        FROM report_on_the_book
        INNER JOIN max_biz_date ON (report_on_the_book.allotment_id = max_biz_date.allotment_id) AND (report_on_the_book.date = max_biz_date.date) AND (report_on_the_book.biz_date = max_biz_date.max_biz_date)
        WHERE report_on_the_book.allotment_type = 2
    ),
    rc AS
    (
        SELECT
            allotment_rate_plan.allotment_id AS allotment_id,
            rate_plan.rate_code AS rate_code
        FROM allotment_rate_plan
        INNER JOIN rate_plan ON allotment_rate_plan.uuid_rate_plan_id = rate_plan.uuid_rate_plan_id
        WHERE is_primary_rate = 1
    ),
    adt_r AS
    (
        SELECT
            allotment.id AS id,
            room_type.room_type_code AS room_type_code,
            allotment_detail.date AS date,
            sum(allotment_detail.max_num_of_room) AS room,
            sum(allotment_detail.original_max_num_of_room) AS original_room
        FROM allotment
        INNER JOIN allotment_detail ON allotment.id = allotment_detail.allotment_id
        INNER JOIN room_type ON (allotment_detail.room_type_id = room_type.id) AND (room_type.is_pseudo = 0)
        WHERE allotment.allotment_type = 2
        GROUP BY
            1,
            2,
            3
    ),
    rmr AS
    (
        SELECT
            allotment.id AS id,
            room_type.room_type_code AS room_type_code,
            allotment_inventory_record.date AS date,
            sum(allotment_inventory_record.quantity) AS pickup_room
        FROM allotment
        INNER JOIN allotment_inventory_record ON allotment.uuid_id = allotment_inventory_record.allotment_id
        INNER JOIN room_type ON (allotment_inventory_record.room_type_id = room_type.uuid_id) AND (room_type.is_pseudo = 0)
        WHERE allotment.allotment_type = 2
        GROUP BY
            1,
            2,
            3
    )
SELECT
    binToString(block_booking_v2.id) AS id,
    pro_hotel.code AS property,
    block_booking_v2.code AS block_code,
    block_booking_v2.name AS block_name,
    rc.rate_code AS rate_code,
    tp.full_name AS agent_name,
    tp.profile_no AS agent_code,
    coalesce(cp.full_name, '') AS company_name,
    cp.profile_no AS company_code,
    block_booking_v2.from_date AS start_date,
    block_booking_v2.to_date AS end_date,
    block_booking_v2.market_code AS market,
    block_booking_v2.source_code AS source,
    block_booking_v2.status AS block_status,
    toDate(adt_r.date) AS allotment_date,
    adt_r.room_type_code AS room_type,
    coalesce(adt_r.original_room, 0) AS original,
    multiIf(block_booking_v2.status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(adt_r.room, 0), 0) AS current,
    multiIf(block_booking_v2.status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(rmr.pickup_room, 0), 0) AS pickup,
    multiIf(block_booking_v2.status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(adt_r.room, 0) - coalesce(rmr.pickup_room, 0), 0) AS available,
    coalesce(report_on_the_book_block_max.rate1, 0) AS rate1,
    multiIf(report_on_the_book_block_max.rate2 > 0, report_on_the_book_block_max.rate2, coalesce(toDecimal32(block_booking_v2.pax_room, 2), 0) >= 2, coalesce(report_on_the_book_block_max.rate1, 0), ((2 - coalesce(toDecimal32(block_booking_v2.pax_room, 2), 0)) * coalesce(report_on_the_book_block_max.extra, 0)) + coalesce(report_on_the_book_block_max.rate1, 0)) AS rate2,
    multiIf(report_on_the_book_block_max.rate3 > 0, report_on_the_book_block_max.rate3, coalesce(toDecimal32(block_booking_v2.pax_room, 2), 0) >= 3, coalesce(report_on_the_book_block_max.rate1, 0), ((3 - coalesce(toDecimal32(block_booking_v2.pax_room, 2), 0)) * coalesce(report_on_the_book_block_max.extra, 0)) + coalesce(report_on_the_book_block_max.rate1, 0)) AS rate3,
    multiIf(report_on_the_book_block_max.rate4 > 0, report_on_the_book_block_max.rate4, coalesce(toDecimal32(block_booking_v2.pax_room, 2), 0) >= 4, coalesce(report_on_the_book_block_max.rate1, 0), ((4 - coalesce(toDecimal32(block_booking_v2.pax_room, 2), 0)) * coalesce(report_on_the_book_block_max.extra, 0)) + coalesce(report_on_the_book_block_max.rate1, 0)) AS rate4,
    coalesce(report_on_the_book_block_max.room_rate_amount, 0) AS room_revenue,
    coalesce(report_on_the_book_block_max.total_amount, 0) AS total_revenue,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM block_booking_v2
INNER JOIN pro_hotel ON binToString(block_booking_v2.property_id) = pro_hotel.id
INNER JOIN allotment ON binToString(block_booking_v2.id) = allotment.uuid_id
LEFT JOIN rc ON allotment.id = rc.allotment_id
LEFT JOIN adt_r ON allotment.id = adt_r.id
LEFT JOIN rmr ON (allotment.id = rmr.id) AND (adt_r.room_type_code = rmr.room_type_code) AND (adt_r.date = rmr.date)
LEFT JOIN report_on_the_book_block_max ON (binToString(block_booking_v2.id) = report_on_the_book_block_max.allotment_id) AND (adt_r.room_type_code = report_on_the_book_block_max.room_type_code) AND (adt_r.date = report_on_the_book_block_max.date)
LEFT JOIN profile AS tp ON (tp.profile_type = 'TravelAgent') AND (tp.id = binToString(block_booking_v2.travel_agent_id))
LEFT JOIN profile AS cp ON (cp.profile_type = 'Company') AND (cp.id = binToString(block_booking_v2.company_id))
```

## Metadata

- **Engine:** View
- **Columns:** 29
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:29
