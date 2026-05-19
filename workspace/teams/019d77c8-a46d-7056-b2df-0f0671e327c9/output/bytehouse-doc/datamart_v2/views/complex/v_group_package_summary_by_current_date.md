# View: v_group_package_summary_by_current_date

## DDL

```sql
CREATE VIEW datamart_v2.v_group_package_summary_by_current_date UUID '2e4be098-c8e0-4b8a-b9b2-2fe022d1373d'
(
    `date` Nullable(Date32),
    `id` FixedString(16),
    `pax_room` Int64,
    `uuid_id` Nullable(String),
    `property_id` Nullable(String),
    `uuid_room_type_id` Nullable(String),
    `room_type_code` String,
    `quantity` Int16,
    `pickup` Int64,
    `organization_id` Nullable(String),
    `breakfast` Int64,
    `lunch` Int64,
    `dinner` Int64,
    `vap` Int64,
    `saf` Int64,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    allotment AS
    (
        SELECT
            id,
            uuid_id AS uuid_id,
            uuid_propertyId AS uuid_property_id,
            paxRoom AS pax_room,
            allotmentType AS allotment_type,
            status
        FROM vp_prod_pms_rate.Allotment
        WHERE 1 AND (excludeProperty(binToString_1(propertyId)) = 1)
    ),
    allotment_detail AS
    (
        SELECT
            allotmentId AS allotment_id,
            date,
            uuid_roomTypeId AS uuid_room_type_id,
            maxNumOfRoom AS max_num_of_room
        FROM vp_prod_pms_rate.AllotmentDetail
    ),
    allotment_inventory_record AS
    (
        SELECT
            allotmentId AS allotment_id,
            date,
            roomTypeId AS room_type_id,
            quantity
        FROM vp_prod_pms_rate.AllotmentInventoryRecord
    ),
    room_type AS
    (
        SELECT
            uuid_id AS uuid_id,
            roomTypeCode AS room_type_code,
            isPseudo AS is_pseudo
        FROM vp_prod_pms_rate.RoomType
        WHERE 1 AND (excludeProperty(binToString_1(propertyId)) = 1)
    ),
    allotment_rate_plan AS
    (
        SELECT
            allotmentId AS allotment_id,
            ratePlanId AS rate_plan_id,
            isPrimaryRate AS is_primary_rate
        FROM vp_prod_pms_rate.AllotmentRatePlan
        WHERE 1 AND (excludeProperty(binToString_1(propertyId)) = 1)
    ),
    package_rate_plan_assignment AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            packageId AS package_id
        FROM vp_prod_pms_rate.PackageRatePlanAssignment
        WHERE 1 AND (excludeProperty(binToString_1(propertyId)) = 1)
    ),
    rate_plan AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            uuid_orgId AS uuid_org_id
        FROM vp_prod_pms_rate.RatePlan
        WHERE 1 AND (excludeProperty(binToString_1(propertyId)) = 1)
    ),
    package AS
    (
        SELECT
            id,
            code,
            isBreakfast AS is_breakfast,
            isLunch AS is_lunch,
            isDinner AS is_dinner,
            calculationRule AS calculation_rule,
            status
        FROM vp_prod_pms_rate.Package
        WHERE 1 AND (excludeProperty(binToString_1(propertyId)) = 1)
    ),
    rmr AS
    (
        SELECT
            allotment_inventory_record.date AS date,
            allotment.id AS id,
            allotment_inventory_record.room_type_id AS room_type_id,
            sum(allotment_inventory_record.quantity) AS pickup_room
        FROM allotment
        INNER JOIN allotment_inventory_record ON allotment.uuid_id = allotment_inventory_record.allotment_id
        INNER JOIN room_type ON (allotment_inventory_record.room_type_id = room_type.uuid_id) AND (room_type.is_pseudo = 0)
        GROUP BY
            1,
            2,
            3
    )
SELECT
    allotment_detail.date AS date,
    allotment.id AS id,
    coalesce(toInt64(allotment.pax_room), 2) AS pax_room,
    allotment.uuid_id AS uuid_id,
    allotment.uuid_property_id AS property_id,
    allotment_detail.uuid_room_type_id AS uuid_room_type_id,
    room_type.room_type_code AS room_type_code,
    coalesce(allotment_detail.max_num_of_room, 0) AS quantity,
    coalesce(rmr.pickup_room, 0) AS pickup,
    rate_plan.uuid_org_id AS organization_id,
    sum(multiIf((package.is_breakfast = 1) AND (package.calculation_rule IN ('PER_ADULT', 'PER_PERSON')), coalesce(allotment_detail.max_num_of_room, 0) - coalesce(rmr.pickup_room, 0), 0)) AS breakfast,
    sum(multiIf((package.is_lunch = 1) AND (package.calculation_rule IN ('PER_ADULT', 'PER_PERSON')), coalesce(allotment_detail.max_num_of_room, 0) - coalesce(rmr.pickup_room, 0), 0)) AS lunch,
    sum(multiIf((package.is_dinner = 1) AND (package.calculation_rule IN ('PER_ADULT', 'PER_PERSON')), coalesce(allotment_detail.max_num_of_room, 0) - coalesce(rmr.pickup_room, 0), 0)) AS dinner,
    sum(multiIf((package.code LIKE 'VAP%') AND (package.calculation_rule IN ('PER_ADULT', 'PER_PERSON')), coalesce(allotment_detail.max_num_of_room, 0) - coalesce(rmr.pickup_room, 0), 0)) AS vap,
    sum(multiIf((package.code LIKE 'SAF%') AND (package.calculation_rule IN ('PER_ADULT', 'PER_PERSON')), coalesce(allotment_detail.max_num_of_room, 0) - coalesce(rmr.pickup_room, 0), 0)) AS saf,
    now('Asia/Bangkok') AS processing_time
FROM allotment
INNER JOIN allotment_detail ON (allotment.id = allotment_detail.allotment_id) AND ((allotment.allotment_type = 1) OR ((allotment.allotment_type = 2) AND (coalesce(allotment.status, 0) IN (2, 3, 6)))) AND (allotment_detail.date >= (today() - toIntervalDay(2)))
INNER JOIN room_type ON (allotment_detail.uuid_room_type_id = room_type.uuid_id) AND (room_type.is_pseudo = 0)
LEFT JOIN rmr ON (allotment.id = rmr.id) AND (allotment_detail.uuid_room_type_id = rmr.room_type_id) AND (allotment_detail.date = rmr.date)
LEFT JOIN allotment_rate_plan ON (allotment.id = allotment_rate_plan.allotment_id) AND (allotment_rate_plan.is_primary_rate = 1)
LEFT JOIN rate_plan ON allotment_rate_plan.rate_plan_id = rate_plan.rate_plan_id
LEFT JOIN package_rate_plan_assignment ON rate_plan.rate_plan_id = package_rate_plan_assignment.rate_plan_id
LEFT JOIN package ON (package_rate_plan_assignment.package_id = package.id) AND (package.status = 1)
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
    10
```

## Metadata

- **Engine:** View
- **Columns:** 16
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:32
