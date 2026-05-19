# View: v_room_back_to_back

## DDL

```sql
CREATE VIEW datamart_v2.v_room_back_to_back UUID '6cce5da2-ab37-41be-836c-afed372e82a2'
AS WITH
    reservation AS (SELECT ReservationId, ConfirmationNumber, ArrivalDate, DepartureDate, Status FROM vp_prod_ops_front_office.Reservation WHERE Status NOT LIKE 'Canceled'),
    room AS (SELECT Id AS id, IsPsuedo AS is_psuedo, IsDeleted AS is_deleted FROM vp_prod_ops_front_office.Room WHERE IsPsuedo = 0 AND IsDeleted = 0),
    room_assignment AS (SELECT Id AS id, RoomId AS room_id, RoomTypeCode, RoomNumber, State, ReservationId, FromDate, ToDate, PropertyId, OrganizationId FROM vp_prod_ops_front_office.RoomAssignment WHERE State IN ('ACTIVE', 'CHECKOUT')),
    room_assignment_agg AS (SELECT ra.*, addDays(ra.to_date, 1) AS biz_date, leadInFrame(ra.from_date) OVER (PARTITION BY ra.room_id ORDER BY ra.from_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS next_from_date, leadInFrame(ra.reservation_id) OVER (...) AS next_reservation_id FROM room_assignment INNER JOIN room ON ra.room_id = room.id),
    filter_b2b AS (SELECT * FROM room_assignment_agg WHERE biz_date = next_from_date),
    final AS (SELECT fb2b.*, concat('In: ', r2.confirmation_number, ...) AS description_input, concat('Out: ', r1.confirmation_number, ...) AS description_output, concat(...) AS description FROM filter_b2b LEFT JOIN reservation AS r1 ON fb2b.reservation_id = r1.reservation_id LEFT JOIN reservation AS r2 ON fb2b.next_reservation_id = r2.reservation_id)
SELECT binToString(final.id) AS id, binToString(final.property_id) AS property_id, binToString(final.organization_id) AS organization_id, ... FROM final
```

## CTE Analysis

- **CTEs:** 6

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation | Reservation | vp_prod_ops_front_office | Filter: Status NOT LIKE 'Canceled' |
| 2 | room | Room | vp_prod_ops_front_office | Filter: IsPsuedo = 0 AND IsDeleted = 0 |
| 3 | room_assignment | RoomAssignment | vp_prod_ops_front_office | Filter: State IN ('ACTIVE', 'CHECKOUT') |
| 4 | room_assignment_agg | room_assignment + room | — | INNER JOIN on room_id = id; window functions: leadInFrame() for next_from_date, next_reservation_id |
| 5 | filter_b2b | room_assignment_agg (CTE 4) | — | Filter: biz_date = next_from_date (back-to-back detection) |
| 6 | final | filter_b2b + reservation (x2) | — | LEFT JOIN reservation twice (r1 for current, r2 for next); computed descriptions |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation | vp_prod_ops_front_office | Reservation |
| room | vp_prod_ops_front_office | Room |
| room_assignment | vp_prod_ops_front_office | RoomAssignment |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB | Location |
|---|-------------|-------------|-----------|-----------|----------|----------|
| 1 | room_assignment | room | INNER | room_assignment.room_id = room.id | NO | CTE room_assignment_agg |
| 2 | filter_b2b | reservation (r1) | LEFT | filter_b2b.reservation_id = r1.reservation_id | NO | CTE final |
| 3 | filter_b2b | reservation (r2) | LEFT | filter_b2b.next_reservation_id = r2.reservation_id | NO | CTE final |

## Join Patterns

- **Total JOINs:** 3 (across CTEs)
- **INNER:** 1 (JOIN 1, within room_assignment_agg CTE)
- **LEFT:** 2 (JOINs 2, 3, within final CTE)
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0 (all same database: vp_prod_ops_front_office)
- **Max Chain Depth:** 4 (room_assignment → room → room_assignment_agg → filter_b2b → final → reservation)
- **Multi-Database:** 1 database only

## Special Patterns

- **Window functions:** `leadInFrame()` OVER (PARTITION BY room_id ORDER BY from_date ASC) — used twice to get next assignment's from_date and reservation_id
- **Back-to-back detection:** filter_b2b CTE filters WHERE biz_date (= to_date + 1 day) = next_from_date — identifies consecutive room assignments
- **Self-join pattern on reservation:** final CTE LEFT JOINs reservation twice (r1 for current reservation, r2 for next reservation)
- **Computed descriptions:** description_input (next reservation info), description_output (current reservation info), description (concatenated with newline)
- **addDays():** Used to compute biz_date = to_date + 1
- **binToString():** Applied in final SELECT on id, property_id, organization_id
- **Single database:** All 3 base tables in vp_prod_ops_front_office
- **Complex CTE chain:** 6 CTEs with progressive transformations (assignment → agg → filter → final)

## Validation Queries

```sql
-- JOIN 1: room_assignment INNER JOIN room (within room_assignment_agg CTE)
SELECT ra.RoomId, r.Id FROM vp_prod_ops_front_office.RoomAssignment ra INNER JOIN vp_prod_ops_front_office.Room r ON ra.RoomId = r.Id WHERE ra.State IN ('ACTIVE', 'CHECKOUT') AND r.IsPsuedo = 0 AND r.IsDeleted = 0 LIMIT 100;

-- JOIN 2: filter_b2b (derived from room_assignment_agg) LEFT JOIN reservation (r1)
-- Direct validation: room_assignment → reservation via reservation_id
SELECT ra.ReservationId, res.ReservationId FROM vp_prod_ops_front_office.RoomAssignment ra LEFT JOIN vp_prod_ops_front_office.Reservation res ON ra.ReservationId = res.ReservationId WHERE ra.State IN ('ACTIVE', 'CHECKOUT') AND res.Status NOT LIKE 'Canceled' LIMIT 100;

-- JOIN 3: filter_b2b (derived from room_assignment_agg) LEFT JOIN reservation (r2) via next_reservation_id
-- next_reservation_id comes from leadInFrame window function on room_assignment.reservation_id
-- Validated structurally: same reservation table join pattern as JOIN 2
SELECT ra.ReservationId, res.ReservationId FROM vp_prod_ops_front_office.RoomAssignment ra LEFT JOIN vp_prod_ops_front_office.Reservation res ON ra.ReservationId = res.ReservationId WHERE ra.State IN ('ACTIVE', 'CHECKOUT') AND res.Status NOT LIKE 'Canceled' LIMIT 100;
```
