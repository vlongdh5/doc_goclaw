# View: v_gih_rate_check

## DDL

```sql
CREATE VIEW datamart_v2.v_gih_rate_check UUID '1744783a-bb33-43c7-9705-df0c14a7f159'
AS WITH
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation),
    reservation_room_rate AS (SELECT ... FROM vp_prod_ops_front_office.ReservationRoomRate WHERE IsDeleted = 0),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel),
    reservation_origin AS (SELECT ... FROM vp_prod_ops_front_office.ReservationOrigin),
    room_assignment AS (SELECT ... FROM vp_prod_ops_front_office.RoomAssignment WHERE State = 'ACTIVE'),
    fixed_charge AS (SELECT ReservationId, sum(Price * Quantity) AS fixed_charges FROM vp_prod_ops_transaction_account.FixedCharge GROUP BY 1),
    reservation_payment AS (SELECT ... FROM vp_prod_ops_front_office.ReservationPayment),
    payment_method_config AS (SELECT ... FROM vp_prod_ops_front_office.PaymentMethodConfig),
    reservation_payment_details AS (SELECT ... FROM reservation_payment LEFT JOIN payment_method_config ON reservation_payment.payment_method_id = binToString(payment_method_config.id)),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile),
    staying AS (SELECT ... FROM vp_prod_ops_front_office.Staying)
SELECT ...
FROM reservation
LEFT JOIN reservation_room_rate ON reservation.reservation_id = reservation_room_rate.reservation_id
LEFT JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
LEFT JOIN reservation_origin ON reservation.origin_id = reservation_origin.id
LEFT JOIN room_assignment ON reservation.reservation_id = room_assignment.reservation_id
LEFT JOIN fixed_charge ON binToString(reservation.reservation_id) = fixed_charge.reservation_id
LEFT JOIN reservation_payment_details ON reservation.reservation_id = reservation_payment_details.reservation_id
INNER JOIN pms_profile ON reservation.reservation_id = pms_profile.reservation_id
LEFT JOIN staying ON pms_profile.id = staying.profile_id
WHERE (reservation.booking_date != timestamp('0001-01-01 00:00:00')) AND (reservation.status IN ('Inhouse', 'Checkout')) AND (pms_profile.profile_type IN ('MainGuest', 'AccompanyGuest'))
```

## CTE Analysis

- **CTEs:** 11

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation | Reservation | vp_prod_ops_front_office | |
| 2 | reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | Filter: IsDeleted = 0 |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 4 | reservation_origin | ReservationOrigin | vp_prod_ops_front_office | |
| 5 | room_assignment | RoomAssignment | vp_prod_ops_front_office | Filter: State = 'ACTIVE' |
| 6 | fixed_charge | FixedCharge | vp_prod_ops_transaction_account | Aggregated: sum(Price*Quantity) GROUP BY ReservationId |
| 7 | reservation_payment | ReservationPayment | vp_prod_ops_front_office | |
| 8 | payment_method_config | PaymentMethodConfig | vp_prod_ops_front_office | |
| 9 | reservation_payment_details | reservation_payment + payment_method_config | vp_prod_ops_front_office | LEFT JOIN with binToString |
| 10 | pms_profile | PmsProfile | vp_prod_ops_front_office | Computed: guest_full_name (concat) |
| 11 | staying | Staying | vp_prod_ops_front_office | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation | vp_prod_ops_front_office | Reservation |
| reservation_room_rate | vp_prod_ops_front_office | ReservationRoomRate |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| reservation_origin | vp_prod_ops_front_office | ReservationOrigin |
| room_assignment | vp_prod_ops_front_office | RoomAssignment |
| fixed_charge | vp_prod_ops_transaction_account | FixedCharge |
| reservation_payment_details | vp_prod_ops_front_office | ReservationPayment, PaymentMethodConfig |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| staying | vp_prod_ops_front_office | Staying |

## CTE-level JOINs

| # | Source CTE | Target CTE | Join Type | Condition | Cross-DB |
|---|-----------|-----------|-----------|-----------|----------|
| 1 | reservation_payment | payment_method_config | LEFT | reservation_payment.payment_method_id = binToString(payment_method_config.id) | NO |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 2 | reservation | reservation_room_rate | LEFT | reservation.reservation_id = reservation_room_rate.reservation_id | NO |
| 3 | reservation | pro_hotel | LEFT | binToString(reservation.property_id) = pro_hotel.id | YES |
| 4 | reservation | reservation_origin | LEFT | reservation.origin_id = reservation_origin.id | NO |
| 5 | reservation | room_assignment | LEFT | reservation.reservation_id = room_assignment.reservation_id | NO |
| 6 | reservation | fixed_charge (CTE) | LEFT | binToString(reservation.reservation_id) = fixed_charge.reservation_id | YES |
| 7 | reservation | reservation_payment_details (CTE) | LEFT | reservation.reservation_id = reservation_payment_details.reservation_id | NO |
| 8 | reservation | pms_profile | INNER | reservation.reservation_id = pms_profile.reservation_id | NO |
| 9 | pms_profile | staying | LEFT | pms_profile.id = staying.profile_id | NO |

## Join Patterns

- **Total JOINs:** 9 (1 CTE-level + 8 main query)
- **INNER:** 1
- **LEFT:** 8
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOINs 3, 6)
- **Max Chain Depth:** 2 (reservation → pms_profile → staying; reservation → reservation_room_rate, pro_hotel, reservation_origin, room_assignment, fixed_charge, reservation_payment_details)

## Special Patterns

- **binToString():** 3 JOINs sử dụng binToString() (JOINs 1, 3, 6)
- **Aggregated CTEs:** fixed_charge (sum Price*Quantity), reservation_payment_details
- **Computed Columns:** guest_full_name (concat), multiIf for adults/children/infant/person/rate amounts, hex() for IDs, MD5 not used
- **Star Pattern:** reservation → 6 tables/CTEs; pms_profile → staying
- **Multi-Database:** 2 databases (vp_prod_ops_front_office, vp_prod_ops_transaction_account, vp_prod_pms_property)
- **Filter:** booking_date != '0001-01-01', status IN ('Inhouse', 'Checkout'), profile_type IN ('MainGuest', 'AccompanyGuest')

## Validation Queries

```sql
-- JOIN 1: reservation_payment LEFT JOIN payment_method_config (CTE-level)
SELECT rp.PaymentMethodId, pmc.id FROM vp_prod_ops_front_office.ReservationPayment rp LEFT JOIN vp_prod_ops_front_office.PaymentMethodConfig pmc ON rp.PaymentMethodId = binToString(pmc.id) LIMIT 100;

-- JOIN 2: reservation LEFT JOIN reservation_room_rate
SELECT r.ReservationId, rrr.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.ReservationRoomRate rrr ON r.ReservationId = rrr.ReservationId WHERE rrr.IsDeleted = 0 LIMIT 100;

-- JOIN 3: reservation LEFT JOIN pro_hotel
SELECT r.PropertyId, h.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id LIMIT 100;

-- JOIN 4: reservation LEFT JOIN reservation_origin
SELECT r.OriginId, ro.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.ReservationOrigin ro ON r.OriginId = ro.id LIMIT 100;

-- JOIN 5: reservation LEFT JOIN room_assignment
SELECT r.ReservationId, ra.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.RoomAssignment ra ON r.ReservationId = ra.ReservationId WHERE ra.State = 'ACTIVE' LIMIT 100;

-- JOIN 6: reservation LEFT JOIN fixed_charge (aggregated CTE)
SELECT r.ReservationId, fc.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN (SELECT ReservationId, sum(Price * Quantity) AS fixed_charges FROM vp_prod_ops_transaction_account.FixedCharge GROUP BY 1) fc ON binToString(r.ReservationId) = fc.ReservationId LIMIT 100;

-- JOIN 7: reservation LEFT JOIN reservation_payment_details (CTE)
SELECT r.ReservationId, rpd.reservation_id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN (SELECT rp.reservation_id, pmc.code, pmc.type, pmc.description FROM vp_prod_ops_front_office.ReservationPayment rp LEFT JOIN vp_prod_ops_front_office.PaymentMethodConfig pmc ON rp.PaymentMethodId = binToString(pmc.id)) rpd ON r.ReservationId = rpd.reservation_id LIMIT 100;

-- JOIN 8: reservation INNER JOIN pms_profile
SELECT r.ReservationId, p.ReservationId FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_ops_front_office.PmsProfile p ON r.ReservationId = p.ReservationId LIMIT 100;

-- JOIN 9: pms_profile LEFT JOIN staying
SELECT p.Id, s.ProfileId FROM vp_prod_ops_front_office.PmsProfile p LEFT JOIN vp_prod_ops_front_office.Staying s ON p.Id = s.ProfileId LIMIT 100;
```
