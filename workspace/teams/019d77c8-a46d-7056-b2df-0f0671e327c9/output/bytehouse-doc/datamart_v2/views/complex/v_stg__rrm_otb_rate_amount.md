# View: v_stg__rrm_otb_rate_amount

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__rrm_otb_rate_amount UUID '4adb50ba-7c9b-44eb-9eb6-aa6546fc9cfa'
(
    `property_id` Nullable(String),
    `rate_code` Nullable(String),
    `allotment_id` Nullable(String),
    `date` Nullable(Date32),
    `room_type_code` Nullable(String),
    `total_rev` Nullable(Float64),
    `room_rev` Nullable(Float64),
    `fb_rev` Nullable(Float64),
    `zone` String,
    `is_villa` Nullable(Int8)
)
AS WITH
    h AS
    (
        SELECT
            id AS id,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    ),
    rt AS
    (
        SELECT
            binToString_1(id) AS id,
            roomTypeCode AS room_type_code,
            roomTypeName AS room_type_name,
            isVilla AS is_villa
        FROM vp_prod_pms_rate.RoomType
    ),
    otb AS
    (
        SELECT
            propertyId AS property_id,
            ratePlanCode AS rate_plan_code,
            allotmentId AS allotment_id,
            date AS date,
            allotmentCode AS allotment_code,
            roomTypeId AS room_type_id,
            roomTypeCode AS room_type_code,
            roomRateAmount AS room_rate_amount,
            remainNumber AS remain_number,
            includePackageAmount AS include_package_amount,
            bizDate AS biz_date
        FROM vp_prod_pms_rate.ReportOnTheBook
        WHERE bizDate = today()
    ),
    otb_agg AS
    (
        SELECT DISTINCT
            otb.property_id AS property_id,
            otb.rate_plan_code AS rate_plan_code,
            otb.allotment_id AS allotment_id,
            otb.date AS date,
            otb.allotment_code AS allotment_code,
            otb.room_type_code AS room_type_code,
            rt.is_villa AS is_villa,
            otb.room_rate_amount / nullIf(otb.remain_number, 0) AS rate_amount,
            otb.include_package_amount / nullIf(otb.remain_number, 0) AS pkg
        FROM otb
        LEFT JOIN rt ON otb.room_type_id = rt.id
    ),
    otb_agg_2 AS
    (
        SELECT
            property_id,
            rate_plan_code AS rate_code,
            allotment_id,
            date,
            allotment_code,
            room_type_code,
            is_villa,
            min(rate_amount) AS rate_amount,
            min(pkg) AS pkg
        FROM otb_agg
        GROUP BY
            1,
            2,
            3,
            4,
            5,
            6,
            7
    )
SELECT
    property_id,
    rate_code,
    allotment_id,
    date,
    room_type_code,
    round(rate_amount / 1.08, 0) AS total_rev,
    round((rate_amount - pkg) / 1.08, 0) AS room_rev,
    round(pkg / 1.08, 0) AS fb_rev,
    multiIf(is_villa = 0, 'Hotel', 'Villa') AS zone,
    is_villa
FROM otb_agg_2
```

## Metadata

- **Engine:** View
- **Columns:** 10
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:49
