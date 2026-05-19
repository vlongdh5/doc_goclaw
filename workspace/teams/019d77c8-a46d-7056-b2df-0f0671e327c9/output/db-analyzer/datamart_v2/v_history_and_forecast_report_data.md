# View: v_history_and_forecast_report_data

## DDL

```sql
CREATE VIEW datamart_v2.v_history_and_forecast_report_data UUID 'f7ffff9c-47a7-4410-b5b8-17f368bcc0e6'
AS WITH
    history_and_forecast_report_data AS (SELECT Date, PropertyId, RoomTypeCode, OrganizationId, DeductGroup, DeductIndiv, DepRooms, ArrRooms FROM vp_prod_ops_front_office.HistoryAndForecastReportData),
    history_and_forecast_report_data_1 AS (SELECT date, property_id, sum(deduct_group) + sum(deduct_indiv) AS deduct, sum(dep_rooms) AS dep_rooms, sum(arr_rooms) AS arr FROM history_and_forecast_report_data WHERE lower(room_type_code) NOT IN ('pm', 'pf') AND binToString(organization_id) = '00000001-0000-0000-0000-000000000000' GROUP BY 1, 2),
    history_and_forecast_report_data_2 AS (SELECT date, property_id, sum(dep_rooms) AS dep_rooms FROM history_and_forecast_report_data WHERE lower(room_type_code) NOT IN ('pm', 'pf') AND binToString(organization_id) = '00000001-0000-0000-0000-000000000000' GROUP BY 1, 2),
    room_type AS (SELECT hotelId AS hotel_id, sum(numberOfRoom) AS total FROM vp_prod_pms_property.pro_room_type WHERE isDeleted != 1 AND organizationId = '00000001-0000-0000-0000-000000000000' GROUP BY 1),
    pro_hotel AS (SELECT code, id, name FROM vp_prod_pms_property.pro_hotel),
    history_and_forecast_report_data_rt AS (SELECT hfrd1.date, hfrd1.property_id, hfrd1.deduct, hfrd1.dep_rooms, hfrd1.arr, room_type.total FROM history_and_forecast_report_data_1 LEFT JOIN room_type ON room_type.hotel_id = binToString(history_and_forecast_report_data_1.property_id)),
    final AS (SELECT ..., coalesce(hfrd2.dep_rooms, 0) AS departure FROM history_and_forecast_report_data_rt LEFT JOIN history_and_forecast_report_data_2 ON (hfrd_rt.property_id = hfrd2.property_id) AND (hfrd_rt.date = hfrd2.date + toIntervalDay(1)) LEFT JOIN pro_hotel ON pro_hotel.id = binToString(hfrd_rt.property_id))
SELECT * FROM final WHERE occ_percent > 0
```

## CTE Analysis

- **CTEs:** 6 (trong đó 2 là aggregated CTEs: history_and_forecast_report_data_1, history_and_forecast_report_data_2; 1 có JOIN: history_and_forecast_report_data_rt)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | history_and_forecast_report_data | HistoryAndForecastReportData | vp_prod_ops_front_office | |
| 2 | history_and_forecast_report_data_1 | history_and_forecast_report_data CTE | vp_prod_ops_front_office | Aggregated: sum(deduct_group+deduct_indiv), sum(dep_rooms), sum(arr_rooms); filter: room_type NOT IN ('pm','pf'), org_id fixed |
| 3 | history_and_forecast_report_data_2 | history_and_forecast_report_data CTE | vp_prod_ops_front_office | Aggregated: sum(dep_rooms); same filters |
| 4 | room_type | pro_room_type | vp_prod_pms_property | Aggregated: sum(numberOfRoom) GROUP BY hotelId; filter: isDeleted!=1, orgId fixed |
| 5 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 6 | history_and_forecast_report_data_rt | history_and_forecast_report_data_1 + room_type | vp_prod_ops_front_office + vp_prod_pms_property | LEFT JOIN |
| 7 | final | history_and_forecast_report_data_rt + history_and_forecast_report_data_2 + pro_hotel | Multiple | 2 LEFT JOINs |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| history_and_forecast_report_data | vp_prod_ops_front_office | HistoryAndForecastReportData |
| room_type | vp_prod_pms_property | pro_room_type |
| pro_hotel | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB | CTE |
|---|-------------|-------------|-----------|-----------|----------|-----|
| 1 | history_and_forecast_report_data_1 | room_type | LEFT | room_type.hotel_id = binToString(history_and_forecast_report_data_1.property_id) | YES | history_and_forecast_report_data_rt |
| 2 | history_and_forecast_report_data_rt | history_and_forecast_report_data_2 | LEFT | hfrd_rt.property_id = hfrd2.property_id AND hfrd_rt.date = hfrd2.date + toIntervalDay(1) | NO | final |
| 3 | history_and_forecast_report_data_rt | pro_hotel | LEFT | pro_hotel.id = binToString(hfrd_rt.property_id) | YES | final |

## Join Patterns

- **Total Main Query JOINs:** 3
- **INNER:** 0
- **LEFT:** 3
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 1, 3)
- **Max Chain Depth:** 3 (history_and_forecast_report_data → history_and_forecast_report_data_1 → room_type → pro_hotel)

## Special Patterns

- **Date-range JOIN:** JOIN 2 sử dụng date arithmetic (hfrd_rt.date = hfrd2.date + toIntervalDay(1))
- **binToString():** 2 JOINs sử dụng binToString() (JOINs 1, 3)
- **Aggregated CTEs:** 2 CTEs (history_and_forecast_report_data_1, history_and_forecast_report_data_2) với GROUP BY
- **Computed columns:** occ_percent = (deduct / total) * 100, formatted_occ_percent = round(occ_percent, 2)
- **Filter:** occ_percent > 0 trong final SELECT
- **Multi-Database:** 2 databases involved
- **All LEFT JOINs:** Không có INNER JOINs
- **Fixed orgId:** Nhiều CTEs filter theo orgId = '00000001-0000-0000-0000-000000000000'

## Validation Queries

```sql
-- JOIN 1: history_and_forecast_report_data_1 LEFT JOIN room_type (via aggregated CTEs)
SELECT hfrd.PropertyId, rt.hotelId FROM vp_prod_ops_front_office.HistoryAndForecastReportData hfrd LEFT JOIN vp_prod_pms_property.pro_room_type rt ON rt.hotelId = binToString(hfrd.PropertyId) WHERE lower(hfrd.RoomTypeCode) NOT IN ('pm', 'pf') AND binToString(hfrd.OrganizationId) = '00000001-0000-0000-0000-000000000000' AND rt.isDeleted != 1 AND rt.organizationId = '00000001-0000-0000-0000-000000000000' LIMIT 100;

-- JOIN 2: history_and_forecast_report_data_rt LEFT JOIN history_and_forecast_report_data_2 (date-range)
SELECT hfrd1.PropertyId, hfrd1.Date, hfrd2.PropertyId, hfrd2.Date FROM vp_prod_ops_front_office.HistoryAndForecastReportData hfrd1 LEFT JOIN vp_prod_ops_front_office.HistoryAndForecastReportData hfrd2 ON hfrd1.PropertyId = hfrd2.PropertyId AND hfrd1.Date = hfrd2.Date + toIntervalDay(1) WHERE lower(hfrd1.RoomTypeCode) NOT IN ('pm', 'pf') AND lower(hfrd2.RoomTypeCode) NOT IN ('pm', 'pf') AND binToString(hfrd1.OrganizationId) = '00000001-0000-0000-0000-000000000000' AND binToString(hfrd2.OrganizationId) = '00000001-0000-0000-0000-000000000000' LIMIT 100;

-- JOIN 3: history_and_forecast_report_data_rt LEFT JOIN pro_hotel
SELECT hfrd.PropertyId, h.id FROM vp_prod_ops_front_office.HistoryAndForecastReportData hfrd LEFT JOIN vp_prod_pms_property.pro_hotel h ON h.id = binToString(hfrd.PropertyId) WHERE lower(hfrd.RoomTypeCode) NOT IN ('pm', 'pf') AND binToString(hfrd.OrganizationId) = '00000001-0000-0000-0000-000000000000' LIMIT 100;
```
