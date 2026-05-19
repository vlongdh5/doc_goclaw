# View: v_guest_status

## DDL

```sql
CREATE VIEW datamart_v2.v_guest_status UUID 'fd05650b-04cd-4216-9e7b-e67c4b8de834'
AS WITH
    staying AS (SELECT ... FROM vp_prod_ops_front_office.Staying),
    pro_hotel AS (SELECT id, code FROM vp_prod_pms_property.pro_hotel),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation),
    room_assignment AS (SELECT ... FROM vp_prod_ops_front_office.RoomAssignment WHERE coalesce(RoomTypeCode, '') NOT IN ('PM', 'PF')),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile),
    travel_agent_profile AS (SELECT id, full_name FROM pms_profile),
    company_profile AS (SELECT id, full_name FROM pms_profile)
SELECT ...
FROM staying
INNER JOIN pro_hotel ON (binToString(staying.property_id) = pro_hotel.id) AND isNotNull(staying.code)
LEFT JOIN reservation ON staying.reservation_id = reservation.reservation_id
INNER JOIN room_assignment ON staying.room_assignment_id = room_assignment.id
LEFT JOIN pms_profile ON staying.profile_id = pms_profile.id
LEFT JOIN travel_agent_profile ON reservation.travel_agent_profile_id = travel_agent_profile.id
LEFT JOIN company_profile ON reservation.company_profile_id = company_profile.id
```

## CTE Analysis

- **CTEs:** 7 (trong đó 2 là derived CTEs từ pms_profile: travel_agent_profile, company_profile)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | staying | Staying | vp_prod_ops_front_office | |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 3 | reservation | Reservation | vp_prod_ops_front_office | |
| 4 | room_assignment | RoomAssignment | vp_prod_ops_front_office | Filter: RoomTypeCode NOT IN ('PM', 'PF') |
| 5 | pms_profile | PmsProfile | vp_prod_ops_front_office | Computed: getFullName() |
| 6 | travel_agent_profile | pms_profile CTE | vp_prod_ops_front_office | Derived: SELECT id, full_name FROM pms_profile |
| 7 | company_profile | pms_profile CTE | vp_prod_ops_front_office | Derived: SELECT id, full_name FROM pms_profile |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| staying | vp_prod_ops_front_office | Staying |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| reservation | vp_prod_ops_front_office | Reservation |
| room_assignment | vp_prod_ops_front_office | RoomAssignment |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| travel_agent_profile | vp_prod_ops_front_office | PmsProfile (via CTE) |
| company_profile | vp_prod_ops_front_office | PmsProfile (via CTE) |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | staying | pro_hotel | INNER | binToString(staying.property_id) = pro_hotel.id AND isNotNull(staying.code) | YES |
| 2 | staying | reservation | LEFT | staying.reservation_id = reservation.reservation_id | NO |
| 3 | staying | room_assignment | INNER | staying.room_assignment_id = room_assignment.id | NO |
| 4 | staying | pms_profile | LEFT | staying.profile_id = pms_profile.id | NO |
| 5 | reservation | travel_agent_profile (pms_profile derived) | LEFT | reservation.travel_agent_profile_id = travel_agent_profile.id | NO |
| 6 | reservation | company_profile (pms_profile derived) | LEFT | reservation.company_profile_id = company_profile.id | NO |

## Join Patterns

- **Total Main Query JOINs:** 6
- **INNER:** 2
- **LEFT:** 4
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1
- **Max Chain Depth:** 2 (staying → reservation → travel_agent_profile/company_profile)

## Special Patterns

- **binToString():** 1 JOIN sử dụng binToString()
- **Derived CTEs:** travel_agent_profile, company_profile đều SELECT từ pms_profile CTE
- **Self-JOIN (multi-alias):** pms_profile dùng 3 lần (trực tiếp + 2 derived CTEs)
- **Star + Chain Hybrid:** staying → pro_hotel, reservation, room_assignment, pms_profile; reservation → travel_agent_profile, company_profile
- **Filter:** isNotNull(staying.code) trên JOIN 1, RoomTypeCode NOT IN ('PM', 'PF') trên room_assignment
- **getFullName():** pms_profile CTE sử dụng getFullName(LastName, FirstName)

## Validation Queries

```sql
-- JOIN 1: staying INNER JOIN pro_hotel
SELECT s.property_id, h.id FROM vp_prod_ops_front_office.Staying s INNER JOIN vp_prod_pms_property.pro_hotel h ON binToString(s.property_id) = h.id WHERE isNotNull(s.code) LIMIT 100;

-- JOIN 2: staying LEFT JOIN reservation
SELECT s.reservation_id, r.reservation_id FROM vp_prod_ops_front_office.Staying s LEFT JOIN vp_prod_ops_front_office.Reservation r ON s.reservation_id = r.reservation_id LIMIT 100;

-- JOIN 3: staying INNER JOIN room_assignment
SELECT s.room_assignment_id, ra.id FROM vp_prod_ops_front_office.Staying s INNER JOIN vp_prod_ops_front_office.RoomAssignment ra ON s.room_assignment_id = ra.id LIMIT 100;

-- JOIN 4: staying LEFT JOIN pms_profile
SELECT s.profile_id, p.id FROM vp_prod_ops_front_office.Staying s LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON s.profile_id = p.id LIMIT 100;

-- JOIN 5: reservation LEFT JOIN pms_profile (travel_agent)
SELECT r.TravelAgentProfileId, p.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.TravelAgentProfileId = p.id LIMIT 100;

-- JOIN 6: reservation LEFT JOIN pms_profile (company)
SELECT r.CompanyProfileId, p.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.CompanyProfileId = p.id LIMIT 100;
```
