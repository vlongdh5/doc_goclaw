# View: v_rate_change

## DDL

```sql
CREATE VIEW datamart_v2.v_rate_change UUID '4c76f7f0-8b0c-40f5-a983-e2af107082b5'
AS WITH
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE isDeleted = 0),
    pmsprofile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile),
    profile AS (SELECT ... FROM vp_prod_ops_pms_profile.Profile),
    prof AS (SELECT ... FROM pmsprofile LEFT JOIN profile ON pmsprofile.reference_id = profile.id WHERE lower(profile.profile_type) IN ('travelagent', 'company') AND lower(profile.state) = 'active' LIMIT 1 BY ...),
    resv AS (SELECT ... FROM reservation LEFT JOIN pro_hotel ON binToString(reservation.property_id) = pro_hotel.id),
    log AS (SELECT ... FROM datamart_v2.v_stg__activity_log_type12)
SELECT ...
FROM log
LEFT JOIN resv ON log.reservation_id = binToString(resv.reservation_id)
LEFT JOIN prof ON log.reservation_id = binToString(prof.resv_id)
WHERE (length(log.from_rate) + length(log.to_rate)) > 0
LIMIT 1 BY log.id, prof.company_name, prof.travel_agent_name
```

## CTE Analysis

- **CTEs:** 7 (4 base + 3 derived)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | reservation | Reservation | vp_prod_ops_front_office | |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: isDeleted = 0 |
| 3 | pmsprofile | PmsProfile | vp_prod_ops_front_office | |
| 4 | profile | Profile | vp_prod_ops_pms_profile | |
| 5 | prof | pmsprofile + profile | Multiple | Derived, LEFT JOIN, LIMIT 1 BY |
| 6 | resv | reservation + pro_hotel | Multiple | Derived, LEFT JOIN with binToString |
| 7 | log | v_stg__activity_log_type12 | datamart_v2 | Staging view |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation | vp_prod_ops_front_office | Reservation |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| pmsprofile | vp_prod_ops_front_office | PmsProfile |
| profile | vp_prod_ops_pms_profile | Profile |
| log | datamart_v2 | v_stg__activity_log_type12 |

## CTE-level JOINs

| # | Source CTE | Target CTE | Join Type | Condition | Cross-DB |
|---|-----------|-----------|-----------|-----------|----------|
| 1 | pmsprofile | profile | LEFT | pmsprofile.reference_id = profile.id | YES |
| 2 | reservation | pro_hotel | LEFT | binToString(reservation.property_id) = pro_hotel.id | YES |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 3 | log | resv (CTE) | LEFT | log.reservation_id = binToString(resv.reservation_id) | YES |
| 4 | log | prof (CTE) | LEFT | log.reservation_id = binToString(prof.resv_id) | YES |

## Join Patterns

- **Total JOINs:** 4 (2 CTE-level + 2 main query)
- **INNER:** 0
- **LEFT:** 4
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 4 (all)
- **Max Chain Depth:** 2 (log → resv/prof; resv → reservation → pro_hotel; prof → pmsprofile → profile)

## Special Patterns

- **binToString():** 4 conditions use binToString() (JOINs 2, 3, 4)
- **Multi-Database:** 4 databases (vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile, datamart_v2)
- **LIMIT 1 BY:** Used in prof CTE (resv_id, company_id, travel_agent_id) and main query (log.id, prof.company_name, prof.travel_agent_name)
- **Computed Columns:** company_name/travel_agent_name (multiIf + coalesce), from_arrival_departure/to_arrival_departure (concat), from_nights/to_nights (dateDiff), property_id/organization_id (binToString)
- **Filter:** lower(profile_type) IN ('travelagent', 'company'), lower(state) = 'active', (length(from_rate) + length(to_rate)) > 0

## Validation Queries

```sql
-- JOIN 1: pmsprofile LEFT JOIN profile (CTE-level)
SELECT pp.ReferenceId, p.Id FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_pms_profile.Profile p ON pp.ReferenceId = p.Id WHERE lower(p.ProfileType) IN ('travelagent', 'company') AND lower(p.State) = 'active' LIMIT 100;

-- JOIN 2: reservation LEFT JOIN pro_hotel (CTE-level)
SELECT r.PropertyId, h.id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id WHERE h.isDeleted = 0 LIMIT 100;

-- JOIN 3: log LEFT JOIN resv (main query)
SELECT l.reservation_id, binToString(r.ReservationId) FROM datamart_v2.v_stg__activity_log_type12 l LEFT JOIN vp_prod_ops_front_office.Reservation r ON l.reservation_id = binToString(r.ReservationId) LIMIT 100;

-- JOIN 4: log LEFT JOIN prof (main query, via pmsprofile+profile)
SELECT l.reservation_id, binToString(pp.ReservationId) FROM datamart_v2.v_stg__activity_log_type12 l LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON l.reservation_id = binToString(pp.ReservationId) LEFT JOIN vp_prod_ops_pms_profile.Profile p ON pp.ReferenceId = p.Id WHERE lower(p.ProfileType) IN ('travelagent', 'company') AND lower(p.State) = 'active' LIMIT 100;
```
