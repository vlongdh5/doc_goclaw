# View: v_stg__mvp_fb_order

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__mvp_fb_order UUID 'b070a2ec-ca04-4173-8c91-0487caa3c7ab'
(
    `property_id` Nullable(String),
    `business_date` Nullable(Date),
    `outlet_name` Nullable(String),
    `check_no` Nullable(Int64),
    `cover` Nullable(Int32),
    `ticket` UInt8,
    `is_inhouse` UInt8,
    `period` String
)
AS WITH
    orders_raw AS
    (
        SELECT
            Id AS id,
            OutletId AS outlet_id,
            Code AS code,
            Cover AS cover,
            PropertyId AS property_id,
            BusinessDate AS business_date,
            RoomNumber AS room_number,
            PaymentDate AS payment_date,
            OrderStatus AS order_status,
            Organization AS organization
        FROM vp_prod_pms_fnb.Orders
        WHERE (OrderStatus IN (4, 7)) AND ((BusinessDate >= (today() - 35)) AND (BusinessDate <= today())) AND (Organization = 'melia-vinpearl')
    ),
    order_payment AS
    (
        SELECT
            OrderId AS order_id,
            PaymentMethod AS payment_method,
            IsDelete AS is_delete,
            Organization AS organization
        FROM vp_prod_pms_fnb.OrderPayments
        WHERE (PaymentMethod NOT IN (5, 7)) AND (IsDelete = 0) AND (Organization = 'melia-vinpearl')
    ),
    orders AS
    (
        SELECT
            orders_raw.outlet_id AS outlet_id,
            orders_raw.code AS code,
            orders_raw.cover AS cover,
            orders_raw.property_id AS property_id,
            orders_raw.business_date AS business_date,
            orders_raw.room_number AS room_number,
            date_trunc('second', CAST(concat(toString(toDate(orders_raw.business_date)), ' ', toString(formatDateTime(orders_raw.payment_date + toIntervalHour(7), '%H:%M:%S'))), 'datetime')) AS business_datetime
        FROM orders_raw
        INNER JOIN order_payment ON orders_raw.id = order_payment.order_id
    ),
    outlets AS
    (
        SELECT
            Id AS id,
            Name AS name
        FROM vp_prod_pms_fnb.Outlets
    ),
    periods AS
    (
        SELECT
            OutletId AS outlet_id,
            Name AS name,
            StartTime AS start_time,
            EndTime AS end_time,
            IsDelete AS is_delete,
            Organization AS organization,
            multiIf(EndTime > StartTime, 0, 1) AS add_date
        FROM vp_prod_pms_fnb.Periods
        WHERE (IsDelete = 0) AND (Organization = 'melia-vinpearl')
    ),
    date_range AS
    (
        SELECT date_series AS date
        FROM
        (
            SELECT arrayJoin(arrayMap(x -> ((today() - toIntervalDay(35)) + x), range(toUInt64(35)))) AS date_series
        )
    ),
    periods_with_date AS
    (
        SELECT
            outlet_id,
            name,
            CAST(concat(date, ' ', concat(start_time, ':00')), 'datetime') AS st,
            multiIf(add_date = 1, CAST(concat(date + toIntervalDay(1), ' ', concat(end_time, ':59')), 'datetime'), CAST(concat(date, ' ', concat(end_time, ':59')), 'datetime')) AS et
        FROM date_range, periods
    ),
    periods_max_time AS
    (
        SELECT
            outlet_id,
            max(start_time) AS start_time
        FROM periods
        WHERE is_delete = 0
        GROUP BY 1
    ),
    periods_max AS
    (
        SELECT
            periods.outlet_id,
            periods.name
        FROM periods
        INNER JOIN periods_max_time ON (periods.outlet_id = periods_max_time.outlet_id) AND (periods.start_time = periods_max_time.start_time)
    ),
    outlet_period AS
    (
        SELECT
            orders.property_id,
            orders.outlet_id,
            orders.code,
            orders.business_date,
            periods_with_date.name
        FROM orders
        CROSS JOIN periods_with_date
        WHERE 1 AND (orders.outlet_id = periods_with_date.outlet_id) AND ((orders.business_datetime >= periods_with_date.st) AND (orders.business_datetime <= periods_with_date.et))
    ),
    order_agg AS
    (
        SELECT
            binToString_35(orders.property_id) AS property_id,
            toDate(orders.business_date) AS business_date,
            o.name AS outlet_name,
            coalesce(outlet_period.name, periods_max.name) AS period,
            toInt64(orders.code) AS check_no,
            orders.cover AS cover,
            1 AS ticket,
            multiIf((orders.room_number = '') OR (orders.room_number = 'UNKNOWN') OR isNull(orders.room_number), 0, 1) AS is_inhouse
        FROM orders
        LEFT JOIN outlet_period ON (orders.code = outlet_period.code) AND (orders.property_id = outlet_period.property_id)
        LEFT JOIN periods_max ON orders.outlet_id = periods_max.outlet_id
        LEFT JOIN outlets AS o ON orders.outlet_id = o.id
        WHERE 1
        ORDER BY
            1 ASC,
            2 ASC,
            4 ASC
    )
SELECT
    property_id,
    business_date,
    outlet_name,
    check_no,
    cover,
    ticket,
    is_inhouse,
    multiIf((lower(period) LIKE '%din%') OR (lower(period) LIKE '%late%') OR (lower(period) LIKE '%sup%'), 'Dinner', lower(period) LIKE '%lun%', 'Lunch', (lower(period) LIKE '%break%') OR (lower(period) LIKE '%bkf%'), 'Breakfast', lower(period) LIKE '%all%', 'Other', 'Other') AS period
FROM order_agg
LIMIT 1 BY check_no
```

## Metadata

- **Engine:** View
- **Columns:** 8
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:48
