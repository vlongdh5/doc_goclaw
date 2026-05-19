# View: v_zero_room_rate

## DDL

```sql
CREATE VIEW datamart_v2.v_zero_room_rate UUID '7ad2c224-d0d0-48fc-958d-db4bf468e3fa'
(
    `reservation_snapshot_id` String,
    `room_no` Nullable(String),
    `name` Nullable(String),
    `title` Nullable(String),
    `prs` Nullable(Int64),
    `ratecode` Nullable(String),
    `market_code` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `balance` Nullable(Decimal(19, 5)),
    `room_type` String,
    `company` String,
    `agent` String,
    `comment` Nullable(String),
    `confirmation_number` String,
    `itinerary_number` String,
    `code` Nullable(String),
    `biz_date_snapshot_at` Nullable(Date),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation_snapshot AS
    (
        SELECT
            Id AS id,
            ReservationId AS reservation_id,
            PropertyId AS property_id,
            BizDateSnapshotAt AS biz_date_snapshot_at,
            Status AS status,
            AssignedRoomNumber AS assigned_room_number,
            RoomTypeCode AS room_type_code,
            RrEffectiveRateAmount AS rr_effective_rate_amount,
            RrEffectiveRatePlanCode AS rr_effective_rate_plan_code,
            MarketCode AS market_code,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            Balance AS balance,
            numberOfChild AS number_of_child,
            numberOfAdult AS number_of_adult,
            CompanyLastName AS company_last_name,
            CompanyFirstName AS company_first_name,
            TravelAgentLastName AS travel_agent_last_name,
            TravelAgentFirstName AS travel_agent_first_name,
            Comment AS comment,
            ConfirmationNumber AS confirmation_number,
            ItineraryNumber AS itinerary_number,
            trimBoth(concat(coalesce(trimBoth(CompanyLastName), ''), ' ', coalesce(trimBoth(CompanyFirstName), ''))) AS company_name,
            trimBoth(concat(coalesce(trimBoth(TravelAgentLastName), ''), ' ', coalesce(trimBoth(TravelAgentFirstName), ''))) AS agent_name,
            numberOfChild + numberOfAdult AS persons
        FROM vp_prod_ops_front_office.ReservationSnapshot
        WHERE (Status = 'Inhouse') AND (RoomTypeCode NOT IN ('PM', 'PF')) AND (RrEffectiveRateAmount = 0)
    ),
    staying_snapshot AS
    (
        SELECT
            ReservationId AS reservation_id,
            BizDateSnapshotAt AS biz_date_snapshot_at,
            Status AS status,
            ProfProfileType AS prof_profile_type,
            ProfLastName AS prof_last_name,
            ProfFirstName AS prof_first_name,
            ProfTitle AS prof_title,
            trimBoth(concat(coalesce(trimBoth(ProfLastName), ''), ' ', coalesce(trimBoth(ProfFirstName), ''))) AS full_name
        FROM vp_prod_ops_front_office.StayingSnapshot
        WHERE (Status = 'Inhouse') AND (ProfProfileType = 'MainGuest')
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId AS organization_id
        FROM vp_prod_pms_property.pro_hotel
    )
SELECT
    binToString(reservation_snapshot.id) AS reservation_snapshot_id,
    reservation_snapshot.assigned_room_number AS room_no,
    staying_snapshot.full_name AS name,
    staying_snapshot.prof_title AS title,
    reservation_snapshot.persons AS prs,
    reservation_snapshot.rr_effective_rate_plan_code AS ratecode,
    reservation_snapshot.market_code AS market_code,
    reservation_snapshot.arrival_date AS arrival_date,
    reservation_snapshot.departure_date AS departure_date,
    reservation_snapshot.balance AS balance,
    reservation_snapshot.room_type_code AS room_type,
    reservation_snapshot.company_name AS company,
    reservation_snapshot.agent_name AS agent,
    reservation_snapshot.comment AS comment,
    reservation_snapshot.confirmation_number AS confirmation_number,
    reservation_snapshot.itinerary_number AS itinerary_number,
    pro_hotel.code AS code,
    toDate(reservation_snapshot.biz_date_snapshot_at) AS biz_date_snapshot_at,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM reservation_snapshot
LEFT JOIN staying_snapshot ON (reservation_snapshot.biz_date_snapshot_at = staying_snapshot.biz_date_snapshot_at) AND (reservation_snapshot.reservation_id = staying_snapshot.reservation_id)
LEFT JOIN pro_hotel ON binToString(reservation_snapshot.property_id) = pro_hotel.id
```

## Metadata

- **Engine:** View
- **Columns:** 21
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:50
