# View: v_return_guest

## DDL

```sql
CREATE VIEW datamart_v2.v_return_guest UUID '1d044cdb-c81e-4a4d-b10a-3837649ad942'
AS WITH
    res AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE binToString(OrganizationId) = '206e6567-...' AND Status NOT IN ('Noshow', 'Canceled')),
    room_type AS (SELECT id FROM vp_prod_pms_property.pro_room_type WHERE isDeleted = 0 AND isPseudo = 0),
    reservation AS (SELECT ... FROM res INNER JOIN room_type ON binToString(res.room_type_id) = room_type.id),
    special_request AS (SELECT ReservationId, Name AS spec FROM vp_prod_ops_front_office.SpecialRequest),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile WHERE isNotNull(ReferenceId) AND ProfileType IN ('MainGuest', 'AccompanyGuest') AND IsVerified = 1 AND OrganizationId = '206e6567-...'),
    return_guest AS (SELECT reference_id, count(reservation_id) AS _c FROM pms_profile GROUP BY 1 HAVING _c > 1),
    return_info AS (SELECT return_guest.reference_id, arrayStringConcat(groupUniqArray(special_request.spec), ',\n') AS history_special_request, arrayStringConcat(groupUniqArray(reservation.confirmation_number), ',\n') AS history_booking FROM return_guest LEFT JOIN pms_profile ON pms_profile.reference_id = return_guest.reference_id LEFT JOIN reservation ON reservation.reservation_id = pms_profile.reservation_id LEFT JOIN special_request ON reservation.reservation_id = special_request.reservation_id WHERE reservation.arrival_date < today() GROUP BY return_guest.reference_id),
    return AS (SELECT DISTINCT reservation.reservation_id, pms_profile.reference_id, ... FROM reservation LEFT JOIN pms_profile ON reservation.reservation_id = pms_profile.reservation_id INNER JOIN return_info ON pms_profile.reference_id = return_info.reference_id)
SELECT binToString(reservation_id) AS reservation_id, ... FROM return
```

## CTE Analysis

- **CTEs:** 8 (trong đó 2 aggregated: return_guest, return_info; 1 có JOIN: reservation; 2 có JOINs: return_info, return)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | res | Reservation | vp_prod_ops_front_office | Filter: orgId fixed, Status NOT IN ('Noshow', 'Canceled') |
| 2 | room_type | pro_room_type | vp_prod_pms_property | Filter: isDeleted=0, isPseudo=0 |
| 3 | reservation | res + room_type | vp_prod_ops_front_office + vp_prod_pms_property | INNER JOIN |
| 4 | special_request | SpecialRequest | vp_prod_ops_front_office | |
| 5 | pms_profile | PmsProfile | vp_prod_ops_front_office | Filter: ProfileType IN ('MainGuest','AccompanyGuest'), IsVerified=1, orgId fixed |
| 6 | return_guest | pms_profile | vp_prod_ops_front_office | Aggregated: count(reservation_id) HAVING > 1 |
| 7 | return_info | return_guest + pms_profile + reservation + special_request | Multiple | 3 LEFT JOINs, aggregated with groupUniqArray |
| 8 | return | reservation + pms_profile + return_info | Multiple | LEFT JOIN + INNER JOIN |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| res, reservation | vp_prod_ops_front_office | Reservation |
| room_type | vp_prod_pms_property | pro_room_type |
| special_request | vp_prod_ops_front_office | SpecialRequest |
| pms_profile, return_guest | vp_prod_ops_front_office | PmsProfile |
| return_info, return | Multiple | (derived) |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB | CTE |
|---|-------------|-------------|-----------|-----------|----------|-----|
| 1 | res | room_type | INNER | binToString(res.room_type_id) = room_type.id | YES | reservation |
| 2 | return_guest | pms_profile | LEFT | pms_profile.reference_id = return_guest.reference_id | NO | return_info |
| 3 | pms_profile | reservation | LEFT | reservation.reservation_id = pms_profile.reservation_id | NO | return_info |
| 4 | reservation | special_request | LEFT | reservation.reservation_id = special_request.reservation_id | NO | return_info |
| 5 | reservation | pms_profile | LEFT | reservation.reservation_id = pms_profile.reservation_id | NO | return |
| 6 | pms_profile | return_info | INNER | pms_profile.reference_id = return_info.reference_id | NO | return |

## Join Patterns

- **Total Main Query JOINs:** 6
- **INNER:** 2
- **LEFT:** 4
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1
- **Max Chain Depth:** 3 (return_guest → pms_profile → reservation → special_request)

## Special Patterns

- **Return guest detection:** return_guest CTE sử dụng HAVING count(reservation_id) > 1 để tìm guests có nhiều bookings
- **Aggregated arrays:** return_info sử dụng groupUniqArray + arrayStringConcat để gom history_booking và history_special_request
- **Date filter:** return_info có WHERE arrival_date < today() (past stays only)
- **Fixed orgId:** res và pms_profile filter theo orgId = '206e6567-5056-452e-b791-b0da17a28441'
- **Computed columns:** guest = trimBoth(concat(last_name, ' ', first_name))
- **binToString():** 2 JOINs sử dụng binToString()
- **Multi-Database:** 2 databases (vp_prod_ops_front_office, vp_prod_pms_property)

## Validation Queries

```sql
-- JOIN 1: res INNER JOIN room_type
SELECT r.RoomTypeId, rt.id FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_pms_property.pro_room_type rt ON binToString(r.RoomTypeId) = rt.id WHERE binToString(r.OrganizationId) = '206e6567-5056-452e-b791-b0da17a28441' AND r.Status NOT IN ('Noshow', 'Canceled') AND rt.isDeleted = 0 AND rt.isPseudo = 0 LIMIT 100;

-- JOIN 2: return_guest LEFT JOIN pms_profile (self-referential, same table)
SELECT pp1.reference_id, pp2.reference_id FROM vp_prod_ops_front_office.PmsProfile pp1 LEFT JOIN vp_prod_ops_front_office.PmsProfile pp2 ON pp1.reference_id = pp2.reference_id WHERE pp1.OrganizationId = '206e6567-5056-452e-b791-b0da17a28441' AND isNotNull(pp1.ReferenceId) AND pp1.ProfileType IN ('MainGuest', 'AccompanyGuest') AND pp1.IsVerified = 1 LIMIT 100;

-- JOIN 3: pms_profile LEFT JOIN reservation
SELECT pp.reservation_id, r.ReservationId FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_front_office.Reservation r ON pp.reservation_id = r.ReservationId WHERE pp.OrganizationId = '206e6567-5056-452e-b791-b0da17a28441' AND isNotNull(pp.ReferenceId) AND pp.ProfileType IN ('MainGuest', 'AccompanyGuest') AND pp.IsVerified = 1 LIMIT 100;

-- JOIN 4: reservation LEFT JOIN special_request
SELECT r.ReservationId, sr.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.SpecialRequest sr ON r.ReservationId = sr.ReservationId WHERE binToString(r.OrganizationId) = '206e6567-5056-452e-b791-b0da17a28441' AND r.Status NOT IN ('Noshow', 'Canceled') LIMIT 100;

-- JOIN 5: reservation LEFT JOIN pms_profile (return CTE)
SELECT r.ReservationId, pp.reservation_id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON r.ReservationId = pp.reservation_id WHERE binToString(r.OrganizationId) = '206e6567-5056-452e-b791-b0da17a28441' AND r.Status NOT IN ('Noshow', 'Canceled') LIMIT 100;

-- JOIN 6: pms_profile INNER JOIN return_info (via return_guest)
SELECT pp.reference_id FROM vp_prod_ops_front_office.PmsProfile pp INNER JOIN (SELECT reference_id FROM vp_prod_ops_front_office.PmsProfile WHERE OrganizationId = '206e6567-5056-452e-b791-b0da17a28441' AND isNotNull(ReferenceId) AND ProfileType IN ('MainGuest', 'AccompanyGuest') AND IsVerified = 1 GROUP BY reference_id HAVING count(reservation_id) > 1) rg ON pp.reference_id = rg.reference_id WHERE pp.OrganizationId = '206e6567-5056-452e-b791-b0da17a28441' AND isNotNull(pp.ReferenceId) AND pp.ProfileType IN ('MainGuest', 'AccompanyGuest') AND pp.IsVerified = 1 LIMIT 100;
```
