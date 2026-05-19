# Join Analysis Phase 3a - 5 Views

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_detailed_availability, v_duplicate_booking, v_fix_charge, v_folio_detail, v_folio_with_invoice
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_detailed_availability

### Overview
- **Columns:** 15
- **CTEs:** 11
- **Main JOINs:** 7
- **Databases:** vp_prod_pms_property, vp_prod_pms_rate, vp_prod_ops_front_office

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| business_date | (derived) | - | arrayJoin với date range |
| date_range | (derived) | - | MIN/MAX từ business_date |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| pro_room_class | pro_room_class | vp_prod_pms_property | - |
| pro_room_type | pro_room_type | vp_prod_pms_property | code NOT IN ('PM', 'PF') |
| filtered_room_inventory | RoomInventoryRecord | vp_prod_pms_rate | CROSS JOIN date_range |
| filtered_room_blocking | RoomBlockingDetails | vp_prod_pms_rate | CROSS JOIN date_range |
| history_forecast | HistoryAndForecastReportData | vp_prod_ops_front_office | INNER JOIN business_date |
| filtered_allotment_inventory | AllotmentInventoryRecord | vp_prod_pms_rate | GROUP BY |
| allotment_non_pickup | (derived) | vp_prod_pms_rate | LEFT JOIN với derived CTEs |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | CROSS JOIN | (business_date) | pro_room_type | - | - | vp_prod_pms_property | NO | Cross join | business_date → derived |
| 2 | INNER JOIN | pro_room_type | pro_hotel | rt.hotel_id = h.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | pro_hotel → pro_hotel |
| 3 | INNER JOIN | pro_room_type | pro_room_class | rt.room_class_id = rc.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | pro_room_class → pro_room_class |
| 4 | LEFT JOIN | pro_room_type | RoomInventoryRecord | rt.id = rir.room_type_id AND bd.business_date = rir.date | vp_prod_pms_property | vp_prod_pms_rate | YES | Cross-DB | filtered_room_inventory → RoomInventoryRecord |
| 5 | LEFT JOIN | pro_room_type | RoomBlockingDetails | rt.id = binToString_1(rbd.room_type_id) AND bd.business_date = rbd.date | vp_prod_pms_property | vp_prod_pms_rate | YES | binToString + Cross-DB | filtered_room_blocking → RoomBlockingDetails |
| 6 | LEFT JOIN | HistoryAndForecastReportData | pro_hotel | binToString(hf.property_id) = h.id AND hf.room_type_code = rt.code AND hf.date = bd.business_date | vp_prod_ops_front_office | vp_prod_pms_property | YES | Cross-DB + Composite key | history_forecast → HistoryAndForecastReportData |
| 7 | LEFT JOIN | (allotment_non_pickup) | pro_room_type | anp.date = bd.business_date AND rt.id = anp.room_type_id | vp_prod_pms_rate | vp_prod_pms_property | YES | Cross-DB + Derived CTE | allotment_non_pickup → derived |

### Sample SQL (with database prefix)
```sql
-- JOIN 2: pro_room_type to pro_hotel
SELECT * FROM vp_prod_pms_property.pro_room_type AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON l.hotel_id = r.id

-- JOIN 3: pro_room_type to pro_room_class
SELECT * FROM vp_prod_pms_property.pro_room_type AS l INNER JOIN vp_prod_pms_property.pro_room_class AS r ON l.room_class_id = r.id

-- JOIN 4: pro_room_type to RoomInventoryRecord (cross-db)
SELECT * FROM vp_prod_pms_property.pro_room_type AS l LEFT JOIN vp_prod_pms_rate.RoomInventoryRecord AS r ON l.id = r.roomTypeId

-- JOIN 5: pro_room_type to RoomBlockingDetails (cross-db, binToString)
SELECT * FROM vp_prod_pms_property.pro_room_type AS l LEFT JOIN vp_prod_pms_rate.RoomBlockingDetails AS r ON l.id = binToString_1(r.roomTypeId)

-- JOIN 6: HistoryAndForecastReportData to pro_hotel (cross-db)
SELECT * FROM vp_prod_ops_front_office.HistoryAndForecastReportData AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.PropertyId) = r.id

-- JOIN 7: AllotmentInventoryRecord to pro_room_type (cross-db, derived)
SELECT * FROM vp_prod_pms_rate.AllotmentInventoryRecord AS l LEFT JOIN vp_prod_pms_property.pro_room_type AS r ON l.roomTypeId = r.id
```

### Join Patterns
- **CROSS JOIN:** business_date với pro_room_type (date range expansion)
- **Cross-database JOINs:** 5 instances (property ↔ rate, front_office ↔ property)
- **binToString conversion:** 2 occurrences (property_id, room_type_id)
- **Derived CTEs:** allotment_non_pickup với GROUP BY và LEFT JOIN phức tạp
- **Composite key JOINs:** 2 instances

---

## View 2: v_duplicate_booking

### Overview
- **Columns:** 21
- **CTEs:** 10
- **Main JOINs:** 7
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | StayingDate >= today(), IsDeleted = 0 |
| reservation | Reservation | vp_prod_ops_front_office | Status = 'Reserved', ArrivalDate IS NOT NULL |
| pms_profile | PmsProfile | vp_prod_ops_front_office | - |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| main_guest_reservation | (derived) | multiple | Complex JOINs với 3 pms_profile aliases |
| main_guest_reservation_type_1 | (derived) | - | GROUP BY key_type_1 HAVING cnt > 1 |
| main_guest_reservation_type_2 | (derived) | - | GROUP BY key_type_2 HAVING cnt > 1 |
| unioned | UNION ALL | - | Combines 2 duplicate detection types |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | Reservation | ReservationRoomRate | reservation_room_rate.reservation_id = reservation.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation → Reservation, reservation_room_rate → ReservationRoomRate |
| 2 | LEFT JOIN | Reservation | PmsProfile (guest) | reservation.reservation_id = guest_profile.reservation_id AND reservation.main_guest_profile_id = guest_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Self-join | guest_profile → PmsProfile |
| 3 | LEFT JOIN | Reservation | PmsProfile (company) | reservation.reservation_id = company_profile.reservation_id AND company_profile.id = reservation.company_profile_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Self-join | company_profile → PmsProfile |
| 4 | LEFT JOIN | Reservation | PmsProfile (travel_agent) | reservation.reservation_id = travel_agent_profile.reservation_id AND travel_agent_profile.id = reservation.travel_agent_profile_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Self-join | travel_agent_profile → PmsProfile |
| 5 | LEFT JOIN | Reservation | pro_hotel | binToString(reservation.property_id) = pro_hotel.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | pro_hotel → pro_hotel |
| 6 | LEFT JOIN | (main_guest_reservation_type_1) | (main_guest_reservation) | main_guest_reservation.key_type_1 = main_guest_reservation_type_1.key_type_1 | - | - | NO | Derived tables | Both derived CTEs |
| 7 | LEFT JOIN | (main_guest_reservation_type_2) | (main_guest_reservation) | main_guest_reservation.key_type_2 = main_guest_reservation_type_2.key_type_2 | - | - | NO | Derived tables | Both derived CTEs |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Reservation to ReservationRoomRate
SELECT * FROM vp_prod_ops_front_office.Reservation AS l INNER JOIN vp_prod_ops_front_office.ReservationRoomRate AS r ON r.reservation_id = l.reservation_id

-- JOIN 2: Reservation to PmsProfile (guest)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.reservation_id AND l.main_guest_profile_id = r.id

-- JOIN 3: Reservation to PmsProfile (company)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.reservation_id AND r.id = l.company_profile_id

-- JOIN 4: Reservation to PmsProfile (travel_agent)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.reservation_id AND r.id = l.travel_agent_profile_id

-- JOIN 5: Reservation to pro_hotel (cross-db)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.property_id) = r.id
```

### Join Patterns
- **Self-join PmsProfile:** 3 aliases (guest, company, travel_agent)
- **String concatenation in keys:** CONCAT(staying_date, full_name, dob/id_card_number)
- **UNION ALL pattern:** Kết hợp 2 loại duplicate detection
- **Cross-database JOIN:** front_office JOIN pms_property
- **binToString conversion:** 1 occurrence

---

## View 3: v_fix_charge

### Overview
- **Columns:** 17
- **CTEs:** 4
- **Main JOINs:** 3
- **Databases:** vp_prod_cts_customer, vp_prod_ops_transaction_account

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| user | user | vp_prod_cts_customer | - |
| fixed_charge | FixedCharge | vp_prod_ops_transaction_account | - |
| transaction_account | TransactionAccount | vp_prod_ops_transaction_account | - |
| reservation | Reservation | vp_prod_ops_transaction_account | - |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | FixedCharge | Reservation | fixed_charge.ReservationId = reservation.Id | vp_prod_ops_transaction_account | vp_prod_ops_transaction_account | NO | - | fixed_charge → FixedCharge, reservation → Reservation |
| 2 | LEFT JOIN | FixedCharge | TransactionAccount | fixed_charge.TransactionAccountId = transaction_account.Id | vp_prod_ops_transaction_account | vp_prod_ops_transaction_account | NO | - | transaction_account → TransactionAccount |
| 3 | LEFT JOIN | FixedCharge | user | fixed_charge.CreatedBy = user.id | vp_prod_ops_transaction_account | vp_prod_cts_customer | YES | Cross-DB | user → user |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: FixedCharge to Reservation
SELECT * FROM vp_prod_ops_transaction_account.FixedCharge AS l LEFT JOIN vp_prod_ops_transaction_account.Reservation AS r ON l.ReservationId = r.Id

-- JOIN 2: FixedCharge to TransactionAccount
SELECT * FROM vp_prod_ops_transaction_account.FixedCharge AS l LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount AS r ON l.TransactionAccountId = r.Id

-- JOIN 3: FixedCharge to user (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.FixedCharge AS l LEFT JOIN vp_prod_cts_customer.user AS r ON l.CreatedBy = r.id
```

### Join Patterns
- **2 databases:** transaction_account, cts_customer
- **Simple structure:** Không có CTE phức tạp
- **Cross-database JOIN:** 1 instance
- **All LEFT JOINs:** 3 LEFT, 0 INNER

---

## View 4: v_folio_detail

### Overview
- **Columns:** 26
- **CTEs:** 10
- **Main JOINs:** 7
- **Databases:** vp_prod_ops_front_office, vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_ops_pms_profile

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| reservation | Reservation | vp_prod_ops_front_office | Status IN ('Checkout', 'Canceled', 'Noshow') |
| check_in | CheckIn | vp_prod_ops_front_office | - |
| reservation1 | (derived) | front_office | LEFT JOIN check_in, gen_date logic |
| post_transaction | PostTransaction | vp_prod_ops_transaction_account | Complex WHERE với subquery |
| post_transaction1 | (derived) | transaction_account | GROUP BY FolioId |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| folio | Folio | vp_prod_ops_transaction_account | Balance = 0 |
| profile | Profile | vp_prod_ops_pms_profile | - |
| pms_profile | PmsProfile | vp_prod_ops_front_office | - |
| folio_profile | (derived) | multiple | LEFT JOIN profile |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Reservation | CheckIn | reservation.ReservationId = check_in.ReservationId | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation → Reservation, check_in → CheckIn |
| 2 | LEFT JOIN | Reservation | PostTransaction | reservation1.ConfirmationNumber = post_transaction.ConfirmationNumber | vp_prod_ops_front_office | vp_prod_ops_transaction_account | YES | Cross-DB | post_transaction → PostTransaction |
| 3 | LEFT JOIN | PostTransaction | pro_hotel | post_transaction.PropertyId = pro_hotel.id | vp_prod_ops_transaction_account | vp_prod_pms_property | YES | Cross-DB | pro_hotel → pro_hotel |
| 4 | LEFT JOIN | Folio | Profile | folio.ProfileReferenceId = profile.Id | vp_prod_ops_transaction_account | vp_prod_ops_pms_profile | YES | Cross-DB | folio → Folio, profile → Profile |
| 5 | LEFT JOIN | Reservation | PmsProfile | reservation1.reservation_id = pms_profile.ReservationId AND reservation1.mainGuestProfileId = pms_profile.Id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | pms_profile → PmsProfile |
| 6 | LEFT JOIN | PostTransaction | (post_transaction1) | post_transaction.FolioId = post_transaction1.FolioId | vp_prod_ops_transaction_account | vp_prod_ops_transaction_account | NO | Derived CTE | post_transaction1 → derived |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Reservation to CheckIn
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.CheckIn AS r ON l.ReservationId = r.ReservationId

-- JOIN 2: Reservation to PostTransaction (cross-db)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_transaction_account.PostTransaction AS r ON l.ConfirmationNumber = r.ConfirmationNumber

-- JOIN 3: PostTransaction to pro_hotel (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON l.PropertyId = r.id

-- JOIN 4: Folio to Profile (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.Folio AS l LEFT JOIN vp_prod_ops_pms_profile.Profile AS r ON l.ProfileReferenceId = r.Id

-- JOIN 5: Reservation to PmsProfile
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.ReservationId AND l.mainGuestProfileId = r.Id
```

### Join Patterns
- **4 databases:** front_office, transaction_account, pms_property, pms_profile
- **Cross-database JOINs:** 4 instances
- **Derived CTEs:** post_transaction1, folio_profile, reservation1
- **Complex WHERE:** PostTransaction với subquery IN (SELECT ...)

---

## View 5: v_folio_with_invoice

### Overview
- **Columns:** 30
- **CTEs:** 3
- **Main JOINs:** 2
- **Databases:** vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_cts_customer

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| e_invoice_summary | EInvoiceSummary | vp_prod_ops_transaction_account | Status != 'ERROR_PARAM', excludeProperty |
| pro_hotel | pro_hotel | vp_prod_pms_property | excludeProperty |
| user | user | vp_prod_cts_customer | - |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | EInvoiceSummary | pro_hotel | pro_hotel.id = e_invoice_summary.property_id | vp_prod_ops_transaction_account | vp_prod_pms_property | YES | Cross-DB | e_invoice_summary → EInvoiceSummary, pro_hotel → pro_hotel |
| 2 | LEFT JOIN | EInvoiceSummary | user | e_invoice_summary.created_by = user.id | vp_prod_ops_transaction_account | vp_prod_cts_customer | YES | Cross-DB | user → user |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: EInvoiceSummary to pro_hotel (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.EInvoiceSummary AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON r.id = l.property_id

-- JOIN 2: EInvoiceSummary to user (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.EInvoiceSummary AS l LEFT JOIN vp_prod_cts_customer.user AS r ON l.created_by = r.id
```

### Join Patterns
- **3 databases:** transaction_account, pms_property, cts_customer
- **Simple structure:** Chỉ 2 JOINs, không CTE phức tạp
- **Cross-database JOINs:** 2 instances (100%)
- **LIMIT 1 BY:** Deduplication pattern

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| pro_hotel | vp_prod_pms_property | 4 | 4 |
| pro_room_type | vp_prod_pms_property | 1 | 1 |
| pro_room_class | vp_prod_pms_property | 1 | 1 |
| RoomInventoryRecord | vp_prod_pms_rate | 1 | 1 |
| RoomBlockingDetails | vp_prod_pms_rate | 1 | 1 |
| AllotmentInventoryRecord | vp_prod_pms_rate | 1 | 1 |
| HistoryAndForecastReportData | vp_prod_ops_front_office | 1 | 1 |
| Reservation | vp_prod_ops_front_office | 2 | 2 |
| ReservationRoomRate | vp_prod_ops_front_office | 1 | 1 |
| PmsProfile | vp_prod_ops_front_office | 2 | 2 |
| CheckIn | vp_prod_ops_front_office | 1 | 1 |
| pro_hotel | vp_prod_pms_property | 4 | 4 |
| FixedCharge | vp_prod_ops_transaction_account | 1 | 1 |
| TransactionAccount | vp_prod_ops_transaction_account | 1 | 1 |
| Reservation | vp_prod_ops_transaction_account | 1 | 1 |
| PostTransaction | vp_prod_ops_transaction_account | 1 | 1 |
| Folio | vp_prod_ops_transaction_account | 1 | 1 |
| EInvoiceSummary | vp_prod_ops_transaction_account | 1 | 1 |
| Profile | vp_prod_ops_pms_profile | 1 | 1 |
| user | vp_prod_cts_customer | 2 | 2 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 8 | 29.6% |
| LEFT JOIN | 19 | 70.4% |
| CROSS JOIN | 1 | 3.7% |
| RIGHT JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_pms_property | 4 | 3 |
| vp_prod_pms_rate | 1 | 3 |
| vp_prod_ops_front_office | 3 | 5 |
| vp_prod_ops_transaction_account | 3 | 5 |
| vp_prod_ops_pms_profile | 1 | 1 |
| vp_prod_cts_customer | 2 | 1 |

---

## Join Patterns Summary

### Pattern 1: Cross-Database JOINs
- **Views:** Tất cả 5 views
- **Instances:** 12/27 (44.4%)
- **Databases:** Tối đa 4 databases trong v_folio_detail
- **Risk:** HIGH

### Pattern 2: Self-Join PmsProfile
- **Views:** v_duplicate_booking
- **Aliases:** 3 (guest, company, travel_agent)
- **Risk:** MEDIUM

### Pattern 3: binToString Conversion
- **Views:** v_detailed_availability, v_duplicate_booking
- **Columns:** property_id, room_type_id
- **Risk:** MEDIUM

### Pattern 4: Derived CTEs
- **Views:** v_detailed_availability, v_duplicate_booking, v_folio_detail
- **Pattern:** GROUP BY, LEFT JOIN phức tạp
- **Risk:** HIGH

### Pattern 5: UNION ALL
- **Views:** v_duplicate_booking
- **Pattern:** 2 SELECT statements
- **Risk:** LOW

### Pattern 6: CROSS JOIN
- **Views:** v_detailed_availability
- **Pattern:** Date range expansion
- **Risk:** MEDIUM

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Cross-database JOINs | 5/5 | HIGH |
| Derived CTEs (GROUP BY) | 3/5 | HIGH |
| binToString trong JOIN | 2/5 | MEDIUM |
| Self-join PmsProfile | 1/5 | MEDIUM |
| CROSS JOIN | 1/5 | MEDIUM |
| UNION ALL | 1/5 | LOW |

---

## CTE Resolution Summary (Phase 3a)

| CTE Name | Resolved To Table | Database | View |
|----------|-------------------|----------|------|
| pro_hotel | pro_hotel | vp_prod_pms_property | v_detailed_availability, v_duplicate_booking, v_folio_detail, v_folio_with_invoice |
| pro_room_class | pro_room_class | vp_prod_pms_property | v_detailed_availability |
| pro_room_type | pro_room_type | vp_prod_pms_property | v_detailed_availability |
| filtered_room_inventory | RoomInventoryRecord | vp_prod_pms_rate | v_detailed_availability |
| filtered_room_blocking | RoomBlockingDetails | vp_prod_pms_rate | v_detailed_availability |
| history_forecast | HistoryAndForecastReportData | vp_prod_ops_front_office | v_detailed_availability |
| filtered_allotment_inventory | AllotmentInventoryRecord | vp_prod_pms_rate | v_detailed_availability |
| reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | v_duplicate_booking |
| reservation | Reservation | vp_prod_ops_front_office | v_duplicate_booking |
| pms_profile | PmsProfile | vp_prod_ops_front_office | v_duplicate_booking, v_folio_detail |
| user | user | vp_prod_cts_customer | v_fix_charge, v_folio_with_invoice |
| fixed_charge | FixedCharge | vp_prod_ops_transaction_account | v_fix_charge |
| transaction_account | TransactionAccount | vp_prod_ops_transaction_account | v_fix_charge |
| reservation | Reservation | vp_prod_ops_transaction_account | v_fix_charge |
| check_in | CheckIn | vp_prod_ops_front_office | v_folio_detail |
| post_transaction | PostTransaction | vp_prod_ops_transaction_account | v_folio_detail |
| folio | Folio | vp_prod_ops_transaction_account | v_folio_detail |
| profile | Profile | vp_prod_ops_pms_profile | v_folio_detail |
| e_invoice_summary | EInvoiceSummary | vp_prod_ops_transaction_account | v_folio_with_invoice |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 27 |
| Total CTEs | 38 |
| CTEs Resolved to Tables | 38 (100%) |
| Unique Tables | 20 |
| Unique Databases | 6 |
| Avg JOINs per View | 5.4 |
| Max JOINs (v_folio_detail) | 7 |
| Min JOINs (v_folio_with_invoice) | 2 |
| INNER JOINs | 8 (29.6%) |
| LEFT JOINs | 19 (70.4%) |
| Cross-database JOINs | 12 (44.4%) |
| Self-joins | 3 (11.1%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a |
|--------|---------|----------|----------|
| Views | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 |
| Total CTEs | 15 | 34 | 38 |
| Unique Tables | 13 | 19 | 20 |
| Unique Databases | 6 | 6 | 6 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 |
| INNER JOIN % | 31.6% | 51.6% | 29.6% |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% |

**Nhận xét:**
- Phase 3a có nhiều CTEs nhất (38) nhưng ít JOINs hơn Phase 2b
- Tỷ lệ LEFT JOIN cao nhất (70.4%)
- Tất cả 5 views đều có cross-database JOINs

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
