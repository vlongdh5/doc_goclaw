# View: v_stg__profile_alias

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__profile_alias UUID 'fb79dbf1-9bd0-4d4a-9e33-3c435c6e5977'
AS WITH
    reservation AS (SELECT ReservationId AS reservation_id FROM vp_prod_ops_front_office.Reservation),
    pms_profile AS (SELECT Id AS id, ReservationId AS reservation_id, ReferenceId AS reference_id, ProfileType AS profile_type, FirstName, LastName, getFullName(LastName, FirstName) AS full_name FROM vp_prod_ops_front_office.PmsProfile),
    profile AS (SELECT Id AS id, AliasName AS alias_name, ProfileType AS profile_type FROM vp_prod_ops_pms_profile.Profile)
SELECT binToString(reservation.reservation_id) AS reservation_id, binToString(pms_profile.id) AS id, profile.alias_name, profile.profile_type, pms_profile.first_name, pms_profile.last_name, pms_profile.full_name
FROM reservation
LEFT JOIN pms_profile ON reservation.reservation_id = pms_profile.reservation_id AND pms_profile.profile_type IN ('Company', 'TravelAgent')
LEFT JOIN profile ON pms_profile.reference_id = profile.id
LIMIT 1 BY pms_profile.id
```

## CTE Analysis

- **CTEs:** 3

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation | Reservation | vp_prod_ops_front_office | Only selects reservation_id |
| 2 | pms_profile | PmsProfile | vp_prod_ops_front_office | Computed: full_name via getFullName(LastName, FirstName) |
| 3 | profile | Profile | vp_prod_ops_pms_profile | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation | vp_prod_ops_front_office | Reservation |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| profile | vp_prod_ops_pms_profile | Profile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | reservation | pms_profile | LEFT | reservation.reservation_id = pms_profile.reservation_id AND pms_profile.profile_type IN ('Company', 'TravelAgent') | NO |
| 2 | pms_profile | profile | LEFT | pms_profile.reference_id = profile.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 0
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 2: vp_prod_ops_front_office → vp_prod_ops_pms_profile)
- **Max Chain Depth:** 2 (reservation → pms_profile → profile)
- **Multi-Database:** 2 databases involved

## Special Patterns

- **Profile type filter in JOIN condition:** JOIN 1 filters pms_profile.profile_type IN ('Company', 'TravelAgent') — only company and travel agent profiles, not MainGuest
- **getFullName():** Computed full_name in pms_profile CTE
- **binToString():** Applied to reservation_id and id in SELECT
- **LIMIT 1 BY pms_profile.id:** Deduplication on profile id
- **Simple structure for "complex" view:** Only 2 JOINs despite being in complex folder
- **Chain pattern:** reservation → pms_profile → profile (linear chain)
- **7 columns:** Minimal output — reservation_id, id, alias_name, profile_type, first_name, last_name, full_name

## Validation Queries

```sql
-- JOIN 1: reservation LEFT JOIN pms_profile (with profile_type filter)
SELECT r.ReservationId, pp.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON r.ReservationId = pp.ReservationId AND pp.ProfileType IN ('Company', 'TravelAgent') LIMIT 100;

-- JOIN 2: pms_profile LEFT JOIN profile (cross-DB)
SELECT pp.ReferenceId, p.Id FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_pms_profile.Profile p ON pp.ReferenceId = p.Id LIMIT 100;
```
