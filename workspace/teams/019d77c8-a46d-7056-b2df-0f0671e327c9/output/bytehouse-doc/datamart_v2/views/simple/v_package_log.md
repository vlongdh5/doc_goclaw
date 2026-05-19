# View: v_package_log

## DDL

```sql
CREATE VIEW datamart_v2.v_package_log UUID '6e6057e1-df12-4c8a-ac1c-3dc0e9007692'
(
    `id` String,
    `log_time_utc` Nullable(DateTime64(3)),
    `log_date` Nullable(Date),
    `log_time` Nullable(DateTime64(3)),
    `username` Nullable(String),
    `confirmation_no` Nullable(String),
    `room_number` Nullable(String),
    `guest_name` Nullable(String),
    `arrival_date` Nullable(Date),
    `departure_date` Nullable(Date),
    `checkin_at` Nullable(DateTime64(3)),
    `checkout_at` Nullable(DateTime64(3)),
    `type` String,
    `description` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    package_update_log AS
    (
        SELECT
            id,
            reservation_id,
            property_id,
            organization_id,
            biz_date,
            user_full_name,
            confirmation_number,
            room_number,
            guest_name,
            arrival_date,
            departure_date,
            created_at,
            added_packages,
            modified_packages,
            deleted_packages
        FROM vp_prod_ops_front_office.reservation_package_update_log
        WHERE 1 AND (excludeProperty(binToString(property_id)) = 1)
    ),
    log_info AS
    (
        SELECT DISTINCT
            id,
            reservation_id,
            property_id,
            organization_id,
            biz_date,
            user_full_name,
            confirmation_number,
            room_number,
            guest_name,
            arrival_date,
            departure_date,
            created_at
        FROM package_update_log
    ),
    log_description AS
    (
        SELECT
            id,
            'added_packages' AS type,
            added_packages AS description
        FROM package_update_log
        WHERE added_packages != ''
        UNION ALL
        SELECT
            id,
            'modified_packages' AS type,
            modified_packages AS description
        FROM package_update_log
        WHERE modified_packages != ''
        UNION ALL
        SELECT
            id,
            'deleted_packages' AS type,
            deleted_packages AS description
        FROM package_update_log
        WHERE deleted_packages != ''
    ),
    check_in AS
    (
        SELECT
            ReservationId AS reservation_id,
            ActualCheckInDate AS actual_check_in_date,
            ActualCheckoutDate AS actual_checkout_date
        FROM vp_prod_ops_front_office.CheckIn
        WHERE 1 AND (excludeProperty(binToString(PropertyId)) = 1)
    )
SELECT
    binToString(log_description.id) AS id,
    log_info.created_at AS log_time_utc,
    toDate(log_info.biz_date) AS log_date,
    subtractHours(log_info.created_at, 1) AS log_time,
    log_info.user_full_name AS username,
    log_info.confirmation_number AS confirmation_no,
    log_info.room_number AS room_number,
    log_info.guest_name AS guest_name,
    log_info.arrival_date AS arrival_date,
    log_info.departure_date AS departure_date,
    subtractHours(check_in.actual_check_in_date, 1) AS checkin_at,
    subtractHours(check_in.actual_checkout_date, 1) AS checkout_at,
    log_description.type AS type,
    log_description.description AS description,
    binToString(log_info.property_id) AS property_id,
    binToString(log_info.organization_id) AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM log_description
LEFT JOIN log_info ON log_description.id = log_info.id
LEFT JOIN check_in ON log_info.reservation_id = check_in.reservation_id
```

## Metadata

- **Engine:** View
- **Columns:** 17
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:43
