# View: v_history_and_forecast_report_data

## DDL

```sql
CREATE VIEW datamart_v2.v_history_and_forecast_report_data UUID 'f7ffff9c-47a7-4410-b5b8-17f368bcc0e6'
(
    `date` Date,
    `property` Nullable(String),
    `property_id` Nullable(String),
    `deduct` Int64,
    `arrival` Int64,
    `departure` Int64,
    `total` Nullable(Int64),
    `formatted_occ_percent` Float64,
    `occ_percent` Float64,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    history_and_forecast_report_data AS
    (
        SELECT
            Date AS date,
            PropertyId AS property_id,
            RoomTypeCode AS room_type_code,
            OrganizationId AS organization_id,
            DeductGroup AS deduct_group,
            DeductIndiv AS deduct_indiv,
            DepRooms AS dep_rooms,
            ArrRooms AS arr_rooms
        FROM vp_prod_ops_front_office.HistoryAndForecastReportData
    ),
    history_and_forecast_report_data_1 AS
    (
        SELECT
            date,
            property_id,
            sum(deduct_group) + sum(deduct_indiv) AS deduct,
            sum(dep_rooms) AS dep_rooms,
            sum(arr_rooms) AS arr
        FROM history_and_forecast_report_data
        WHERE (lower(room_type_code) NOT IN ('pm', 'pf')) AND (binToString(organization_id) = '00000001-0000-0000-0000-000000000000')
        GROUP BY
            1,
            2
    ),
    history_and_forecast_report_data_2 AS
    (
        SELECT
            date,
            property_id,
            sum(dep_rooms) AS dep_rooms
        FROM history_and_forecast_report_data
        WHERE (lower(room_type_code) NOT IN ('pm', 'pf')) AND (binToString(organization_id) = '00000001-0000-0000-0000-000000000000')
        GROUP BY
            1,
            2
    ),
    room_type AS
    (
        SELECT
            hotelId AS hotel_id,
            sum(numberOfRoom) AS total
        FROM vp_prod_pms_property.pro_room_type
        WHERE (isDeleted != 1) AND (organizationId = '00000001-0000-0000-0000-000000000000')
        GROUP BY 1
    ),
    pro_hotel AS
    (
        SELECT
            code,
            id,
            name
        FROM vp_prod_pms_property.pro_hotel
    ),
    history_and_forecast_report_data_rt AS
    (
        SELECT
            history_and_forecast_report_data_1.date AS date,
            history_and_forecast_report_data_1.property_id AS property_id,
            history_and_forecast_report_data_1.deduct AS deduct,
            history_and_forecast_report_data_1.dep_rooms AS dep_rooms,
            history_and_forecast_report_data_1.arr AS arr,
            room_type.total AS total
        FROM history_and_forecast_report_data_1
        LEFT JOIN room_type ON room_type.hotel_id = binToString(history_and_forecast_report_data_1.property_id)
    ),
    final AS
    (
        SELECT
            toDate(history_and_forecast_report_data_rt.date) AS date,
            pro_hotel.name AS property,
            pro_hotel.id AS property_id,
            coalesce(history_and_forecast_report_data_rt.deduct, 0) AS deduct,
            coalesce(history_and_forecast_report_data_rt.arr, 0) AS arrival,
            coalesce(history_and_forecast_report_data_2.dep_rooms, 0) AS departure,
            history_and_forecast_report_data_rt.total AS total,
            round(coalesce((history_and_forecast_report_data_rt.deduct / history_and_forecast_report_data_rt.total) * 100, 0), 2) AS formatted_occ_percent,
            coalesce((history_and_forecast_report_data_rt.deduct / history_and_forecast_report_data_rt.total) * 100, 0) AS occ_percent
        FROM history_and_forecast_report_data_rt
        LEFT JOIN history_and_forecast_report_data_2 ON (history_and_forecast_report_data_rt.property_id = history_and_forecast_report_data_2.property_id) AND (history_and_forecast_report_data_rt.date = (history_and_forecast_report_data_2.date + toIntervalDay(1)))
        LEFT JOIN pro_hotel ON pro_hotel.id = binToString(history_and_forecast_report_data_rt.property_id)
    )
SELECT
    date AS date,
    property AS property,
    property_id AS property_id,
    deduct AS deduct,
    arrival AS arrival,
    departure AS departure,
    total AS total,
    formatted_occ_percent AS formatted_occ_percent,
    occ_percent AS occ_percent,
    now('Asia/Bangkok') AS processing_time
FROM final
WHERE occ_percent > 0
```

## Metadata

- **Engine:** View
- **Columns:** 10
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:33
