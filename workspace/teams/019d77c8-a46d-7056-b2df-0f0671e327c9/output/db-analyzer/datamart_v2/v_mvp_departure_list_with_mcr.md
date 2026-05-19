# View: v_mvp_departure_list_with_mcr

## DDL

```sql
CREATE VIEW datamart_v2.v_mvp_departure_list_with_mcr UUID '5e37a737-072b-4075-95be-212d00a8f634'
AS WITH
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE lower(Status) NOT IN ('canceled', 'noshow')),
    room_type AS (SELECT id, isPseudo AS is_pseudo FROM vp_prod_pms_property.pro_room_type),
    check_in AS (SELECT ReservationId AS reservation_id, ActualCheckoutDate AS actual_checkout_date FROM vp_prod_ops_front_office.CheckIn),
    profile_guest AS (SELECT ReservationId, ReferenceId, getFullName(LastName, FirstName) AS full_name, VipCode, Nationality, ProfileType, Email, Phone FROM vp_prod_ops_front_office.PmsProfile),
    mapping_loyalty AS (SELECT profile_id, membership_profile_id FROM vp_prod_ops_pms_profile.membership_profile_mapping WHERE provider_code = 'MCR' AND membership_id_type = 'per_id' AND is_deleted = 0),
    profile AS (SELECT Id AS id, FullName AS full_name, NationalityCode AS nationality_code, Email AS email, PhoneNumber AS phone_number FROM vp_prod_ops_pms_profile.Profile),
    profile_agent AS (SELECT id, reservation_id, full_name FROM datamart_v2.stg__profile_alias),
    profile_company AS (SELECT id, reservation_id, full_name FROM profile_agent)
SELECT ...
FROM reservation
LEFT JOIN room_type ON binToString(reservation.room_type_id) = room_type.id
LEFT JOIN check_in ON reservation.reservation_id = check_in.reservation_id
LEFT JOIN profile_guest ON reservation.reservation_id = profile_guest.reservation_id
LEFT JOIN profile ON profile_guest.reference_id = profile.id
LEFT JOIN mapping_loyalty ON profile_guest.reference_id = mapping_loyalty.profile_id
LEFT JOIN profile_agent ON (binToString(reservation.travel_agent_profile_id) = profile_agent.id) AND (binToString(reservation.reservation_id) = profile_agent.reservation_id)
LEFT JOIN profile_company ON (binToString(reservation.company_profile_id) = profile_company.id) AND (binToString(reservation.reservation_id) = profile_company.reservation_id)
WHERE (lower(profile_guest.profile_type) IN ('mainguest', 'accompanyguest')) AND ((room_type.is_pseudo = 0) OR isNull(room_type.is_pseudo))
GROUP BY 1,2,3,4,5,7,8,11,12,13,14,15,16,17,18,19,20,22,23,24
```

## CTE Analysis

- **CTEs:** 8

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation | Reservation | vp_prod_ops_front_office | Filter: status NOT IN ('canceled', 'noshow') |
| 2 | room_type | pro_room_type | vp_prod_pms_property | |
| 3 | check_in | CheckIn | vp_prod_ops_front_office | |
| 4 | profile_guest | PmsProfile | vp_prod_ops_front_office | Computed: getFullName(LastName, FirstName) |
| 5 | mapping_loyalty | membership_profile_mapping | vp_prod_ops_pms_profile | Filter: provider_code='MCR', membership_id_type='per_id', is_deleted=0 |
| 6 | profile | Profile | vp_prod_ops_pms_profile | |
| 7 | profile_agent | stg__profile_alias | datamart_v2 | |
| 8 | profile_company | profile_agent (CTE) | datamart_v2 | Derived: SELECT * FROM profile_agent |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation | vp_prod_ops_front_office | Reservation |
| room_type | vp_prod_pms_property | pro_room_type |
| check_in | vp_prod_ops_front_office | CheckIn |
| profile_guest | vp_prod_ops_front_office | PmsProfile |
| mapping_loyalty | vp_prod_ops_pms_profile | membership_profile_mapping |
| profile | vp_prod_ops_pms_profile | Profile |
| profile_agent, profile_company | datamart_v2 | stg__profile_alias |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | reservation | room_type | LEFT | binToString(reservation.room_type_id) = room_type.id | YES |
| 2 | reservation | check_in | LEFT | reservation.reservation_id = check_in.reservation_id | NO |
| 3 | reservation | profile_guest | LEFT | reservation.reservation_id = profile_guest.reservation_id | NO |
| 4 | profile_guest | profile | LEFT | profile_guest.reference_id = profile.id | YES |
| 5 | profile_guest | mapping_loyalty | LEFT | profile_guest.reference_id = mapping_loyalty.profile_id | YES |
| 6 | reservation | profile_agent | LEFT | binToString(reservation.travel_agent_profile_id) = profile_agent.id AND binToString(reservation.reservation_id) = profile_agent.reservation_id | YES |
| 7 | reservation | profile_company | LEFT | binToString(reservation.company_profile_id) = profile_company.id AND binToString(reservation.reservation_id) = profile_company.reservation_id | YES |

## Join Patterns

- **Total Main Query JOINs:** 7
- **INNER:** 0
- **LEFT:** 7
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 4 (JOINs 1, 4, 5, 6, 7)
- **Max Chain Depth:** 3 (reservation → profile_guest → profile/mapping_loyalty)

## Special Patterns

- **binToString():** 4 JOINs sử dụng binToString() (JOINs 1, 6, 7)
- **Composite Key JOINs:** JOINs 6, 7 (2-col: profile_id + reservation_id)
- **GROUP BY:** 20 columns (sau SELECT với groupConcat aggregations)
- **groupConcat('\n'):** 5 columns sử dụng groupConcat để gom nhiều rows thành string
- **multiIf coalesce pattern:** name, nationality, email, phone columns sử dụng multiIf để ưu tiên profile over profile_guest
- **Self-derived CTE:** profile_company = SELECT * FROM profile_agent (cùng source table, alias khác nhau)
- **Multi-Database:** 5 databases involved
- **All LEFT JOINs:** Không có INNER JOINs trong main query
- **Star pattern:** reservation → {room_type, check_in, profile_guest, profile_agent, profile_company}; profile_guest → {profile, mapping_loyalty}

## Validation Queries

```sql
-- JOIN 1: reservation LEFT JOIN room_type
SELECT r.RoomTypeId, rt.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_pms_property.pro_room_type rt ON binToString(r.RoomTypeId) = rt.id WHERE lower(r.Status) NOT IN ('canceled', 'noshow') LIMIT 100;

-- JOIN 2: reservation LEFT JOIN check_in
SELECT r.ReservationId, ci.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.CheckIn ci ON r.ReservationId = ci.ReservationId WHERE lower(r.Status) NOT IN ('canceled', 'noshow') LIMIT 100;

-- JOIN 3: reservation LEFT JOIN profile_guest
SELECT r.ReservationId, pp.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON r.ReservationId = pp.ReservationId WHERE lower(r.Status) NOT IN ('canceled', 'noshow') LIMIT 100;

-- JOIN 4: profile_guest LEFT JOIN profile
SELECT pp.ReferenceId, p.Id FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_pms_profile.Profile p ON pp.ReferenceId = p.Id LIMIT 100;

-- JOIN 5: profile_guest LEFT JOIN mapping_loyalty
SELECT pp.ReferenceId, ml.profile_id FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_pms_profile.membership_profile_mapping ml ON pp.ReferenceId = ml.profile_id AND ml.provider_code = 'MCR' AND ml.membership_id_type = 'per_id' AND ml.is_deleted = 0 LIMIT 100;

-- JOIN 6: reservation LEFT JOIN profile_agent (composite key)
SELECT r.TravelAgentProfileId, r.ReservationId, pa.id, pa.reservation_id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN datamart_v2.stg__profile_alias pa ON binToString(r.TravelAgentProfileId) = pa.id AND binToString(r.ReservationId) = pa.reservation_id WHERE lower(r.Status) NOT IN ('canceled', 'noshow') LIMIT 100;

-- JOIN 7: reservation LEFT JOIN profile_company (composite key)
SELECT r.CompanyProfileId, r.ReservationId, pc.id, pc.reservation_id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN datamart_v2.stg__profile_alias pc ON binToString(r.CompanyProfileId) = pc.id AND binToString(r.ReservationId) = pc.reservation_id WHERE lower(r.Status) NOT IN ('canceled', 'noshow') LIMIT 100;
```
