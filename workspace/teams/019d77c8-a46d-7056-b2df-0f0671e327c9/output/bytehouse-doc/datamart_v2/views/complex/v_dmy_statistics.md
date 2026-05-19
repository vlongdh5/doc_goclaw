# View: v_dmy_statistics

## DDL

```sql
CREATE VIEW datamart_v2.v_dmy_statistics UUID '6394eec4-c269-428e-8355-2d54d77531eb'
(
    `business_date` Date,
    `market_code` String,
    `market_description` String,
    `property_id` String,
    `organization_id` Nullable(String),
    `resort` Nullable(String),
    `total_rooms` Nullable(Int32),
    `day_stay_rooms` Nullable(UInt64),
    `mtd_stay_rooms` Nullable(UInt64),
    `ytd_stay_rooms` Nullable(UInt64),
    `day_room_revenue` Nullable(Decimal(38, 2)),
    `mtd_room_revenue` Nullable(Decimal(38, 2)),
    `ytd_room_revenue` Nullable(Decimal(38, 2)),
    `day_prs` Nullable(UInt64),
    `mtd_prs` Nullable(UInt64),
    `ytd_prs` Nullable(UInt64),
    `day_adr` Nullable(Decimal(38, 2)),
    `mtd_adr` Nullable(Decimal(38, 2)),
    `ytd_adr` Nullable(Decimal(38, 2)),
    `day_occ_rate` Nullable(Float64),
    `mtd_occ_rate` Nullable(Float64),
    `ytd_occ_rate` Nullable(Float64),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    v_reservation_stat AS
    (
        SELECT
            organization_id,
            property_id,
            resort,
            market_code,
            market_description,
            business_date,
            total_rooms,
            room_revenue,
            stay_rooms,
            stay_persons
        FROM datamart_v2.v_reservation_stat
    ),
    v_reservation_stat_1 AS
    (
        SELECT DISTINCT
            organization_id,
            property_id,
            resort,
            coalesce(market_code, '') AS market_code,
            coalesce(market_description, '') AS market_description
        FROM v_reservation_stat
    ),
    dim AS
    (
        SELECT
            day AS business_date,
            v.organization_id AS organization_id,
            v.property_id AS property_id,
            v.resort AS resort,
            v.market_code AS market_code,
            v.market_description AS market_description
        FROM
        (
            SELECT toDate('2022-01-01') + number AS day
            FROM numbers(dateDiff('day', toDate('2022-01-01'), today()) + 1)
        ) AS dates
        CROSS JOIN v_reservation_stat_1 AS v
    ),
    day AS
    (
        SELECT
            organization_id,
            property_id,
            resort,
            business_date,
            market_code,
            market_description,
            total_rooms,
            sum(room_revenue) AS day_room_revenue,
            sum(stay_rooms) AS day_stay_rooms,
            sum(stay_persons) AS day_stay_persons
        FROM v_reservation_stat
        GROUP BY
            1,
            2,
            3,
            4,
            5,
            6,
            7
    ),
    v_reservation_stat_2 AS
    (
        SELECT DISTINCT
            business_date,
            property_id,
            total_rooms
        FROM v_reservation_stat
    ),
    fact AS
    (
        SELECT
            toDate(dim.business_date) AS business_date,
            dim.market_code AS market_code,
            dim.market_description AS market_description,
            dim.property_id AS property_id,
            dim.organization_id AS organization_id,
            dim.resort AS resort,
            t.total_rooms AS total_rooms,
            day.day_stay_rooms AS day_stay_rooms,
            sum(day.day_stay_rooms) OVER (PARTITION BY dim.property_id, dim.market_code, toYear(dim.business_date), toMonth(dim.business_date) ORDER BY dim.business_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS mtd_stay_rooms,
            sum(day.day_stay_rooms) OVER (PARTITION BY dim.property_id, dim.market_code, toYear(dim.business_date) ORDER BY dim.business_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS ytd_stay_rooms,
            day.day_room_revenue AS day_room_revenue,
            sum(day.day_room_revenue) OVER (PARTITION BY dim.property_id, dim.market_code, toYear(dim.business_date), toMonth(dim.business_date) ORDER BY dim.business_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS mtd_room_revenue,
            sum(day.day_room_revenue) OVER (PARTITION BY dim.property_id, dim.market_code, toYear(dim.business_date) ORDER BY dim.business_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS ytd_room_revenue,
            day.day_stay_persons AS day_prs,
            sum(day.day_stay_persons) OVER (PARTITION BY dim.property_id, dim.market_code, toYear(dim.business_date), toMonth(dim.business_date) ORDER BY dim.business_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS mtd_prs,
            sum(day.day_stay_persons) OVER (PARTITION BY dim.property_id, dim.market_code, toYear(dim.business_date) ORDER BY dim.business_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS ytd_prs
        FROM dim
        LEFT JOIN day ON (dim.business_date = day.business_date) AND (dim.market_code = day.market_code) AND (dim.property_id = day.property_id)
        LEFT JOIN v_reservation_stat_2 AS t ON (dim.business_date = t.business_date) AND (dim.property_id = t.property_id)
    )
SELECT
    business_date,
    market_code,
    market_description,
    property_id,
    organization_id,
    resort,
    total_rooms,
    day_stay_rooms,
    mtd_stay_rooms,
    ytd_stay_rooms,
    day_room_revenue,
    mtd_room_revenue,
    ytd_room_revenue,
    day_prs,
    mtd_prs,
    ytd_prs,
    day_room_revenue / nullIf(day_stay_rooms, 0) AS day_adr,
    mtd_room_revenue / nullIf(mtd_stay_rooms, 0) AS mtd_adr,
    ytd_room_revenue / nullIf(ytd_stay_rooms, 0) AS ytd_adr,
    day_stay_rooms / nullIf(total_rooms, 0) AS day_occ_rate,
    mtd_stay_rooms / nullIf(total_rooms * toDayOfMonth(business_date), 0) AS mtd_occ_rate,
    ytd_stay_rooms / nullIf(total_rooms * toDayOfYear(business_date), 0) AS ytd_occ_rate,
    now('Asia/Bangkok') AS processing_time
FROM fact
```

## Metadata

- **Engine:** View
- **Columns:** 23
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:31
