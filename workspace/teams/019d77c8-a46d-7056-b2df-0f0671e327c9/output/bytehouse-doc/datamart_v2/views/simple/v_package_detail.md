# View: v_package_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_package_detail UUID 'dc761003-bcb3-4b46-ae25-46a22730a1bf'
(
    `automation_posting_activity_id` String,
    `row_num` UInt64,
    `business_date` Nullable(Date),
    `price` Nullable(Decimal(19, 2)),
    `transaction_account_code` Nullable(String),
    `transaction_account_text` Nullable(String),
    `package_in_rate_code` Nullable(String),
    `package_type` Nullable(String),
    `rate_code` Nullable(String),
    `rate_amount` Nullable(Decimal(38, 2)),
    `confirmation_number` String,
    `main_guest_full_name` Nullable(String),
    `room_number` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `reservation_status` String,
    `itinerary_number` String,
    `comment` Nullable(String),
    `property` Nullable(String),
    `quantity_per_staying_date` Nullable(Int32),
    `breakfast` Int16,
    `lunch` Int16,
    `dinner` Int16,
    `property_id` String,
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    automation_posting_activity AS
    (
        SELECT
            Id AS id,
            State AS state,
            ExecuteDate AS execute_date,
            ReservationId AS reservation_id,
            PackageInRateCode AS package_in_rate_code,
            TransactionAccountCode AS transaction_account_code,
            CreatedAt AS created_at,
            Price AS price,
            TransactionAccountText AS transaction_account_text,
            PackageType AS package_type,
            RateCode AS rate_code,
            RateAmount AS rate_amount,
            PropertyId AS property_id,
            QuantityPerStayingDate AS quantity_per_staying_date,
            IsBreakfast AS is_breakfast,
            IsLunch AS is_lunch,
            IsDinner AS is_dinner
        FROM vp_prod_ops_transaction_account.AutomationPostingActivity
        WHERE (State IN (1, 5)) AND (excludeProperty(PropertyId) = 1)
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE excludeProperty(id) = 1
    ),
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            PropertyId AS property_id,
            ConfirmationNumber AS confirmation_number,
            AssignedRoomNumber AS assigned_room_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            Status AS status,
            ItineraryNumber AS itinerary_number,
            Comment AS comment,
            mainGuestProfileId AS main_guest_profile_id
        FROM vp_prod_ops_front_office.Reservation
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    pms_profile AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            getFullName(LastName, FirstName) AS full_name
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    package_detail AS
    (
        SELECT
            automation_posting_activity.id AS automation_posting_activity_id,
            row_number() OVER (PARTITION BY automation_posting_activity.execute_date, automation_posting_activity.reservation_id, automation_posting_activity.package_in_rate_code, automation_posting_activity.transaction_account_code ORDER BY automation_posting_activity.created_at DESC) AS row_num,
            toDate(automation_posting_activity.execute_date) AS business_date,
            automation_posting_activity.price AS price,
            automation_posting_activity.transaction_account_code AS transaction_account_code,
            automation_posting_activity.transaction_account_text AS transaction_account_text,
            automation_posting_activity.package_in_rate_code AS package_in_rate_code,
            automation_posting_activity.package_type AS package_type,
            automation_posting_activity.rate_code AS rate_code,
            multiIf(automation_posting_activity.price = 0, 0, automation_posting_activity.rate_amount) AS rate_amount,
            reservation.confirmation_number AS confirmation_number,
            pms_profile.full_name AS main_guest_full_name,
            reservation.assigned_room_number AS room_number,
            reservation.arrival_date AS arrival_date,
            reservation.departure_date AS departure_date,
            reservation.status AS reservation_status,
            reservation.itinerary_number AS itinerary_number,
            reservation.comment AS comment,
            pro_hotel.code AS property,
            automation_posting_activity.quantity_per_staying_date AS quantity_per_staying_date,
            coalesce(automation_posting_activity.is_breakfast, 0) AS breakfast,
            coalesce(automation_posting_activity.is_lunch, 0) AS lunch,
            coalesce(automation_posting_activity.is_dinner, 0) AS dinner,
            pro_hotel.id AS property_id,
            pro_hotel.organization_id AS organization_id,
            now('Asia/Bangkok') AS processing_time
        FROM automation_posting_activity
        INNER JOIN pro_hotel ON automation_posting_activity.property_id = pro_hotel.id
        INNER JOIN reservation ON (automation_posting_activity.reservation_id = binToString(reservation.reservation_id)) AND (automation_posting_activity.property_id = binToString(reservation.property_id)) AND (reservation.status NOT IN ('Canceled'))
        LEFT JOIN pms_profile ON (reservation.reservation_id = pms_profile.reservation_id) AND (reservation.main_guest_profile_id = pms_profile.id)
    )
SELECT *
FROM package_detail
WHERE row_num = 1
```

## Metadata

- **Engine:** View
- **Columns:** 26
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:43
