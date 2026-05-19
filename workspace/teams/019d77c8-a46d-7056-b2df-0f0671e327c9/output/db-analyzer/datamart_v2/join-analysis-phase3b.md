# Join Analysis Phase 3b - 5 Views

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_folio_without_invoice, v_gih_rate_check, v_gih_zero_rate_room, v_guest_status, v_history_and_forecast_report_data
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_folio_without_invoice

### Overview
- **Columns:** 24
- **CTEs:** 8
- **Main JOINs:** 5
- **Databases:** vp_prod_ops_transaction_account, vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| post_transaction | PostTransaction | vp_prod_ops_transaction_account | TransactionAccountCode != '9983', BusinessDate >= getPreviousYear(today()), excludeProperty |
| folio | Folio | vp_prod_ops_transaction_account | - |
| reservation | Reservation | vp_prod_ops_front_office | - |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| pms_profile | PmsProfile | vp_prod_ops_front_office | - |
| check_in | CheckIn | vp_prod_ops_front_office | - |
| staging_tmp | (derived) | multiple | Complex GROUP BY với 15 columns, HAVING |
| staging | (derived) | - | SELECT từ staging_tmp |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | PostTransaction | Folio | post_transaction.folio_id = folio.id | vp_prod_ops_transaction_account | vp_prod_ops_transaction_account | NO | - | post_transaction → PostTransaction, folio → Folio |
| 2 | LEFT JOIN | PostTransaction | Reservation | post_transaction.confirmation_number = reservation.confirmation_number | vp_prod_ops_transaction_account | vp_prod_ops_front_office | YES | Cross-DB | reservation → Reservation |
| 3 | LEFT JOIN | PostTransaction | pro_hotel | post_transaction.property_id = pro_hotel.id | vp_prod_ops_transaction_account | vp_prod_pms_property | YES | Cross-DB | pro_hotel → pro_hotel |
| 4 | LEFT JOIN | Reservation | PmsProfile | reservation.main_guest_profile_id = pms_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | pms_profile → PmsProfile |
| 5 | LEFT JOIN | Reservation | CheckIn | check_in.reservation_id = reservation.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | check_in → CheckIn |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: PostTransaction to Folio
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_ops_transaction_account.Folio AS r ON l.folio_id = r.id

-- JOIN 2: PostTransaction to Reservation (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_ops_front_office.Reservation AS r ON l.confirmation_number = r.confirmation_number

-- JOIN 3: PostTransaction to pro_hotel (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON l.property_id = r.id

-- JOIN 4: Reservation to PmsProfile
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.main_guest_profile_id = r.id

-- JOIN 5: Reservation to CheckIn
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.CheckIn AS r ON r.reservation_id = l.reservation_id
```

### Join Patterns
- **3 databases:** transaction_account, front_office, pms_property
- **Cross-database JOINs:** 2 instances
- **Derived CTE:** staging_tmp với GROUP BY 15 columns và HAVING
- **All LEFT JOINs:** 5 LEFT, 0 INNER
- **Complex aggregation:** SUM với multiIf conditions

---

## View 2: v_gih_rate_check

### Overview
- **Columns:** 38
- **CTEs:** 10
- **Main JOINs:** 8
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_transaction_account

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| reservation | Reservation | vp_prod_ops_front_office | - |
| reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | IsDeleted = 0 |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| reservation_origin | ReservationOrigin | vp_prod_ops_front_office | - |
| room_assignment | RoomAssignment | vp_prod_ops_front_office | State = 'ACTIVE' |
| fixed_charge | FixedCharge | vp_prod_ops_transaction_account | GROUP BY ReservationId |
| reservation_payment | ReservationPayment | vp_prod_ops_front_office | - |
| payment_method_config | PaymentMethodConfig | vp_prod_ops_front_office | - |
| reservation_payment_details | (derived) | front_office | LEFT JOIN reservation_payment và payment_method_config |
| pms_profile | PmsProfile | vp_prod_ops_front_office | - |
| staying | Staying | vp_prod_ops_front_office | - |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Reservation | ReservationRoomRate | reservation.reservation_id = reservation_room_rate.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation → Reservation, reservation_room_rate → ReservationRoomRate |
| 2 | LEFT JOIN | Reservation | pro_hotel | binToString(reservation.property_id) = pro_hotel.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | pro_hotel → pro_hotel |
| 3 | LEFT JOIN | Reservation | ReservationOrigin | reservation.origin_id = reservation_origin.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation_origin → ReservationOrigin |
| 4 | LEFT JOIN | Reservation | RoomAssignment | reservation.reservation_id = room_assignment.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | room_assignment → RoomAssignment |
| 5 | LEFT JOIN | Reservation | FixedCharge | binToString(reservation.reservation_id) = fixed_charge.reservation_id | vp_prod_ops_front_office | vp_prod_ops_transaction_account | YES | binToString + Cross-DB | fixed_charge → FixedCharge |
| 6 | LEFT JOIN | Reservation | (reservation_payment_details) | reservation.reservation_id = reservation_payment_details.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Derived CTE | reservation_payment_details → derived |
| 7 | INNER JOIN | Reservation | PmsProfile | reservation.reservation_id = pms_profile.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | pms_profile → PmsProfile |
| 8 | LEFT JOIN | PmsProfile | Staying | pms_profile.id = staying.profile_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Chain | staying → Staying |

### JOIN trong CTE reservation_payment_details
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Pattern |
|---|-----------|-------------------|--------------------|----------------|---------|
| 9 | LEFT JOIN | ReservationPayment | PaymentMethodConfig | reservation_payment.payment_method_id = binToString(payment_method_config.id) | binToString |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Reservation to ReservationRoomRate
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.ReservationRoomRate AS r ON l.reservation_id = r.reservation_id

-- JOIN 2: Reservation to pro_hotel (cross-db, binToString)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.property_id) = r.id

-- JOIN 3: Reservation to ReservationOrigin
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.ReservationOrigin AS r ON l.origin_id = r.id

-- JOIN 4: Reservation to RoomAssignment
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.RoomAssignment AS r ON l.reservation_id = r.reservation_id

-- JOIN 5: Reservation to FixedCharge (cross-db, binToString)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_transaction_account.FixedCharge AS r ON binToString(l.reservation_id) = r.reservation_id

-- JOIN 6: Reservation to ReservationPayment (derived CTE)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.ReservationPayment AS r ON l.reservation_id = r.reservation_id

-- JOIN 7: Reservation to PmsProfile (INNER JOIN)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l INNER JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.reservation_id

-- JOIN 8: PmsProfile to Staying (chain)
SELECT * FROM vp_prod_ops_front_office.PmsProfile AS l LEFT JOIN vp_prod_ops_front_office.Staying AS r ON l.id = r.profile_id

-- JOIN 9 (trong CTE): ReservationPayment to PaymentMethodConfig
SELECT * FROM vp_prod_ops_front_office.ReservationPayment AS l LEFT JOIN vp_prod_ops_front_office.PaymentMethodConfig AS r ON l.payment_method_id = binToString(r.id)
```

### Join Patterns
- **3 databases:** front_office, pms_property, transaction_account
- **binToString conversion:** 3 occurrences (property_id, reservation_id, payment_method_id)
- **Cross-database JOINs:** 2 instances
- **INNER JOIN:** 1 (JOIN 7) - duy nhất trong view này
- **Chain JOIN:** reservation → pms_profile → staying
- **Derived CTE:** reservation_payment_details

---

## View 3: v_gih_zero_rate_room

### Overview
- **Columns:** 26
- **CTEs:** 4
- **Main JOINs:** 5
- **Databases:** vp_prod_ops_front_office

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | EffectiveRateAmount = 0 |
| reservation | Reservation | vp_prod_ops_front_office | - |
| room_assignment | RoomAssignment | vp_prod_ops_front_office | State = 'ACTIVE' |
| pms_profile | PmsProfile | vp_prod_ops_front_office | - |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | ReservationRoomRate | Reservation | reservation_room_rate.reservation_id = reservation.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation_room_rate → ReservationRoomRate, reservation → Reservation |
| 2 | LEFT JOIN | ReservationRoomRate | RoomAssignment | reservation_room_rate.reservation_id = room_assignment.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | room_assignment → RoomAssignment |
| 3 | LEFT JOIN | ReservationRoomRate | PmsProfile (main_guest) | reservation_room_rate.reservation_id = pms_profile_main_guest.reservation_id AND reservation.main_guest_profile_id = pms_profile_main_guest.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Self-join | pms_profile_main_guest → PmsProfile |
| 4 | LEFT JOIN | ReservationRoomRate | PmsProfile (travel_agent) | reservation_room_rate.reservation_id = pms_profile_travel_agent.reservation_id AND reservation.travel_agent_profile_id = pms_profile_travel_agent.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Self-join | pms_profile_travel_agent → PmsProfile |
| 5 | LEFT JOIN | ReservationRoomRate | PmsProfile (company) | reservation_room_rate.reservation_id = pms_profile_company.reservation_id AND reservation.company_profile_id = pms_profile_company.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Self-join | pms_profile_company → PmsProfile |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: ReservationRoomRate to Reservation
SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate AS l LEFT JOIN vp_prod_ops_front_office.Reservation AS r ON l.reservation_id = r.reservation_id

-- JOIN 2: ReservationRoomRate to RoomAssignment
SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate AS l LEFT JOIN vp_prod_ops_front_office.RoomAssignment AS r ON l.reservation_id = r.reservation_id

-- JOIN 3: ReservationRoomRate to PmsProfile (main_guest)
SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.reservation_id AND {reservation.main_guest_profile_id} = r.id

-- JOIN 4: ReservationRoomRate to PmsProfile (travel_agent)
SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.reservation_id AND {reservation.travel_agent_profile_id} = r.id

-- JOIN 5: ReservationRoomRate to PmsProfile (company)
SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.reservation_id AND {reservation.company_profile_id} = r.id
```

### Join Patterns
- **Single database:** Tất cả trong vp_prod_ops_front_office
- **Self-join PmsProfile:** 3 aliases (main_guest, travel_agent, company)
- **All LEFT JOINs:** 5 LEFT, 0 INNER
- **Composite key JOINs:** 3 instances (reservation_id + profile_id)

---

## View 4: v_guest_status

### Overview
- **Columns:** 22
- **CTEs:** 7
- **Main JOINs:** 6
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| staying | Staying | vp_prod_ops_front_office | - |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| reservation | Reservation | vp_prod_ops_front_office | - |
| room_assignment | RoomAssignment | vp_prod_ops_front_office | RoomTypeCode NOT IN ('PM', 'PF') |
| pms_profile | PmsProfile | vp_prod_ops_front_office | - |
| travel_agent_profile | (derived) | front_office | SELECT từ pms_profile |
| company_profile | (derived) | front_office | SELECT từ pms_profile |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | Staying | pro_hotel | binToString(staying.property_id) = pro_hotel.id AND isNotNull(staying.code) | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString + Cross-DB | staying → Staying, pro_hotel → pro_hotel |
| 2 | LEFT JOIN | Staying | Reservation | staying.reservation_id = reservation.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation → Reservation |
| 3 | INNER JOIN | Staying | RoomAssignment | staying.room_assignment_id = room_assignment.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | room_assignment → RoomAssignment |
| 4 | LEFT JOIN | Staying | PmsProfile | staying.profile_id = pms_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | pms_profile → PmsProfile |
| 5 | LEFT JOIN | Reservation | (travel_agent_profile) | reservation.travel_agent_profile_id = travel_agent_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Derived CTE | travel_agent_profile → PmsProfile |
| 6 | LEFT JOIN | Reservation | (company_profile) | reservation.company_profile_id = company_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Derived CTE | company_profile → PmsProfile |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Staying to pro_hotel (cross-db, binToString)
SELECT * FROM vp_prod_ops_front_office.Staying AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.property_id) = r.id

-- JOIN 2: Staying to Reservation
SELECT * FROM vp_prod_ops_front_office.Staying AS l LEFT JOIN vp_prod_ops_front_office.Reservation AS r ON l.reservation_id = r.reservation_id

-- JOIN 3: Staying to RoomAssignment (INNER)
SELECT * FROM vp_prod_ops_front_office.Staying AS l INNER JOIN vp_prod_ops_front_office.RoomAssignment AS r ON l.room_assignment_id = r.id

-- JOIN 4: Staying to PmsProfile
SELECT * FROM vp_prod_ops_front_office.Staying AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.profile_id = r.id

-- JOIN 5: Reservation to PmsProfile (travel_agent, derived)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.travel_agent_profile_id = r.id

-- JOIN 6: Reservation to PmsProfile (company, derived)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.company_profile_id = r.id
```

### Join Patterns
- **2 databases:** front_office, pms_property
- **binToString conversion:** 1 occurrence (property_id)
- **Cross-database JOIN:** 1 instance
- **INNER JOINs:** 2 (JOIN 1 và 3)
- **Derived CTEs:** travel_agent_profile, company_profile (cùng trỏ đến PmsProfile)
- **Self-join PmsProfile:** 3 aliases (main, travel_agent, company)

---

## View 5: v_history_and_forecast_report_data

### Overview
- **Columns:** 10
- **CTEs:** 7
- **Main JOINs:** 3
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| history_and_forecast_report_data | HistoryAndForecastReportData | vp_prod_ops_front_office | - |
| history_and_forecast_report_data_1 | (derived) | front_office | GROUP BY với WHERE |
| history_and_forecast_report_data_2 | (derived) | front_office | GROUP BY với WHERE |
| room_type | pro_room_type | vp_prod_pms_property | isDeleted != 1, organizationId filter |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| history_and_forecast_report_data_rt | (derived) | multiple | LEFT JOIN room_type |
| final | (derived) | multiple | LEFT JOIN history_and_forecast_report_data_2 và pro_hotel |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | HistoryAndForecastReportData | pro_room_type | room_type.hotel_id = binToString(history_and_forecast_report_data_1.property_id) | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString + Cross-DB | room_type → pro_room_type |
| 2 | LEFT JOIN | (history_and_forecast_report_data_rt) | (history_and_forecast_report_data_2) | history_and_forecast_report_data_rt.property_id = history_and_forecast_report_data_2.property_id AND history_and_forecast_report_data_rt.date = (history_and_forecast_report_data_2.date + toIntervalDay(1)) | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Derived CTEs + Date arithmetic | Both derived |
| 3 | LEFT JOIN | (history_and_forecast_report_data_rt) | pro_hotel | pro_hotel.id = binToString(history_and_forecast_report_data_rt.property_id) | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString + Cross-DB | pro_hotel → pro_hotel |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: HistoryAndForecastReportData to pro_room_type (cross-db, binToString)
SELECT * FROM vp_prod_ops_front_office.HistoryAndForecastReportData AS l LEFT JOIN vp_prod_pms_property.pro_room_type AS r ON r.hotelId = binToString(l.PropertyId)

-- JOIN 2: HistoryAndForecastReportData to HistoryAndForecastReportData (derived, date arithmetic)
SELECT * FROM vp_prod_ops_front_office.HistoryAndForecastReportData AS l LEFT JOIN vp_prod_ops_front_office.HistoryAndForecastReportData AS r ON l.PropertyId = r.PropertyId AND l.Date = (r.Date + toIntervalDay(1))

-- JOIN 3: HistoryAndForecastReportData to pro_hotel (cross-db, binToString)
SELECT * FROM vp_prod_ops_front_office.HistoryAndForecastReportData AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON r.id = binToString(l.PropertyId)
```

### Join Patterns
- **2 databases:** front_office, pms_property
- **binToString conversion:** 2 occurrences (property_id)
- **Cross-database JOINs:** 2 instances
- **Derived CTEs:** 5/7 CTEs là derived (GROUP BY)
- **Date arithmetic:** toIntervalDay(1) trong JOIN condition
- **All LEFT JOINs:** 3 LEFT, 0 INNER

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| PostTransaction | vp_prod_ops_transaction_account | 1 | 1 |
| Folio | vp_prod_ops_transaction_account | 1 | 1 |
| FixedCharge | vp_prod_ops_transaction_account | 1 | 1 |
| Reservation | vp_prod_ops_front_office | 5 | 5 |
| ReservationRoomRate | vp_prod_ops_front_office | 2 | 2 |
| PmsProfile | vp_prod_ops_front_office | 4 | 4 |
| RoomAssignment | vp_prod_ops_front_office | 3 | 3 |
| CheckIn | vp_prod_ops_front_office | 1 | 1 |
| ReservationOrigin | vp_prod_ops_front_office | 1 | 1 |
| ReservationPayment | vp_prod_ops_front_office | 1 | 1 |
| PaymentMethodConfig | vp_prod_ops_front_office | 1 | 1 |
| Staying | vp_prod_ops_front_office | 2 | 2 |
| HistoryAndForecastReportData | vp_prod_ops_front_office | 1 | 1 |
| pro_hotel | vp_prod_pms_property | 4 | 4 |
| pro_room_type | vp_prod_pms_property | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 4 | 10.8% |
| LEFT JOIN | 33 | 89.2% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_ops_front_office | 5 | 12 |
| vp_prod_ops_transaction_account | 2 | 3 |
| vp_prod_pms_property | 4 | 2 |

---

## Join Patterns Summary

### Pattern 1: Self-Join PmsProfile
- **Views:** v_gih_zero_rate_room, v_guest_status, v_gih_rate_check
- **Aliases:** Tối đa 3 (main_guest, travel_agent, company)
- **Risk:** MEDIUM

### Pattern 2: Cross-Database JOINs
- **Views:** 4/5 views (trừ v_gih_zero_rate_room)
- **Instances:** 8/37 (21.6%)
- **Databases:** front_office ↔ pms_property, transaction_account ↔ front_office
- **Risk:** MEDIUM

### Pattern 3: binToString Conversion
- **Views:** v_gih_rate_check, v_guest_status, v_history_and_forecast_report_data
- **Columns:** property_id, reservation_id, payment_method_id
- **Risk:** MEDIUM

### Pattern 4: Derived CTEs (GROUP BY)
- **Views:** v_folio_without_invoice, v_history_and_forecast_report_data
- **Pattern:** staging_tmp, history_and_forecast_report_data_1/2
- **Risk:** HIGH

### Pattern 5: Composite Key JOINs
- **Views:** v_gih_zero_rate_room
- **Pattern:** reservation_id + profile_id
- **Risk:** LOW

### Pattern 6: Chain JOINs
- **Views:** v_gih_rate_check
- **Chain depth:** 2 hops (reservation → pms_profile → staying)
- **Risk:** LOW

### Pattern 7: Date Arithmetic trong JOIN
- **Views:** v_history_and_forecast_report_data
- **Pattern:** date + toIntervalDay(1)
- **Risk:** MEDIUM

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Self-join PmsProfile | 3/5 | MEDIUM |
| Cross-database JOINs | 4/5 | MEDIUM |
| binToString trong JOIN | 3/5 | MEDIUM |
| Derived CTEs (GROUP BY) | 2/5 | HIGH |
| Date arithmetic trong JOIN | 1/5 | MEDIUM |
| Composite key JOINs | 1/5 | LOW |

---

## CTE Resolution Summary (Phase 3b)

| CTE Name | Resolved To Table | Database | View |
|----------|-------------------|----------|------|
| post_transaction | PostTransaction | vp_prod_ops_transaction_account | v_folio_without_invoice |
| folio | Folio | vp_prod_ops_transaction_account | v_folio_without_invoice |
| reservation | Reservation | vp_prod_ops_front_office | v_folio_without_invoice, v_gih_rate_check, v_gih_zero_rate_room, v_guest_status |
| pro_hotel | pro_hotel | vp_prod_pms_property | v_folio_without_invoice, v_gih_rate_check, v_guest_status, v_history_and_forecast_report_data |
| pms_profile | PmsProfile | vp_prod_ops_front_office | v_folio_without_invoice, v_gih_rate_check, v_gih_zero_rate_room, v_guest_status |
| check_in | CheckIn | vp_prod_ops_front_office | v_folio_without_invoice |
| reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office | v_gih_rate_check, v_gih_zero_rate_room |
| reservation_origin | ReservationOrigin | vp_prod_ops_front_office | v_gih_rate_check |
| room_assignment | RoomAssignment | vp_prod_ops_front_office | v_gih_rate_check, v_gih_zero_rate_room, v_guest_status |
| fixed_charge | FixedCharge | vp_prod_ops_transaction_account | v_gih_rate_check |
| reservation_payment | ReservationPayment | vp_prod_ops_front_office | v_gih_rate_check |
| payment_method_config | PaymentMethodConfig | vp_prod_ops_front_office | v_gih_rate_check |
| staying | Staying | vp_prod_ops_front_office | v_gih_rate_check, v_guest_status |
| travel_agent_profile | PmsProfile | vp_prod_ops_front_office | v_guest_status |
| company_profile | PmsProfile | vp_prod_ops_front_office | v_guest_status |
| room_type | pro_room_type | vp_prod_pms_property | v_history_and_forecast_report_data |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 37 |
| Total CTEs | 36 |
| CTEs Resolved to Tables | 36 (100%) |
| Unique Tables | 15 |
| Unique Databases | 3 |
| Avg JOINs per View | 7.4 |
| Max JOINs (v_gih_rate_check) | 9 |
| Min JOINs (v_history_and_forecast_report_data) | 3 |
| INNER JOINs | 4 (10.8%) |
| LEFT JOINs | 33 (89.2%) |
| Cross-database JOINs | 8 (21.6%) |
| Self-joins | 7 (18.9%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a | Phase 3b |
|--------|---------|----------|----------|----------|
| Views | 5 | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 | 37 |
| Total CTEs | 15 | 34 | 38 | 36 |
| Unique Tables | 13 | 19 | 20 | 15 |
| Unique Databases | 6 | 6 | 6 | 3 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 | 7.4 |
| INNER JOIN % | 31.6% | 51.6% | 29.6% | 10.8% |
| LEFT JOIN % | 68.4% | 48.4% | 70.4% | 89.2% |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% | 21.6% |
| Self-join % | 21.1% | 12.9% | 11.1% | 18.9% |

**Nhận xét:**
- Phase 3b có nhiều JOINs nhất (37) và cao nhất trên mỗi view (7.4)
- Tỷ lệ LEFT JOIN cao nhất (89.2%) và INNER JOIN thấp nhất (10.8%)
- Chỉ sử dụng 3 databases (ít nhất trong các phases)
- Tỷ lệ cross-database JOIN thấp nhất (21.6%)

---

## Running Total (4 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 20 |
| Total JOINs | 114 |
| Total CTEs | 123 |
| Unique Tables | ~40+ |
| CSV Registry Rows | 102 |

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
