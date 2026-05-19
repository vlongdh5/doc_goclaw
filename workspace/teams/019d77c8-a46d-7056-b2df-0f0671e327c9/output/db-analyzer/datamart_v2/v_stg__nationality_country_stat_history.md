# View: v_stg__nationality_country_stat_history

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__nationality_country_stat_history UUID 'b8ba6ed8-1f20-43ba-b12b-240f3b77fc5c'
AS WITH
    staying_snapshot AS (SELECT Id, ReservationId, ProfileId, BizDateSnapshotAt, Status, ProfProfileType, ProfTitle, DATE(CheckoutAt) AS checkout_at, DATE(CheckinAt) AS checkin_at, upper(ProfTitle) AS prof_title_upper FROM vp_prod_ops_front_office.StayingSnapshot WHERE excludeProperty(binToString(PropertyId)) = 1),
    reservation_snapshot AS (SELECT Id, ReservationId, PropertyId, BizDateSnapshotAt, RoomTypeCode, ConfirmationNumber, ArrivalDate, DepartureDate, Status, RIsPsuedo, RRoomNumber, DATE(CiActualCheckoutDate) AS ci_actual_checkout_date, DATE(CiActualCheckInDate) AS ci_actual_check_in_date FROM vp_prod_ops_front_office.ReservationSnapshot WHERE excludeProperty(binToString(PropertyId)) = 1),
    pro_hotel AS (SELECT id, code, organizationId AS organization_id FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1),
    pms_profile AS (SELECT Id, ReferenceId, trimBoth(concat(coalesce(LastName,''), ' ', coalesce(FirstName,''))) AS full_name, Title, coalesce(CountryCode,'') AS country_code, coalesce(Nationality,'') AS nationality_code, upper(Title) AS title_upper FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(binToString(PropertyId)) = 1),
    profile AS (SELECT Id, coalesce(CountryCode,'') AS country_code, coalesce(NationalityCode,'') AS nationality_code FROM vp_prod_ops_pms_profile.Profile WHERE excludeProperty(binToString(PropertyId)) = 1)
SELECT staying_snapshot.biz_date_snapshot_at AS business_date, pro_hotel.code AS resort, ..., multiIf(isNotNull(pms_profile.reference_id), profile.country_code, pms_profile.country_code) AS country, ..., lower(hex(MD5(concat(staying_snapshot.id, '-', reservation_snapshot.id, '-', pro_hotel.id, '-', pms_profile.id, '-', profile.id)))) AS id
FROM staying_snapshot
LEFT JOIN reservation_snapshot ON staying_snapshot.reservation_id = reservation_snapshot.reservation_id AND staying_snapshot.biz_date_snapshot_at = reservation_snapshot.biz_date_snapshot_at
LEFT JOIN pro_hotel ON binToString(reservation_snapshot.property_id) = pro_hotel.id
LEFT JOIN pms_profile ON staying_snapshot.profile_id = pms_profile.id
LEFT JOIN profile ON pms_profile.reference_id = profile.id
WHERE reservation_snapshot.status NOT IN ('Canceled', 'Noshow') AND ((ci_actual_checkout_date >= biz_date_snapshot_at OR isNull(ci_actual_checkout_date)) OR status = 'Canceled' OR (status = 'Noshow' AND arrival_date = biz_date_snapshot_at))
```

## CTE Analysis

- **CTEs:** 5

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | staying_snapshot | StayingSnapshot | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1; computed: checkout_at, checkin_at, prof_title_upper |
| 2 | reservation_snapshot | ReservationSnapshot | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1; computed: ci_actual_checkout_date, ci_actual_check_in_date |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty(id) = 1 |
| 4 | pms_profile | PmsProfile | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1; computed: full_name, title_upper, country_code, nationality_code |
| 5 | profile | Profile | vp_prod_ops_pms_profile | Filter: excludeProperty(binToString(PropertyId)) = 1; coalesce for country_code, nationality_code |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| staying_snapshot | vp_prod_ops_front_office | StayingSnapshot |
| reservation_snapshot | vp_prod_ops_front_office | ReservationSnapshot |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| profile | vp_prod_ops_pms_profile | Profile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | staying_snapshot | reservation_snapshot | LEFT | staying_snapshot.reservation_id = reservation_snapshot.reservation_id AND staying_snapshot.biz_date_snapshot_at = reservation_snapshot.biz_date_snapshot_at | NO |
| 2 | reservation_snapshot | pro_hotel | LEFT | binToString(reservation_snapshot.property_id) = pro_hotel.id | YES |
| 3 | staying_snapshot | pms_profile | LEFT | staying_snapshot.profile_id = pms_profile.id | NO |
| 4 | pms_profile | profile | LEFT | pms_profile.reference_id = profile.id | YES |

## Join Patterns

- **Total Main Query JOINs:** 4
- **INNER:** 0
- **LEFT:** 4
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 2, 4)
- **Max Chain Depth:** 3 (staying_snapshot → reservation_snapshot → pro_hotel; staying_snapshot → pms_profile → profile)
- **Composite Key JOINs:** JOIN 1 (2-col: reservation_id + biz_date_snapshot_at)
- **binToString():** JOIN 2
- **Multi-Database:** 3 databases involved (vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile)

## Special Patterns

- **Snapshot-based matching:** JOIN 1 uses composite key (reservation_id + biz_date_snapshot_at) — matches staying and reservation snapshots on the same business date
- **multiIf country/nationality:** Prioritizes profile.country_code over pms_profile.country_code when reference_id IS NOT NULL — fallback pattern for linked profiles
- **multiIf arr_rooms:** MainGuest + status IN ('Inhouse','Checkout') + ci_actual_check_in_date = biz_date_snapshot_at + room_type NOT IN ('PM','PF') + r_is_psuedo = 0
- **multiIf arr_persons:** Excludes 'BA' title + room_type NOT IN ('PM','PF') + r_is_psuedo = 0 + status IN ('Inhouse','Checkout') + checkin_at = biz_date_snapshot_at
- **multiIf stay_rooms:** MainGuest + status NOT IN ('Canceled','Noshow') + room_type NOT IN ('PM','PF') + r_is_psuedo = 0 + complex checkout/inhouse logic + isNotNull(r_room_number)
- **multiIf stay_persons:** Excludes 'BA' title + status = 'Inhouse' + room_type NOT IN ('PM','PF') + r_is_psuedo = 0 + (isNull(checkout_at) OR checkout_at > biz_date_snapshot_at)
- **multiIf primary_yn:** 'Y' for MainGuest, 'N' otherwise
- **multiIf trunc_end_date:** If status = 'Checkout' then checkout_at, else departure_date
- **MD5 hashing:** id = lower(hex(MD5(concat(staying_snapshot.id, '-', reservation_snapshot.id, '-', pro_hotel.id, '-', pms_profile.id, '-', profile.id)))) — 5-component composite hash
- **excludeProperty():** Custom function used in all 5 CTEs
- **Computed columns:** full_name (trimBoth + concat), title_upper (upper(Title)), checkout_at/checkin_at (DATE cast), ci_actual_checkout_date/ci_actual_check_in_date (DATE cast)
- **Complex WHERE clause:** reservation_snapshot.status NOT IN ('Canceled','Noshow') AND ((ci_actual_checkout_date >= biz_date_snapshot_at OR isNull) OR status = 'Canceled' OR (status = 'Noshow' AND arrival_date = biz_date_snapshot_at))
- **Star + Chain pattern:** staying_snapshot → {reservation_snapshot, pms_profile}; reservation_snapshot → pro_hotel; pms_profile → profile
- **History vs Forecast:** This view uses StayingSnapshot/ReservationSnapshot (historical snapshots) vs forecast version uses Staying/Reservation (live tables)

## Validation Queries

```sql
-- JOIN 1: staying_snapshot LEFT JOIN reservation_snapshot (composite key: reservation_id + biz_date_snapshot_at)
SELECT ss.ReservationId, ss.BizDateSnapshotAt, rs.ReservationId, rs.BizDateSnapshotAt FROM vp_prod_ops_front_office.StayingSnapshot ss LEFT JOIN vp_prod_ops_front_office.ReservationSnapshot rs ON ss.ReservationId = rs.ReservationId AND ss.BizDateSnapshotAt = rs.BizDateSnapshotAt WHERE excludeProperty(binToString(ss.PropertyId)) = 1 AND excludeProperty(binToString(rs.PropertyId)) = 1 LIMIT 100;

-- JOIN 2: reservation_snapshot LEFT JOIN pro_hotel
SELECT rs.PropertyId, ph.id FROM vp_prod_ops_front_office.ReservationSnapshot rs LEFT JOIN vp_prod_pms_property.pro_hotel ph ON binToString(rs.PropertyId) = ph.id WHERE excludeProperty(binToString(rs.PropertyId)) = 1 AND excludeProperty(ph.id) = 1 LIMIT 100;

-- JOIN 3: staying_snapshot LEFT JOIN pms_profile
SELECT ss.ProfileId, pp.Id FROM vp_prod_ops_front_office.StayingSnapshot ss LEFT JOIN vp_prod_ops_front_office.PmsProfile pp ON ss.ProfileId = pp.Id WHERE excludeProperty(binToString(ss.PropertyId)) = 1 AND excludeProperty(binToString(pp.PropertyId)) = 1 LIMIT 100;

-- JOIN 4: pms_profile LEFT JOIN profile
SELECT pp.ReferenceId, p.Id FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_pms_profile.Profile p ON pp.ReferenceId = p.Id WHERE excludeProperty(binToString(pp.PropertyId)) = 1 AND excludeProperty(binToString(p.PropertyId)) = 1 LIMIT 100;
```
