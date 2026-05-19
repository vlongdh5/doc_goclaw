# View: v_package_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_package_forecast UUID 'd1c9f355-b53b-41b9-bc8c-acb633b7923a'
(
    `id` Nullable(String),
    `property_code` Nullable(String),
    `organization_id` Nullable(String),
    `staying_date` Date,
    `week_date_name` String,
    `dep_rooms` Int64,
    `dep_persons` Int64,
    `breakfasts` Int64,
    `lunches` Int64,
    `dinners` Int64,
    `vap` Int64,
    `saf` Int64,
    `total` Int64,
    `room_occ_origin` UInt64,
    `adults_in_house` Int64,
    `children_in_house` Int64,
    `arr_rooms_origin` UInt64,
    `arr_persons_origin` Int64,
    `b_breakfasts` Decimal(38, 2),
    `b_lunches` Decimal(38, 2),
    `b_dinners` Decimal(38, 2),
    `b_vap` Decimal(38, 2),
    `b_saf` Decimal(38, 2),
    `b_total` Decimal(38, 2),
    `b_room_occ` Int64,
    `b_arr_rooms` Int64,
    `b_arr_persons` Decimal(38, 2),
    `a_breakfasts` Decimal(38, 2),
    `a_lunches` Decimal(38, 2),
    `a_dinners` Decimal(38, 2),
    `a_vap` Decimal(38, 2),
    `a_saf` Decimal(38, 2),
    `a_total` Decimal(38, 2),
    `a_room_occ` Int64,
    `a_arr_rooms` Int64,
    `a_arr_persons` Decimal(38, 2),
    `property_id` String,
    `processing_time` DateTime('Asia/Bangkok'),
    `week_date` String,
    `arr_rooms` Int64,
    `arr_persons` Int64,
    `room_occ` Int64
)
AS WITH
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE 1 AND (excludeProperty(id) = 1)
    ),
    date_range AS
    (
        SELECT date_series AS date
        FROM
        (
            SELECT arrayJoin(arrayMap(x -> ((today() - toIntervalDay(3)) + x), range(toUInt64(93)))) AS date_series
        )
    ),
    BASE AS
    (
        SELECT
            pro_hotel.id AS property_id,
            pro_hotel.code AS property_code,
            pro_hotel.organization_id AS organization_id,
            date_range.date AS staying_date,
            formatDateTime(date_range.date, '%a') AS week_date
        FROM date_range
        CROSS JOIN pro_hotel
    ),
    reservation AS
    (
        SELECT
            ConfirmationNumber AS confirmation_number,
            Status AS status,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            IsDayUse AS is_day_use,
            numberOfAdult AS number_of_adult,
            numberOfChild AS number_of_child,
            binToString(PropertyId) AS property_id,
            binToString(ReservationId) AS reservation_id,
            RoomTypeCode AS room_type_code
        FROM vp_prod_ops_front_office.Reservation
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    reservation2 AS
    (
        SELECT *
        FROM reservation
        WHERE coalesce(room_type_code, '0') NOT IN ('PM', 'PF')
    ),
    reservation1 AS
    (
        SELECT *
        FROM reservation2
        WHERE status NOT IN ('Canceled', 'Noshow')
    ),
    reservation3 AS
    (
        SELECT *
        FROM reservation
        WHERE status NOT IN ('Canceled', 'Checkout', 'Noshow')
    ),
    reservation_room_rate AS
    (
        SELECT
            binToString(ReservationId) AS reservation_id,
            StayingDate AS staying_date,
            IsDeleted AS is_deleted
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    reservation_room_rate1 AS
    (
        SELECT *
        FROM reservation_room_rate
        WHERE (is_deleted = 0) AND (staying_date >= (today() - toIntervalDay(2)))
    ),
    reservation_room_rate2 AS
    (
        SELECT *
        FROM reservation_room_rate
        WHERE (staying_date >= (today() - toIntervalDay(1))) AND (is_deleted = 0)
    ),
    check_in AS
    (
        SELECT
            ActualCheckoutDate AS actual_checkout_date,
            binToString(ReservationId) AS reservation_id
        FROM vp_prod_ops_front_office.CheckIn
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    automation_posting_activity AS
    (
        SELECT
            ExecuteDate AS execute_date,
            ReservationId AS reservation_id,
            PackageInRateCode AS package_in_rate_code,
            TransactionAccountCode AS transaction_account_code,
            CreatedAt AS created_at,
            PropertyId AS property_id,
            IsBreakfast AS is_breakfast,
            IsDinner AS is_dinner,
            QuantityPerStayingDate AS quantity_per_staying_date,
            IsLunch AS is_lunch,
            PackageType AS package_type,
            State AS state
        FROM vp_prod_ops_transaction_account.AutomationPostingActivity
        WHERE 1 AND (excludeProperty(PropertyId) = 1)
    ),
    automation_posting_activity1 AS
    (
        SELECT *
        FROM automation_posting_activity
        WHERE (package_type = 'INCLUDE') AND (state IN (1, 5)) AND (execute_date >= (today() - toIntervalDay(2)))
    ),
    automation_posting_activity2 AS
    (
        SELECT *
        FROM automation_posting_activity
        WHERE (state IN (1, 5)) AND (execute_date >= (today() - toIntervalDay(1)))
    ),
    X_T_DEP AS
    (
        SELECT
            pro_hotel.code AS property_code,
            pro_hotel.organization_id AS organization_id,
            reservation1.confirmation_number AS confirmation_number,
            reservation1.status AS status,
            reservation1.arrival_date AS arrival_date,
            reservation1.departure_date AS departure_date,
            reservation1.is_day_use AS is_day_use,
            check_in.actual_checkout_date AS actual_checkout_date,
            reservation1.number_of_adult AS number_of_adult,
            reservation1.number_of_child AS number_of_child,
            reservation_room_rate1.staying_date + toIntervalDay(1) AS staying_date,
            multiIf(((reservation1.departure_date = (reservation_room_rate1.staying_date + toIntervalDay(1))) AND (isNull(check_in.actual_checkout_date) OR (DATE(check_in.actual_checkout_date) = (DATE(reservation_room_rate1.staying_date) + toIntervalDay(1))))) OR (reservation1.is_day_use = 1) OR ((reservation1.departure_date > (reservation_room_rate1.staying_date + toIntervalDay(1))) AND (reservation1.status IN ('Checkout')) AND (DATE(check_in.actual_checkout_date) = (DATE(reservation_room_rate1.staying_date) + toIntervalDay(1)))), 1, 0) AS dep_rooms,
            multiIf((reservation1.departure_date = (reservation_room_rate1.staying_date + toIntervalDay(1))) OR (reservation1.is_day_use = 1) OR ((reservation1.departure_date > (reservation_room_rate1.staying_date + toIntervalDay(1))) AND (reservation1.status IN ('Checkout')) AND (DATE(check_in.actual_checkout_date) = (DATE(reservation_room_rate1.staying_date) + toIntervalDay(1)))), CAST(coalesce(reservation1.number_of_adult, 0), 'INT') + CAST(coalesce(reservation1.number_of_child, 0), 'INT'), 0) AS dep_persons
        FROM reservation1
        INNER JOIN pro_hotel ON reservation1.property_id = pro_hotel.id
        LEFT JOIN reservation_room_rate1 ON reservation1.reservation_id = reservation_room_rate1.reservation_id
        LEFT JOIN check_in ON reservation1.reservation_id = check_in.reservation_id
    ),
    T_DEP AS
    (
        SELECT
            property_code,
            organization_id,
            staying_date,
            sum(dep_rooms) AS dep_rooms,
            sum(dep_persons) AS dep_persons
        FROM X_T_DEP
        GROUP BY
            1,
            2,
            3
    ),
    X AS
    (
        SELECT DISTINCT
            pro_hotel.code AS property_code,
            pro_hotel.organization_id AS organization_id,
            reservation2.reservation_id AS reservation_id,
            reservation_room_rate2.staying_date AS staying_date,
            T_DEP.dep_rooms AS dep_rooms,
            T_DEP.dep_persons AS dep_persons,
            multiIf(reservation2.status IN ('Reserved', 'Precheckin', 'Inhouse'), 1, 0) AS room_occ,
            multiIf(reservation2.status IN ('Reserved', 'Precheckin', 'Inhouse'), coalesce(reservation2.number_of_adult, 0), 0) AS adults_in_house,
            multiIf(reservation2.status IN ('Reserved', 'Precheckin', 'Inhouse'), coalesce(reservation2.number_of_child, 0), 0) AS children_in_house,
            multiIf((reservation_room_rate2.staying_date = reservation2.arrival_date) AND (reservation2.status IN ('Reserved', 'Precheckin', 'Inhouse')), 1, 0) AS arr_rooms,
            multiIf((reservation_room_rate2.staying_date = reservation2.arrival_date) AND (reservation2.status IN ('Reserved', 'Precheckin', 'Inhouse')), CAST(coalesce(reservation2.number_of_adult, 0), 'INT') + CAST(coalesce(reservation2.number_of_child, 0), 'INT'), 0) AS arr_persons
        FROM reservation2
        INNER JOIN pro_hotel ON reservation2.property_id = pro_hotel.id
        LEFT JOIN reservation_room_rate2 ON reservation2.reservation_id = reservation_room_rate2.reservation_id
        LEFT JOIN T_DEP ON (T_DEP.staying_date = reservation_room_rate2.staying_date) AND (T_DEP.property_code = pro_hotel.code) AND (T_DEP.organization_id = pro_hotel.organization_id)
    ),
    APA AS
    (
        SELECT
            row_number() OVER (PARTITION BY automation_posting_activity1.execute_date, automation_posting_activity1.reservation_id, automation_posting_activity1.package_in_rate_code, automation_posting_activity1.transaction_account_code ORDER BY automation_posting_activity1.created_at DESC) AS row_num,
            automation_posting_activity1.*
        FROM automation_posting_activity1
        INNER JOIN reservation3 ON automation_posting_activity1.reservation_id = reservation3.reservation_id
    ),
    Y AS
    (
        SELECT
            pro_hotel.code AS property_code,
            pro_hotel.organization_id AS organization_id,
            APA.execute_date + toIntervalDay(1) AS staying_date,
            sum(multiIf(APA.is_breakfast = 1, coalesce(APA.quantity_per_staying_date, 0), 0)) AS breakfasts,
            sum(multiIf(APA.is_lunch = 1, coalesce(APA.quantity_per_staying_date, 0), 0)) AS lunches
        FROM APA
        INNER JOIN pro_hotel ON APA.property_id = pro_hotel.id
        WHERE APA.row_num = 1
        GROUP BY
            1,
            2,
            3
    ),
    APA1 AS
    (
        SELECT
            row_number() OVER (PARTITION BY automation_posting_activity2.execute_date, automation_posting_activity2.reservation_id, automation_posting_activity2.package_in_rate_code, automation_posting_activity2.transaction_account_code ORDER BY automation_posting_activity2.created_at DESC) AS row_num,
            automation_posting_activity2.*
        FROM automation_posting_activity2
        INNER JOIN reservation3 ON automation_posting_activity2.reservation_id = reservation3.reservation_id
    ),
    Z AS
    (
        SELECT
            pro_hotel.code AS property_code,
            pro_hotel.organization_id AS organization_id,
            APA1.execute_date AS staying_date,
            sum(multiIf(APA1.is_dinner = 1, coalesce(APA1.quantity_per_staying_date, 0), 0)) AS dinners,
            sum(multiIf(APA1.package_in_rate_code LIKE 'VAP%', coalesce(APA1.quantity_per_staying_date, 0), 0)) AS vap,
            sum(multiIf(APA1.package_in_rate_code LIKE 'SAF%', coalesce(APA1.quantity_per_staying_date, 0), 0)) AS saf,
            sum(multiIf((APA1.is_breakfast = 1) AND (APA1.package_type = 'BOOKABLE'), coalesce(APA1.quantity_per_staying_date, 0), 0)) AS breakfasts,
            sum(multiIf((APA1.is_lunch = 1) AND (APA1.package_type = 'BOOKABLE'), coalesce(APA1.quantity_per_staying_date, 0), 0)) AS lunches
        FROM APA1
        INNER JOIN pro_hotel ON APA1.property_id = pro_hotel.id
        WHERE APA1.row_num = 1
        GROUP BY
            1,
            2,
            3
    ),
    group_package_summary_by_current_date AS
    (
        SELECT
            * EXCEPT pax_room,
            coalesce(toDecimal32(pax_room, 2), 0) AS pax_room
        FROM datamart_v2.v_group_package_summary_by_current_date
    ),
    A AS
    (
        SELECT
            property_id AS property_id,
            date AS date,
            0 AS b_breakfasts,
            0 AS b_lunches,
            sum(coalesce(dinner, 0) * coalesce(pax_room, 0)) AS b_dinners,
            sum(coalesce(vap, 0) * coalesce(pax_room, 0)) AS b_vap,
            sum(coalesce(saf, 0) * coalesce(pax_room, 0)) AS b_saf,
            sum(coalesce(quantity, 0) - coalesce(pickup, 0)) AS b_arr_rooms,
            sum((coalesce(quantity, 0) - coalesce(pickup, 0)) * coalesce(pax_room, 0)) AS b_arr_persons
        FROM group_package_summary_by_current_date
        GROUP BY
            1,
            2,
            3,
            4
    ),
    A_B AS
    (
        SELECT
            property_id AS property_id,
            date AS date,
            sum(coalesce(breakfast, 0) * coalesce(pax_room, 0)) AS b_breakfasts,
            sum(coalesce(lunch, 0) * coalesce(pax_room, 0)) AS b_lunches
        FROM group_package_summary_by_current_date
        GROUP BY
            1,
            2
    )
SELECT
    *,
    week_date_name AS week_date,
    toInt64(arr_rooms_origin) AS arr_rooms,
    arr_persons_origin AS arr_persons,
    toInt64(room_occ_origin) AS room_occ
FROM
(
    SELECT
        concat(BASE.property_code, BASE.organization_id, BASE.staying_date, BASE.property_id) AS id,
        BASE.property_code AS property_code,
        BASE.organization_id AS organization_id,
        toDate(BASE.staying_date) AS staying_date,
        BASE.week_date AS week_date_name,
        toInt64(coalesce(T_DEP.dep_rooms, 0)) AS dep_rooms,
        coalesce(T_DEP.dep_persons, 0) AS dep_persons,
        coalesce(Y.breakfasts, 0) + coalesce(Z.breakfasts, 0) AS breakfasts,
        coalesce(Y.lunches, 0) + coalesce(Z.lunches, 0) AS lunches,
        coalesce(Z.dinners, 0) AS dinners,
        coalesce(Z.vap, 0) AS vap,
        coalesce(Z.saf, 0) AS saf,
        (((((coalesce(Y.breakfasts, 0) + coalesce(Z.breakfasts, 0)) + coalesce(Y.lunches, 0)) + coalesce(Z.lunches, 0)) + coalesce(Z.dinners, 0)) + coalesce(Z.vap, 0)) + coalesce(Z.saf, 0) AS total,
        sum(coalesce(room_occ, 0)) AS room_occ_origin,
        sum(coalesce(X.adults_in_house, 0)) AS adults_in_house,
        sum(coalesce(children_in_house, 0)) AS children_in_house,
        sum(coalesce(arr_rooms, 0)) AS arr_rooms_origin,
        sum(coalesce(arr_persons, 0)) AS arr_persons_origin,
        coalesce(A_B.b_breakfasts, 0) AS b_breakfasts,
        coalesce(A_B.b_lunches, 0) AS b_lunches,
        coalesce(A.b_dinners, 0) AS b_dinners,
        coalesce(A.b_vap, 0) AS b_vap,
        coalesce(A.b_saf, 0) AS b_saf,
        (((coalesce(A_B.b_breakfasts, 0) + coalesce(A_B.b_lunches, 0)) + coalesce(A.b_dinners, 0)) + coalesce(A.b_vap, 0)) + coalesce(A.b_saf, 0) AS b_total,
        coalesce(A.b_arr_rooms, 0) AS b_room_occ,
        coalesce(A.b_arr_rooms, 0) AS b_arr_rooms,
        coalesce(A.b_arr_persons, 0) AS b_arr_persons,
        (coalesce(Y.breakfasts, 0) + coalesce(Z.breakfasts, 0)) + coalesce(A_B.b_breakfasts, 0) AS a_breakfasts,
        (coalesce(Y.lunches, 0) + coalesce(Z.lunches, 0)) + coalesce(A_B.b_lunches, 0) AS a_lunches,
        coalesce(dinners, 0) + coalesce(A.b_dinners, 0) AS a_dinners,
        coalesce(vap, 0) + coalesce(A.b_vap, 0) AS a_vap,
        coalesce(saf, 0) + coalesce(A.b_saf, 0) AS a_saf,
        ((((((((((coalesce(Y.breakfasts, 0) + coalesce(Z.breakfasts, 0)) + coalesce(Y.lunches, 0)) + coalesce(Z.lunches, 0)) + coalesce(dinners, 0)) + coalesce(vap, 0)) + coalesce(saf, 0)) + coalesce(A_B.b_breakfasts, 0)) + coalesce(A_B.b_lunches, 0)) + coalesce(A.b_dinners, 0)) + coalesce(A.b_vap, 0)) + coalesce(A.b_saf, 0) AS a_total,
        sum(coalesce(X.room_occ, 0)) + coalesce(A.b_arr_rooms, 0) AS a_room_occ,
        sum(coalesce(X.arr_rooms, 0)) + coalesce(A.b_arr_rooms, 0) AS a_arr_rooms,
        sum(coalesce(X.arr_persons, 0)) + coalesce(A.b_arr_persons, 0) AS a_arr_persons,
        BASE.property_id AS property_id,
        now('Asia/Bangkok') AS processing_time
    FROM BASE
    LEFT JOIN T_DEP ON (BASE.staying_date = T_DEP.staying_date) AND (BASE.property_code = T_DEP.property_code) AND (BASE.organization_id = T_DEP.organization_id)
    LEFT JOIN X ON (BASE.staying_date = X.staying_date) AND (BASE.property_code = X.property_code) AND (BASE.organization_id = X.organization_id)
    LEFT JOIN Y ON (BASE.staying_date = Y.staying_date) AND (BASE.property_code = Y.property_code) AND (BASE.organization_id = Y.organization_id)
    LEFT JOIN Z ON (BASE.staying_date = Z.staying_date) AND (BASE.property_code = Z.property_code) AND (BASE.organization_id = Z.organization_id)
    LEFT JOIN A ON (BASE.staying_date = A.date) AND (BASE.property_id = A.property_id)
    LEFT JOIN A_B ON (BASE.staying_date = (A_B.date + toIntervalDay(1))) AND (BASE.property_id = A_B.property_id)
    GROUP BY
        BASE.property_code,
        BASE.property_id,
        BASE.organization_id,
        BASE.staying_date,
        BASE.week_date,
        T_DEP.dep_rooms,
        T_DEP.dep_persons,
        Y.breakfasts,
        Y.lunches,
        Z.dinners,
        Z.vap,
        Z.saf,
        Z.breakfasts,
        Z.lunches,
        A.b_dinners,
        A.b_vap,
        A.b_saf,
        A.b_arr_rooms,
        A.b_arr_persons,
        A_B.b_breakfasts,
        A_B.b_lunches
)
```

## Metadata

- **Engine:** View
- **Columns:** 42
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:43
