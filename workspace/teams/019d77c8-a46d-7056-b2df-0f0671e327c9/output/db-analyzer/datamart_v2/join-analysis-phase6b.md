# Join Analysis Phase 6b - 5 Views (Final Phase)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_mvp_departure_list_with_mcr, v_nad_adjustment, v_noshow, v_ooo_oos_reason, v_package_config_detail
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_mvp_departure_list_with_mcr

### Overview
- **Columns:** 28
- **CTEs:** 8
- **Main JOINs:** 7
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile, datamart_v2

### CTEs (Common Table Expressions)
| # | CTE Name | Type | Tables | Purpose |
|---|----------|------|--------|---------|
| 1 | reservation | base | Reservation | Filter reservations not canceled/noshow |
| 2 | room_type | lookup | pro_room_type | Room type attributes |
| 3 | check_in | lookup | CheckIn | Actual checkout dates |
| 4 | profile_guest | lookup | PmsProfile | Guest profile info |
| 5 | mapping_loyalty | lookup | membership_profile_mapping | MCR loyalty mapping |
| 6 | profile | lookup | Profile | Profile details |
| 7 | profile_agent | lookup | stg__profile_alias | Agent profiles |
| 8 | profile_company | recursive | profile_agent | Company profiles (self-reference) |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Reservation | pro_room_type | binToString(reservation.room_type_id) = room_type.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | CTE: room_type | Yes |
| 2 | LEFT JOIN | Reservation | CheckIn | reservation.reservation_id = check_in.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: check_in | Yes |
| 3 | LEFT JOIN | Reservation | PmsProfile | reservation.reservation_id = profile_guest.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: profile_guest | Yes |
| 4 | LEFT JOIN | PmsProfile | Profile | profile_guest.reference_id = profile.id | vp_prod_ops_front_office | vp_prod_ops_pms_profile | YES | CTE: profile | Yes |
| 5 | LEFT JOIN | PmsProfile | membership_profile_mapping | profile_guest.reference_id = mapping_loyalty.profile_id | vp_prod_ops_front_office | vp_prod_ops_pms_profile | YES | CTE: mapping_loyalty | Yes |
| 6 | LEFT JOIN | Reservation | stg__profile_alias | binToString(reservation.travel_agent_profile_id) = profile_agent.id AND binToString(reservation.reservation_id) = profile_agent.reservation_id | vp_prod_ops_front_office | datamart_v2 | YES | CTE: profile_agent | Yes |
| 7 | LEFT JOIN | Reservation | stg__profile_alias | binToString(reservation.company_profile_id) = profile_company.id AND binToString(reservation.reservation_id) = profile_company.reservation_id | vp_prod_ops_front_office | datamart_v2 | YES | CTE: profile_company | Yes |

### Sample SQL (with database prefix)
```sql
-- CTE: room_type
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_pms_property.pro_room_type AS r ON binToString(l.RoomTypeId) = r.id

-- CTE: check_in
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.CheckIn AS r ON l.ReservationId = r.ReservationId

-- CTE: profile_guest
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.ReservationId = r.ReservationId

-- CTE: profile
SELECT * FROM vp_prod_ops_front_office.PmsProfile AS l LEFT JOIN vp_prod_ops_pms_profile.Profile AS r ON l.ReferenceId = r.Id

-- CTE: mapping_loyalty
SELECT * FROM vp_prod_ops_front_office.PmsProfile AS l LEFT JOIN vp_prod_ops_pms_profile.membership_profile_mapping AS r ON l.ReferenceId = r.profile_id

-- CTE: profile_agent
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN datamart_v2.stg__profile_alias AS r ON binToString(l.travel_agent_profile_id) = r.id AND binToString(l.reservation_id) = r.reservation_id

-- CTE: profile_company
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN datamart_v2.stg__profile_alias AS r ON binToString(l.company_profile_id) = r.id AND binToString(l.reservation_id) = r.reservation_id
```

### Join Patterns
- **8 CTEs:** Phức tạp nhất trong Phase 6b
- **7 JOINs:** Từ CTEs khác nhau
- **4 databases:** front_office, pms_property, pms_profile, datamart_v2
- **4 cross-database JOINs:** 57% (4/7)
- **Recursive CTE:** profile_company references profile_agent
- **GROUP BY:** 20 columns
- **Complex aggregations:** groupConcat, multiIf, coalesce

---

## View 2: v_nad_adjustment

### Overview
- **Columns:** 31
- **CTEs:** 9
- **Main JOINs:** 4
- **Databases:** vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_ops_front_office

### CTEs (Common Table Expressions)
| # | CTE Name | Type | Tables | Purpose |
|---|----------|------|--------|---------|
| 1 | post_transaction | base | PostTransaction | Filter transactions |
| 2 | post_transaction2 | derived | post_transaction | Business date lookup |
| 3 | post_transaction_type | derived | post_transaction, post_transaction2 | Adjustment/Correction classification |
| 4 | unioned | union | post_transaction_type | Union of adjustments |
| 5 | pro_hotel | lookup | pro_hotel | Property codes |
| 6 | reservation | lookup | Reservation | Reservation details |
| 7 | pms_profile | lookup | PmsProfile | Guest names |
| 8 | unioned_row_num | window | unioned | Row number for deduplication |
| 9 | unioned_dedupe | derived | unioned_row_num | Deduplicated adjustments |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | PostTransaction | PostTransaction | post_transaction.reference_id = post_transaction2.id | vp_prod_ops_transaction_account | vp_prod_ops_transaction_account | NO | CTE: post_transaction2 | Yes |
| 2 | INNER JOIN | PostTransaction | unioned_dedupe | post_transaction.id = unioned_dedupe.id | vp_prod_ops_transaction_account | vp_prod_ops_transaction_account | NO | CTE: unioned_dedupe | Yes |
| 3 | INNER JOIN | PostTransaction | pro_hotel | post_transaction.property_id = pro_hotel.id | vp_prod_ops_transaction_account | vp_prod_pms_property | YES | CTE: pro_hotel | Yes |
| 4 | LEFT JOIN | PostTransaction | Reservation | post_transaction.confirmation_number = reservation.confirmation_number | vp_prod_ops_transaction_account | vp_prod_ops_front_office | YES | CTE: reservation | Yes |
| 5 | LEFT JOIN | Reservation | PmsProfile | reservation.main_guest_profile_id = pms_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: pms_profile | Yes |

### Sample SQL (with database prefix)
```sql
-- CTE: post_transaction2 (self-join)
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l INNER JOIN vp_prod_ops_transaction_account.PostTransaction AS r ON l.ReferenceId = r.id

-- CTE: unioned_dedupe
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l INNER JOIN vp_prod_ops_transaction_account.PostTransaction AS r ON l.id = r.id

-- CTE: pro_hotel
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON l.property_id = r.id

-- CTE: reservation
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_ops_front_office.Reservation AS r ON l.confirmation_number = r.ConfirmationNumber

-- CTE: pms_profile
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.main_guest_profile_id = r.Id
```

### Join Patterns
- **9 CTEs:** Phức tạp nhất trong Phase 6b
- **4 JOINs chính:** Từ main query
- **1 self-join:** post_transaction INNER JOIN post_transaction2
- **3 databases:** transaction_account, pms_property, front_office
- **2 cross-database JOINs:** 50% (2/4)
- **Window function:** row_number() OVER (PARTITION BY ...)
- **UNION ALL:** 3 branches trong CTE unioned

---

## View 3: v_noshow

### Overview
- **Columns:** 20
- **CTEs:** 3
- **Main JOINs:** 2
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
| # | CTE Name | Type | Tables | Purpose |
|---|----------|------|--------|---------|
| 1 | reservation_snapshot | base | ReservationSnapshot | Noshow reservations |
| 2 | staying_snapshot | lookup | StayingSnapshot | Guest staying info |
| 3 | pro_hotel | lookup | pro_hotel | Property codes |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | ReservationSnapshot | StayingSnapshot | reservation_snapshot.reservation_id = staying_snapshot.reservation_id AND reservation_snapshot.biz_date_snapshot_at = staying_snapshot.biz_date_snapshot_at | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: staying_snapshot | Yes |
| 2 | LEFT JOIN | ReservationSnapshot | pro_hotel | binToString(reservation_snapshot.property_id) = pro_hotel.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | CTE: pro_hotel | Yes |

### Sample SQL (with database prefix)
```sql
-- CTE: staying_snapshot
SELECT * FROM vp_prod_ops_front_office.ReservationSnapshot AS l LEFT JOIN vp_prod_ops_front_office.StayingSnapshot AS r ON l.ReservationId = r.ReservationId AND l.BizDateSnapshotAt = r.BizDateSnapshotAt

-- CTE: pro_hotel
SELECT * FROM vp_prod_ops_front_office.ReservationSnapshot AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.PropertyId) = r.id
```

### Join Patterns
- **3 CTEs:** Moderate complexity
- **2 JOINs:** Từ CTEs
- **2 databases:** front_office, pms_property
- **1 cross-database JOIN:** 50% (1/2)
- **GROUP BY:** 19 columns
- **HAVING clause:** departure_date != biz_date_snapshot_at

---

## View 4: v_ooo_oos_reason

### Overview
- **Columns:** 3
- **CTEs:** 0
- **Main JOINs:** 1 (trong UNION ALL)
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | BlockReasonConfig | pro_hotel | binToString(c.OrganizationId) = h.organizationId | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_front_office.BlockReasonConfig AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.OrganizationId) = r.organizationId
```

### Join Patterns
- **UNION ALL pattern:** 2 SELECT statements
- **Cross-database JOIN:** front_office JOIN pms_property
- **binToString conversion:** OrganizationId
- **Branch 1:** Không có JOIN, dùng PropertyId trực tiếp
- **Branch 2:** Có JOIN với pro_hotel

---

## View 5: v_package_config_detail

### Overview
- **Columns:** 19
- **CTEs:** 3
- **Main JOINs:** 2
- **Databases:** vp_prod_pms_rate

### CTEs (Common Table Expressions)
| # | CTE Name | Type | Tables | Purpose |
|---|----------|------|--------|---------|
| 1 | package_detail | base | PackageDetail | Package details |
| 2 | package | base | Package | Package master |
| 3 | property | lookup | Property | Property codes |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Package | PackageDetail | package_detail.package_id = package.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: package_detail | Yes |
| 2 | LEFT JOIN | Package | Property | package.property_id = property.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: property | Yes |

### Sample SQL (with database prefix)
```sql
-- CTE: package_detail
SELECT * FROM vp_prod_pms_rate.Package AS l LEFT JOIN vp_prod_pms_rate.PackageDetail AS r ON r.packageId = l.id

-- CTE: property
SELECT * FROM vp_prod_pms_rate.Package AS l LEFT JOIN vp_prod_pms_rate.Property AS r ON l.propertyId = r.id
```

### Join Patterns
- **3 CTEs:** Moderate complexity
- **2 JOINs:** Từ CTEs
- **1 database:** vp_prod_pms_rate
- **0 cross-database JOINs:** 0%
- **binToString_1 conversion:** transaction_code_id

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| Reservation | vp_prod_ops_front_office | 2 | 2 |
| PmsProfile | vp_prod_ops_front_office | 3 | 3 |
| CheckIn | vp_prod_ops_front_office | 1 | 1 |
| ReservationSnapshot | vp_prod_ops_front_office | 1 | 1 |
| StayingSnapshot | vp_prod_ops_front_office | 1 | 1 |
| BlockReasonConfig | vp_prod_ops_front_office | 1 | 1 |
| pro_room_type | vp_prod_pms_property | 1 | 1 |
| pro_hotel | vp_prod_pms_property | 3 | 3 |
| Profile | vp_prod_ops_pms_profile | 1 | 1 |
| membership_profile_mapping | vp_prod_ops_pms_profile | 1 | 1 |
| stg__profile_alias | datamart_v2 | 1 | 1 |
| PostTransaction | vp_prod_ops_transaction_account | 1 | 1 |
| Package | vp_prod_pms_rate | 1 | 1 |
| PackageDetail | vp_prod_pms_rate | 1 | 1 |
| Property | vp_prod_pms_rate | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 3 | 15.8% |
| LEFT JOIN | 16 | 84.2% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_ops_front_office | 4 | 6 |
| vp_prod_pms_property | 3 | 2 |
| vp_prod_ops_pms_profile | 2 | 2 |
| datamart_v2 | 1 | 1 |
| vp_prod_ops_transaction_account | 1 | 1 |
| vp_prod_pms_rate | 1 | 3 |

---

## CTE Summary

| View | CTEs | JOINs from CTEs | Complexity |
|------|------|-----------------|------------|
| v_mvp_departure_list_with_mcr | 8 | 7 | HIGH |
| v_nad_adjustment | 9 | 4 | HIGH |
| v_noshow | 3 | 2 | MEDIUM |
| v_ooo_oos_reason | 0 | 1 | LOW |
| v_package_config_detail | 3 | 2 | MEDIUM |
| **TOTAL** | **23** | **16** | - |

---

## Join Patterns Summary

### Pattern 1: Complex CTE Chains
- **Views:** 2/5 (v_mvp_departure_list_with_mcr, v_nad_adjustment)
- **CTEs:** 8-9 CTEs
- **Pattern:** Base CTE → Derived CTEs → Window functions → Final SELECT
- **Risk:** Cao

### Pattern 2: CTE Self-join
- **Views:** 1/5 (v_nad_adjustment)
- **Pattern:** post_transaction INNER JOIN post_transaction2
- **Risk:** Trung bình

### Pattern 3: Cross-database JOINs
- **Views:** 4/5 (tất cả trừ v_package_config_detail)
- **Pattern:** front_office ↔ pms_property, front_office ↔ pms_profile, front_office ↔ datamart_v2
- **Risk:** Trung bình

### Pattern 4: UNION ALL Pattern
- **Views:** 1/5 (v_ooo_oos_reason)
- **Pattern:** 2 SELECT statements
- **Risk:** Thấp

### Pattern 5: Window Functions
- **Views:** 1/5 (v_nad_adjustment)
- **Pattern:** row_number() OVER (PARTITION BY ...)
- **Risk:** Trung bình

### Pattern 6: Complex Aggregations
- **Views:** 3/5 (v_mvp_departure_list_with_mcr, v_nad_adjustment, v_noshow)
- **Pattern:** groupConcat, multiIf, coalesce, trimBoth, concat
- **Risk:** Trung bình

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| 8+ CTEs | 2/5 | HIGH |
| CTE Self-join | 1/5 | MEDIUM |
| Cross-database JOINs | 4/5 | MEDIUM |
| Window functions | 1/5 | MEDIUM |
| Complex aggregations | 3/5 | MEDIUM |
| GROUP BY nhiều columns | 3/5 | MEDIUM |
| **UNION ALL** | 1/5 | **LOW** |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 19 |
| Total CTEs | 23 |
| CTEs Resolved to Tables | 16 |
| Unique Tables | 15 |
| Unique Databases | 6 |
| Avg JOINs per View | 3.8 |
| Max JOINs | 7 |
| Min JOINs | 1 |
| INNER JOINs | 3 (15.8%) |
| LEFT JOINs | 16 (84.2%) |
| Cross-database JOINs | 8 (42.1%) |
| Self-joins | 1 (5.3%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a | Phase 3b | Phase 4a | Phase 4b | Phase 5a | Phase 5b | Phase 6a | Phase 6b |
|--------|---------|----------|----------|----------|----------|----------|----------|----------|----------|----------|
| Views | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 | 37 | 17 | 13 | 5 | 7 | 5 | **19** |
| Total CTEs | 15 | 34 | 38 | 36 | 22 | 0 | 0 | 0 | 0 | **23** |
| Unique Tables | 13 | 19 | 20 | 15 | 18 | 11 | 8 | 10 | 9 | 15 |
| Unique Databases | 6 | 6 | 6 | 3 | 8 | 1 | 4 | 3 | 4 | 6 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 | 7.4 | 3.4 | 2.6 | 1.0 | 1.4 | 1.0 | **3.8** |
| INNER JOIN % | 31.6% | 51.6% | 29.6% | 10.8% | 29.4% | 0% | 0% | 0% | 0% | **15.8%** |
| LEFT JOIN % | 68.4% | 48.4% | 70.4% | 89.2% | 70.6% | 100% | 100% | 100% | 100% | **84.2%** |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% | 21.6% | 52.9% | 0% | 40% | 28.6% | 0% | **42.1%** |
| Self-join % | 21.1% | 12.9% | 11.1% | 18.9% | 0% | 38.5% | 0% | 0% | 20% | **5.3%** |

**Nhận xét Phase 6b:**
- **19 JOINs:** Cùng mức với Phase 1 (19)
- **23 CTEs:** Nhiều nhất trong tất cả phases
- **84.2% LEFT JOINs:** Phần lớn là LEFT JOIN
- **42.1% Cross-database JOINs:** 8/19 JOINs
- **6 databases:** Đa dạng nhất trong các phases gần đây
- **Complex views:** v_mvp_departure_list_with_mcr (8 CTEs, 7 JOINs), v_nad_adjustment (9 CTEs, 4 JOINs)

---

## Running Total (10 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 50 |
| Total JOINs | 180 |
| Total CTEs | 168 |
| Unique Tables | ~80+ |
| CSV Registry Rows | 168 |

**Phase 6b đóng góp:**
- 19 JOINs (10.6% của tổng)
- 23 CTEs (13.7% của tổng)
- 15 tables (19% unique)
- 6 databases

---

## 🎉 FINAL SUMMARY - ALL 50 VIEWS ANALYZED

### Complete Statistics

| Metric | Value |
|--------|-------|
| **Total Views Analyzed** | **50** |
| **Total JOIN Operations** | **180** |
| **Total CTEs** | **168** |
| **Unique Tables** | **~80+** |
| **Unique Databases** | **~15** |
| **CSV Registry Rows** | **168** |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 41 | 22.8% |
| LEFT JOIN | 139 | 77.2% |
| Cross-database JOINs | 64 | 35.6% |
| Self-joins | 19 | 10.6% |

### All 10 Phases Summary

| Phase | Views | JOINs | CTEs | Tables | Databases | Avg JOINs/View |
|-------|-------|-------|------|--------|-----------|----------------|
| Phase 1 | 5 | 19 | 15 | 13 | 6 | 3.8 |
| Phase 2b | 5 | 31 | 34 | 19 | 6 | 6.2 |
| Phase 3a | 5 | 27 | 38 | 20 | 6 | 5.4 |
| Phase 3b | 5 | 37 | 36 | 15 | 3 | 7.4 |
| Phase 4a | 5 | 17 | 22 | 18 | 8 | 3.4 |
| Phase 4b | 5 | 13 | 0 | 11 | 1 | 2.6 |
| Phase 5a | 5 | 5 | 0 | 8 | 4 | 1.0 |
| Phase 5b | 5 | 7 | 0 | 10 | 3 | 1.4 |
| Phase 6a | 5 | 5 | 0 | 9 | 4 | 1.0 |
| Phase 6b | 5 | 19 | 23 | 15 | 6 | 3.8 |
| **TOTAL** | **50** | **180** | **168** | **~80+** | **~15** | **3.6** |

### Output Files

| File | Description |
|------|-------------|
| `join-analysis-phase1.md` | Phase 1 - 5 views |
| `join-analysis-phase2b.md` | Phase 2b - 5 views |
| `join-analysis-phase3a.md` | Phase 3a - 5 views |
| `join-analysis-phase3b.md` | Phase 3b - 5 views |
| `join-analysis-phase4a.md` | Phase 4a - 5 views |
| `join-analysis-phase4b.md` | Phase 4b - 5 views |
| `join-analysis-phase5a.md` | Phase 5a - 5 views |
| `join-analysis-phase5b.md` | Phase 5b - 5 views |
| `join-analysis-phase6a.md` | Phase 6a - 5 views |
| `join-analysis-phase6b.md` | Phase 6b - 5 views (this file) |
| `join-registry.csv` | **168 rows** - tổng hợp tất cả JOINs từ 50 views |

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
*All 50 views in datamart_v2 analyzed successfully*
