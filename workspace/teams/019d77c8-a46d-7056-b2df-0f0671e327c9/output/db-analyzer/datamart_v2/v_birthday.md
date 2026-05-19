# View: v_birthday

## DDL

```sql
CREATE VIEW datamart_v2.v_birthday UUID 'ab374b27-7b5f-4c4d-8fc3-fab4c9e6a11a'
AS WITH
    reservation AS (SELECT * FROM vp_prod_ops_front_office.Reservation WHERE excludeProperty(binToString(PropertyId)) = 1),
    pro_hotel AS (SELECT * FROM vp_prod_pms_property.pro_hotel),
    pms_profile AS (SELECT *, trimBoth(concat(coalesce(LastName, ''), ' ', coalesce(FirstName, ''))) AS full_name FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(PropertyId) = 1),
    staying AS (SELECT * FROM vp_prod_ops_front_office.Staying),
    company AS (SELECT * FROM pms_profile WHERE ProfileType = 'Company'),
    travel_agent AS (SELECT * FROM pms_profile WHERE ProfileType = 'TravelAgent')
SELECT
    hex(staying.Id) AS id,
    reservation.ArrivalDate AS arrival_date,
    reservation.DepartureDate AS departure_date,
    reservation.RoomTypeCode AS room_type_code,
    reservation.Status AS resv_status,
    pms_profile.full_name AS guest_name,
    staying.Status AS guest_status,
    pro_hotel.code AS code,
    pms_profile.VipCode AS vip_code,
    pms_profile.Country AS country,
    pms_profile.Dob AS dob,
    toDayOfMonth(pms_profile.Dob) AS day,
    toMonth(pms_profile.Dob) AS month,
    multiIf(isNull(reservation.TravelAgentProfileId) AND isNotNull(reservation.CompanyProfileId), company.full_name, isNotNull(reservation.TravelAgentProfileId) AND isNull(reservation.CompanyProfileId), travel_agent.full_name, isNotNull(reservation.TravelAgentProfileId) AND isNotNull(reservation.CompanyProfileId), concat(company.full_name, '/', travel_agent.full_name), NULL) AS ta_com_name,
    reservation.AssignedRoomNumber AS room_number,
    pms_profile.ProfileType AS profile_type,
    reservation.ConfirmationNumber AS confirmation_number,
    pro_hotel.id AS property_id,
    pro_hotel.organizationId AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM reservation
LEFT JOIN pro_hotel ON binToString(reservation.PropertyId) = pro_hotel.id
LEFT JOIN pms_profile ON reservation.ReservationId = pms_profile.ReservationId
LEFT JOIN staying ON staying.ProfileId = pms_profile.Id
LEFT JOIN company ON (reservation.ReservationId = company.ReservationId) AND (company.Id = reservation.CompanyProfileId)
LEFT JOIN travel_agent ON (reservation.ReservationId = travel_agent.ReservationId) AND (travel_agent.Id = reservation.TravelAgentProfileId)
WHERE ((reservation.Status NOT IN ('Canceled', 'Noshow')) AND (reservation.RoomTypeCode NOT IN ('PM', 'PF'))) AND (pms_profile.ProfileType IN ('MainGuest', 'AccompanyGuest')) AND isNotNull(pms_profile.Dob)
```

## CTE Analysis

- **CTEs:** 6

| # | CTE Name | Source | Base Table | Database | Notes |
|---|----------|--------|-----------|----------|-------|
| 1 | reservation | `vp_prod_ops_front_office.Reservation` | Reservation | vp_prod_ops_front_office | Filter: excludeProperty |
| 2 | pro_hotel | `vp_prod_pms_property.pro_hotel` | pro_hotel | vp_prod_pms_property | Lookup table |
| 3 | pms_profile | `vp_prod_ops_front_office.PmsProfile` | PmsProfile | vp_prod_ops_front_office | Computed: full_name, Filter: excludeProperty |
| 4 | staying | `vp_prod_ops_front_office.Staying` | Staying | vp_prod_ops_front_office | Lookup table |
| 5 | company | `pms_profile` CTE | PmsProfile | vp_prod_ops_front_office | Filter: ProfileType = 'Company' |
| 6 | travel_agent | `pms_profile` CTE | PmsProfile | vp_prod_ops_front_office | Filter: ProfileType = 'TravelAgent' |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation | vp_prod_ops_front_office | Reservation |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| staying | vp_prod_ops_front_office | Staying |
| company | vp_prod_ops_front_office | PmsProfile (same table, filtered) |
| travel_agent | vp_prod_ops_front_office | PmsProfile (same table, filtered) |

## JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | Reservation | pro_hotel | LEFT | binToString(reservation.PropertyId) = pro_hotel.id | YES |
| 2 | Reservation | PmsProfile | LEFT | reservation.ReservationId = pms_profile.ReservationId | NO |
| 3 | PmsProfile | Staying | LEFT | staying.ProfileId = pms_profile.Id | NO |
| 4 | Reservation | PmsProfile (company) | LEFT | reservation.ReservationId = company.ReservationId AND company.Id = reservation.CompanyProfileId | NO |
| 5 | Reservation | PmsProfile (travel_agent) | LEFT | reservation.ReservationId = travel_agent.ReservationId AND travel_agent.Id = reservation.TravelAgentProfileId | NO |

## Join Patterns

- **Total JOINs:** 5
- **INNER:** 0
- **LEFT:** 5
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 1: vp_prod_ops_front_office → vp_prod_pms_property)
- **Max Chain Depth:** 2 (Reservation → PmsProfile → Staying)

## Special Patterns

- **Self-JOIN (multi-alias filtered):** PmsProfile được dùng 3 lần với filter khác nhau:
  - pms_profile: ProfileType IN ('MainGuest', 'AccompanyGuest') — guest chính
  - company: ProfileType = 'Company' — công ty
  - travel_agent: ProfileType = 'TravelAgent' — đại lý du lịch
- **Composite Key JOINs:** JOINs 4, 5 sử dụng 2-column conditions
- **binToString():** JOIN 1 sử dụng binToString() để convert binary PropertyId
- **multiIf() ta_com_name:** Logic phức tạp kết hợp company/travel_agent names
- **Star + Chain Hybrid:**
  - Star: Reservation JOIN pro_hotel, pms_profile, company, travel_agent
  - Chain: Reservation → PmsProfile → Staying

## WHERE Filters

- `reservation.Status NOT IN ('Canceled', 'Noshow')`
- `reservation.RoomTypeCode NOT IN ('PM', 'PF')`
- `pms_profile.ProfileType IN ('MainGuest', 'AccompanyGuest')`
- `isNotNull(pms_profile.Dob)` — Chỉ lấy guests có ngày sinh

## Column Mapping

| View Column | Source Expression |
|-------------|------------------|
| id | hex(staying.Id) |
| arrival_date | reservation.ArrivalDate |
| departure_date | reservation.DepartureDate |
| room_type_code | reservation.RoomTypeCode |
| resv_status | reservation.Status |
| guest_name | pms_profile.full_name |
| guest_status | staying.Status |
| code | pro_hotel.code |
| vip_code | pms_profile.VipCode |
| country | pms_profile.Country |
| dob | pms_profile.Dob |
| day | toDayOfMonth(pms_profile.Dob) |
| month | toMonth(pms_profile.Dob) |
| ta_com_name | multiIf(...) — company/travel_agent names |
| room_number | reservation.AssignedRoomNumber |
| profile_type | pms_profile.ProfileType |
| confirmation_number | reservation.ConfirmationNumber |
| property_id | pro_hotel.id |
| organization_id | pro_hotel.organizationId |
| processing_time | now('Asia/Bangkok') |

## Validation Queries

```sql
-- JOIN 1: Reservation LEFT JOIN pro_hotel
SELECT r.ReservationId, h.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id WHERE r.Status NOT IN ('Canceled', 'Noshow') AND r.RoomTypeCode NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 2: Reservation LEFT JOIN PmsProfile
SELECT r.ReservationId, pp.ReservationId as pp_ResId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON r.ReservationId = pp.ReservationId WHERE r.Status NOT IN ('Canceled', 'Noshow') AND r.RoomTypeCode NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 3: PmsProfile LEFT JOIN Staying
SELECT pp.Id, s.ProfileId FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_front_office.Staying s ON s.ProfileId = pp.Id WHERE pp.excludeProperty(pp.PropertyId) = 1 LIMIT 100;

-- JOIN 4: Reservation LEFT JOIN PmsProfile (company)
SELECT r.ReservationId, c.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile c ON r.ReservationId = c.ReservationId AND c.Id = r.CompanyProfileId WHERE r.Status NOT IN ('Canceled', 'Noshow') AND isNotNull(r.CompanyProfileId) LIMIT 100;

-- JOIN 5: Reservation LEFT JOIN PmsProfile (travel_agent)
SELECT r.ReservationId, ta.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile ta ON r.ReservationId = ta.ReservationId AND ta.Id = r.TravelAgentProfileId WHERE r.Status NOT IN ('Canceled', 'Noshow') AND isNotNull(r.TravelAgentProfileId) LIMIT 100;
```
