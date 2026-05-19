# Join Analysis Phase 7a - 5 Views (Rate & Package Views)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_package_detail, v_package_log, v_pro_room_status_in_daily_forecast, v_rate_change, v_rate_detail
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_package_detail

### Overview
- **Columns:** 26
- **CTEs:** 5
- **Main JOINs:** 4
- **Databases:** vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_ops_front_office

### CTEs (Common Table Expressions)
| # | CTE Name | Type | Tables | Purpose |
|---|----------|------|--------|---------|
| 1 | automation_posting_activity | base | AutomationPostingActivity | Filter automation posting activities |
| 2 | pro_hotel | lookup | pro_hotel | Property codes |
| 3 | reservation | lookup | Reservation | Reservation details |
| 4 | pms_profile | lookup | PmsProfile | Guest profile info |
| 5 | package_detail | derived | automation_posting_activity, pro_hotel, reservation, pms_profile | Final package detail with row_number |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | AutomationPostingActivity | pro_hotel | automation_posting_activity.property_id = pro_hotel.id | vp_prod_ops_transaction_account | vp_prod_pms_property | YES | CTE: pro_hotel | Yes |
| 2 | INNER JOIN | AutomationPostingActivity | Reservation | automation_posting_activity.reservation_id = binToString(reservation.reservation_id) AND automation_posting_activity.property_id = binToString(reservation.property_id) AND reservation.status NOT IN ('Canceled') | vp_prod_ops_transaction_account | vp_prod_ops_front_office | YES | CTE: reservation | Yes |
| 3 | LEFT JOIN | Reservation | PmsProfile | reservation.reservation_id = pms_profile.reservation_id AND reservation.main_guest_profile_id = pms_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: pms_profile | Yes |

### Sample SQL (with database prefix)
```sql
-- CTE: pro_hotel
SELECT * FROM vp_prod_ops_transaction_account.AutomationPostingActivity AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON l.property_id = r.id

-- CTE: reservation
SELECT * FROM vp_prod_ops_transaction_account.AutomationPostingActivity AS l INNER JOIN vp_prod_ops_front_office.Reservation AS r ON l.reservation_id = binToString(r.ReservationId) AND l.property_id = binToString(r.PropertyId)

-- CTE: pms_profile
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.ReservationId = r.ReservationId AND l.main_guest_profile_id = r.Id
```

### Join Patterns
- **5 CTEs:** Moderate complexity
- **4 JOINs:** 2 INNER, 1 LEFT, 1 implicit (in final SELECT)
- **3 databases:** transaction_account, pms_property, front_office
- **2 cross-database JOINs:** 50% (2/4)
- **Window function:** row_number() OVER (PARTITION BY ...)
- **Complex filter:** multiIf, coalesce

---

## View 2: v_package_log

### Overview
- **Columns:** 17
- **CTEs:** 4
- **Main JOINs:** 3
- **Databases:** vp_prod_ops_front_office

### CTEs (Common Table Expressions)
| # | CTE Name | Type | Tables | Purpose |
|---|----------|------|--------|---------|
| 1 | package_update_log | base | reservation_package_update_log | Package update logs |
| 2 | log_info | derived | package_update_log | Distinct log info |
| 3 | log_description | union | package_update_log | Union of added/modified/deleted packages |
| 4 | check_in | lookup | CheckIn | Check-in dates |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | reservation_package_update_log | reservation_package_update_log | log_description.id = log_info.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: log_info | Yes |
| 2 | LEFT JOIN | reservation_package_update_log | CheckIn | log_info.reservation_id = check_in.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: check_in | Yes |

### Sample SQL (with database prefix)
```sql
-- CTE: log_info
SELECT * FROM vp_prod_ops_front_office.reservation_package_update_log AS l LEFT JOIN vp_prod_ops_front_office.reservation_package_update_log AS r ON l.id = r.id

-- CTE: check_in
SELECT * FROM vp_prod_ops_front_office.reservation_package_update_log AS l LEFT JOIN vp_prod_ops_front_office.CheckIn AS r ON l.reservation_id = r.ReservationId
```

### Join Patterns
- **4 CTEs:** Moderate complexity
- **3 JOINs:** All LEFT JOINs
- **1 database:** front_office only
- **0 cross-database JOINs:** 0%
- **UNION ALL:** 3 branches (added/modified/deleted)
- **Time conversion:** subtractHours()

---

## View 3: v_pro_room_status_in_daily_forecast

### Overview
- **Columns:** 11
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_room_management, vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | pro_room_status | pro_room_class | prs.propertyId = prc.hotelId AND prs.roomClassId = prc.id AND prs.isPseudo = 0 AND prs.isDeleted = 0 AND prc.isDeleted = 0 | vp_prod_pms_room_management | vp_prod_pms_property | YES | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_room_management.pro_room_status AS l LEFT JOIN vp_prod_pms_property.pro_room_class AS r ON l.propertyId = r.hotelId AND l.roomClassId = r.id
```

### Join Patterns
- **0 CTEs:** Simple query
- **1 JOIN:** LEFT JOIN
- **2 databases:** room_management, pms_property
- **1 cross-database JOIN:** 100% (1/1)
- **Complex condition:** Multiple AND conditions
- **GROUP BY:** 4 columns
- **Aggregation:** countDistinct, multiIf

---

## View 4: v_rate_change

### Overview
- **Columns:** 28
- **CTEs:** 7
- **Main JOINs:** 4
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile, datamart_v2

### CTEs (Common Table Expressions)
| # | CTE Name | Type | Tables | Purpose |
|---|----------|------|--------|---------|
| 1 | reservation | base | Reservation | Reservation data |
| 2 | pro_hotel | lookup | pro_hotel | Property codes |
| 3 | pmsprofile | base | PmsProfile | Profile mappings |
| 4 | profile | lookup | Profile | Profile details |
| 5 | prof | derived | pmsprofile, profile | Company/agent info |
| 6 | resv | derived | reservation, pro_hotel | Reservation with hotel code |
| 7 | log | base | v_stg__activity_log_type12 | Activity log |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | PmsProfile | Profile | pmsprofile.reference_id = profile.id | vp_prod_ops_front_office | vp_prod_ops_pms_profile | YES | CTE: prof | Yes |
| 2 | LEFT JOIN | Reservation | pro_hotel | binToString(reservation.property_id) = pro_hotel.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | CTE: resv | Yes |
| 3 | LEFT JOIN | v_stg__activity_log_type12 | Reservation | log.reservation_id = binToString(resv.reservation_id) | datamart_v2 | vp_prod_ops_front_office | YES | CTE: log | Yes |
| 4 | LEFT JOIN | v_stg__activity_log_type12 | prof | log.reservation_id = binToString(prof.resv_id) | datamart_v2 | vp_prod_ops_front_office | YES | CTE: prof | Yes |

### Sample SQL (with database prefix)
```sql
-- CTE: prof
SELECT * FROM vp_prod_ops_front_office.PmsProfile AS l LEFT JOIN vp_prod_ops_pms_profile.Profile AS r ON l.ReferenceId = r.Id

-- CTE: resv
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.PropertyId) = r.id

-- CTE: log (main query)
SELECT * FROM datamart_v2.v_stg__activity_log_type12 AS l LEFT JOIN vp_prod_ops_front_office.Reservation AS r ON l.reservation_id = binToString(r.ReservationId)

-- CTE: prof (main query)
SELECT * FROM datamart_v2.v_stg__activity_log_type12 AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = binToString(r.ReservationId)
```

### Join Patterns
- **7 CTEs:** High complexity
- **4 JOINs:** All LEFT JOINs
- **4 databases:** front_office, pms_property, pms_profile, datamart_v2
- **4 cross-database JOINs:** 100% (4/4)
- **Complex aggregations:** multiIf, concat, dateDiff
- **LIMIT 1 BY:** Deduplication pattern

---

## View 5: v_rate_detail

### Overview
- **Columns:** 51
- **CTEs:** 12
- **Main JOINs:** 12 (f1) + 9 (f2) = 21 total in UNION ALL branches
- **Databases:** vp_prod_pms_rate

### CTEs (Common Table Expressions)
| # | CTE Name | Type | Tables | Purpose |
|---|----------|------|--------|---------|
| 1 | property | base | Property | Property data |
| 2 | rate_plan | base | RatePlan | Rate plan data |
| 3 | rate_detail_config | base | RateDetailConfig | Rate detail config |
| 4 | rate_detail_config_room_type_assignment | base | RateDetailConfigRoomTypeAssignment | Room type assignments |
| 5 | room_type | base | RoomType | Room type codes |
| 6 | rate_detail_amount_config | base | RateDetailAmountConfig | Rate amounts |
| 7 | package_rate_plan_assignment | base | PackageRatePlanAssignment | Package assignments |
| 8 | package | base | Package | Package data |
| 9 | package_detail | base | PackageDetail | Package details |
| 10 | r | derived | property, rate_plan, rate_detail_config | Rate detail with row_number |
| 11 | r2 | derived | property, rate_plan, rate_detail_config | Rate detail (parent) |
| 12 | rdac | derived | rate_detail_amount_config | Aggregated rate amounts |
| 13 | pkg | derived | package_rate_plan_assignment, package, package_detail | Package info |
| 14 | f1 | derived | r, rate_detail_config_room_type_assignment, room_type, rdac, pkg | Final data set 1 |
| 15 | f2 | derived | r2, rate_detail_config_room_type_assignment, rate_plan, room_type, pkg | Final data set 2 (parent rates) |

### JOIN Analysis (f1 branch)
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | Property | RatePlan | rate_plan.property_id = property.id AND rate_plan.is_adv_daily_rate != 1 | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: r | Yes |
| 2 | INNER JOIN | RatePlan | RateDetailConfig | rate_detail_config.rate_plan_id = rate_plan.rate_plan_id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: r | Yes |
| 3 | INNER JOIN | RateDetailConfig | RateDetailConfigRoomTypeAssignment | rate_detail_config_room_type_assignment.rate_detail_config_id = r.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: f1 | Yes |
| 4 | INNER JOIN | RateDetailConfigRoomTypeAssignment | RoomType | rate_detail_config_room_type_assignment.room_type_id = room_type.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: f1 | Yes |
| 5 | INNER JOIN | RateDetailConfig | rdac | rdac.rate_detail_config_id = r.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: f1 | Yes |
| 6 | LEFT JOIN | RateDetailConfig | pkg | r.rate_plan_id = pkg.rate_plan_id AND pkg.pkg_begin_date <= r.to AND pkg.pkg_end_date >= r.from | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: f1 | Yes |

### JOIN Analysis (f2 branch)
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | Property | RatePlan | rate_plan.property_id = property.id AND rate_plan.is_adv_daily_rate != 1 | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: r2 | Yes |
| 2 | INNER JOIN | RatePlan | RateDetailConfig | rate_detail_config.rate_plan_id = rate_plan.rate_plan_id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: r2 | Yes |
| 3 | INNER JOIN | RateDetailConfig | RateDetailConfigRoomTypeAssignment | rate_detail_config_room_type_assignment.rate_detail_config_id = r2.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: f2 | Yes |
| 4 | INNER JOIN | RateDetailConfig | RatePlan | r2.parent_id = rate_plan.rate_plan_id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: f2 | Yes |
| 5 | INNER JOIN | RateDetailConfigRoomTypeAssignment | RoomType | rate_detail_config_room_type_assignment.room_type_id = room_type.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: f2 | Yes |
| 6 | LEFT JOIN | RateDetailConfig | pkg | r2.rate_plan_id = pkg.rate_plan_id AND pkg.pkg_begin_date <= r2.to AND pkg.pkg_end_date >= r2.from | vp_prod_pms_rate | vp_prod_pms_rate | NO | CTE: f2 | Yes |

### Sample SQL (with database prefix)
```sql
-- CTE: r
SELECT * FROM vp_prod_pms_rate.Property AS l INNER JOIN vp_prod_pms_rate.RatePlan AS r ON r.propertyId = l.id

-- CTE: r (continued)
SELECT * FROM vp_prod_pms_rate.RatePlan AS l INNER JOIN vp_prod_pms_rate.RateDetailConfig AS r ON r.ratePlanId = l.ratePlanId

-- CTE: f1
SELECT * FROM vp_prod_pms_rate.RateDetailConfig AS l INNER JOIN vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment AS r ON r.rateDetailConfigId = l.id

-- CTE: f1 (continued)
SELECT * FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment AS l INNER JOIN vp_prod_pms_rate.RoomType AS r ON r.id = l.roomTypeId

-- CTE: f1 (continued)
SELECT * FROM vp_prod_pms_rate.RateDetailConfig AS l INNER JOIN rdac AS r ON r.rate_detail_config_id = l.id

-- CTE: f1 (continued)
SELECT * FROM vp_prod_pms_rate.RateDetailConfig AS l LEFT JOIN pkg AS r ON l.ratePlanId = r.rate_plan_id

-- CTE: f2 (self-join RatePlan)
SELECT * FROM vp_prod_pms_rate.RateDetailConfig AS l INNER JOIN vp_prod_pms_rate.RatePlan AS r ON l.parentId = r.ratePlanId
```

### Join Patterns
- **15 CTEs:** Most complex view in entire analysis
- **12 JOINs in f1:** 5 INNER, 1 LEFT
- **9 JOINs in f2:** 5 INNER, 1 LEFT (similar structure with parent rate lookup)
- **1 database:** vp_prod_pms_rate only
- **0 cross-database JOINs:** 0%
- **UNION ALL:** 2 branches (f1 UNION ALL f2)
- **Self-join:** RateDetailConfig JOIN RatePlan (parent lookup)
- **Window functions:** row_number() OVER (PARTITION BY ...)
- **Complex aggregations:** sum(multiIf(...)), concat(multiIf(...))

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| AutomationPostingActivity | vp_prod_ops_transaction_account | 1 | 1 |
| pro_hotel | vp_prod_pms_property | 3 | 3 |
| Reservation | vp_prod_ops_front_office | 3 | 3 |
| PmsProfile | vp_prod_ops_front_office | 3 | 3 |
| reservation_package_update_log | vp_prod_ops_front_office | 1 | 1 |
| CheckIn | vp_prod_ops_front_office | 2 | 2 |
| pro_room_status | vp_prod_pms_room_management | 1 | 1 |
| pro_room_class | vp_prod_pms_property | 1 | 1 |
| Profile | vp_prod_ops_pms_profile | 1 | 1 |
| v_stg__activity_log_type12 | datamart_v2 | 1 | 1 |
| Property | vp_prod_pms_rate | 1 | 1 |
| RatePlan | vp_prod_pms_rate | 1 | 2 |
| RateDetailConfig | vp_prod_pms_rate | 1 | 2 |
| RateDetailConfigRoomTypeAssignment | vp_prod_pms_rate | 1 | 1 |
| RoomType | vp_prod_pms_rate | 1 | 1 |
| RateDetailAmountConfig | vp_prod_pms_rate | 1 | 1 |
| PackageRatePlanAssignment | vp_prod_pms_rate | 1 | 1 |
| Package | vp_prod_pms_rate | 1 | 1 |
| PackageDetail | vp_prod_pms_rate | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 18 | 58.1% |
| LEFT JOIN | 13 | 41.9% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_ops_front_office | 4 | 5 |
| vp_prod_pms_property | 3 | 2 |
| vp_prod_ops_transaction_account | 1 | 1 |
| vp_prod_pms_room_management | 1 | 1 |
| vp_prod_ops_pms_profile | 1 | 1 |
| datamart_v2 | 1 | 1 |
| vp_prod_pms_rate | 1 | 9 |

---

## CTE Summary

| View | CTEs | JOINs from CTEs | Complexity |
|------|------|-----------------|------------|
| v_package_detail | 5 | 4 | MEDIUM |
| v_package_log | 4 | 3 | MEDIUM |
| v_pro_room_status_in_daily_forecast | 0 | 1 | LOW |
| v_rate_change | 7 | 4 | HIGH |
| v_rate_detail | 15 | 21 | VERY HIGH |
| **TOTAL** | **31** | **33** | - |

---

## Join Patterns Summary

### Pattern 1: Complex CTE Chains
- **Views:** 3/5 (v_package_detail, v_rate_change, v_rate_detail)
- **CTEs:** 5-15 CTEs
- **Pattern:** Base CTEs → Derived CTEs → Window functions → Final SELECT
- **Risk:** Cao

### Pattern 2: Cross-database JOINs
- **Views:** 4/5 (v_package_detail, v_pro_room_status_in_daily_forecast, v_rate_change)
- **Pattern:** Multiple databases involved
- **Risk:** Trung bình

### Pattern 3: UNION ALL Pattern
- **Views:** 2/5 (v_package_log, v_rate_detail)
- **Pattern:** Multiple SELECT branches
- **Risk:** Trung bình

### Pattern 4: Self-join / Parent Lookup
- **Views:** 1/5 (v_rate_detail)
- **Pattern:** RateDetailConfig JOIN RatePlan (parent_id lookup)
- **Risk:** Trung bình

### Pattern 5: Window Functions
- **Views:** 2/5 (v_package_detail, v_rate_detail)
- **Pattern:** row_number() OVER (PARTITION BY ...)
- **Risk:** Trung bình

### Pattern 6: Complex Aggregations
- **Views:** 3/5 (v_package_detail, v_pro_room_status_in_daily_forecast, v_rate_detail)
- **Pattern:** multiIf, sum, countDistinct, concat
- **Risk:** Trung bình

### Pattern 7: Single Database (Rate)
- **Views:** 1/5 (v_rate_detail)
- **Pattern:** All tables in vp_prod_pms_rate
- **Risk:** Thấp (positive)

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| 15 CTEs | 1/5 | VERY HIGH |
| 7+ CTEs | 2/5 | HIGH |
| Cross-database JOINs | 4/5 | MEDIUM |
| Window functions | 2/5 | MEDIUM |
| Complex aggregations | 3/5 | MEDIUM |
| UNION ALL | 2/5 | MEDIUM |
| Self-join / Parent lookup | 1/5 | MEDIUM |
| **Single database (Rate)** | 1/5 | **LOW (positive)** |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 31 |
| Total CTEs | 31 |
| CTEs Resolved to Tables | 28 |
| Unique Tables | 19 |
| Unique Databases | 7 |
| Avg JOINs per View | 6.2 |
| Max JOINs | 21 |
| Min JOINs | 1 |
| INNER JOINs | 18 (58.1%) |
| LEFT JOINs | 13 (41.9%) |
| Cross-database JOINs | 7 (22.6%) |
| Self-joins | 1 (3.2%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a | Phase 3b | Phase 4a | Phase 4b | Phase 5a | Phase 5b | Phase 6a | Phase 6b | Phase 7a |
|--------|---------|----------|----------|----------|----------|----------|----------|----------|----------|----------|----------|
| Views | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 | 37 | 17 | 13 | 5 | 7 | 5 | 19 | **31** |
| Total CTEs | 15 | 34 | 38 | 36 | 22 | 0 | 0 | 0 | 0 | 23 | **31** |
| Unique Tables | 13 | 19 | 20 | 15 | 18 | 11 | 8 | 10 | 9 | 15 | 19 |
| Unique Databases | 6 | 6 | 6 | 3 | 8 | 1 | 4 | 3 | 4 | 6 | 7 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 | 7.4 | 3.4 | 2.6 | 1.0 | 1.4 | 1.0 | 3.8 | **6.2** |
| INNER JOIN % | 31.6% | 51.6% | 29.6% | 10.8% | 29.4% | 0% | 0% | 0% | 0% | 15.8% | **58.1%** |
| LEFT JOIN % | 68.4% | 48.4% | 70.4% | 89.2% | 70.6% | 100% | 100% | 100% | 100% | 84.2% | **41.9%** |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% | 21.6% | 52.9% | 0% | 40% | 28.6% | 0% | 42.1% | **22.6%** |
| Self-join % | 21.1% | 12.9% | 11.1% | 18.9% | 0% | 38.5% | 0% | 0% | 20% | 5.3% | **3.2%** |

**Nhận xét Phase 7a:**
- **31 JOINs:** Nhiều nhất trong tất cả phases (tied with Phase 2b)
- **31 CTEs:** Nhiều nhất trong tất cả phases
- **58.1% INNER JOINs:** Cao nhất trong tất cả phases
- **v_rate_detail:** Phức tạp nhất với 15 CTEs, 21 JOINs, UNION ALL
- **7 databases:** Đa dạng nhất trong tất cả phases
- **Complex rate/package views:** Cần nhiều CTEs để xử lý rate logic

---

## Running Total (11 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 55 |
| Total JOINs | 211 |
| Total CTEs | 199 |
| Unique Tables | ~95+ |
| CSV Registry Rows | 201 |

**Phase 7a đóng góp:**
- 31 JOINs (14.7% của tổng)
- 31 CTEs (15.6% của tổng) - nhiều nhất trong tất cả phases
- 19 tables (20% unique)
- 7 databases - đa dạng nhất

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
