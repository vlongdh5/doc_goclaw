# View: v_stg__activity_log_type12

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__activity_log_type12 UUID 'f6f84d0a-01a5-4aa7-bb56-78e004fe4c04'
(
    `id` String,
    `confirmation_no` Nullable(String),
    `user` Nullable(String),
    `created_at` DateTime64(3, 'Asia/Bangkok'),
    `description` Nullable(String),
    `from_rate` Nullable(String),
    `from_amount` Nullable(Float64),
    `to_rate` Nullable(String),
    `to_amount` Nullable(Float64),
    `reservation_id` Nullable(String),
    `confirmation_number` Nullable(String),
    `itinerary_number` Nullable(String),
    `from_arrival_date` Nullable(String),
    `to_arrival_date` Nullable(String),
    `from_departure_date` Nullable(String),
    `to_departure_date` Nullable(String),
    `from_number_of_adult` Nullable(String),
    `to_number_of_adult` Nullable(String),
    `from_number_of_child` Nullable(String),
    `to_number_of_child` Nullable(String),
    `from_number_of_infant` Nullable(String),
    `to_number_of_infant` Nullable(String)
)
AS WITH
    activity_log AS
    (
        SELECT
            id,
            confirmation_no,
            full_name AS user,
            toTimezone(created_at, 'Asia/Bangkok') AS created_at,
            description AS description
        FROM vp_prod_ops_activity_log.activity_log
        WHERE (activity_type_id = 12) AND (created_at >= addYears(getPreviousYear(today()), 1)) AND (excludeProperty(property_id) = 1)
    ),
    key_value AS
    (
        SELECT DISTINCT
            activity_log.id AS id,
            JSONExtractString(obj, 'key') AS key,
            JSONExtractString(obj, 'value') AS value
        FROM activity_log
ARRAY JOIN JSONExtractArrayRaw(description) AS obj
    ),
    key_value_rate AS
    (
        SELECT
            id,
            arrayJoin(JSONExtractKeys(value)) AS date,
            extract(JSONExtractString(value, date), '\\[(.*?),') AS from_rate,
            toFloat64OrNull(extract(JSONExtractString(value, date), ', (\\d+\\.?\\d*)] -> ')) AS from_amount,
            extract(JSONExtractString(value, date), '-> \\[(.*?),') AS to_rate,
            toFloat64OrNull(extract(JSONExtractString(value, date), ', (\\d+\\.?\\d*)]$')) AS to_amount
        FROM key_value
        WHERE (key = 'dailyRateChange') AND (value != '{}')
        LIMIT 1 BY
            id,
            date
    ),
    log_reservationId AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'reservationId', value, NULL) AS value
        FROM key_value
        WHERE key = 'reservationId'
    ),
    log_confirmationNumber AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'confirmationNumber', value, NULL) AS value
        FROM key_value
        WHERE key = 'confirmationNumber'
    ),
    log_itineraryNumber AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'itineraryNumber', value, NULL) AS value
        FROM key_value
        WHERE key = 'itineraryNumber'
    ),
    log_fromArrivalDate AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'fromArrivalDate', value, NULL) AS value
        FROM key_value
        WHERE key = 'fromArrivalDate'
    ),
    log_toArrivalDate AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'toArrivalDate', value, NULL) AS value
        FROM key_value
        WHERE key = 'toArrivalDate'
    ),
    log_fromDepartureDate AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'fromDepartureDate', value, NULL) AS value
        FROM key_value
        WHERE key = 'fromDepartureDate'
    ),
    log_toDepartureDate AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'toDepartureDate', value, NULL) AS value
        FROM key_value
        WHERE key = 'toDepartureDate'
    ),
    log_fromNumberOfAdult AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'fromNumberOfAdult', value, NULL) AS value
        FROM key_value
        WHERE key = 'fromNumberOfAdult'
    ),
    log_toNumberOfAdult AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'toNumberOfAdult', value, NULL) AS value
        FROM key_value
        WHERE key = 'toNumberOfAdult'
    ),
    log_fromNumberOfChild AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'fromNumberOfChild', value, NULL) AS value
        FROM key_value
        WHERE key = 'fromNumberOfChild'
    ),
    log_toNumberOfChild AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'toNumberOfChild', value, NULL) AS value
        FROM key_value
        WHERE key = 'toNumberOfChild'
    ),
    log_fromNumberOfInfant AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'fromNumberOfInfant', value, NULL) AS value
        FROM key_value
        WHERE key = 'fromNumberOfInfant'
    ),
    log_toNumberOfInfant AS
    (
        SELECT
            * EXCEPT value,
            multiIf(key = 'toNumberOfInfant', value, NULL) AS value
        FROM key_value
        WHERE key = 'toNumberOfInfant'
    ),
    result AS
    (
        SELECT
            binToString(activity_log.id) AS id,
            activity_log.confirmation_no AS confirmation_no,
            activity_log.user AS user,
            activity_log.created_at AS created_at,
            activity_log.description AS description,
            key_value_rate.from_rate AS from_rate,
            key_value_rate.from_amount AS from_amount,
            key_value_rate.to_rate AS to_rate,
            key_value_rate.to_amount AS to_amount,
            log_reservationId.value AS reservation_id,
            log_confirmationNumber.value AS confirmation_number,
            log_itineraryNumber.value AS itinerary_number,
            log_fromArrivalDate.value AS from_arrival_date,
            log_toArrivalDate.value AS to_arrival_date,
            log_fromDepartureDate.value AS from_departure_date,
            log_toDepartureDate.value AS to_departure_date,
            log_fromNumberOfAdult.value AS from_number_of_adult,
            log_toNumberOfAdult.value AS to_number_of_adult,
            log_fromNumberOfChild.value AS from_number_of_child,
            log_toNumberOfChild.value AS to_number_of_child,
            log_fromNumberOfInfant.value AS from_number_of_infant,
            log_toNumberOfInfant.value AS to_number_of_infant
        FROM activity_log
        LEFT JOIN key_value_rate ON activity_log.id = key_value_rate.id
        LEFT JOIN log_reservationId ON activity_log.id = log_reservationId.id
        LEFT JOIN log_fromArrivalDate ON activity_log.id = log_fromArrivalDate.id
        LEFT JOIN log_toArrivalDate ON activity_log.id = log_toArrivalDate.id
        LEFT JOIN log_fromDepartureDate ON activity_log.id = log_fromDepartureDate.id
        LEFT JOIN log_toDepartureDate ON activity_log.id = log_toDepartureDate.id
        LEFT JOIN log_fromNumberOfAdult ON activity_log.id = log_fromNumberOfAdult.id
        LEFT JOIN log_toNumberOfAdult ON activity_log.id = log_toNumberOfAdult.id
        LEFT JOIN log_fromNumberOfChild ON activity_log.id = log_fromNumberOfChild.id
        LEFT JOIN log_toNumberOfChild ON activity_log.id = log_toNumberOfChild.id
        LEFT JOIN log_fromNumberOfInfant ON activity_log.id = log_fromNumberOfInfant.id
        LEFT JOIN log_toNumberOfInfant ON activity_log.id = log_toNumberOfInfant.id
        LEFT JOIN log_itineraryNumber ON activity_log.id = log_itineraryNumber.id
        LEFT JOIN log_confirmationNumber ON activity_log.id = log_confirmationNumber.id
        LIMIT 1 BY activity_log.id
    )
SELECT *
FROM result
```

## Metadata

- **Engine:** View
- **Columns:** 22
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:48
