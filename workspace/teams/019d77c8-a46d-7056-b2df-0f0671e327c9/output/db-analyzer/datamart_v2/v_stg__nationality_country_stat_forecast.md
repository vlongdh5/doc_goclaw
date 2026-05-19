# View: v_stg__nationality_country_stat_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__nationality_country_stat_forecast UUID '6a89615a-2585-46b1-9f07-fa1fcdb6bf8d'
AS WITH
    staying AS (SELECT Id, ReservationId, ProfileId, Status FROM vp_prod_ops_front_office.Staying WHERE excludeProperty(binToString(PropertyId)) = 1),
    reservation AS (SELECT ReservationId, Id, PropertyId, ArrivalDate, DepartureDate, ConfirmationNumber, RoomTypeCode, Status FROM vp_prod_ops_front_office.Reservation WHERE excludeProperty(binToString(PropertyId)) = 1),
    reservation_room_rate AS (SELECT Id, ReservationId, StayingDate FROM vp_prod_ops_front_office.ReservationRoomRate WHERE excludeProperty(binToString(PropertyId)) = 1),
    pro_hotel AS (SELECT id, code, organizationId AS organization_id FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1),
    pms_profile AS (SELECT Id, ReferenceId, trimBoth(concat(coalesce(LastName,''), ' ', coalesce(FirstName,''))) AS full_name, Title, ProfileType, coalesce(CountryCode,'') AS country_code, coalesce(Nationality,'') AS nationality_code, upper(Title) AS title_upper FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(PropertyId) = 1),
    profile AS (SELECT Id, coalesce(CountryCode,'') AS country_code, coalesce(NationalityCode,'') AS nationality_code FROM vp_prod_ops_pms_profile.Profile WHERE excludeProperty(PropertyId) = 1)
SELECT pro_hotel.code AS resort, ..., multiIf(isNotNull(pms_profile.reference_id), profile.country_code, pms_profile.country_code) AS country, ..., lower(hex(MD5(concat(staying.id, '-', reservation.id, '-', reservation_room_rate.id, '-', pro_hotel.id, '-', pms_profile.id, '-', profile.id)))) AS id
FROM staying
LEFT JOIN reservation ON staying.reservation_id = reservation.reservation_id
LEFT JOIN reservation_room_rate ON reservation.reservation_id = reservation_room_rate.reservation_id
LEFT JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
LEFT JOIN pms_profile ON staying.profile_id = pms_profile.id
LEFT JOIN profile ON pms_profile.reference_id = profile.id
WHERE reservation.status NOT IN ('Canceled', 'Noshow', 'Checkout') AND reservation_room_rate.staying_date >= today()
```

## CTE Analysis

- **CTEs:** 6

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | staying | Staying | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |
| 2 | reservation | Reservation | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |
| 3 | reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |
| 4 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty(id) = 1 |
| 5 | pms_profile | PmsProfile | vp_prod_ops_front_office | Filter: excludeProperty(PropertyId) = 1; computed: full_name, title_upper, country_code, nationality_code |
| 6 | profile | Profile | vp_prod_ops_pms_profile | Filter: excludeProperty(PropertyId) = 1; coalesce for country_code, nationality_code |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| staying | vp_prod_ops_front_office | Staying |
| reservation | vp_prod_ops_front_office | Reservation |
| reservation_room_rate | vp_prod_ops_front_office | ReservationRoomRate |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| profile | vp_prod_ops_pms_profile | Profile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | staying | reservation | LEFT | staying.reservation_id = reservation.reservation_id | NO |
| 2 | reservation | reservation_room_rate | LEFT | reservation.reservation_id = reservation_room_rate.reservation_id | NO |
| 3 | reservation | pro_hotel | LEFT | binToString(reservation.property_id) = pro_hotel.id | YES |
| 4 | staying | pms_profile | LEFT | staying.profile_id = pms_profile.id | NO |
| 5 | pms_profile | profile | LEFT | pms_profile.reference_id = profile.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 5 (note: 6 CTEs but only 5 JOINs)
- **INNER:** 0
- **LEFT:** 5
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 3, 5)
- **Max Chain Depth:** 3 (staying → reservation → reservation_room_rate/pro_hotel; staying → pms_profile → profile)
- **binToString():** JOIN 3
- **Multi-Database:** 4 databases involved (vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile)

## Special Patterns

- **multiIf country/nationality:** Prioritizes profile.country_code over pms_profile.country_code when reference_id IS NOT NULL — fallback pattern for linked profiles
- **multiIf arr_rooms:** MainGuest + arrival_date = staying_date + room_type NOT IN ('PM', 'PF')
- **multiIf arr_persons:** Excludes 'BA' title (likely Baby) + room_type NOT IN ('PM', 'PF') + staying.status IN ('Inhouse', 'Checkout', 'Reserved') + arrival_date = staying_date
- **multiIf stay_rooms:** MainGuest + room_type NOT IN ('PM', 'PF')
- **multiIf stay_persons:** Excludes 'BA' title + room_type NOT IN ('PM', 'PF')
- **multiIf primary_yn:** 'Y' for MainGuest, 'N' otherwise
- **MD5 hashing:** id = lower(hex(MD5(concat(staying.id, '-', reservation.id, '-', reservation_room_rate.id, '-', pro_hotel.id, '-', pms_profile.id, '-', profile.id)))) — 6-component composite hash
- **excludeProperty():** Custom function used in all 6 CTEs
- **Computed columns:** full_name (trimBoth + concat), title_upper (upper(Title)), country_code/nationality_code (coalesce)
- **Forecast filter:** reservation_room_rate.staying_date >= today() — future-looking only
- **Status filter:** reservation.status NOT IN ('Canceled', 'Noshow', 'Checkout')
- **Star pattern:** staying → {reservation, pms_profile}; reservation → {reservation_room_rate, pro_hotel}; pms_profile → profile
- **Chain pattern 1:** staying → reservation → reservation_room_rate/pro_hotel
- **Chain pattern 2:** staying → pms_profile → profile

## Validation Queries

```sql
-- JOIN 1: staying LEFT JOIN reservation
SELECT s.ReservationId, r.ReservationId FROM vp_prod_ops_front_office.Staying s LEFT JOIN vp_prod_ops_front_office.Reservation r ON s.ReservationId = r.ReservationId WHERE excludeProperty(binToString(s.PropertyId)) = 1 AND excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;

-- JOIN 2: reservation LEFT JOIN reservation_room_rate
SELECT r.ReservationId, rrr.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.ReservationRoomRate rrr ON r.ReservationId = rrr.ReservationId WHERE excludeProperty(binToString(r.PropertyId)) = 1 AND excludeProperty(binToString(rrr.PropertyId)) = 1 LIMIT 100;

-- JOIN 3: reservation LEFT JOIN pro_hotel
SELECT r.PropertyId, ph.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_pms_property.pro_hotel ph ON binToString(r.PropertyId) = ph.id WHERE excludeProperty(binToString(r.PropertyId)) = 1 AND excludeProperty(ph.id) = 1 LIMIT 100;

-- JOIN 4: staying LEFT JOIN pms_profile
SELECT s.ProfileId, pp.Id FROM vp_prod_ops_front_office.Staying s LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON s.ProfileId = pp.Id WHERE excludeProperty(binToString(s.PropertyId)) = 1 AND excludeProperty(pp.PropertyId) = 1 LIMIT 100;

-- JOIN 5: pms_profile LEFT JOIN profile
SELECT pp.ReferenceId, p.Id FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_pms_profile.Profile p ON pp.ReferenceId = p.Id WHERE excludeProperty(pp.PropertyId) = 1 AND excludeProperty(p.PropertyId) = 1 LIMIT 100;
```
