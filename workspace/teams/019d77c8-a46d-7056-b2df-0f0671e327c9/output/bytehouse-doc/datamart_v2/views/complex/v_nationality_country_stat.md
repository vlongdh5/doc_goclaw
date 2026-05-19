# View: v_nationality_country_stat

## DDL

```sql
CREATE VIEW datamart_v2.v_nationality_country_stat UUID 'ae2a67cd-8617-440b-8e56-992242452124'
(
    `business_date` Nullable(Date),
    `resort` Nullable(String),
    `room_type` Nullable(String),
    `resv_name_id` Nullable(String),
    `trunc_begin_date` Nullable(Date),
    `full_name` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `trunc_end_date` Nullable(Date),
    `country` Nullable(String),
    `nationality` String,
    `primary_yn` String,
    `arr_rooms` UInt8,
    `arr_persons` UInt8,
    `stay_rooms` UInt8,
    `stay_persons` UInt8,
    `country_name` Nullable(String),
    `nationality_name` Nullable(String),
    `id` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    history AS
    (
        SELECT
            business_date,
            resort,
            room_type,
            resv_name_id,
            trunc_begin_date,
            full_name,
            property_id,
            organization_id,
            trunc_end_date,
            country,
            nationality,
            primary_yn,
            arr_rooms,
            arr_persons,
            stay_rooms,
            stay_persons,
            id
        FROM datamart_v2.v_stg__nationality_country_stat_history
    ),
    forecast AS
    (
        SELECT
            business_date,
            resort,
            room_type,
            resv_name_id,
            trunc_begin_date,
            full_name,
            property_id,
            organization_id,
            trunc_end_date,
            country,
            nationality,
            primary_yn,
            arr_rooms,
            arr_persons,
            stay_rooms,
            stay_persons,
            id
        FROM datamart_v2.v_stg__nationality_country_stat_forecast
    ),
    union_stat AS
    (
        SELECT
            business_date,
            resort,
            room_type,
            resv_name_id,
            trunc_begin_date,
            full_name,
            property_id,
            organization_id,
            trunc_end_date,
            country,
            nationality,
            primary_yn,
            arr_rooms,
            arr_persons,
            stay_rooms,
            stay_persons,
            id,
            'history' AS stat_type
        FROM history
        UNION ALL
        SELECT
            business_date,
            resort,
            room_type,
            resv_name_id,
            trunc_begin_date,
            full_name,
            property_id,
            organization_id,
            trunc_end_date,
            country,
            nationality,
            primary_yn,
            arr_rooms,
            arr_persons,
            stay_rooms,
            stay_persons,
            id,
            'forecast' AS stat_type
        FROM forecast
    ),
    pro_country AS
    (
        SELECT
            code,
            name
        FROM vp_prod_pms_property.pro_country
    )
SELECT
    toDate(union_stat.business_date) AS business_date,
    union_stat.resort AS resort,
    union_stat.room_type AS room_type,
    union_stat.resv_name_id AS resv_name_id,
    union_stat.trunc_begin_date AS trunc_begin_date,
    union_stat.full_name AS full_name,
    union_stat.property_id AS property_id,
    union_stat.organization_id AS organization_id,
    union_stat.trunc_end_date AS trunc_end_date,
    union_stat.country AS country,
    coalesce(union_stat.nationality, '') AS nationality,
    union_stat.primary_yn AS primary_yn,
    union_stat.arr_rooms AS arr_rooms,
    union_stat.arr_persons AS arr_persons,
    union_stat.stay_rooms AS stay_rooms,
    union_stat.stay_persons AS stay_persons,
    C1.name AS country_name,
    C2.name AS nationality_name,
    lower(hex(MD5(concat(toString(coalesce(union_stat.id, '')), '-', toString(coalesce(union_stat.stat_type, '')), '-', toString(coalesce(C1.code, '')), '-', toString(coalesce(C2.code, '')))))) AS id,
    now('Asia/Bangkok') AS processing_time
FROM union_stat
LEFT JOIN pro_country AS C1 ON C1.code = union_stat.country
LEFT JOIN pro_country AS C2 ON C2.code = union_stat.nationality
```

## Metadata

- **Engine:** View
- **Columns:** 20
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:43
