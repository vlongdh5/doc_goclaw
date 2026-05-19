# View: v_noshow

## DDL

```sql
CREATE VIEW datamart_v2.v_noshow UUID '28d81988-66dd-46c1-9dbc-c35257bd5201'
(
    `id` Nullable(String),
    `room` Nullable(String),
    `confirmation_number` String,
    `name` Nullable(String),
    `travel_agent_company` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `room_type_code` String,
    `rate_code` Nullable(String),
    `rate_amount` Decimal(38, 4),
    `night` UInt8,
    `payment` String,
    `potential_revenue` Decimal(38, 4),
    `deposit` Decimal(38, 5),
    `property` Nullable(String),
    `business_date` Nullable(Date),
    `prof_profile_type` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation_snapshot AS
    (
        SELECT
            ReservationId AS reservation_id,
            PropertyId AS property_id,
            RRoomNumber AS r_room_number,
            ConfirmationNumber AS confirmation_number,
            Status AS status,
            RoomTypeCode AS room_type_code,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            RateCode AS rate_code,
            RrEffectiveRateAmount AS rr_effective_rate_amount,
            Total AS total,
            Balance AS balance,
            BizDateSnapshotAt AS biz_date_snapshot_at,
            CompanyProfileId AS company_profile_id,
            CompanyLastName AS company_last_name,
            CompanyFirstName AS company_first_name,
            TravelAgentProfileId AS travel_agent_profile_id,
            TravelAgentLastName AS travel_agent_last_name,
            TravelAgentFirstName AS travel_agent_first_name,
            trimBoth(concat(coalesce(trimBoth(CompanyLastName), ''), ' ', coalesce(trimBoth(CompanyFirstName), ''))) AS company_name,
            trimBoth(concat(coalesce(trimBoth(TravelAgentLastName), ''), ' ', coalesce(trimBoth(TravelAgentFirstName), ''))) AS agent_name
        FROM vp_prod_ops_front_office.ReservationSnapshot
        WHERE (Status = 'Noshow') AND (RoomTypeCode NOT IN ('PM', 'PF')) AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    staying_snapshot AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            BizDateSnapshotAt AS biz_date_snapshot_at,
            ProfLastName AS prof_last_name,
            ProfFirstName AS prof_first_name,
            ProfProfileType AS prof_profile_type,
            trimBoth(concat(coalesce(trimBoth(ProfLastName), ''), ' ', coalesce(trimBoth(ProfFirstName), ''))) AS full_name
        FROM vp_prod_ops_front_office.StayingSnapshot
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
        WHERE excludeProperty(id) = 1
    )
SELECT
    binToString(staying_snapshot.id) AS id,
    reservation_snapshot.r_room_number AS room,
    reservation_snapshot.confirmation_number AS confirmation_number,
    staying_snapshot.full_name AS name,
    multiIf(isNotNull(reservation_snapshot.travel_agent_profile_id) AND isNull(reservation_snapshot.company_profile_id), reservation_snapshot.agent_name, isNull(reservation_snapshot.travel_agent_profile_id) AND isNotNull(reservation_snapshot.company_profile_id), reservation_snapshot.company_name, isNotNull(reservation_snapshot.travel_agent_profile_id) AND isNotNull(reservation_snapshot.company_profile_id), concat(reservation_snapshot.agent_name, '/', reservation_snapshot.company_name), NULL) AS travel_agent_company,
    reservation_snapshot.arrival_date AS arrival_date,
    reservation_snapshot.departure_date AS departure_date,
    reservation_snapshot.room_type_code AS room_type_code,
    reservation_snapshot.rate_code AS rate_code,
    multiIf(staying_snapshot.prof_profile_type = 'MainGuest', coalesce(reservation_snapshot.rr_effective_rate_amount, 0), 0) AS rate_amount,
    multiIf(staying_snapshot.prof_profile_type = 'MainGuest', 1, 0) AS night,
    'Cash' AS payment,
    multiIf(staying_snapshot.prof_profile_type = 'MainGuest', coalesce(reservation_snapshot.total, 0), 0) AS potential_revenue,
    multiIf(staying_snapshot.prof_profile_type = 'MainGuest', coalesce(reservation_snapshot.balance, 0), 0) AS deposit,
    pro_hotel.code AS property,
    toDate(reservation_snapshot.biz_date_snapshot_at) AS business_date,
    staying_snapshot.prof_profile_type AS prof_profile_type,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM reservation_snapshot
LEFT JOIN staying_snapshot ON (reservation_snapshot.reservation_id = staying_snapshot.reservation_id) AND (reservation_snapshot.biz_date_snapshot_at = staying_snapshot.biz_date_snapshot_at)
LEFT JOIN pro_hotel ON binToString(reservation_snapshot.property_id) = pro_hotel.id
GROUP BY
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19
HAVING reservation_snapshot.departure_date != reservation_snapshot.biz_date_snapshot_at
```

## Metadata

- **Engine:** View
- **Columns:** 20
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:43
