# View: v_duplicate_booking

## DDL

```sql
CREATE VIEW datamart_v2.v_duplicate_booking UUID '817ee7e1-2bab-4716-8632-58a86971044c'
AS WITH
    reservation_room_rate AS (SELECT ... FROM vp_prod_ops_front_office.ReservationRoomRate WHERE StayingDate >= today() AND IsDeleted = 0),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE Status = 'Reserved' AND isNotNull(ArrivalDate)),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel),
    main_guest_reservation AS (SELECT ... FROM reservation INNER JOIN reservation_room_rate ... LEFT JOIN pms_profile AS guest_profile ... LEFT JOIN pms_profile AS company_profile ... LEFT JOIN pms_profile AS travel_agent_profile ... LEFT JOIN pro_hotel ...),
    main_guest_reservation_type_1 AS (SELECT key_type_1, count(*) AS cnt FROM main_guest_reservation GROUP BY 1 HAVING cnt > 1),
    main_guest_reservation_type_2 AS (SELECT key_type_2, count(*) AS cnt FROM main_guest_reservation GROUP BY 1 HAVING cnt > 1),
    unioned AS (SELECT ... FROM main_guest_reservation_type_1 LEFT JOIN main_guest_reservation ... UNION ALL SELECT ... FROM main_guest_reservation_type_2 LEFT JOIN main_guest_reservation ...)
SELECT ... FROM unioned
```

## CTE Analysis

- **CTEs:** 8

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | Filter: StayingDate >= today(), IsDeleted = 0 |
| 2 | reservation | Reservation | vp_prod_ops_front_office | Filter: Status = 'Reserved', isNotNull(ArrivalDate) |
| 3 | pms_profile | PmsProfile | vp_prod_ops_front_office | Computed: getFullName(LastName, FirstName) |
| 4 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 5 | main_guest_reservation | reservation + reservation_room_rate + pms_profile (3 aliases) + pro_hotel | Multiple | 5 JOINs, composite key generation |
| 6 | main_guest_reservation_type_1 | main_guest_reservation CTE | - | Aggregated: GROUP BY key_type_1 HAVING cnt > 1 |
| 7 | main_guest_reservation_type_2 | main_guest_reservation CTE | - | Aggregated: GROUP BY key_type_2 HAVING cnt > 1 |
| 8 | unioned | main_guest_reservation_type_1 + main_guest_reservation_type_2 + main_guest_reservation | - | UNION ALL of 2 LEFT JOINs |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation_room_rate | vp_prod_ops_front_office | ReservationRoomRate |
| reservation | vp_prod_ops_front_office | Reservation |
| pms_profile (guest_profile, company_profile, travel_agent_profile) | vp_prod_ops_front_office | PmsProfile |
| pro_hotel | vp_prod_pms_property | pro_hotel |

## Main Guest Reservation CTE JOIN Operations (5 JOINs)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | reservation | reservation_room_rate | INNER | reservation_room_rate.reservation_id = reservation.reservation_id | NO |
| 2 | reservation | pms_profile (guest_profile) | LEFT | reservation.reservation_id = guest_profile.reservation_id AND reservation.main_guest_profile_id = guest_profile.id | NO |
| 3 | reservation | pms_profile (company_profile) | LEFT | reservation.reservation_id = company_profile.reservation_id AND company_profile.id = reservation.company_profile_id | NO |
| 4 | reservation | pms_profile (travel_agent_profile) | LEFT | reservation.reservation_id = travel_agent_profile.reservation_id AND travel_agent_profile.id = reservation.travel_agent_profile_id | NO |
| 5 | reservation | pro_hotel | LEFT | binToString(reservation.property_id) = pro_hotel.id | YES |

## Unioned CTE JOIN Operations (2 JOINs)

| # | Source CTE | Target CTE | Join Type | Condition | Cross-DB |
|---|-----------|-----------|-----------|-----------|----------|
| 6 | main_guest_reservation_type_1 | main_guest_reservation | LEFT | main_guest_reservation.key_type_1 = main_guest_reservation_type_1.key_type_1 | NO |
| 7 | main_guest_reservation_type_2 | main_guest_reservation | LEFT | main_guest_reservation.key_type_2 = main_guest_reservation_type_2.key_type_2 | NO |

## Join Patterns

- **Total JOINs:** 7 (across CTEs)
- **INNER:** 1
- **LEFT:** 6
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 5)
- **Max Chain Depth:** 2 (reservation → reservation_room_rate, pms_profile, pro_hotel; then unioned → main_guest_reservation)

## Special Patterns

- **Self-JOIN (multi-alias):** pms_profile CTE dùng 3 lần (guest_profile, company_profile, travel_agent_profile)
- **binToString():** 1 JOIN sử dụng binToString() (JOIN 5)
- **Composite Key Generation:** key_type_1 = staying_date + full_name + dob, key_type_2 = staying_date + full_name + id_card_number
- **Duplicate Detection:** HAVING cnt > 1 on grouped composite keys
- **UNION ALL:** unioned CTE combines 2 duplicate detection types
- **Computed Columns:** full_name (getFullName), ta_com_name (multiIf), key_type_1/2 (concat + coalesce), id (MD5 hash)
- **Multi-Database:** 2 databases (vp_prod_ops_front_office, vp_prod_pms_property)
- **Star Pattern:** reservation → reservation_room_rate, pms_profile (3x), pro_hotel

## Validation Queries

```sql
-- JOIN 1: reservation INNER JOIN reservation_room_rate
SELECT r.ReservationId, rrr.ReservationId FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_ops_front_office.ReservationRoomRate rrr ON rrr.ReservationId = r.ReservationId WHERE r.Status = 'Reserved' AND isNotNull(r.ArrivalDate) AND rrr.StayingDate >= today() AND rrr.IsDeleted = 0 LIMIT 100;

-- JOIN 2: reservation LEFT JOIN pms_profile (guest_profile)
SELECT r.ReservationId, r.mainGuestProfileId, p.id, p.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.ReservationId = p.ReservationId AND r.mainGuestProfileId = p.id WHERE r.Status = 'Reserved' AND isNotNull(r.ArrivalDate) LIMIT 100;

-- JOIN 3: reservation LEFT JOIN pms_profile (company_profile)
SELECT r.ReservationId, r.companyProfileId, p.id, p.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.ReservationId = p.ReservationId AND p.id = r.companyProfileId WHERE r.Status = 'Reserved' AND isNotNull(r.ArrivalDate) LIMIT 100;

-- JOIN 4: reservation LEFT JOIN pms_profile (travel_agent_profile)
SELECT r.ReservationId, r.travelAgentProfileId, p.id, p.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.ReservationId = p.ReservationId AND p.id = r.travelAgentProfileId WHERE r.Status = 'Reserved' AND isNotNull(r.ArrivalDate) LIMIT 100;

-- JOIN 5: reservation LEFT JOIN pro_hotel
SELECT r.PropertyId, h.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id WHERE r.Status = 'Reserved' AND isNotNull(r.ArrivalDate) LIMIT 100;

-- JOIN 6: main_guest_reservation_type_1 LEFT JOIN main_guest_reservation (via key_type_1)
-- Tested via: GROUP BY composite key on Reservation + ReservationRoomRate + PmsProfile
SELECT r.ReservationId, concat(coalesce(toString(rrr.StayingDate), ''), coalesce(getFullName(p.LastName, p.FirstName), ' '), coalesce(toString(p.Dob), '')) AS key_type_1 FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_ops_front_office.ReservationRoomRate rrr ON rrr.ReservationId = r.ReservationId LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.ReservationId = p.ReservationId AND r.mainGuestProfileId = p.id WHERE r.Status = 'Reserved' AND isNotNull(r.ArrivalDate) AND rrr.StayingDate >= today() AND rrr.IsDeleted = 0 LIMIT 100;

-- JOIN 7: main_guest_reservation_type_2 LEFT JOIN main_guest_reservation (via key_type_2)
-- Tested via: GROUP BY composite key on Reservation + ReservationRoomRate + PmsProfile
SELECT r.ReservationId, concat(coalesce(toString(rrr.StayingDate), ''), coalesce(getFullName(p.LastName, p.FirstName), ' '), coalesce(p.IdCardNumber, '')) AS key_type_2 FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_ops_front_office.ReservationRoomRate rrr ON rrr.ReservationId = r.ReservationId LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.ReservationId = p.ReservationId AND r.mainGuestProfileId = p.id WHERE r.Status = 'Reserved' AND isNotNull(r.ArrivalDate) AND rrr.StayingDate >= today() AND rrr.IsDeleted = 0 LIMIT 100;
```
