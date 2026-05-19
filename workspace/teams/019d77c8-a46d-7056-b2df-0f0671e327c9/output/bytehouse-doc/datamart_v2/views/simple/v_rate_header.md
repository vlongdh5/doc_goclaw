# View: v_rate_header

## DDL

```sql
CREATE VIEW datamart_v2.v_rate_header UUID '0e20d422-980d-453b-a4e3-bc60701c8827'
(
    `property_code` Nullable(String),
    `rate_code` Nullable(String),
    `property_id` Nullable(String),
    `rate_name` Nullable(String),
    `rate_type` String,
    `last_generate_time` Nullable(DateTime64(3)),
    `begin_sell_date` Nullable(DateTime64(3)),
    `end_sell_date` Nullable(DateTime64(3)),
    `day_use` Nullable(String),
    `market_code` String,
    `source_code` String,
    `min_los` Nullable(Int32),
    `max_los` Nullable(Int32),
    `min_adv` Nullable(Int32),
    `max_adv` Nullable(Int32),
    `cancellation_policy` String,
    `parent_rate` String,
    `package_codes` String,
    `room_types` Nullable(String)
)
AS SELECT
    P.code AS property_code,
    RP.rateCode AS rate_code,
    binToString_1(RP.propertyId) AS property_id,
    RP.name AS rate_name,
    multiIf(RP.isAdvDailyBaseRate = 1, 'Base Rate', RP.isAdvDailyRate = 1, 'Advanced Daily Rate', 'Normal Rate') AS rate_type,
    RP.lastGenerateTime + toIntervalHour(7) AS last_generate_time,
    RP.beginSellDate AS begin_sell_date,
    RP.endSellDate AS end_sell_date,
    multiIf(RP.dayUse = 1, 'TRUE', RP.dayUse = 0, 'FALSE', NULL) AS day_use,
    coalesce(M.code, '') AS market_code,
    coalesce(S.code, '') AS source_code,
    RP.minLos AS min_los,
    RP.maxLos AS max_los,
    RP.minAdvanceBooking AS min_adv,
    RP.maxAdvanceBooking AS max_adv,
    coalesce(CP.code, '') AS cancellation_policy,
    coalesce(PRP.rateCode, '') AS parent_rate,
    coalesce(pkg.package_codes, '') AS package_codes,
    arrayStringConcat(groupArray(RT.roomTypeCode), ',') AS room_types
FROM vp_prod_pms_rate.RatePlan AS RP
LEFT JOIN vp_prod_pms_rate.Market AS M ON RP.uuid_marketId = M.id
LEFT JOIN vp_prod_pms_rate.Source AS S ON RP.uuid_sourceId = S.id
LEFT JOIN vp_prod_pms_rate.CancelPolicy AS CP ON RP.cancelPolicyId = CP.id
LEFT JOIN vp_prod_pms_rate.RatePlan AS PRP ON RP.parentId = PRP.ratePlanId
LEFT JOIN vp_prod_pms_rate.RatePlanRoomTypeAssignment AS RPRTA ON RP.ratePlanId = RPRTA.ratePlanId
LEFT JOIN vp_prod_pms_rate.RoomType AS RT ON RPRTA.roomTypeId = RT.id
LEFT JOIN
(
    SELECT
        pra.ratePlanId AS ratePlanId,
        arrayStringConcat(groupArray(p.code), ',') AS package_codes
    FROM vp_prod_pms_rate.PackageRatePlanAssignment AS pra
    INNER JOIN vp_prod_pms_rate.Package AS p ON p.id = pra.packageId
    GROUP BY 1
) AS pkg ON RP.ratePlanId = pkg.ratePlanId
LEFT JOIN vp_prod_pms_rate.Property AS P ON RP.propertyId = P.id
WHERE 1 = 1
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
    18
ORDER BY
    1 ASC,
    2 ASC
```

## Metadata

- **Engine:** View
- **Columns:** 19
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:44
