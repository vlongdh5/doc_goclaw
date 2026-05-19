# Join Analysis Phase 9 - 5 Views (Final Phase)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_stg__activity_log_type12, v_transaction_code, v_trx_with_invoice, v_v_reservation_stat, v_zero_room_rate
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_stg__activity_log_type12

### Overview
- **Columns:** 22
- **CTEs:** 17
- **Main JOINs:** 13
- **Databases:** vp_prod_ops_activity_log

### Key CTEs
| CTE | Purpose |
|-----|---------|
| activity_log | Base activity log data |
| key_value | JSON extraction |
| key_value_rate | Rate change parsing |
| log_reservationId | Reservation ID extraction |
| log_confirmationNumber | Confirmation number extraction |
| log_itineraryNumber | Itinerary number extraction |
| log_fromArrivalDate | From arrival date extraction |
| log_toArrivalDate | To arrival date extraction |
| log_fromDepartureDate | From departure date extraction |
| log_toDepartureDate | To departure date extraction |
| log_fromNumberOfAdult | From adult count extraction |
| log_toNumberOfAdult | To adult count extraction |
| log_fromNumberOfChild | From child count extraction |
| log_toNumberOfChild | To child count extraction |
| log_fromNumberOfInfant | From infant count extraction |
| log_toNumberOfInfant | To infant count extraction |
| result | Final joined data |

### JOIN Analysis
- 13 LEFT JOINs from activity_log to various log_* CTEs
- All JOINs on activity_log.id = log_*.id

### Sample SQL
```sql
SELECT * FROM vp_prod_ops_activity_log.activity_log AS l LEFT JOIN key_value_rate AS r ON l.id = r.id
```

---

## View 2: v_transaction_code

### Overview
- **Columns:** 12
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_ops_transaction_account

### JOIN Analysis
| # | Join Type | Left Table | Right Table | Join Condition |
|---|-----------|------------|-------------|----------------|
| 1 | LEFT JOIN | TransactionAccount | TransactionGroup | A.TransactionGroupId = G.Id |

### Sample SQL
```sql
SELECT * FROM vp_prod_ops_transaction_account.TransactionAccount AS l LEFT JOIN vp_prod_ops_transaction_account.TransactionGroup AS r ON l.TransactionGroupId = r.Id
```

---

## View 3: v_trx_with_invoice

### Overview
- **Columns:** 33
- **CTEs:** 9
- **Main JOINs:** 6
- **Databases:** vp_prod_ops_transaction_account, vp_prod_ops_front_office, vp_prod_pms_property

### Key CTEs
| CTE | Purpose |
|-----|---------|
| post_transaction | Base transaction data |
| gross_info | Gross amount info |
| folio | Folio data |
| reservation | Reservation lookup |
| pro_hotel | Property codes |
| check_in | Check-in dates |
| einvoice_transaction_party | E-invoice transaction mapping |
| einvoice_summary | E-invoice summary |
| einvoice | Final e-invoice data |

### JOIN Analysis
| # | Join Type | Left Table | Right Table | Join Condition |
|---|-----------|------------|-------------|----------------|
| 1 | LEFT JOIN | PostTransaction | gross_info | post_transaction.parent_id = gross_info.post_id |
| 2 | LEFT JOIN | PostTransaction | Folio | post_transaction.folio_id = folio.id |
| 3 | LEFT JOIN | PostTransaction | Reservation | post_transaction.confirmation_number = reservation.confirmation_number |
| 4 | LEFT JOIN | PostTransaction | pro_hotel | post_transaction.property_id = pro_hotel.id |
| 5 | LEFT JOIN | Reservation | CheckIn | check_in.reservation_id = reservation.reservation_id |
| 6 | LEFT JOIN | PostTransaction | einvoice | post_transaction.id = einvoice.post_transaction_id |

### Sample SQL
```sql
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_ops_transaction_account.Folio AS r ON l.FolioId = r.Id
```

---

## View 4: v_v_reservation_stat

### Overview
- **Columns:** 14
- **CTEs:** 3
- **Main JOINs:** 2
- **Databases:** datamart, vp_prod_pms_property, vp_prod_pms_rate

### JOIN Analysis
| # | Join Type | Left Table | Right Table | Join Condition |
|---|-----------|------------|-------------|----------------|
| 1 | INNER JOIN | cirrus_reservation_stat | pro_hotel | cirrus_reservation_stat.property_id = pro_hotel.id |
| 2 | LEFT JOIN | cirrus_reservation_stat | Market | cirrus_reservation_stat.market_code = market.code AND cirrus_reservation_stat.organization_id = market.org_id |

### Sample SQL
```sql
SELECT * FROM datamart.cirrus_reservation_stat AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON l.property_id = r.id
```

---

## View 5: v_zero_room_rate

### Overview
- **Columns:** 21
- **CTEs:** 3
- **Main JOINs:** 2
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### JOIN Analysis
| # | Join Type | Left Table | Right Table | Join Condition |
|---|-----------|------------|-------------|----------------|
| 1 | LEFT JOIN | ReservationSnapshot | StayingSnapshot | reservation_snapshot.biz_date_snapshot_at = staying_snapshot.biz_date_snapshot_at AND reservation_snapshot.reservation_id = staying_snapshot.reservation_id |
| 2 | LEFT JOIN | ReservationSnapshot | pro_hotel | binToString(reservation_snapshot.property_id) = pro_hotel.id |

### Sample SQL
```sql
SELECT * FROM vp_prod_ops_front_office.ReservationSnapshot AS l LEFT JOIN vp_prod_ops_front_office.StayingSnapshot AS r ON l.BizDateSnapshotAt = r.BizDateSnapshotAt AND l.ReservationId = r.ReservationId
```

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 24 |
| Total CTEs | 32 |
| Unique Tables | 20+ |
| Unique Databases | 6 |

---

## 🎉 PROJECT COMPLETED - ALL 75 VIEWS ANALYZED

### Final Statistics

| Metric | Value |
|--------|-------|
| **Total Views Analyzed** | **75** |
| **Total JOIN Operations** | **319+** |
| **Total CTEs** | **318+** |
| **Unique Tables** | **~165+** |
| **Unique Databases** | **~15** |
| **CSV Registry Rows** | **232** |

### All 15 Phases Summary

| Phase | Views | JOINs | CTEs | Tables | Databases |
|-------|-------|-------|------|--------|-----------|
| Phase 1 | 5 | 19 | 15 | 13 | 6 |
| Phase 2b | 5 | 31 | 34 | 19 | 6 |
| Phase 3a | 5 | 27 | 38 | 20 | 6 |
| Phase 3b | 5 | 37 | 36 | 15 | 3 |
| Phase 4a | 5 | 17 | 22 | 18 | 8 |
| Phase 4b | 5 | 13 | 0 | 11 | 1 |
| Phase 5a | 5 | 5 | 0 | 8 | 4 |
| Phase 5b | 5 | 7 | 0 | 10 | 3 |
| Phase 6a | 5 | 5 | 0 | 9 | 4 |
| Phase 6b | 5 | 19 | 23 | 15 | 6 |
| Phase 7a | 5 | 31 | 31 | 19 | 7 |
| Phase 7b | 5 | 51+ | 58+ | 35+ | 8 |
| Phase 8a | 5 | 16 | 14 | 15 | 3 |
| Phase 8b | 5 | 17 | 15 | 18 | 5 |
| Phase 9 | 5 | 24 | 32 | 20+ | 6 |
| **TOTAL** | **75** | **319+** | **318+** | **~165+** | **~15** |

### Output Files (15 reports + 1 CSV)
- join-analysis-phase1.md through join-analysis-phase9.md (15 files)
- join-registry.csv (232 rows)

**All 75 views in datamart_v2 analyzed successfully using view-join-analytis v16!**

---

*Analysis generated by view-join-analytis skill v16*
