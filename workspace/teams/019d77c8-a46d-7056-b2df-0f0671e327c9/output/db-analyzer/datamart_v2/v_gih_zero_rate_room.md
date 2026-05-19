# View: v_gih_zero_rate_room

## DDL

```sql
CREATE VIEW datamart_v2.v_gih_zero_rate_room UUID '13162e70-b15f-4f29-ba3c-71b54237e2f4'
AS WITH
    reservation_room_rate AS (SELECT Id, ReservationId, StayingDate, EffectiveRateAmount FROM vp_prod_ops_front_office.ReservationRoomRate WHERE EffectiveRateAmount = 0),
    reservation AS (SELECT ReservationId, Id, SourceCode, Status, mainGuestProfileId, TravelAgentProfileId, CompanyProfileId, RateCode, MarketCode, ArrivalDate, DepartureDate, Balance, RoomTypeCode, BlockBookingCode, OperaConfirmationNumber, ConfirmationNumber, OrganizationId, PropertyId FROM vp_prod_ops_front_office.Reservation),
    room_assignment AS (SELECT Id, ReservationId, RoomNumber, State FROM vp_prod_ops_front_office.RoomAssignment WHERE State = 'ACTIVE'),
    pms_profile AS (SELECT Id, ReservationId, ProfileType, FirstName, LastName FROM vp_prod_ops_front_office.PmsProfile)
SELECT
    concat(binToString(reservation_room_rate.id), binToString(coalesce(reservation.id, '')), binToString(coalesce(room_assignment.id, ''))) AS id,
    binToString(reservation_room_rate.reservation_id) AS reservation_id,
    ...
FROM reservation_room_rate
LEFT JOIN reservation ON reservation_room_rate.reservation_id = reservation.reservation_id
LEFT JOIN room_assignment ON reservation_room_rate.reservation_id = room_assignment.reservation_id
LEFT JOIN pms_profile AS pms_profile_main_guest ON (reservation_room_rate.reservation_id = pms_profile_main_guest.reservation_id) AND (reservation.main_guest_profile_id = pms_profile_main_guest.id)
LEFT JOIN pms_profile AS pms_profile_travel_agent ON (reservation_room_rate.reservation_id = pms_profile_travel_agent.reservation_id) AND (reservation.travel_agent_profile_id = pms_profile_travel_agent.id)
LEFT JOIN pms_profile AS pms_profile_company ON (reservation_room_rate.reservation_id = pms_profile_company.reservation_id) AND (reservation.company_profile_id = pms_profile_company.id)
```

## CTE Analysis

- **CTEs:** 4

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | Filter: EffectiveRateAmount = 0 |
| 2 | reservation | Reservation | vp_prod_ops_front_office | |
| 3 | room_assignment | RoomAssignment | vp_prod_ops_front_office | Filter: State = 'ACTIVE' |
| 4 | pms_profile | PmsProfile | vp_prod_ops_front_office | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation_room_rate | vp_prod_ops_front_office | ReservationRoomRate |
| reservation | vp_prod_ops_front_office | Reservation |
| room_assignment | vp_prod_ops_front_office | RoomAssignment |
| pms_profile (main_guest, travel_agent, company) | vp_prod_ops_front_office | PmsProfile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | reservation_room_rate | reservation | LEFT | reservation_room_rate.reservation_id = reservation.reservation_id | NO |
| 2 | reservation_room_rate | room_assignment | LEFT | reservation_room_rate.reservation_id = room_assignment.reservation_id | NO |
| 3 | reservation_room_rate + reservation | pms_profile (main_guest) | LEFT | reservation_room_rate.reservation_id = pms_profile_main_guest.reservation_id AND reservation.main_guest_profile_id = pms_profile_main_guest.id | NO |
| 4 | reservation_room_rate + reservation | pms_profile (travel_agent) | LEFT | reservation_room_rate.reservation_id = pms_profile_travel_agent.reservation_id AND reservation.travel_agent_profile_id = pms_profile_travel_agent.id | NO |
| 5 | reservation_room_rate + reservation | pms_profile (company) | LEFT | reservation_room_rate.reservation_id = pms_profile_company.reservation_id AND reservation.company_profile_id = pms_profile_company.id | NO |

## Join Patterns

- **Total Main Query JOINs:** 5
- **INNER:** 0
- **LEFT:** 5
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 2 (reservation_room_rate → reservation → pms_profile)

## Special Patterns

- **Single database:** Tất cả 4 tables cùng trong vp_prod_ops_front_office
- **Self-JOIN (multi-alias):** pms_profile CTE dùng 3 lần (main_guest, travel_agent, company)
- **Composite Key JOINs:** JOINs 3, 4, 5 đều dùng 2-column conditions (reservation_id + profile_id)
- **Star pattern:** reservation_room_rate → reservation, room_assignment, pms_profile(x3)
- **Filter:** EffectiveRateAmount = 0 (chỉ lấy zero-rate rooms)
- **concat(binToString(...)):** Tạo composite ID từ 3 tables

## Validation Queries

```sql
-- JOIN 1: reservation_room_rate LEFT JOIN reservation
SELECT rrr.ReservationId, res.ReservationId FROM vp_prod_ops_front_office.ReservationRoomRate rrr LEFT JOIN vp_prod_ops_front_office.Reservation res ON rrr.ReservationId = res.ReservationId WHERE rrr.EffectiveRateAmount = 0 LIMIT 100;

-- JOIN 2: reservation_room_rate LEFT JOIN room_assignment
SELECT rrr.ReservationId, ra.ReservationId FROM vp_prod_ops_front_office.ReservationRoomRate rrr LEFT JOIN vp_prod_ops_front_office.RoomAssignment ra ON rrr.ReservationId = ra.ReservationId WHERE rrr.EffectiveRateAmount = 0 LIMIT 100;

-- JOIN 3: reservation_room_rate + reservation LEFT JOIN pms_profile (main_guest)
SELECT rrr.ReservationId, res.mainGuestProfileId, pp.Id FROM vp_prod_ops_front_office.ReservationRoomRate rrr LEFT JOIN vp_prod_ops_front_office.Reservation res ON rrr.ReservationId = res.ReservationId LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON rrr.ReservationId = pp.ReservationId AND res.mainGuestProfileId = pp.Id WHERE rrr.EffectiveRateAmount = 0 LIMIT 100;

-- JOIN 4: reservation_room_rate + reservation LEFT JOIN pms_profile (travel_agent)
SELECT rrr.ReservationId, res.TravelAgentProfileId, pp.Id FROM vp_prod_ops_front_office.ReservationRoomRate rrr LEFT JOIN vp_prod_ops_front_office.Reservation res ON rrr.ReservationId = res.ReservationId LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON rrr.ReservationId = pp.ReservationId AND res.TravelAgentProfileId = pp.Id WHERE rrr.EffectiveRateAmount = 0 LIMIT 100;

-- JOIN 5: reservation_room_rate + reservation LEFT JOIN pms_profile (company)
SELECT rrr.ReservationId, res.CompanyProfileId, pp.Id FROM vp_prod_ops_front_office.ReservationRoomRate rrr LEFT JOIN vp_prod_ops_front_office.Reservation res ON rrr.ReservationId = res.ReservationId LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON rrr.ReservationId = pp.ReservationId AND res.CompanyProfileId = pp.Id WHERE rrr.EffectiveRateAmount = 0 LIMIT 100;
```
