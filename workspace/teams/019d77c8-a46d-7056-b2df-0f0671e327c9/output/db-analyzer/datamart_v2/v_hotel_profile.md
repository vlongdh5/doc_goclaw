# View: v_hotel_profile

## DDL

```sql
CREATE VIEW datamart_v2.v_hotel_profile UUID 'ef1991cf-e59f-43e5-aead-9a50e6e20686'
AS WITH
    tmp_profile AS (SELECT ... FROM datamart_v2.v_stg__profile_total_tmp),
    mapping_loyalty AS (SELECT profile_id, groupConcat(membership_profile_id) FROM vp_prod_ops_pms_profile.membership_profile_mapping WHERE provider_code = 'MCR' AND membership_id_type = 'per_id' AND is_deleted = 0 GROUP BY 1),
    staying AS (SELECT ReservationId, ProfileId, PropertyId, Status, PlanArrivalDate, PlanDepartureDate FROM vp_prod_ops_front_office.Staying),
    pro_hotel AS (SELECT code, id FROM vp_prod_pms_property.pro_hotel),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE lower(Status) NOT IN ('noshow', 'canceled') AND RoomTypeCode NOT IN ('PM', 'PF')),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile WHERE lower(ProfileType) NOT IN ('company', 'travelagent', 'booker')),
    purpose_of_stay AS (SELECT Id, Description FROM vp_prod_ops_front_office.PurposeOfStay),
    pro_country AS (SELECT code, nationality FROM vp_prod_pms_property.pro_country),
    final_data AS (SELECT ... FROM staying INNER JOIN pro_hotel ... INNER JOIN reservation ... INNER JOIN pms_profile ... LEFT JOIN tmp_profile ... LEFT JOIN pro_country ... LEFT JOIN purpose_of_stay ... LEFT JOIN mapping_loyalty ... LIMIT 1 BY binToString(pms_profile.id))
SELECT *, multiIf(organization_id = '...', mcr_id, pearl_club_id) AS loyalty_id FROM final_data
```

## CTE Analysis

- **CTEs:** 9

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | tmp_profile | v_stg__profile_total_tmp | datamart_v2 | Staging view |
| 2 | mapping_loyalty | membership_profile_mapping | vp_prod_ops_pms_profile | GROUP BY profile_id; filter provider_code='MCR' |
| 3 | staying | Staying | vp_prod_ops_front_office | |
| 4 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 5 | reservation | Reservation | vp_prod_ops_front_office | Filter: status NOT IN ('noshow','canceled'), RoomTypeCode NOT IN ('PM','PF') |
| 6 | pms_profile | PmsProfile | vp_prod_ops_front_office | Filter: ProfileType NOT IN ('company','travelagent','booker') |
| 7 | purpose_of_stay | PurposeOfStay | vp_prod_ops_front_office | |
| 8 | pro_country | pro_country | vp_prod_pms_property | |
| 9 | final_data | Derived (JOINs of CTEs 3-8, 1, 2) | — | Contains all 7 JOINs + LIMIT 1 BY + multiIf coalesce logic |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| tmp_profile | datamart_v2 | v_stg__profile_total_tmp |
| mapping_loyalty | vp_prod_ops_pms_profile | membership_profile_mapping |
| staying | vp_prod_ops_front_office | Staying |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| reservation | vp_prod_ops_front_office | Reservation |
| pms_profile | vp_prod_ops_front_office | PmsProfile |
| purpose_of_stay | vp_prod_ops_front_office | PurposeOfStay |
| pro_country | vp_prod_pms_property | pro_country |

## Main Query JOIN Operations (in final_data CTE)

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | staying | pro_hotel | INNER | binToString(staying.property_id) = pro_hotel.id | YES |
| 2 | staying | reservation | INNER | staying.reservation_id = reservation.reservation_id | NO |
| 3 | staying | pms_profile | INNER | staying.reservation_id = pms_profile.reservation_id AND staying.profile_id = pms_profile.id | NO |
| 4 | pms_profile | tmp_profile | LEFT | pms_profile.reference_id = tmp_profile.id | YES |
| 5 | pms_profile | pro_country | LEFT | pms_profile.nationality = pro_country.code | YES |
| 6 | reservation | purpose_of_stay | LEFT | reservation.purpose_of_stay_id = purpose_of_stay.id | NO |
| 7 | pms_profile | mapping_loyalty | LEFT | mapping_loyalty.profile_id = pms_profile.reference_id | YES |

## Join Patterns

- **Total Main Query JOINs:** 7
- **INNER:** 3
- **LEFT:** 4
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 4 (JOINs 1, 4, 5, 7)
- **Max Chain Depth:** 3 (staying → pms_profile → tmp_profile/pro_country/mapping_loyalty)
- **Composite Key JOINs:** JOIN 3 (2-col: reservation_id + profile_id)
- **binToString():** JOIN 1
- **LIMIT 1 BY:** final_data uses LIMIT 1 BY binToString(pms_profile.id) for deduplication
- **multiIf coalesce pattern:** 20+ columns sử dụng multiIf để ưu tiên tmp_profile over pms_profile khi reference_id != '' AND tmp_profile.id IS NOT NULL
- **Star pattern:** staying → {pro_hotel, reservation, pms_profile}; pms_profile → {tmp_profile, pro_country, mapping_loyalty}; reservation → purpose_of_stay
- **Multi-Database:** 5 databases involved

## Special Patterns

- **multiIf coalesce (20+ columns):** guest_id, first_name, last_name, full_name, card_type, address, address1, title, nationality, email, phone_number, id_card_passpord_no, card_issued_date, card_issued_place, card_expired_date, dateof_birth, gender, country, vip_code, pearl_club_id
- **rate_amount calculation:** dateDiff-based per-day rate computation với nullIf divisor
- **loyalty_id derivation:** outer SELECT multiIf(organization_id = 'uuid', mcr_id, pearl_club_id)
- **groupConcat in mapping_loyalty:** Aggregates membership_profile_id per profile_id
- **LIMIT 1 BY:** Deduplication trên pms_profile.id
- **ProfileType filter:** pms_profile CTE loại trừ company, travelagent, booker profiles

## Validation Queries

```sql
-- JOIN 1: staying INNER JOIN pro_hotel
SELECT s.PropertyId, ph.id FROM vp_prod_ops_front_office.Staying s INNER JOIN vp_prod_pms_property.pro_hotel ph ON binToString(s.PropertyId) = ph.id LIMIT 100;

-- JOIN 2: staying INNER JOIN reservation
SELECT s.ReservationId, r.ReservationId FROM vp_prod_ops_front_office.Staying s INNER JOIN vp_prod_ops_front_office.Reservation r ON s.ReservationId = r.ReservationId WHERE lower(r.Status) NOT IN ('noshow', 'canceled') AND r.RoomTypeCode NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 3: staying INNER JOIN pms_profile (composite key)
SELECT s.ReservationId, s.ProfileId, pp.ReservationId, pp.Id FROM vp_prod_ops_front_office.Staying s INNER JOIN vp_prod_ops_front_office.PmsProfile pp ON s.ReservationId = pp.ReservationId AND s.ProfileId = pp.Id WHERE lower(pp.ProfileType) NOT IN ('company', 'travelagent', 'booker') LIMIT 100;

-- JOIN 4: pms_profile LEFT JOIN tmp_profile (v_stg__profile_total_tmp)
SELECT pp.ReferenceId, tp.id FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN datamart_v2.v_stg__profile_total_tmp tp ON pp.ReferenceId = tp.id WHERE lower(pp.ProfileType) NOT IN ('company', 'travelagent', 'booker') LIMIT 100;

-- JOIN 5: pms_profile LEFT JOIN pro_country
SELECT pp.Nationality, pc.code FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_pms_property.pro_country pc ON pp.Nationality = pc.code WHERE lower(pp.ProfileType) NOT IN ('company', 'travelagent', 'booker') LIMIT 100;

-- JOIN 6: reservation LEFT JOIN purpose_of_stay
SELECT r.PurposeOfStayId, pos.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PurposeOfStay pos ON r.PurposeOfStayId = pos.Id WHERE lower(r.Status) NOT IN ('noshow', 'canceled') AND r.RoomTypeCode NOT IN ('PM', 'PF') LIMIT 100;

-- JOIN 7: pms_profile LEFT JOIN mapping_loyalty
SELECT pp.ReferenceId, ml.profile_id FROM vp_prod_ops_front_office.PmsProfile pp LEFT JOIN vp_prod_ops_pms_profile.membership_profile_mapping ml ON ml.profile_id = pp.ReferenceId AND ml.provider_code = 'MCR' AND ml.membership_id_type = 'per_id' AND ml.is_deleted = 0 WHERE lower(pp.ProfileType) NOT IN ('company', 'travelagent', 'booker') LIMIT 100;
```
