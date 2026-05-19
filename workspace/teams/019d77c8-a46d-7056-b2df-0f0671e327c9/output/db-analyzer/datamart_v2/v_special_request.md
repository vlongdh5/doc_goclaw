# View: v_special_request

## DDL

```sql
CREATE VIEW datamart_v2.v_special_request UUID '22fc55b4-3e07-41d6-8794-72c987e290ca'
AS WITH
    special_request AS (SELECT id, ReservationId AS reservation_id, Code AS code, Name AS name FROM vp_prod_ops_front_office.SpecialRequest),
    reservation AS (SELECT ReservationId AS reservation_id, ConfirmationNumber AS confirmation_number, AssignedRoomNumber AS assigned_room_number, RoomTypeCode AS room_type_code, numberOfAdult AS number_of_adult, numberOfChild AS number_of_child, ArrivalDate AS arrival_date, DepartureDate AS departure_date, PropertyId AS property_id, mainGuestProfileId AS main_guest_profile_id, TravelAgentProfileId AS travel_agent_profile_id, CompanyProfileId AS company_profile_id, Status AS status FROM vp_prod_ops_front_office.Reservation WHERE lower(status) NOT LIKE 'canceled'),
    mg_profile AS (SELECT Id AS id, ProfileType AS profile_type, getFullName(LastName, FirstName) AS full_name, FirstName AS first_name FROM vp_prod_ops_front_office.PmsProfile),
    ta_profile AS (SELECT id, first_name FROM mg_profile WHERE profile_type = 'TravelAgent'),
    company_profile AS (SELECT id, first_name FROM mg_profile WHERE profile_type = 'Company'),
    pro_hotel AS (SELECT id, code, organizationId AS organization_id FROM vp_prod_pms_property.pro_hotel)
SELECT
    lower(hex(MD5(concat(coalesce(toString(reservation.reservation_id), ''), '-', coalesce(toString(special_request.id), ''))))) AS id,
    reservation.confirmation_number AS confirmation,
    mg_profile.full_name AS name,
    reservation.assigned_room_number AS room_no,
    reservation.room_type_code AS room_type,
    toInt64(coalesce(reservation.number_of_adult, toInt64(0))) AS adults,
    toInt64(coalesce(reservation.number_of_child, toInt64(0))) AS children,
    dateDiff('day', reservation.arrival_date, reservation.departure_date) AS nights,
    company_profile.first_name AS company,
    ta_profile.first_name AS travel_agent,
    reservation.arrival_date AS arr_date,
    reservation.departure_date AS dep_date,
    special_request.code AS specials_code,
    special_request.name AS special_description,
    pro_hotel.code AS property,
    pro_hotel.id AS property_id,
    pro_hotel.organization_id AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM special_request
INNER JOIN reservation ON special_request.reservation_id = reservation.reservation_id
INNER JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id
INNER JOIN mg_profile ON mg_profile.id = reservation.main_guest_profile_id
LEFT JOIN ta_profile ON ta_profile.id = reservation.travel_agent_profile_id
LEFT JOIN company_profile ON company_profile.id = reservation.company_profile_id
```

## CTE Analysis

- **CTEs:** 6 (trong đó 2 là derived từ mg_profile CTE: ta_profile, company_profile)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | special_request | SpecialRequest | vp_prod_ops_front_office | |
| 2 | reservation | Reservation | vp_prod_ops_front_office | Filter: lower(status) NOT LIKE 'canceled' |
| 3 | mg_profile | PmsProfile | vp_prod_ops_front_office | Computed: getFullName(LastName, FirstName) |
| 4 | ta_profile | mg_profile CTE | vp_prod_ops_front_office | Derived: profile_type = 'TravelAgent' |
| 5 | company_profile | mg_profile CTE | vp_prod_ops_front_office | Derived: profile_type = 'Company' |
| 6 | pro_hotel | pro_hotel | vp_prod_pms_property | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| special_request | vp_prod_ops_front_office | SpecialRequest |
| reservation | vp_prod_ops_front_office | Reservation |
| mg_profile, ta_profile, company_profile | vp_prod_ops_front_office | PmsProfile |
| pro_hotel | vp_prod_pms_property | pro_hotel |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | special_request | reservation | INNER | special_request.reservation_id = reservation.reservation_id | NO |
| 2 | reservation | pro_hotel | INNER | binToString(reservation.property_id) = pro_hotel.id | YES |
| 3 | mg_profile | reservation | INNER | mg_profile.id = reservation.main_guest_profile_id | NO |
| 4 | ta_profile | reservation | LEFT | ta_profile.id = reservation.travel_agent_profile_id | NO |
| 5 | company_profile | reservation | LEFT | company_profile.id = reservation.company_profile_id | NO |

## Join Patterns

- **Total Main Query JOINs:** 5
- **INNER:** 3
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 2)
- **Max Chain Depth:** 2 (special_request → reservation → pro_hotel/mg_profile)

## Special Patterns

- **CTE-derived tables:** ta_profile và company_profile đều derived từ mg_profile CTE (filter theo profile_type)
- **binToString():** 1 JOIN sử dụng binToString() (JOIN 2)
- **Computed columns in SELECT:**
  - MD5 hash ID: `lower(hex(MD5(concat(reservation_id, '-', special_request_id))))`
  - Nights: `dateDiff('day', arrival_date, departure_date)`
  - Adults/Children: `toInt64(coalesce(..., 0))`
- **Filter:** lower(status) NOT LIKE 'canceled'
- **Multi-Database:** 2 databases
- **Star pattern:** special_request → reservation → {pro_hotel, mg_profile, ta_profile, company_profile}

## Validation Queries

```sql
-- JOIN 1: special_request INNER JOIN reservation
SELECT sr.ReservationId, r.ReservationId FROM vp_prod_ops_front_office.SpecialRequest sr INNER JOIN vp_prod_ops_front_office.Reservation r ON sr.ReservationId = r.ReservationId WHERE lower(r.Status) NOT LIKE 'canceled' LIMIT 100;

-- JOIN 2: reservation INNER JOIN pro_hotel
SELECT r.PropertyId, h.id FROM vp_prod_ops_front_office.Reservation r INNER JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id WHERE lower(r.Status) NOT LIKE 'canceled' LIMIT 100;

-- JOIN 3: mg_profile INNER JOIN reservation (main_guest)
SELECT p.Id, r.mainGuestProfileId FROM vp_prod_ops_front_office.PmsProfile p INNER JOIN vp_prod_ops_front_office.Reservation r ON p.Id = r.mainGuestProfileId WHERE lower(r.Status) NOT LIKE 'canceled' LIMIT 100;

-- JOIN 4: ta_profile LEFT JOIN reservation (travel_agent)
SELECT p.Id, r.TravelAgentProfileId FROM vp_prod_ops_front_office.PmsProfile p LEFT JOIN vp_prod_ops_front_office.Reservation r ON p.Id = r.TravelAgentProfileId WHERE p.ProfileType = 'TravelAgent' AND lower(r.Status) NOT LIKE 'canceled' LIMIT 100;

-- JOIN 5: company_profile LEFT JOIN reservation (company)
SELECT p.Id, r.CompanyProfileId FROM vp_prod_ops_front_office.PmsProfile p LEFT JOIN vp_prod_ops_front_office.Reservation r ON p.Id = r.CompanyProfileId WHERE p.ProfileType = 'Company' AND lower(r.Status) NOT LIKE 'canceled' LIMIT 100;
```
