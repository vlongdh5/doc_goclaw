# View: v_daily_forecast_agg

## DDL

```sql
CREATE VIEW datamart_v2.v_daily_forecast_agg UUID 'fa1baf69-0d4c-49e2-a5f0-6218120aa9d5'
(
    `organization_id` Nullable(String),
    `property_id` Nullable(String),
    `property_code` Nullable(String),
    `business_date` Date,
    `room_class_code` Nullable(String),
    `room_class_group` String,
    `room_capacity` UInt64,
    `breakfast_pax` Nullable(Int64),
    `lunch_pax` Nullable(Int64),
    `dinner_pax` Nullable(Int64),
    `arrival` Nullable(UInt64),
    `departure` Nullable(UInt64),
    `guest_number` Nullable(Int64),
    `occupied` Nullable(UInt64),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    automation_posting_activity AS
    (
        SELECT
            ReservationId AS reservation_id,
            PropertyId AS property_id,
            PackageInRateCode AS package_in_rate_code,
            PackageType AS package_type,
            IsBreakfast AS is_breakfast,
            IsLunch AS is_lunch,
            IsDinner AS is_dinner,
            QuantityPerStayingDate AS quantity_per_staying_date,
            State AS state
        FROM vp_prod_ops_transaction_account.AutomationPostingActivity
    ),
    reservation AS
    (
        SELECT
            binToString(ReservationId) AS reservation_id,
            ConfirmationNumber AS confirmation_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            Status AS status,
            RoomClassCode AS room_class_code,
            numberOfAdult AS number_of_adult,
            numberOfChild AS number_of_child
        FROM vp_prod_ops_front_office.Reservation
    ),
    pro_hotel AS
    (
        SELECT
            id,
            organizationId AS organization_id,
            code,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_hotel
    ),
    date_series_raw AS
    (
        SELECT date_series AS date
        FROM
        (
            SELECT arrayJoin(arrayMap(x -> ((today() - toIntervalDay(3)) + x), range(toUInt64((today() + 7) - (today() - 3))))) AS date_series
        )
    ),
    date_series AS
    (
        SELECT DISTINCT
            pro_hotel.organization_id,
            pro_hotel.id AS property_id,
            pro_hotel.code AS property_code,
            DATE(date) AS businessdate
        FROM date_series_raw
        CROSS JOIN pro_hotel
        ORDER BY
            1 ASC,
            3 ASC,
            4 ASC
    ),
    f AS
    (
        SELECT DISTINCT
            date_series.organization_id AS organization_id,
            date_series.property_id AS property_id,
            date_series.property_code AS property_code,
            reservation.reservation_id AS reservation_id,
            reservation.confirmation_number AS confirmation_number,
            date_series.businessdate AS business_date,
            reservation.arrival_date AS arrival_date,
            reservation.departure_date AS departure_date,
            reservation.status AS status,
            reservation.room_class_code AS room_class_code,
            automation_posting_activity.package_in_rate_code AS package_in_rate_code,
            automation_posting_activity.package_type AS package_type,
            multiIf(automation_posting_activity.is_breakfast = 1, 'Breakfast', automation_posting_activity.is_lunch = 1, 'Lunch', automation_posting_activity.is_dinner = 1, 'Dinner', 'Other') AS package_name,
            automation_posting_activity.quantity_per_staying_date AS quantity_per_staying_date,
            reservation.number_of_adult + reservation.number_of_child AS guest_number,
            multiIf(date_series.businessdate = reservation.arrival_date, 1, NULL) AS arrival,
            multiIf(date_series.businessdate = reservation.departure_date, 1, NULL) AS departure,
            multiIf((date_series.businessdate >= reservation.arrival_date) AND (date_series.businessdate < reservation.departure_date), 1, NULL) AS occupied
        FROM automation_posting_activity
        LEFT JOIN reservation ON automation_posting_activity.reservation_id = reservation.reservation_id
        LEFT JOIN date_series ON (automation_posting_activity.property_id = date_series.property_id) AND ((date_series.businessdate >= reservation.arrival_date) AND (date_series.businessdate <= reservation.departure_date))
        WHERE (automation_posting_activity.state = 1) AND isNotNull(reservation.confirmation_number) AND ((date_series.businessdate >= reservation.arrival_date) AND (date_series.businessdate <= reservation.departure_date)) AND (reservation.status NOT IN ('Noshow', 'Canceled')) AND (reservation.room_class_code NOT IN ('PSE', 'PSEU'))
    ),
    daily_forecast_fact AS
    (
        SELECT
            organization_id,
            property_id,
            property_code,
            reservation_id,
            confirmation_number,
            business_date,
            arrival_date,
            departure_date,
            status,
            room_class_code,
            package_in_rate_code,
            package_type,
            package_name,
            quantity_per_staying_date,
            guest_number,
            arrival,
            departure,
            occupied,
            multiIf(row_number() OVER (PARTITION BY confirmation_number, business_date) = 1, 1, 0) AS flag_resv_day
        FROM f
    ),
    pro_room AS
    (
        SELECT
            id,
            organizationId AS organization_id,
            hotelId AS hotel_id,
            roomClassId AS room_class_id,
            isPsuedo AS is_psuedo,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_room
    ),
    pro_room_class AS
    (
        SELECT
            id,
            hotelId AS hotel_id,
            code,
            isDeleted AS is_deleted
        FROM vp_prod_pms_property.pro_room_class
    ),
    p AS
    (
        SELECT
            pro_room.organization_id AS organization_id,
            pro_room.hotel_id AS property_id,
            pro_hotel.code AS property_code,
            pro_room.room_class_id AS room_class_id,
            pro_room_class.code AS room_class_code,
            countDistinct(pro_room.id) AS room_capacity
        FROM pro_room
        LEFT JOIN pro_room_class ON (pro_room.hotel_id = pro_room_class.hotel_id) AND (pro_room.room_class_id = pro_room_class.id) AND (pro_room.is_psuedo = 0) AND (pro_room.is_deleted = 0) AND (pro_room_class.is_deleted = 0)
        LEFT JOIN pro_hotel ON (pro_room.hotel_id = pro_hotel.id) AND (pro_hotel.is_deleted = 0)
        WHERE (pro_room.is_deleted = 0) AND (pro_room_class.is_deleted = 0) AND (pro_room.is_psuedo = 0) AND (pro_hotel.is_deleted = 0)
        GROUP BY
            1,
            2,
            3,
            4,
            5
        ORDER BY
            3 ASC,
            5 ASC
    )
SELECT
    p.organization_id AS organization_id,
    p.property_id AS property_id,
    p.property_code AS property_code,
    toDate(date_series_raw.date) AS business_date,
    p.room_class_code AS room_class_code,
    multiIf(p.room_class_code IN ('DIS3', 'VLS'), 'Villa', 'Hotel') AS room_class_group,
    p.room_capacity AS room_capacity,
    sum(multiIf((daily_forecast_fact.package_name = 'Breakfast') AND ((daily_forecast_fact.business_date > daily_forecast_fact.arrival_date) AND (daily_forecast_fact.business_date <= daily_forecast_fact.departure_date)), daily_forecast_fact.quantity_per_staying_date, 0)) AS breakfast_pax,
    sum(multiIf((daily_forecast_fact.package_name = 'Lunch') AND ((daily_forecast_fact.business_date > daily_forecast_fact.arrival_date) AND (daily_forecast_fact.business_date <= daily_forecast_fact.departure_date)), daily_forecast_fact.quantity_per_staying_date, 0)) AS lunch_pax,
    sum(multiIf((daily_forecast_fact.package_name = 'Dinner') AND ((daily_forecast_fact.business_date >= daily_forecast_fact.arrival_date) AND (daily_forecast_fact.business_date < daily_forecast_fact.departure_date)), daily_forecast_fact.quantity_per_staying_date, 0)) AS dinner_pax,
    sum(multiIf((daily_forecast_fact.flag_resv_day = 1) AND (daily_forecast_fact.arrival_date = daily_forecast_fact.business_date), daily_forecast_fact.arrival, 0)) AS arrival,
    sum(multiIf((daily_forecast_fact.flag_resv_day = 1) AND (daily_forecast_fact.departure_date = daily_forecast_fact.business_date), daily_forecast_fact.departure, 0)) AS departure,
    sum(multiIf(daily_forecast_fact.flag_resv_day = 1, daily_forecast_fact.guest_number, 0)) AS guest_number,
    sum(multiIf(daily_forecast_fact.flag_resv_day = 1, daily_forecast_fact.occupied, 0)) AS occupied,
    now('Asia/Bangkok') AS processing_time
FROM date_series_raw
CROSS JOIN p
LEFT JOIN daily_forecast_fact ON (daily_forecast_fact.property_id = p.property_id) AND (daily_forecast_fact.room_class_code = p.room_class_code) AND (date_series_raw.date = daily_forecast_fact.business_date)
GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7
```

## Metadata

- **Engine:** View
- **Columns:** 15
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:30
