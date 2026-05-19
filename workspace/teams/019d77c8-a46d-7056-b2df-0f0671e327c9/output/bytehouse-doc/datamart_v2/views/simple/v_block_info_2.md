# View: v_block_info_2

## DDL

```sql
CREATE VIEW datamart_v2.v_block_info_2 UUID 'f932c0b8-8411-4961-a9ac-9c509a413a5f'
(
    `block_id` String,
    `property` Nullable(String),
    `allotment_date` Nullable(Date32),
    `block_code` String,
    `block_name` Nullable(String),
    `block_status` Nullable(String),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `room_type` Nullable(String),
    `original` Nullable(Int64),
    `current` Int64,
    `pickup` Int64,
    `available` Int64,
    `cutoff_date` Nullable(Date32),
    `cut_off_day` Nullable(Int32),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `rate_code` Nullable(String),
    `agent_name` Nullable(String),
    `agent_code` Nullable(Int64),
    `company_name` Nullable(String),
    `company_code` Nullable(Int64),
    `market` Nullable(String),
    `source` Nullable(String),
    `rate1` Decimal(38, 4),
    `room_revenue` Decimal(38, 4),
    `total_revenue` Decimal(38, 4),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    report_on_the_book AS
    (
        SELECT *
        FROM vp_prod_pms_rate.ReportOnTheBook
        WHERE allotmentType = 2
    ),
    block_booking_v2 AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.BlockBookingV2
    ),
    pro_hotel AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_hotel
    ),
    allotment AS
    (
        SELECT *
        FROM vp_prod_pms_rate.Allotment
        WHERE allotmentType = 2
    ),
    allotment_rate_plan AS
    (
        SELECT *
        FROM vp_prod_pms_rate.AllotmentRatePlan
    ),
    rate_plan AS
    (
        SELECT *
        FROM vp_prod_pms_rate.RatePlan
    ),
    rc AS
    (
        SELECT
            allotment_rate_plan.uuid_allotmentId AS allotment_id,
            rate_plan.rateCode AS rate_code
        FROM allotment_rate_plan
        INNER JOIN rate_plan ON allotment_rate_plan.uuid_ratePlanId = rate_plan.uuid_ratePlanId
        WHERE allotment_rate_plan.isPrimaryRate = 1
    ),
    allotment_detail AS
    (
        SELECT *
        FROM vp_prod_pms_rate.AllotmentDetail
    ),
    room_type AS
    (
        SELECT *
        FROM vp_prod_pms_rate.RoomType
    ),
    allotment_inventory_record AS
    (
        SELECT *
        FROM vp_prod_pms_rate.AllotmentInventoryRecord
    ),
    profile AS
    (
        SELECT
            *,
            trimBoth(concat(coalesce(LastName, ''), ' ', coalesce(FirstName, ''))) AS full_name
        FROM vp_prod_ops_pms_profile.Profile
    ),
    max_biz_date AS
    (
        SELECT
            allotmentId AS allotment_id,
            date AS date,
            max(bizDate) AS max_biz_date
        FROM report_on_the_book
        GROUP BY
            1,
            2
    ),
    report_on_the_book_block_max AS
    (
        SELECT
            report_on_the_book.allotmentId AS allotment_id,
            report_on_the_book.date AS date,
            report_on_the_book.roomTypeCode AS room_type_code,
            report_on_the_book.totalAmount AS total_amount,
            report_on_the_book.roomRateAmount AS room_rate_amount,
            report_on_the_book.remainNumber AS remain_number,
            report_on_the_book.paxRoom AS pax_room,
            multiIf(report_on_the_book.t1Amount1A > 0, report_on_the_book.t1Amount1A, (report_on_the_book.roomRateAmount / multiIf(report_on_the_book.remainNumber = 0, 1, report_on_the_book.remainNumber)) / multiIf(report_on_the_book.paxRoom = 0, 1, report_on_the_book.paxRoom)) AS rate1
        FROM report_on_the_book
        INNER JOIN max_biz_date ON (report_on_the_book.allotmentId = max_biz_date.allotment_id) AND (report_on_the_book.date = max_biz_date.date) AND (report_on_the_book.bizDate = max_biz_date.max_biz_date)
    ),
    adt_r AS
    (
        SELECT
            allotment_detail.date AS date,
            allotment.id AS id,
            allotment_detail.uuid_roomTypeId AS room_type_id,
            room_type.roomTypeCode AS room_type_code,
            sum(allotment_detail.maxNumOfRoom) AS room,
            sum(allotment_detail.originalMaxNumOfRoom) AS original
        FROM allotment
        INNER JOIN allotment_detail ON allotment.id = allotment_detail.allotmentId
        INNER JOIN room_type ON (allotment_detail.roomTypeId = room_type.id) AND (room_type.isPseudo = 0)
        GROUP BY
            1,
            2,
            3,
            4
    ),
    rmr AS
    (
        SELECT
            allotment_inventory_record.date AS date,
            allotment.id AS id,
            allotment_inventory_record.roomTypeId AS room_type_id,
            room_type.roomTypeCode AS room_type_code,
            sum(allotment_inventory_record.quantity) AS pickup_room
        FROM allotment
        INNER JOIN allotment_inventory_record ON allotment.uuid_id = allotment_inventory_record.allotmentId
        INNER JOIN room_type ON (allotment_inventory_record.roomTypeId = room_type.uuid_id) AND (room_type.isPseudo = 0)
        GROUP BY
            1,
            2,
            3,
            4
    )
SELECT DISTINCT
    hex(block_booking_v2.Id) AS block_id,
    pro_hotel.code AS property,
    adt_r.date AS allotment_date,
    block_booking_v2.Code AS block_code,
    block_booking_v2.Name AS block_name,
    block_booking_v2.Status AS block_status,
    block_booking_v2.FromDate AS start_date,
    block_booking_v2.ToDate AS end_date,
    room_type.roomTypeCode AS room_type,
    adt_r.original AS original,
    multiIf(block_booking_v2.Status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(adt_r.room, 0), 0) AS current,
    multiIf(block_booking_v2.Status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(rmr.pickup_room, 0), 0) AS pickup,
    multiIf(block_booking_v2.Status IN ('TENTATIVE', 'DEFINITE', 'ACTUAL'), coalesce(adt_r.room, 0) - coalesce(rmr.pickup_room, 0), 0) AS available,
    block_booking_v2.CutOffDate AS cutoff_date,
    block_booking_v2.CutOffDay AS cut_off_day,
    allotment.uuid_propertyId AS property_id,
    allotment.uuid_orgId AS organization_id,
    rc.rate_code AS rate_code,
    tp.full_name AS agent_name,
    tp.ProfileNo AS agent_code,
    cp.full_name AS company_name,
    cp.ProfileNo AS company_code,
    block_booking_v2.MarketCode AS market,
    block_booking_v2.SourceCode AS source,
    coalesce(report_on_the_book_block_max.rate1, 0) AS rate1,
    coalesce(report_on_the_book_block_max.room_rate_amount, 0) AS room_revenue,
    coalesce(report_on_the_book_block_max.total_amount, 0) AS total_revenue,
    now('Asia/Bangkok') AS processing_time
FROM block_booking_v2
INNER JOIN pro_hotel ON pro_hotel.id = binToString(block_booking_v2.PropertyId)
INNER JOIN allotment ON (block_booking_v2.Code = allotment.code) AND (pro_hotel.id = allotment.uuid_propertyId)
LEFT JOIN rc ON allotment.uuid_id = rc.allotment_id
LEFT JOIN adt_r ON allotment.id = adt_r.id
LEFT JOIN rmr ON (allotment.id = rmr.id) AND (adt_r.room_type_id = rmr.room_type_id) AND (adt_r.date = rmr.date)
LEFT JOIN room_type ON adt_r.room_type_id = room_type.uuid_id
LEFT JOIN report_on_the_book_block_max ON (binToString(block_booking_v2.Id) = report_on_the_book_block_max.allotment_id) AND (adt_r.room_type_code = report_on_the_book_block_max.room_type_code) AND (adt_r.date = report_on_the_book_block_max.date)
LEFT JOIN profile AS tp ON (tp.ProfileType = 'TravelAgent') AND (tp.Id = binToString(block_booking_v2.TravelAgentId))
LEFT JOIN profile AS cp ON (cp.ProfileType = 'Company') AND (cp.Id = binToString(block_booking_v2.CompanyId))
```

## Metadata

- **Engine:** View
- **Columns:** 28
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:29
