# View: v_rate_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_rate_detail UUID '5fe5b7e6-85e8-4f73-a875-88fc7f2743b0'
(
    `resort` Nullable(String),
    `rate_code` Nullable(String),
    `begin_date` Nullable(Date),
    `end_date` Nullable(Date32),
    `weekdays` Nullable(String),
    `room_types` String,
    `adult_1` Nullable(Decimal(38, 4)),
    `adult_2` Nullable(Decimal(38, 4)),
    `adult_3` Nullable(Decimal(38, 4)),
    `adult_4` Nullable(Decimal(38, 4)),
    `adult_5` Nullable(Decimal(38, 4)),
    `adult_6` Nullable(Decimal(38, 4)),
    `adult_e` Nullable(Decimal(38, 4)),
    `child_1` Nullable(Decimal(38, 4)),
    `child_2` Nullable(Decimal(38, 4)),
    `child_3` Nullable(Decimal(38, 4)),
    `child_4` Nullable(Decimal(38, 4)),
    `child_e` Nullable(Decimal(38, 4)),
    `p_adult_1` Nullable(Int64),
    `p_adult_2` Nullable(Int64),
    `p_adult_3` Nullable(Int64),
    `p_adult_4` Nullable(Int64),
    `p_adult_5` Nullable(Int64),
    `p_adult_6` Nullable(Int64),
    `p_adult_e` Nullable(Int64),
    `p_child_1` Nullable(Int64),
    `p_child_2` Nullable(Int64),
    `p_child_3` Nullable(Int64),
    `p_child_4` Nullable(Int64),
    `p_child_e` Nullable(Int64),
    `parent_rate_code` Nullable(String),
    `rate_modify_type` Nullable(String),
    `rate_modify_amount` Nullable(Decimal(19, 4)),
    `rate_rounding_type` Nullable(String),
    `rate_rounding_to` Nullable(Int32),
    `keep_extra_price` Nullable(String),
    `pkg_modify_type` Nullable(String),
    `pkg_modify_amount` Nullable(Decimal(10, 0)),
    `pkg_rounding_type` Nullable(String),
    `pkg_rounding_to` Nullable(Int32),
    `package` Nullable(String),
    `pkg_begin_date` Nullable(Date32),
    `pkg_end_date` Nullable(Date32),
    `pkg_weekdays` Nullable(String),
    `pkg_adult_amt` Nullable(Decimal(19, 4)),
    `pkg_child_amt` Nullable(Decimal(19, 4)),
    `pkg_adult_point` Nullable(Int32),
    `pkg_child_point` Nullable(Int32),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    property AS
    (
        SELECT
            id,
            code,
            uuid_id,
            uuid_orgId AS uuid_org_id
        FROM vp_prod_pms_rate.Property
    ),
    rate_plan AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            propertyId AS property_id,
            rateCode AS rate_code,
            uuid_ratePlanId AS uuid_rate_plan_id,
            isAdvDailyRate AS is_adv_daily_rate,
            packageModifyAmount AS package_modify_amount,
            packageModifyType AS package_modify_type,
            packageModifyRoundingType AS package_modify_rounding_type,
            packageModifyRoundingValue AS package_modify_rounding_value
        FROM vp_prod_pms_rate.RatePlan
    ),
    rate_detail_config AS
    (
        SELECT
            id,
            ratePlanId AS rate_plan_id,
            parentId AS parent_id,
            from,
            to,
            weekdays,
            baseRateModifyUnitType AS base_rate_modify_unit_type,
            baseRateModifyAmount AS base_rate_modify_amount,
            baseRateModifyRoundingType AS base_rate_modify_rounding_type,
            baseRateModifyRoundingTo AS base_rate_modify_rounding_to,
            keepInheritedExtra AS keep_inherited_extra,
            createdAt AS created_at,
            updatedAt AS updated_at
        FROM vp_prod_pms_rate.RateDetailConfig
    ),
    rate_detail_config_room_type_assignment AS
    (
        SELECT
            rateDetailConfigId AS rate_detail_config_id,
            roomTypeId AS room_type_id
        FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment
    ),
    room_type AS
    (
        SELECT
            id,
            roomTypeCode AS room_type_code
        FROM vp_prod_pms_rate.RoomType
    ),
    rate_detail_amount_config AS
    (
        SELECT
            rateDetailConfigId AS rate_detail_config_id,
            applyFor AS apply_for,
            numberOfPeople AS number_of_people,
            amount,
            point
        FROM vp_prod_pms_rate.RateDetailAmountConfig
    ),
    package_rate_plan_assignment AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            packageId AS package_id
        FROM vp_prod_pms_rate.PackageRatePlanAssignment
    ),
    package AS
    (
        SELECT
            id,
            code,
            packageType AS package_type
        FROM vp_prod_pms_rate.Package
    ),
    package_detail AS
    (
        SELECT
            packageId AS package_id,
            startDate AS start_date,
            endDate AS end_date,
            dowMon AS dow_mon,
            dowTue AS dow_tue,
            dowWed AS dow_wed,
            dowThu AS dow_thu,
            dowFri AS dow_fri,
            dowSat AS dow_sat,
            dowSun AS dow_sun,
            priceAdult AS price_adult,
            priceChild AS price_child,
            pointAdult AS point_adult,
            pointChild AS point_child
        FROM vp_prod_pms_rate.PackageDetail
    ),
    r AS
    (
        SELECT
            row_number() OVER (PARTITION BY property.code, rate_plan.rate_code, rate_plan.uuid_rate_plan_id, rate_detail_config.from, rate_detail_config.to ORDER BY rate_detail_config.updated_at DESC, rate_detail_config.created_at DESC) AS row_num,
            property.code AS code,
            rate_plan.rate_code AS rate_code,
            property.uuid_id AS property_id,
            property.uuid_org_id AS organization_id,
            rate_detail_config.from AS from,
            rate_detail_config.to AS to,
            rate_detail_config.weekdays AS weekdays,
            rate_detail_config.id AS id,
            rate_detail_config.rate_plan_id AS rate_plan_id
        FROM property
        INNER JOIN rate_plan ON (rate_plan.property_id = property.id) AND (rate_plan.is_adv_daily_rate != 1)
        INNER JOIN rate_detail_config ON rate_detail_config.rate_plan_id = rate_plan.rate_plan_id
        WHERE (1 = 1) AND (rate_detail_config.to >= today())
    ),
    r2 AS
    (
        SELECT
            row_number() OVER (PARTITION BY property.code, rate_plan.rate_code, rate_plan.uuid_rate_plan_id, rate_detail_config.from, rate_detail_config.to ORDER BY rate_detail_config.updated_at DESC, rate_detail_config.created_at DESC) AS row_num,
            property.code AS code,
            rate_plan.rate_code AS rate_code,
            rate_plan.package_modify_amount AS package_modify_amount,
            rate_plan.package_modify_type AS package_modify_type,
            rate_plan.package_modify_rounding_type AS package_modify_rounding_type,
            rate_plan.package_modify_rounding_value AS package_modify_rounding_value,
            property.uuid_id AS property_id,
            property.uuid_org_id AS organization_id,
            rate_detail_config.base_rate_modify_unit_type AS base_rate_modify_unit_type,
            rate_detail_config.base_rate_modify_amount AS base_rate_modify_amount,
            rate_detail_config.base_rate_modify_rounding_type AS base_rate_modify_rounding_type,
            rate_detail_config.base_rate_modify_rounding_to AS base_rate_modify_rounding_to,
            rate_detail_config.keep_inherited_extra AS keep_inherited_extra,
            rate_detail_config.from AS from,
            rate_detail_config.to AS to,
            rate_detail_config.weekdays AS weekdays,
            rate_detail_config.id AS id,
            rate_detail_config.rate_plan_id AS rate_plan_id,
            rate_detail_config.parent_id AS parent_id
        FROM property
        INNER JOIN rate_plan ON (rate_plan.property_id = property.id) AND (rate_plan.is_adv_daily_rate != 1)
        INNER JOIN rate_detail_config ON rate_detail_config.rate_plan_id = rate_plan.rate_plan_id
        WHERE (1 = 1) AND (rate_detail_config.to >= today())
    ),
    rdac AS
    (
        SELECT
            rate_detail_config_id AS rate_detail_config_id,
            sum(multiIf((apply_for = 1) AND (number_of_people = 1), amount, NULL)) AS adult_1,
            sum(multiIf((apply_for = 1) AND (number_of_people = 2), amount, NULL)) AS adult_2,
            sum(multiIf((apply_for = 1) AND (number_of_people = 3), amount, NULL)) AS adult_3,
            sum(multiIf((apply_for = 1) AND (number_of_people = 4), amount, NULL)) AS adult_4,
            sum(multiIf((apply_for = 1) AND (number_of_people = 5), amount, NULL)) AS adult_5,
            sum(multiIf((apply_for = 1) AND (number_of_people = 6), amount, NULL)) AS adult_6,
            sum(multiIf((apply_for = 3) AND (number_of_people = 1), amount, NULL)) AS adult_e,
            sum(multiIf((apply_for = 2) AND (number_of_people = 1), amount, NULL)) AS child_1,
            sum(multiIf((apply_for = 2) AND (number_of_people = 2), amount, NULL)) AS child_2,
            sum(multiIf((apply_for = 2) AND (number_of_people = 3), amount, NULL)) AS child_3,
            sum(multiIf((apply_for = 2) AND (number_of_people = 4), amount, NULL)) AS child_4,
            sum(multiIf((apply_for = 4) AND (number_of_people = 1), amount, NULL)) AS child_e,
            sum(multiIf((apply_for = 1) AND (number_of_people = 1), point, NULL)) AS p_adult_1,
            sum(multiIf((apply_for = 1) AND (number_of_people = 2), point, NULL)) AS p_adult_2,
            sum(multiIf((apply_for = 1) AND (number_of_people = 3), point, NULL)) AS p_adult_3,
            sum(multiIf((apply_for = 1) AND (number_of_people = 4), point, NULL)) AS p_adult_4,
            sum(multiIf((apply_for = 1) AND (number_of_people = 5), point, NULL)) AS p_adult_5,
            sum(multiIf((apply_for = 1) AND (number_of_people = 6), point, NULL)) AS p_adult_6,
            sum(multiIf((apply_for = 3) AND (number_of_people = 1), point, NULL)) AS p_adult_e,
            sum(multiIf((apply_for = 2) AND (number_of_people = 1), point, NULL)) AS p_child_1,
            sum(multiIf((apply_for = 2) AND (number_of_people = 2), point, NULL)) AS p_child_2,
            sum(multiIf((apply_for = 2) AND (number_of_people = 3), point, NULL)) AS p_child_3,
            sum(multiIf((apply_for = 2) AND (number_of_people = 4), point, NULL)) AS p_child_4,
            sum(multiIf((apply_for = 4) AND (number_of_people = 1), point, NULL)) AS p_child_e
        FROM rate_detail_amount_config
        GROUP BY 1
    ),
    pkg AS
    (
        SELECT
            package_rate_plan_assignment.rate_plan_id AS rate_plan_id,
            package.code AS package,
            package_detail.start_date AS pkg_begin_date,
            package_detail.end_date AS pkg_end_date,
            concat(multiIf(package_detail.dow_mon = 1, '1,', NULL), multiIf(package_detail.dow_tue = 1, '2,', NULL), multiIf(package_detail.dow_wed = 1, '3,', NULL), multiIf(package_detail.dow_thu = 1, '4,', NULL), multiIf(package_detail.dow_fri = 1, '5,', NULL), multiIf(package_detail.dow_sat = 1, '6,', NULL), multiIf(package_detail.dow_sun = 1, '7', NULL)) AS pkg_weekdays,
            package_detail.price_adult AS pkg_adult_amt,
            package_detail.price_child AS pkg_child_amt,
            package_detail.point_adult AS pkg_adult_point,
            package_detail.point_child AS pkg_child_point
        FROM package_rate_plan_assignment
        INNER JOIN package ON (package.id = package_rate_plan_assignment.package_id) AND (package.package_type = 'INCLUDE')
        INNER JOIN package_detail ON package_detail.package_id = package.id
    ),
    f1 AS
    (
        SELECT
            r.code AS resort,
            r.rate_code AS rate_code,
            toDate(r.from) AS begin_date,
            r.to AS end_date,
            r.weekdays AS weekdays,
            room_type.room_type_code AS room_types,
            rdac.adult_1 AS adult_1,
            rdac.adult_2 AS adult_2,
            rdac.adult_3 AS adult_3,
            rdac.adult_4 AS adult_4,
            rdac.adult_5 AS adult_5,
            rdac.adult_6 AS adult_6,
            rdac.adult_e AS adult_e,
            rdac.child_1 AS child_1,
            rdac.child_2 AS child_2,
            rdac.child_3 AS child_3,
            rdac.child_4 AS child_4,
            rdac.child_e AS child_e,
            rdac.p_adult_1 AS p_adult_1,
            rdac.p_adult_2 AS p_adult_2,
            rdac.p_adult_3 AS p_adult_3,
            rdac.p_adult_4 AS p_adult_4,
            rdac.p_adult_5 AS p_adult_5,
            rdac.p_adult_6 AS p_adult_6,
            rdac.p_adult_e AS p_adult_e,
            rdac.p_child_1 AS p_child_1,
            rdac.p_child_2 AS p_child_2,
            rdac.p_child_3 AS p_child_3,
            rdac.p_child_4 AS p_child_4,
            rdac.p_child_e AS p_child_e,
            NULL AS parent_rate_code,
            NULL AS rate_modify_type,
            NULL AS rate_modify_amount,
            NULL AS rate_rounding_type,
            NULL AS rate_rounding_to,
            NULL AS keep_extra_price,
            NULL AS pkg_modify_type,
            NULL AS pkg_modify_amount,
            NULL AS pkg_rounding_type,
            NULL AS pkg_rounding_to,
            pkg.package AS package,
            pkg.pkg_begin_date AS pkg_begin_date,
            pkg.pkg_end_date AS pkg_end_date,
            pkg.pkg_weekdays AS pkg_weekdays,
            pkg.pkg_adult_amt AS pkg_adult_amt,
            pkg.pkg_child_amt AS pkg_child_amt,
            pkg.pkg_adult_point AS pkg_adult_point,
            pkg.pkg_child_point AS pkg_child_point,
            r.property_id AS property_id,
            r.organization_id AS organization_id,
            now('Asia/Bangkok') AS processing_time
        FROM r
        INNER JOIN rate_detail_config_room_type_assignment ON rate_detail_config_room_type_assignment.rate_detail_config_id = r.id
        INNER JOIN room_type ON rate_detail_config_room_type_assignment.room_type_id = room_type.id
        INNER JOIN rdac ON rdac.rate_detail_config_id = r.id
        LEFT JOIN pkg ON (r.rate_plan_id = pkg.rate_plan_id) AND (pkg.pkg_begin_date <= r.to) AND (pkg.pkg_end_date >= r.from)
    ),
    f2 AS
    (
        SELECT
            r2.code AS resort,
            r2.rate_code AS rate_code,
            toDate(r2.from) AS begin_date,
            r2.to AS end_date,
            r2.weekdays AS weekdays,
            room_type.room_type_code AS room_types,
            NULL AS adult_1,
            NULL AS adult_2,
            NULL AS adult_3,
            NULL AS adult_4,
            NULL AS adult_5,
            NULL AS adult_6,
            NULL AS adult_e,
            NULL AS child_1,
            NULL AS child_2,
            NULL AS child_3,
            NULL AS child_4,
            NULL AS child_e,
            NULL AS p_adult_1,
            NULL AS p_adult_2,
            NULL AS p_adult_3,
            NULL AS p_adult_4,
            NULL AS p_adult_5,
            NULL AS p_adult_6,
            NULL AS p_adult_e,
            NULL AS p_child_1,
            NULL AS p_child_2,
            NULL AS p_child_3,
            NULL AS p_child_4,
            NULL AS p_child_e,
            rate_plan.rate_code AS parent_rate_code,
            multiIf(CAST(coalesce(r2.base_rate_modify_unit_type, 0), 'int') = 0, 'PERCENTAGE', 'FLAT') AS rate_modify_type,
            r2.base_rate_modify_amount AS rate_modify_amount,
            caseWithExpression(CAST(coalesce(r2.base_rate_modify_rounding_type, 0), 'int'), 0, 'NONE', 1, 'UP', 2, 'DOWN', 3, 'MROUND', 4, 'MROUND_UP', 5, 'MROUND_DOWN', 'INVALID') AS rate_rounding_type,
            r2.base_rate_modify_rounding_to AS rate_rounding_to,
            multiIf(r2.keep_inherited_extra = 0, 'FALSE', 'TRUE') AS keep_extra_price,
            multiIf(r2.package_modify_type = 'PERCENTAGE', 'PERCENTAGE', 'FLAT') AS pkg_modify_type,
            r2.package_modify_amount AS pkg_modify_amount,
            r2.package_modify_rounding_type AS pkg_rounding_type,
            r2.package_modify_rounding_value AS pkg_rounding_to,
            pkg.package AS package,
            pkg.pkg_begin_date AS pkg_begin_date,
            pkg.pkg_end_date AS pkg_end_date,
            pkg.pkg_weekdays AS pkg_weekdays,
            pkg.pkg_adult_amt AS pkg_adult_amt,
            pkg.pkg_child_amt AS pkg_child_amt,
            pkg.pkg_adult_point AS pkg_adult_point,
            pkg.pkg_child_point AS pkg_child_point,
            r2.property_id AS property_id,
            r2.organization_id AS organization_id,
            now('Asia/Bangkok') AS processing_time
        FROM r2
        INNER JOIN rate_detail_config_room_type_assignment ON rate_detail_config_room_type_assignment.rate_detail_config_id = r2.id
        INNER JOIN rate_plan ON r2.parent_id = rate_plan.rate_plan_id
        INNER JOIN room_type ON rate_detail_config_room_type_assignment.room_type_id = room_type.id
        LEFT JOIN pkg ON (r2.rate_plan_id = pkg.rate_plan_id) AND (pkg.pkg_begin_date <= r2.to) AND (pkg.pkg_end_date >= r2.from)
    )
SELECT *
FROM f1
UNION ALL
WITH
    property AS
    (
        SELECT
            id,
            code,
            uuid_id,
            uuid_orgId AS uuid_org_id
        FROM vp_prod_pms_rate.Property
    ),
    rate_plan AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            propertyId AS property_id,
            rateCode AS rate_code,
            uuid_ratePlanId AS uuid_rate_plan_id,
            isAdvDailyRate AS is_adv_daily_rate,
            packageModifyAmount AS package_modify_amount,
            packageModifyType AS package_modify_type,
            packageModifyRoundingType AS package_modify_rounding_type,
            packageModifyRoundingValue AS package_modify_rounding_value
        FROM vp_prod_pms_rate.RatePlan
    ),
    rate_detail_config AS
    (
        SELECT
            id,
            ratePlanId AS rate_plan_id,
            parentId AS parent_id,
            from,
            to,
            weekdays,
            baseRateModifyUnitType AS base_rate_modify_unit_type,
            baseRateModifyAmount AS base_rate_modify_amount,
            baseRateModifyRoundingType AS base_rate_modify_rounding_type,
            baseRateModifyRoundingTo AS base_rate_modify_rounding_to,
            keepInheritedExtra AS keep_inherited_extra,
            createdAt AS created_at,
            updatedAt AS updated_at
        FROM vp_prod_pms_rate.RateDetailConfig
    ),
    rate_detail_config_room_type_assignment AS
    (
        SELECT
            rateDetailConfigId AS rate_detail_config_id,
            roomTypeId AS room_type_id
        FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment
    ),
    room_type AS
    (
        SELECT
            id,
            roomTypeCode AS room_type_code
        FROM vp_prod_pms_rate.RoomType
    ),
    rate_detail_amount_config AS
    (
        SELECT
            rateDetailConfigId AS rate_detail_config_id,
            applyFor AS apply_for,
            numberOfPeople AS number_of_people,
            amount,
            point
        FROM vp_prod_pms_rate.RateDetailAmountConfig
    ),
    package_rate_plan_assignment AS
    (
        SELECT
            ratePlanId AS rate_plan_id,
            packageId AS package_id
        FROM vp_prod_pms_rate.PackageRatePlanAssignment
    ),
    package AS
    (
        SELECT
            id,
            code,
            packageType AS package_type
        FROM vp_prod_pms_rate.Package
    ),
    package_detail AS
    (
        SELECT
            packageId AS package_id,
            startDate AS start_date,
            endDate AS end_date,
            dowMon AS dow_mon,
            dowTue AS dow_tue,
            dowWed AS dow_wed,
            dowThu AS dow_thu,
            dowFri AS dow_fri,
            dowSat AS dow_sat,
            dowSun AS dow_sun,
            priceAdult AS price_adult,
            priceChild AS price_child,
            pointAdult AS point_adult,
            pointChild AS point_child
        FROM vp_prod_pms_rate.PackageDetail
    ),
    r AS
    (
        SELECT
            row_number() OVER (PARTITION BY property.code, rate_plan.rate_code, rate_plan.uuid_rate_plan_id, rate_detail_config.from, rate_detail_config.to ORDER BY rate_detail_config.updated_at DESC, rate_detail_config.created_at DESC) AS row_num,
            property.code AS code,
            rate_plan.rate_code AS rate_code,
            property.uuid_id AS property_id,
            property.uuid_org_id AS organization_id,
            rate_detail_config.from AS from,
            rate_detail_config.to AS to,
            rate_detail_config.weekdays AS weekdays,
            rate_detail_config.id AS id,
            rate_detail_config.rate_plan_id AS rate_plan_id
        FROM property
        INNER JOIN rate_plan ON (rate_plan.property_id = property.id) AND (rate_plan.is_adv_daily_rate != 1)
        INNER JOIN rate_detail_config ON rate_detail_config.rate_plan_id = rate_plan.rate_plan_id
        WHERE (1 = 1) AND (rate_detail_config.to >= today())
    ),
    r2 AS
    (
        SELECT
            row_number() OVER (PARTITION BY property.code, rate_plan.rate_code, rate_plan.uuid_rate_plan_id, rate_detail_config.from, rate_detail_config.to ORDER BY rate_detail_config.updated_at DESC, rate_detail_config.created_at DESC) AS row_num,
            property.code AS code,
            rate_plan.rate_code AS rate_code,
            rate_plan.package_modify_amount AS package_modify_amount,
            rate_plan.package_modify_type AS package_modify_type,
            rate_plan.package_modify_rounding_type AS package_modify_rounding_type,
            rate_plan.package_modify_rounding_value AS package_modify_rounding_value,
            property.uuid_id AS property_id,
            property.uuid_org_id AS organization_id,
            rate_detail_config.base_rate_modify_unit_type AS base_rate_modify_unit_type,
            rate_detail_config.base_rate_modify_amount AS base_rate_modify_amount,
            rate_detail_config.base_rate_modify_rounding_type AS base_rate_modify_rounding_type,
            rate_detail_config.base_rate_modify_rounding_to AS base_rate_modify_rounding_to,
            rate_detail_config.keep_inherited_extra AS keep_inherited_extra,
            rate_detail_config.from AS from,
            rate_detail_config.to AS to,
            rate_detail_config.weekdays AS weekdays,
            rate_detail_config.id AS id,
            rate_detail_config.rate_plan_id AS rate_plan_id,
            rate_detail_config.parent_id AS parent_id
        FROM property
        INNER JOIN rate_plan ON (rate_plan.property_id = property.id) AND (rate_plan.is_adv_daily_rate != 1)
        INNER JOIN rate_detail_config ON rate_detail_config.rate_plan_id = rate_plan.rate_plan_id
        WHERE (1 = 1) AND (rate_detail_config.to >= today())
    ),
    rdac AS
    (
        SELECT
            rate_detail_config_id AS rate_detail_config_id,
            sum(multiIf((apply_for = 1) AND (number_of_people = 1), amount, NULL)) AS adult_1,
            sum(multiIf((apply_for = 1) AND (number_of_people = 2), amount, NULL)) AS adult_2,
            sum(multiIf((apply_for = 1) AND (number_of_people = 3), amount, NULL)) AS adult_3,
            sum(multiIf((apply_for = 1) AND (number_of_people = 4), amount, NULL)) AS adult_4,
            sum(multiIf((apply_for = 1) AND (number_of_people = 5), amount, NULL)) AS adult_5,
            sum(multiIf((apply_for = 1) AND (number_of_people = 6), amount, NULL)) AS adult_6,
            sum(multiIf((apply_for = 3) AND (number_of_people = 1), amount, NULL)) AS adult_e,
            sum(multiIf((apply_for = 2) AND (number_of_people = 1), amount, NULL)) AS child_1,
            sum(multiIf((apply_for = 2) AND (number_of_people = 2), amount, NULL)) AS child_2,
            sum(multiIf((apply_for = 2) AND (number_of_people = 3), amount, NULL)) AS child_3,
            sum(multiIf((apply_for = 2) AND (number_of_people = 4), amount, NULL)) AS child_4,
            sum(multiIf((apply_for = 4) AND (number_of_people = 1), amount, NULL)) AS child_e,
            sum(multiIf((apply_for = 1) AND (number_of_people = 1), point, NULL)) AS p_adult_1,
            sum(multiIf((apply_for = 1) AND (number_of_people = 2), point, NULL)) AS p_adult_2,
            sum(multiIf((apply_for = 1) AND (number_of_people = 3), point, NULL)) AS p_adult_3,
            sum(multiIf((apply_for = 1) AND (number_of_people = 4), point, NULL)) AS p_adult_4,
            sum(multiIf((apply_for = 1) AND (number_of_people = 5), point, NULL)) AS p_adult_5,
            sum(multiIf((apply_for = 1) AND (number_of_people = 6), point, NULL)) AS p_adult_6,
            sum(multiIf((apply_for = 3) AND (number_of_people = 1), point, NULL)) AS p_adult_e,
            sum(multiIf((apply_for = 2) AND (number_of_people = 1), point, NULL)) AS p_child_1,
            sum(multiIf((apply_for = 2) AND (number_of_people = 2), point, NULL)) AS p_child_2,
            sum(multiIf((apply_for = 2) AND (number_of_people = 3), point, NULL)) AS p_child_3,
            sum(multiIf((apply_for = 2) AND (number_of_people = 4), point, NULL)) AS p_child_4,
            sum(multiIf((apply_for = 4) AND (number_of_people = 1), point, NULL)) AS p_child_e
        FROM rate_detail_amount_config
        GROUP BY 1
    ),
    pkg AS
    (
        SELECT
            package_rate_plan_assignment.rate_plan_id AS rate_plan_id,
            package.code AS package,
            package_detail.start_date AS pkg_begin_date,
            package_detail.end_date AS pkg_end_date,
            concat(multiIf(package_detail.dow_mon = 1, '1,', NULL), multiIf(package_detail.dow_tue = 1, '2,', NULL), multiIf(package_detail.dow_wed = 1, '3,', NULL), multiIf(package_detail.dow_thu = 1, '4,', NULL), multiIf(package_detail.dow_fri = 1, '5,', NULL), multiIf(package_detail.dow_sat = 1, '6,', NULL), multiIf(package_detail.dow_sun = 1, '7', NULL)) AS pkg_weekdays,
            package_detail.price_adult AS pkg_adult_amt,
            package_detail.price_child AS pkg_child_amt,
            package_detail.point_adult AS pkg_adult_point,
            package_detail.point_child AS pkg_child_point
        FROM package_rate_plan_assignment
        INNER JOIN package ON (package.id = package_rate_plan_assignment.package_id) AND (package.package_type = 'INCLUDE')
        INNER JOIN package_detail ON package_detail.package_id = package.id
    ),
    f1 AS
    (
        SELECT
            r.code AS resort,
            r.rate_code AS rate_code,
            toDate(r.from) AS begin_date,
            r.to AS end_date,
            r.weekdays AS weekdays,
            room_type.room_type_code AS room_types,
            rdac.adult_1 AS adult_1,
            rdac.adult_2 AS adult_2,
            rdac.adult_3 AS adult_3,
            rdac.adult_4 AS adult_4,
            rdac.adult_5 AS adult_5,
            rdac.adult_6 AS adult_6,
            rdac.adult_e AS adult_e,
            rdac.child_1 AS child_1,
            rdac.child_2 AS child_2,
            rdac.child_3 AS child_3,
            rdac.child_4 AS child_4,
            rdac.child_e AS child_e,
            rdac.p_adult_1 AS p_adult_1,
            rdac.p_adult_2 AS p_adult_2,
            rdac.p_adult_3 AS p_adult_3,
            rdac.p_adult_4 AS p_adult_4,
            rdac.p_adult_5 AS p_adult_5,
            rdac.p_adult_6 AS p_adult_6,
            rdac.p_adult_e AS p_adult_e,
            rdac.p_child_1 AS p_child_1,
            rdac.p_child_2 AS p_child_2,
            rdac.p_child_3 AS p_child_3,
            rdac.p_child_4 AS p_child_4,
            rdac.p_child_e AS p_child_e,
            NULL AS parent_rate_code,
            NULL AS rate_modify_type,
            NULL AS rate_modify_amount,
            NULL AS rate_rounding_type,
            NULL AS rate_rounding_to,
            NULL AS keep_extra_price,
            NULL AS pkg_modify_type,
            NULL AS pkg_modify_amount,
            NULL AS pkg_rounding_type,
            NULL AS pkg_rounding_to,
            pkg.package AS package,
            pkg.pkg_begin_date AS pkg_begin_date,
            pkg.pkg_end_date AS pkg_end_date,
            pkg.pkg_weekdays AS pkg_weekdays,
            pkg.pkg_adult_amt AS pkg_adult_amt,
            pkg.pkg_child_amt AS pkg_child_amt,
            pkg.pkg_adult_point AS pkg_adult_point,
            pkg.pkg_child_point AS pkg_child_point,
            r.property_id AS property_id,
            r.organization_id AS organization_id,
            now('Asia/Bangkok') AS processing_time
        FROM r
        INNER JOIN rate_detail_config_room_type_assignment ON rate_detail_config_room_type_assignment.rate_detail_config_id = r.id
        INNER JOIN room_type ON rate_detail_config_room_type_assignment.room_type_id = room_type.id
        INNER JOIN rdac ON rdac.rate_detail_config_id = r.id
        LEFT JOIN pkg ON (r.rate_plan_id = pkg.rate_plan_id) AND (pkg.pkg_begin_date <= r.to) AND (pkg.pkg_end_date >= r.from)
    ),
    f2 AS
    (
        SELECT
            r2.code AS resort,
            r2.rate_code AS rate_code,
            toDate(r2.from) AS begin_date,
            r2.to AS end_date,
            r2.weekdays AS weekdays,
            room_type.room_type_code AS room_types,
            NULL AS adult_1,
            NULL AS adult_2,
            NULL AS adult_3,
            NULL AS adult_4,
            NULL AS adult_5,
            NULL AS adult_6,
            NULL AS adult_e,
            NULL AS child_1,
            NULL AS child_2,
            NULL AS child_3,
            NULL AS child_4,
            NULL AS child_e,
            NULL AS p_adult_1,
            NULL AS p_adult_2,
            NULL AS p_adult_3,
            NULL AS p_adult_4,
            NULL AS p_adult_5,
            NULL AS p_adult_6,
            NULL AS p_adult_e,
            NULL AS p_child_1,
            NULL AS p_child_2,
            NULL AS p_child_3,
            NULL AS p_child_4,
            NULL AS p_child_e,
            rate_plan.rate_code AS parent_rate_code,
            multiIf(CAST(coalesce(r2.base_rate_modify_unit_type, 0), 'int') = 0, 'PERCENTAGE', 'FLAT') AS rate_modify_type,
            r2.base_rate_modify_amount AS rate_modify_amount,
            caseWithExpression(CAST(coalesce(r2.base_rate_modify_rounding_type, 0), 'int'), 0, 'NONE', 1, 'UP', 2, 'DOWN', 3, 'MROUND', 4, 'MROUND_UP', 5, 'MROUND_DOWN', 'INVALID') AS rate_rounding_type,
            r2.base_rate_modify_rounding_to AS rate_rounding_to,
            multiIf(r2.keep_inherited_extra = 0, 'FALSE', 'TRUE') AS keep_extra_price,
            multiIf(r2.package_modify_type = 'PERCENTAGE', 'PERCENTAGE', 'FLAT') AS pkg_modify_type,
            r2.package_modify_amount AS pkg_modify_amount,
            r2.package_modify_rounding_type AS pkg_rounding_type,
            r2.package_modify_rounding_value AS pkg_rounding_to,
            pkg.package AS package,
            pkg.pkg_begin_date AS pkg_begin_date,
            pkg.pkg_end_date AS pkg_end_date,
            pkg.pkg_weekdays AS pkg_weekdays,
            pkg.pkg_adult_amt AS pkg_adult_amt,
            pkg.pkg_child_amt AS pkg_child_amt,
            pkg.pkg_adult_point AS pkg_adult_point,
            pkg.pkg_child_point AS pkg_child_point,
            r2.property_id AS property_id,
            r2.organization_id AS organization_id,
            now('Asia/Bangkok') AS processing_time
        FROM r2
        INNER JOIN rate_detail_config_room_type_assignment ON rate_detail_config_room_type_assignment.rate_detail_config_id = r2.id
        INNER JOIN rate_plan ON r2.parent_id = rate_plan.rate_plan_id
        INNER JOIN room_type ON rate_detail_config_room_type_assignment.room_type_id = room_type.id
        LEFT JOIN pkg ON (r2.rate_plan_id = pkg.rate_plan_id) AND (pkg.pkg_begin_date <= r2.to) AND (pkg.pkg_end_date >= r2.from)
    )
SELECT *
FROM f2
```

## Metadata

- **Engine:** View
- **Columns:** 51
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:44
