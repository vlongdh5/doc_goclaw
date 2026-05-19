# View: v_alerts

## DDL

```sql
CREATE VIEW datamart_v2.v_alerts UUID 'c821d457-55eb-4f80-8aa3-a555974e2ee1'
(
    `id` String,
    `conf_no` String,
    `room_no` Nullable(String),
    `name` String,
    `arr_date` Date,
    `dep_date` Date,
    `room_type` String,
    `alert_area` String,
    `alert_code` String,
    `alert_description` String,
    `property` Nullable(String),
    `created_at` DateTime64(3),
    `created_by` String,
    `modified_at` Nullable(DateTime64(3)),
    `modified_by` String,
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation_alert AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.ReservationAlert
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    alert_config AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.AlertConfig
    ),
    reservation AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.Reservation
        WHERE (Status != 'Canceled') AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    pro_hotel AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_hotel
    ),
    pms_profile AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    cts_user AS
    (
        SELECT *
        FROM vp_prod_cts_customer.user
    )
SELECT
    hex(reservation_alert.Id) AS id,
    reservation.ConfirmationNumber AS conf_no,
    reservation.AssignedRoomNumber AS room_no,
    trimBoth(concat(coalesce(trimBoth(pms_profile.LastName), ''), ' ', coalesce(trimBoth(pms_profile.FirstName), ''))) AS name,
    reservation.ArrivalDate AS arr_date,
    reservation.DepartureDate AS dep_date,
    reservation.RoomTypeCode AS room_type,
    reservation_alert.Area AS alert_area,
    alert_config.Code AS alert_code,
    reservation_alert.Description AS alert_description,
    pro_hotel.code AS property,
    reservation_alert.CreatedAt AS created_at,
    trimBoth(concat(coalesce(trimBoth(u1.lastname), ''), ' ', coalesce(trimBoth(u1.firstname), ''))) AS created_by,
    reservation_alert.ModifiedAt AS modified_at,
    trimBoth(concat(coalesce(trimBoth(u2.lastname), ''), ' ', coalesce(trimBoth(u2.firstname), ''))) AS modified_by,
    binToString(reservation.PropertyId) AS property_id,
    binToString(reservation.OrganizationId) AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM reservation_alert
INNER JOIN alert_config ON reservation_alert.CodeId = alert_config.Id
INNER JOIN reservation ON reservation_alert.ReservationId = reservation.ReservationId
INNER JOIN pro_hotel ON binToString(reservation.PropertyId) = pro_hotel.id
INNER JOIN pms_profile ON pms_profile.Id = reservation.mainGuestProfileId
LEFT JOIN cts_user AS u1 ON reservation_alert.CreatedBy = u1.id
LEFT JOIN cts_user AS u2 ON reservation_alert.ModifiedBy = u2.id
```

## Metadata

- **Engine:** View
- **Columns:** 18
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:28
