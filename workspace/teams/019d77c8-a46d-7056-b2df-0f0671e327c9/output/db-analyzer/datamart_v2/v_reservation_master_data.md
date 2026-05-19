# View: v_reservation_master_data

## DDL Summary

```sql
CREATE VIEW datamart_v2.v_reservation_master_data
AS WITH
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE excludeProperty(...)),
    reservation_room_rate AS (SELECT ... FROM vp_prod_ops_front_office.ReservationRoomRate WHERE IsDeleted=0 AND date filter),
    reservation_room_rate_team_3 AS (SELECT ... FROM vp_prod_res_booking.ReservationRoomRate),
    profile_guest AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(...)),
    profile AS (SELECT ... FROM vp_prod_ops_pms_profile.Profile WHERE excludeProperty(...)),
    profile_agent_company AS (SELECT ... FROM datamart_v2.v_stg__profile_alias),
    profile_booker AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(...)),
    check_in AS (SELECT ... FROM vp_prod_ops_front_office.CheckIn WHERE excludeProperty(...)),
    pro_room_type AS (SELECT ... FROM vp_prod_pms_property.pro_room_type),
    pro_room_class AS (SELECT ... FROM vp_prod_pms_property.pro_room_class),
    purpose_of_stay AS (SELECT ... FROM vp_prod_ops_front_office.PurposeOfStay),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(...)),
    cts_organization AS (SELECT ... FROM vp_prod_cts_customer.cts_organization),
    allotment AS (SELECT ... FROM vp_prod_pms_rate.Allotment WHERE excludeProperty(...)),
    special_request AS (SELECT ReservationId, groupConcatDistinct(Name) FROM vp_prod_ops_front_office.SpecialRequest GROUP BY 1),
    automation_posting AS (SELECT ... FROM vp_prod_ops_transaction_account.AutomationPostingActivity WHERE excludeProperty(...)),
    add_amount AS (SELECT ReservationId, ExecuteDate, sum(multiIf(...)) FROM automation_posting WHERE State=1 AND Price!=0 GROUP BY 1,2),
    final_table AS (SELECT ... FROM reservation
        INNER JOIN reservation_room_rate ON reservation.ReservationId = reservation_room_rate.ReservationId
        LEFT JOIN profile_guest ON reservation.mainGuestProfileId = profile_guest.Id
        LEFT JOIN profile ON profile_guest.ReferenceId = profile.Id
        LEFT JOIN profile_agent_company AS profile_agent ON binToString(reservation.TravelAgentProfileId) = profile_agent.id AND binToString(reservation.ReservationId) = profile_agent.reservation_id
        LEFT JOIN profile_agent_company AS profile_company ON binToString(reservation.CompanyProfileId) = profile_company.id AND binToString(reservation.ReservationId) = profile_company.reservation_id
        LEFT JOIN profile_booker ON reservation.BookerProfileId = profile_booker.Id
        LEFT JOIN check_in ON reservation.ReservationId = check_in.ReservationId
        LEFT JOIN pro_room_type ON reservation_room_rate.RoomTypeCode = pro_room_type.code AND binToString(reservation.PropertyId) = pro_room_type.hotelId AND pro_room_type.isDeleted = 0
        LEFT JOIN pro_room_class ON pro_room_type.roomClassId = pro_room_class.id AND binToString(reservation.PropertyId) = pro_room_class.hotelId
        LEFT JOIN purpose_of_stay ON reservation.PurposeOfStayId = purpose_of_stay.Id
        LEFT JOIN pro_hotel ON binToString(reservation.PropertyId) = pro_hotel.id
        LEFT JOIN cts_organization ON pro_hotel.organizationId = cts_organization.id
        LEFT JOIN reservation_room_rate_team_3 ON binToString(reservation.ReservationId) = binToString_35(reservation_room_rate_team_3.ReservationID) AND DATE(reservation_room_rate_team_3.StayDate) = reservation_room_rate.StayingDate
        LEFT JOIN allotment ON reservation_room_rate_team_3.AllotmentId = binToString_1(allotment.id)
        LEFT JOIN special_request ON reservation.ReservationId = special_request.ReservationId
        LEFT JOIN add_amount ON binToString(reservation.ReservationId) = add_amount.ReservationId AND reservation_room_rate.StayingDate = add_amount.ExecuteDate)
SELECT * FROM final_table WHERE isNotNull(staying_date) LIMIT 1 BY reservation_id, staying_date
```

## CTE Analysis

- **CTEs:** 18 (trong đó 2 aggregated: special_request, add_amount)

## Main Query JOIN Operations (final_table CTE)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | reservation | reservation_room_rate | INNER | reservation.ReservationId = reservation_room_rate.ReservationId | NO |
| 2 | reservation | profile_guest | LEFT | reservation.mainGuestProfileId = profile_guest.Id | NO |
| 3 | profile_guest | profile | LEFT | profile_guest.ReferenceId = profile.Id | YES |
| 4 | reservation | profile_agent_company (agent) | LEFT | binToString(TravelAgentProfileId) = id AND binToString(ReservationId) = reservation_id | YES |
| 5 | reservation | profile_agent_company (company) | LEFT | binToString(CompanyProfileId) = id AND binToString(ReservationId) = reservation_id | YES |
| 6 | reservation | profile_booker | LEFT | reservation.BookerProfileId = profile_booker.Id | NO |
| 7 | reservation | check_in | LEFT | reservation.ReservationId = check_in.ReservationId | NO |
| 8 | reservation_room_rate | pro_room_type | LEFT | RoomTypeCode = code AND binToString(PropertyId) = hotelId AND isDeleted=0 | YES |
| 9 | pro_room_type | pro_room_class | LEFT | roomClassId = id AND binToString(PropertyId) = hotelId | YES |
| 10 | reservation | purpose_of_stay | LEFT | reservation.PurposeOfStayId = purpose_of_stay.Id | NO |
| 11 | reservation | pro_hotel | LEFT | binToString(PropertyId) = pro_hotel.id | YES |
| 12 | pro_hotel | cts_organization | LEFT | pro_hotel.organizationId = cts_organization.id | YES |
| 13 | reservation | reservation_room_rate_team_3 | LEFT | binToString(ReservationId) = binToString_35(ReservationID) AND DATE(StayDate) = StayingDate | YES |
| 14 | reservation_room_rate_team_3 | allotment | LEFT | AllotmentId = binToString_1(allotment.id) | YES |
| 15 | reservation | special_request | LEFT | reservation.ReservationId = special_request.ReservationId | NO |
| 16 | reservation | add_amount | LEFT | binToString(ReservationId) = add_amount.ReservationId AND StayingDate = ExecuteDate | YES |

## Join Patterns

- **Total Main Query JOINs:** 16
- **INNER:** 1
- **LEFT:** 15
- **Cross-DB JOINs:** 8
- **Max Chain Depth:** 4 (reservation → reservation_room_rate → reservation_room_rate_team_3 → allotment; reservation → profile_guest → profile)

## Special Patterns

- **Composite Key JOINs:** 4, 5, 8, 9, 13, 16 (2-3 col each)
- **binToString():** 8 JOINs sử dụng binToString/binToString_1/binToString_35
- **Date-range JOINs:** 13 (DATE(StayDate) = StayingDate), 16 (StayingDate = ExecuteDate)
- **Self-JOIN (multi-alias):** profile_agent_company dùng 2 lần (agent, company)
- **Chain pattern:** reservation → profile_guest → profile; reservation → reservation_room_rate → reservation_room_rate_team_3 → allotment; reservation → pro_hotel → cts_organization
- **Aggregated CTEs:** special_request (groupConcatDistinct), add_amount (sum multiIf)
- **Multi-Database:** 8 databases
- **LIMIT 1 BY:** reservation_id, staying_date

## Validation Queries

```sql
-- JOIN 1: reservation INNER JOIN reservation_room_rate
SELECT r.ReservationId, rrr.ReservationId FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_ops_front_office.ReservationRoomRate rrr ON r.ReservationId = rrr.ReservationId WHERE rrr.IsDeleted = 0 LIMIT 50;

-- JOIN 2: reservation LEFT JOIN profile_guest
SELECT r.mainGuestProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON binToString(r.mainGuestProfileId) = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;

-- JOIN 3: profile_guest LEFT JOIN profile
SELECT p.ReferenceId, pf.Id FROM vp_prod_ops_front_office.PmsProfile p LEFT JOIN vp_prod_ops_pms_profile.Profile pf ON p.ReferenceId = pf.Id WHERE excludeProperty(binToString(p.PropertyId)) = 1 LIMIT 50;

-- JOIN 4: reservation LEFT JOIN profile_agent_company (agent)
SELECT r.TravelAgentProfileId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN datamart_v2.v_stg__profile_alias pa ON binToString(r.TravelAgentProfileId) = pa.id AND binToString(r.ReservationId) = pa.reservation_id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;

-- JOIN 5: reservation LEFT JOIN profile_agent_company (company) - same pattern as 4
SELECT r.CompanyProfileId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN datamart_v2.v_stg__profile_alias pa ON binToString(r.CompanyProfileId) = pa.id AND binToString(r.ReservationId) = pa.reservation_id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;

-- JOIN 6: reservation LEFT JOIN profile_booker
SELECT r.BookerProfileId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON binToString(r.BookerProfileId) = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;

-- JOIN 7: reservation LEFT JOIN check_in
SELECT r.ReservationId, ci.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.CheckIn ci ON r.ReservationId = ci.ReservationId WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;

-- JOIN 8: reservation_room_rate LEFT JOIN pro_room_type
SELECT rrr.RoomTypeCode, r.PropertyId, rt.code, rt.hotelId FROM vp_prod_ops_front_office.ReservationRoomRate rrr INNER JOIN vp_prod_ops_front_office.Reservation r ON r.ReservationId = rrr.ReservationId LEFT JOIN vp_prod_pms_property.pro_room_type rt ON rrr.RoomTypeCode = rt.code AND binToString(r.PropertyId) = rt.hotelId WHERE rrr.IsDeleted = 0 AND rt.isDeleted = 0 LIMIT 50;

-- JOIN 9: pro_room_type LEFT JOIN pro_room_class
SELECT rt.roomClassId, rc.id FROM vp_prod_pms_property.pro_room_type rt LEFT JOIN vp_prod_pms_property.pro_room_class rc ON rt.roomClassId = rc.id LIMIT 50;

-- JOIN 10: reservation LEFT JOIN purpose_of_stay
SELECT r.PurposeOfStayId, pos.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PurposeOfStay pos ON binToString(r.PurposeOfStayId) = pos.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;

-- JOIN 11: reservation LEFT JOIN pro_hotel
SELECT r.PropertyId, h.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;

-- JOIN 12: pro_hotel LEFT JOIN cts_organization
SELECT h.organizationId, o.id FROM vp_prod_pms_property.pro_hotel h LEFT JOIN vp_prod_cts_customer.cts_organization o ON h.organizationId = o.id WHERE excludeProperty(h.id) = 1 LIMIT 50;

-- JOIN 13: reservation LEFT JOIN reservation_room_rate_team_3 (date-range, cross-DB)
SELECT r.ReservationId, rrr.ReservationID FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_res_booking.ReservationRoomRate rrr ON binToString(r.ReservationId) = binToString_35(rrr.ReservationID) AND DATE(rrr.StayDate) = rrr.StayDate LIMIT 50;

-- JOIN 14: reservation_room_rate_team_3 LEFT JOIN allotment
SELECT rrr.AllotmentId, a.id FROM vp_prod_res_booking.ReservationRoomRate rrr LEFT JOIN vp_prod_pms_rate.Allotment a ON rrr.AllotmentId = binToString_1(a.id) LIMIT 50;

-- JOIN 15: reservation LEFT JOIN special_request
SELECT r.ReservationId, sr.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN (SELECT ReservationId FROM vp_prod_ops_front_office.SpecialRequest GROUP BY 1) sr ON r.ReservationId = sr.ReservationId WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;

-- JOIN 16: reservation LEFT JOIN add_amount (via AutomationPostingActivity)
SELECT r.ReservationId, apa.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_transaction_account.AutomationPostingActivity apa ON binToString(r.ReservationId) = apa.ReservationId WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 50;
```
