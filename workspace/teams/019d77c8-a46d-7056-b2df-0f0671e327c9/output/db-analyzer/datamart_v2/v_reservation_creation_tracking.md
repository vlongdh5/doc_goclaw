# View: v_reservation_creation_tracking

## DDL Summary

```sql
CREATE VIEW datamart_v2.v_reservation_creation_tracking
AS WITH
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE excludeProperty(...)),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(...)),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(...)),
    profile AS (SELECT ... FROM vp_prod_ops_pms_profile.Profile WHERE excludeProperty(...)),
    block_booking AS (SELECT ... FROM vp_prod_ops_front_office.BlockBookingV2 WHERE excludeProperty(...)),
    fo_reservation_room_rate AS (SELECT ... FROM vp_prod_ops_front_office.ReservationRoomRate WHERE IsDeleted=0),
    booking_reservation_room_rate AS (SELECT ... FROM vp_prod_res_booking.ReservationRoomRate),
    pms_rate_allotment AS (SELECT ... FROM vp_prod_pms_rate.Allotment WHERE excludeProperty(...)),
    purpose_of_stay AS (SELECT ... FROM vp_prod_ops_front_office.PurposeOfStay WHERE excludeProperty(...)),
    booking_reservation AS (SELECT ... FROM vp_prod_res_booking.Reservation WHERE excludeProperty(...)),
    automation_posting_activity AS (SELECT reservation_id, sum(Price*Quantity) FROM vp_prod_ops_transaction_account.AutomationPostingActivity GROUP BY 1),
    room_type AS (SELECT id, isPseudo FROM vp_prod_pms_property.pro_room_type WHERE isDeleted=0),
    final AS (SELECT ... FROM reservation
        INNER JOIN pro_hotel ON reservation.property_id = pro_hotel.id
        LEFT JOIN pms_profile AS pp_booker ON reservation.booker_profile_id = pp_booker.id
        LEFT JOIN pms_profile AS pp_mainguest ON reservation.main_guest_profile_id = pp_mainguest.id
        LEFT JOIN profile AS pf_mainguest ON pp_mainguest.reference_id = pf_mainguest.id
        LEFT JOIN pms_profile AS pp_travelagent ON reservation.travel_agent_profile_id = pp_travelagent.id
        LEFT JOIN pms_profile AS pp_company ON reservation.company_profile_id = pp_company.id
        LEFT JOIN profile AS pf_travelagent ON pp_travelagent.reference_id = pf_travelagent.id AND pf_travelagent.state = 'ACTIVE'
        LEFT JOIN profile AS pf_company ON pp_company.reference_id = pf_company.id AND pf_company.state = 'ACTIVE'
        LEFT JOIN block_booking ON reservation.block_booking_id = block_booking.id
        LEFT JOIN fo_reservation_room_rate ON reservation.reservation_id = fo_reservation_room_rate.reservation_id AND reservation.arrival_date = fo_reservation_room_rate.staying_date
        LEFT JOIN booking_reservation_room_rate ON booking_reservation_room_rate.reservation_id = reservation.reservation_id AND DATE(booking_reservation_room_rate.stay_date) = reservation.arrival_date
        LEFT JOIN pms_rate_allotment ON booking_reservation_room_rate.allotment_id = pms_rate_allotment.uuid_id
        LEFT JOIN purpose_of_stay ON reservation.purpose_of_stay_id = purpose_of_stay.id
        LEFT JOIN booking_reservation ON reservation.reservation_id = booking_reservation.id
        LEFT JOIN automation_posting_activity ON reservation.reservation_id = automation_posting_activity.reservation_id
        LEFT JOIN room_type ON reservation.room_type_id = room_type.id
        LIMIT 1 BY reservation.reservation_id)
SELECT ... FROM final WHERE (is_deleted = 0 OR isNull(is_deleted)) AND (room_type_is_pseudo = 0 OR (room_type_is_pseudo = 1 AND room_type_code = 'PM'))
```

## CTE Analysis

- **CTEs:** 13 (+ final)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation | Reservation | vp_prod_ops_front_office | Filter: excludeProperty |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty |
| 3 | pms_profile | PmsProfile | vp_prod_ops_front_office | Computed: full_name, binToString(Id) |
| 4 | profile | Profile | vp_prod_ops_pms_profile | Filter: excludeProperty |
| 5 | block_booking | BlockBookingV2 | vp_prod_ops_front_office | Filter: excludeProperty |
| 6 | fo_reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | Filter: IsDeleted=0 |
| 7 | booking_reservation_room_rate | ReservationRoomRate | vp_prod_res_booking | |
| 8 | pms_rate_allotment | Allotment | vp_prod_pms_rate | Filter: excludeProperty |
| 9 | purpose_of_stay | PurposeOfStay | vp_prod_ops_front_office | Filter: excludeProperty |
| 10 | booking_reservation | Reservation | vp_prod_res_booking | Filter: excludeProperty |
| 11 | automation_posting_activity | AutomationPostingActivity | vp_prod_ops_transaction_account | Aggregated: sum(Price*Quantity) GROUP BY reservation_id |
| 12 | room_type | pro_room_type | vp_prod_pms_property | Filter: isDeleted=0 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation | vp_prod_ops_front_office | Reservation |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| pms_profile (pp_booker, pp_mainguest, pp_travelagent, pp_company) | vp_prod_ops_front_office | PmsProfile |
| profile (pf_mainguest, pf_travelagent, pf_company) | vp_prod_ops_pms_profile | Profile |
| block_booking | vp_prod_ops_front_office | BlockBookingV2 |
| fo_reservation_room_rate | vp_prod_ops_front_office | ReservationRoomRate |
| booking_reservation_room_rate | vp_prod_res_booking | ReservationRoomRate |
| pms_rate_allotment | vp_prod_pms_rate | Allotment |
| purpose_of_stay | vp_prod_ops_front_office | PurposeOfStay |
| booking_reservation | vp_prod_res_booking | Reservation |
| automation_posting_activity | vp_prod_ops_transaction_account | AutomationPostingActivity |
| room_type | vp_prod_pms_property | pro_room_type |

## Main Query JOIN Operations (final CTE)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | reservation | pro_hotel | INNER | reservation.property_id = pro_hotel.id | YES |
| 2 | reservation | pms_profile (pp_booker) | LEFT | reservation.booker_profile_id = pp_booker.id | NO |
| 3 | reservation | pms_profile (pp_mainguest) | LEFT | reservation.main_guest_profile_id = pp_mainguest.id | NO |
| 4 | pms_profile (pp_mainguest) | profile (pf_mainguest) | LEFT | pp_mainguest.reference_id = pf_mainguest.id | YES |
| 5 | reservation | pms_profile (pp_travelagent) | LEFT | reservation.travel_agent_profile_id = pp_travelagent.id | NO |
| 6 | reservation | pms_profile (pp_company) | LEFT | reservation.company_profile_id = pp_company.id | NO |
| 7 | pms_profile (pp_travelagent) | profile (pf_travelagent) | LEFT | pp_travelagent.reference_id = pf_travelagent.id AND pf_travelagent.state = 'ACTIVE' | YES |
| 8 | pms_profile (pp_company) | profile (pf_company) | LEFT | pp_company.reference_id = pf_company.id AND pf_company.state = 'ACTIVE' | YES |
| 9 | reservation | block_booking | LEFT | reservation.block_booking_id = block_booking.id | NO |
| 10 | reservation | fo_reservation_room_rate | LEFT | reservation.reservation_id = fo_reservation_room_rate.reservation_id AND reservation.arrival_date = fo_reservation_room_rate.staying_date | NO |
| 11 | reservation | booking_reservation_room_rate | LEFT | booking_reservation_room_rate.reservation_id = reservation.reservation_id AND DATE(booking_reservation_room_rate.stay_date) = reservation.arrival_date | YES |
| 12 | booking_reservation_room_rate | pms_rate_allotment | LEFT | booking_reservation_room_rate.allotment_id = pms_rate_allotment.uuid_id | YES |
| 13 | reservation | purpose_of_stay | LEFT | reservation.purpose_of_stay_id = purpose_of_stay.id | NO |
| 14 | reservation | booking_reservation | LEFT | reservation.reservation_id = booking_reservation.id | YES |
| 15 | reservation | automation_posting_activity | LEFT | reservation.reservation_id = automation_posting_activity.reservation_id | YES |
| 16 | reservation | room_type | LEFT | reservation.room_type_id = room_type.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 16
- **INNER:** 1
- **LEFT:** 15
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 7
- **Max Chain Depth:** 3 (reservation → pms_profile → profile; reservation → booking_reservation_room_rate → pms_rate_allotment)

## Special Patterns

- **Composite Key JOINs:** JOINs 10, 11 (2-col: reservation_id + date)
- **binToString():** Nhiều CTEs sử dụng binToString() cho ID columns
- **Self-JOIN (multi-alias):** pms_profile dùng 4 lần (pp_booker, pp_mainguest, pp_travelagent, pp_company); profile dùng 3 lần (pf_mainguest, pf_travelagent, pf_company)
- **Chain pattern:** reservation → pms_profile → profile (JOINs 3→4, 5→7, 6→8)
- **Date-range JOINs:** JOINs 10, 11 (arrival_date = staying_date/stay_date)
- **Aggregated CTE:** automation_posting_activity (sum GROUP BY)
- **Computed columns:** payment_status, guarantee_type (caseWithExpression), night (dateDiff), full_name (trimBoth concat)
- **Multi-Database:** 7 databases involved
- **LIMIT 1 BY:** final CTE sử dụng LIMIT 1 BY reservation.reservation_id
- **Filter:** is_deleted = 0 OR isNull(is_deleted); room_type_is_pseudo = 0 OR (room_type_is_pseudo = 1 AND room_type_code = 'PM')

## Validation Queries

```sql
-- JOIN 1: reservation INNER JOIN pro_hotel
SELECT r.PropertyId, h.id FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 2: reservation LEFT JOIN pms_profile (booker)
SELECT r.BookerProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON binToString(r.BookerProfileId) = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 3: reservation LEFT JOIN pms_profile (main_guest)
SELECT r.mainGuestProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON binToString(r.mainGuestProfileId) = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 4: pms_profile LEFT JOIN profile (chain from main_guest)
SELECT p.referenceId, pf.Id FROM vp_prod_ops_front_office.PmsProfile p LEFT JOIN vp_prod_ops_pms_profile.Profile pf ON p.referenceId = pf.Id WHERE excludeProperty(binToString(p.PropertyId)) = 1 LIMIT 100;

-- JOIN 5: reservation LEFT JOIN pms_profile (travel_agent)
SELECT r.TravelAgentProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON binToString(r.TravelAgentProfileId) = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 6: reservation LEFT JOIN pms_profile (company)
SELECT r.CompanyProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON binToString(r.CompanyProfileId) = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 7: pms_profile LEFT JOIN profile (travel_agent chain)
SELECT p.referenceId, pf.Id FROM vp_prod_ops_front_office.PmsProfile p LEFT JOIN vp_prod_ops_pms_profile.Profile pf ON p.referenceId = pf.Id AND pf.state = 'ACTIVE' WHERE excludeProperty(binToString(p.PropertyId)) = 1 LIMIT 100;

-- JOIN 8: pms_profile LEFT JOIN profile (company chain)
SELECT p.referenceId, pf.Id FROM vp_prod_ops_front_office.PmsProfile p LEFT JOIN vp_prod_ops_pms_profile.Profile pf ON p.referenceId = pf.Id AND pf.state = 'ACTIVE' WHERE excludeProperty(binToString(p.PropertyId)) = 1 LIMIT 100;

-- JOIN 9: reservation LEFT JOIN block_booking
SELECT r.BlockBookingId, bb.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.BlockBookingV2 bb ON binToString(r.BlockBookingId) = bb.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 10: reservation LEFT JOIN fo_reservation_room_rate (date-range)
SELECT r.ReservationId, rrr.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.ReservationRoomRate rrr ON binToString(r.ReservationId) = rrr.ReservationId AND r.ArrivalDate = rrr.StayingDate WHERE rrr.IsDeleted = 0 LIMIT 100;

-- JOIN 11: reservation LEFT JOIN booking_reservation_room_rate (date-range, cross-DB)
SELECT r.ReservationId, brrr.ReservationID FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_res_booking.ReservationRoomRate brrr ON binToString_35(r.ReservationId) = brrr.ReservationID AND DATE(brrr.StayDate) = r.ArrivalDate LIMIT 100;

-- JOIN 12: booking_reservation_room_rate LEFT JOIN pms_rate_allotment
SELECT brrr.AllotmentId, a.uuid_id FROM vp_prod_res_booking.ReservationRoomRate brrr LEFT JOIN vp_prod_pms_rate.Allotment a ON brrr.AllotmentId = a.uuid_id LIMIT 100;

-- JOIN 13: reservation LEFT JOIN purpose_of_stay
SELECT r.PurposeOfStayId, pos.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PurposeOfStay pos ON binToString(r.PurposeOfStayId) = pos.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 14: reservation LEFT JOIN booking_reservation (cross-DB)
SELECT r.ReservationId, br.ID FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_res_booking.Reservation br ON binToString(r.ReservationId) = binToString_35(br.ID) LIMIT 100;

-- JOIN 15: reservation LEFT JOIN automation_posting_activity
SELECT r.ReservationId, apa.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_transaction_account.AutomationPostingActivity apa ON r.ReservationId = apa.ReservationId LIMIT 100;

-- JOIN 16: reservation LEFT JOIN room_type
SELECT r.RoomTypeId, rt.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_pms_property.pro_room_type rt ON binToString(r.RoomTypeId) = rt.id WHERE rt.isDeleted = 0 LIMIT 100;
```
