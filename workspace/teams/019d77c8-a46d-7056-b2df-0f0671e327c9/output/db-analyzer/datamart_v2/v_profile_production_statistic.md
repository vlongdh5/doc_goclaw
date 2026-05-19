# View: v_profile_production_statistic

## DDL

```sql
CREATE VIEW datamart_v2.v_profile_production_statistic UUID '245f45a4-30b9-415e-8378-2a8249d6962c'
AS WITH
    cirrus_reservation_stat AS (SELECT ... FROM datamart.cirrus_reservation_stat GROUP BY business_date, resort, resv_name_id, stayed_id, rate_code, source_code, market_code, room_type, resv_status, trunc_begin_date, trunc_end_date, room, room_class),
    reservation AS (SELECT ConfirmationNumber, RefNumber, mainGuestProfileId, CompanyProfileId, TravelAgentProfileId, PropertyId, ReservationId FROM vp_prod_ops_front_office.Reservation WHERE isNotNull(ConfirmationNumber) AND ConfirmationNumber != '' AND ReservationId != 'uuid'),
    pmsprofile AS (SELECT Id AS id, ProfileType, getFullName(LastName, FirstName) AS full_name, OrganizationId, ReservationId FROM vp_prod_ops_front_office.PmsProfile),
    mg_pmsprofile AS (SELECT id, full_name, organization_id FROM pmsprofile WHERE profile_type = 'MainGuest'),
    company_pmsprofile AS (SELECT id, profile_type, full_name, reservation_id FROM pmsprofile WHERE profile_type = 'Company'),
    ta_pmsprofile AS (SELECT id, profile_type, full_name, reservation_id FROM pmsprofile WHERE profile_type = 'TravelAgent')
SELECT
    lower(hex(MD5(concat(coalesce(toString(business_date), ''), '-', coalesce(toString(resv_name_id), ''), '-', coalesce(toString(stayed_id), ''))))) AS id,
    ...
FROM cirrus_reservation_stat
INNER JOIN reservation ON cirrus_reservation_stat.resv_name_id = reservation.confirmation_number
LEFT JOIN mg_pmsprofile ON mg_pmsprofile.id = reservation.main_guest_profile_id
LEFT JOIN company_pmsprofile ON (company_pmsprofile.id = reservation.company_profile_id) AND (reservation.reservation_id = company_pmsprofile.reservation_id)
LEFT JOIN ta_pmsprofile ON (ta_pmsprofile.id = reservation.travel_agent_profile_id) AND (reservation.reservation_id = ta_pmsprofile.reservation_id)
```

## CTE Analysis

- **CTEs:** 6

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | cirrus_reservation_stat | cirrus_reservation_stat | datamart | Aggregated: GROUP BY 12 columns with sum() on 14 metric columns |
| 2 | reservation | Reservation | vp_prod_ops_front_office | Filter: isNotNull(ConfirmationNumber), ConfirmationNumber != '', exclude specific ReservationId |
| 3 | pmsprofile | PmsProfile | vp_prod_ops_front_office | Computed: getFullName(LastName, FirstName) |
| 4 | mg_pmsprofile | pmsprofile (CTE 3) | — | Derived: WHERE profile_type = 'MainGuest' |
| 5 | company_pmsprofile | pmsprofile (CTE 3) | — | Derived: WHERE profile_type = 'Company' |
| 6 | ta_pmsprofile | pmsprofile (CTE 3) | — | Derived: WHERE profile_type = 'TravelAgent' |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| cirrus_reservation_stat | datamart | cirrus_reservation_stat |
| reservation | vp_prod_ops_front_office | Reservation |
| pmsprofile, mg_pmsprofile, company_pmsprofile, ta_pmsprofile | vp_prod_ops_front_office | PmsProfile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | cirrus_reservation_stat | reservation | INNER | cirrus_reservation_stat.resv_name_id = reservation.confirmation_number | YES (datamart → vp_prod_ops_front_office) |
| 2 | reservation | mg_pmsprofile | LEFT | mg_pmsprofile.id = reservation.main_guest_profile_id | NO |
| 3 | reservation | company_pmsprofile | LEFT | company_pmsprofile.id = reservation.company_profile_id AND reservation.reservation_id = company_pmsprofile.reservation_id | NO |
| 4 | reservation | ta_pmsprofile | LEFT | ta_pmsprofile.id = reservation.travel_agent_profile_id AND reservation.reservation_id = ta_pmsprofile.reservation_id | NO |

## Join Patterns

- **Total Main Query JOINs:** 4
- **INNER:** 1
- **LEFT:** 3
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 1 (JOIN 1: datamart → vp_prod_ops_front_office)
- **Max Chain Depth:** 2 (cirrus_reservation_stat → reservation → mg_pmsprofile/company_pmsprofile/ta_pmsprofile)
- **Composite Key JOINs:** JOINs 3, 4 (2-col: profile_id + reservation_id)
- **Multi-Database:** 3 databases involved (datamart, vp_prod_ops_front_office)

## Special Patterns

- **MD5 hashing:** Primary key `id` generated via lower(hex(MD5(concat(business_date, resv_name_id, stayed_id))))
- **GROUP BY aggregation:** cirrus_reservation_stat CTE aggregates 14 metrics (sum) across 12 grouping columns
- **multiIf profile_type classification:** 4-way logic — 'TACOM' (both Company+TA), 'COM' (Company only), 'TA' (TA only), 'NONE'
- **multiIf profile_id derivation:** Priority chain: company_profile_id → travel_agent_profile_id → main_guest_profile_id
- **Profile splitting pattern:** pmsprofile split into 3 filtered CTEs (MainGuest, Company, TravelAgent) — same base table, different profile types
- **Composite key JOINs:** company_pmsprofile and ta_pmsprofile both use 2-col join (profile_id + reservation_id)
- **binToString():** Applied to guest_id, company_id, ta_id, property_id, profile_id in SELECT
- **Star pattern:** cirrus_reservation_stat → reservation → {mg_pmsprofile, company_pmsprofile, ta_pmsprofile}
- **Cross-database aggregation:** datamart.cirrus_reservation_stat joined with vp_prod_ops_front_office tables
- **getFullName():** Computed full_name in pmsprofile CTE

## Validation Queries

```sql
-- JOIN 1: cirrus_reservation_stat INNER JOIN reservation
SELECT crs.resv_name_id, r.ConfirmationNumber FROM datamart.cirrus_reservation_stat crs INNER JOIN vp_prod_ops_front_office.Reservation r ON crs.resv_name_id = r.ConfirmationNumber WHERE isNotNull(r.ConfirmationNumber) AND r.ConfirmationNumber != '' AND r.ReservationId != '7ef2072a-2acc-4eed-8aad-429cbd3e2c81' LIMIT 100;

-- JOIN 2: reservation LEFT JOIN mg_pmsprofile (MainGuest)
SELECT r.mainGuestProfileId, pp.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON pp.Id = r.mainGuestProfileId WHERE pp.ProfileType = 'MainGuest' AND isNotNull(r.ConfirmationNumber) AND r.ConfirmationNumber != '' AND r.ReservationId != '7ef2072a-2acc-4eed-8aad-429cbd3e2c81' LIMIT 100;

-- JOIN 3: reservation LEFT JOIN company_pmsprofile (composite key)
SELECT r.CompanyProfileId, r.ReservationId, pp.Id, pp.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON pp.Id = r.CompanyProfileId AND r.ReservationId = pp.ReservationId WHERE pp.ProfileType = 'Company' AND isNotNull(r.ConfirmationNumber) AND r.ConfirmationNumber != '' AND r.ReservationId != '7ef2072a-2acc-4eed-8aad-429cbd3e2c81' LIMIT 100;

-- JOIN 4: reservation LEFT JOIN ta_pmsprofile (composite key)
SELECT r.TravelAgentProfileId, r.ReservationId, pp.Id, pp.ReservationId FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON pp.Id = r.TravelAgentProfileId AND r.ReservationId = pp.ReservationId WHERE pp.ProfileType = 'TravelAgent' AND isNotNull(r.ConfirmationNumber) AND r.ConfirmationNumber != '' AND r.ReservationId != '7ef2072a-2acc-4eed-8aad-429cbd3e2c81' LIMIT 100;
```
