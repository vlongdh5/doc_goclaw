# ALL_TABLES_SUMMARY: vp_prod_res_booking

## 📊 Database Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_res_booking` |
| **Total Tables** | 9 |
| **Total Records** | 147,485,289 |
| **Largest Table** | ReservationExtra (51,837,326 - 35.1%) |
| **Second Largest** | ReservationProfile (37,392,708 - 25.2%) |
| **Center Table** | Reservation (7,506,071 - 5.1%) |
| **Smallest Table** | ReservationCancellationInfo (752,229 - 0.5%) |
| **Internal FKs** | 8 |
| **External FKs** | 1 |
| **FK Quality** | **100%** (Excellent) |
| **Design Pattern** | Reservation-centric (star schema) |

---

## 🗄️ Table Summary

| # | Table | Records | Columns | Purpose | Relationship |
|---|-------|---------|---------|---------|--------------|
| 1 | ReservationExtra | 51,837,326 | 14 | Dịch vụ phát sinh | 1:N to Reservation |
| 2 | ReservationProfile | 37,392,708 | 25 | Thông tin khách hàng | 1:N to Reservation |
| 3 | ReservationRoomRate | 16,366,600 | 24 | Giá phòng chi tiết | 1:N to Reservation |
| 4 | ReservationReferenceID | 11,818,123 | 7 | Reference IDs (OTA/GDS) | 1:N to Reservation |
| 5 | ReservationRequest | 9,397,023 | 7 | Yêu cầu đặc biệt | 1:N to Reservation |
| 6 | ReservationPaymentHistoryInfo | 7,958,558 | 10 | Lịch sử thanh toán | 1:N to Reservation |
| 7 | Reservation | 7,506,071 | 48 | Đặt phòng chính (header) | CENTER TABLE |
| 8 | ReservationGuaranteeInfo | 4,619,642 | 12 | Thông tin guarantee | 1:1 to Reservation |
| 9 | ReservationCancellationInfo | 752,229 | 11 | Thông tin hủy | 1:1 to Reservation |
| **TOTAL** | **9** | **147,485,289** | **~150** | | |

---

## 🔗 Relationship Summary

### Internal Relationships (All to Reservation.ID)

| Source | FK Column | Target | Match Rate | Type | Status |
|--------|-----------|--------|------------|------|--------|
| ReservationRoomRate | ReservationID | Reservation.ID | **100%** | 1:N | ✅ VALID |
| ReservationProfile | ReservationID | Reservation.ID | **100%** | 1:N | ✅ VALID |
| ReservationExtra | ReservationID | Reservation.ID | **100%** | 1:N | ✅ VALID |
| ReservationGuaranteeInfo | ReservationID | Reservation.ID | **100%** | 1:1 | ✅ VALID |
| ReservationPaymentHistoryInfo | ReservationID | Reservation.ID | **100%** | 1:N | ✅ VALID |
| ReservationRequest | ReservationID | Reservation.ID | **100%** | 1:N | ✅ VALID |
| ReservationCancellationInfo | ReservationID | Reservation.ID | **100%** | 1:1 | ✅ VALID |
| ReservationReferenceID | ReservationID | Reservation.ID | **100%** | 1:N | ✅ VALID |

### External Relationships

| Source | FK Column | Target | Match Rate | Status |
|--------|-----------|--------|------------|--------|
| Reservation | PropertyID | pro_hotel.id | **100%** | ✅ VALID |

---

## 📈 Key Statistics by Table

### 1. Reservation (7,506,071 records) - CENTER TABLE

| Metric | Value |
|--------|-------|
| **Total Records** | 7,506,071 |
| **Properties Referenced** | All valid (100% FK match) |
| **Avg Room Rates per Reservation** | ~2.18 |
| **Avg Profiles per Reservation** | ~4.98 |
| **Avg Extras per Reservation** | ~6.90 |

---

### 2. ReservationRoomRate (16,366,600 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 16,366,600 |
| **FK Validation** | ✅ 100% valid |
| **Avg per Reservation** | ~2.18 rates |
| **Purpose** | Daily room pricing |

---

### 3. ReservationProfile (37,392,708 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 37,392,708 |
| **FK Validation** | ✅ 100% valid |
| **Avg per Reservation** | ~4.98 profiles |
| **Purpose** | Guest information |

---

### 4. ReservationExtra (51,837,326 records) - LARGEST

| Metric | Value |
|--------|-------|
| **Total Records** | 51,837,326 |
| **FK Validation** | ✅ 100% valid |
| **Avg per Reservation** | ~6.90 extras |
| **Purpose** | Additional services |

---

### 5. ReservationPaymentHistoryInfo (7,958,558 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 7,958,558 |
| **FK Validation** | ✅ 100% valid |
| **Avg per Reservation** | ~1.06 payments |
| **Purpose** | Payment audit trail |

---

### 6. ReservationGuaranteeInfo (4,619,642 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 4,619,642 |
| **FK Validation** | ✅ 100% valid |
| **Avg per Reservation** | ~0.62 guarantees |
| **Purpose** | Guarantee/deposit info |

---

### 7. ReservationRequest (9,397,023 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 9,397,023 |
| **FK Validation** | ✅ 100% valid |
| **Avg per Reservation** | ~1.25 requests |
| **Purpose** | Special requests |

---

### 8. ReservationCancellationInfo (752,229 records) - SMALLEST

| Metric | Value |
|--------|-------|
| **Total Records** | 752,229 |
| **FK Validation** | ✅ 100% valid |
| **% of Reservations** | ~10% (cancelled only) |
| **Purpose** | Cancellation details |

---

### 9. ReservationReferenceID (11,818,123 records)

| Metric | Value |
|--------|-------|
| **Total Records** | 11,818,123 |
| **FK Validation** | ✅ 100% valid |
| **Avg per Reservation** | ~1.57 references |
| **Purpose** | OTA/GDS reference IDs |

---

## 🎯 Entity Relationship Diagram

```
vp_prod_res_booking
│
└── Reservation (PK: ID) [7,506,071 records] - CENTER TABLE
    │
    ├───> pro_hotel (FK: PropertyID) ✅ 100% [External: vp_prod_pms_property]
    │
    ├───< ReservationRoomRate (FK: ReservationID) [16,366,600 records]
    │       ✅ 100% valid | 1:N | Avg 2.18 per reservation
    │       Purpose: Daily room pricing per stay night
    │
    ├───< ReservationProfile (FK: ReservationID) [37,392,708 records]
    │       ✅ 100% valid | 1:N | Avg 4.98 per reservation
    │       Purpose: Guest profiles (primary + accompanying)
    │
    ├───< ReservationExtra (FK: ReservationID) [51,837,326 records] - LARGEST
    │       ✅ 100% valid | 1:N | Avg 6.90 per reservation
    │       Purpose: Extra services (breakfast, transfer, etc.)
    │
    ├───< ReservationPaymentHistoryInfo (FK: ReservationID) [7,958,558 records]
    │       ✅ 100% valid | 1:N | Avg 1.06 per reservation
    │       Purpose: Payment transaction history
    │
    ├───< ReservationGuaranteeInfo (FK: ReservationID) [4,619,642 records]
    │       ✅ 100% valid | 1:1 | Avg 0.62 per reservation
    │       Purpose: Guarantee/deposit information
    │
    ├───< ReservationRequest (FK: ReservationID) [9,397,023 records]
    │       ✅ 100% valid | 1:N | Avg 1.25 per reservation
    │       Purpose: Special requests (room, service)
    │
    ├───< ReservationCancellationInfo (FK: ReservationID) [752,229 records]
    │       ✅ 100% valid | 1:1 | Only when cancelled (~10%)
    │       Purpose: Cancellation details + penalty
    │
    └───< ReservationReferenceID (FK: ReservationID) [11,818,123 records]
            ✅ 100% valid | 1:N | Avg 1.57 per reservation
            Purpose: OTA/GDS reference IDs (Booking.com, Expedia, etc.)

External Dependencies:
└── vp_prod_pms_property.pro_hotel (properties) - ✅ 100% valid
```

---

## ⚠️ Data Quality Issues

### No Critical Issues Found

All FKs validated at **100% match rate**. Excellent data quality.

### Minor Observations:

| Issue | Table | Impact | Status |
|-------|-------|--------|--------|
| RefID High NULL | ReservationPaymentHistoryInfo | Low | 74.3% NULL - optional field |
| CardInfo NULL | Payment tables | Expected | 100% NULL - security (not stored) |
| RequestRefID NULL | ReservationRequest | Low | 100% NULL - not populated |
| Policy Names NULL | CancellationInfo | Low | Some NULL - optional |

---

## 💡 Key Insights

### 1. Reservation-Centric Star Schema
- Reservation is the center table with 8 child tables
- All child tables have `ReservationID` FK pointing to Reservation.ID
- Classic star schema design for reservation system

### 2. Excellent FK Quality (100%)
- All 9 FKs validated at 100% match rate
- No orphan records found
- Perfect referential integrity

### 3. 1:N Extension Pattern
- Most tables are 1:N (multiple records per reservation)
- ReservationRoomRate: ~2.18 records per reservation (avg nights)
- ReservationProfile: ~4.98 profiles per reservation (guests)
- ReservationExtra: ~6.90 extras per reservation (services)

### 4. 1:1 Extensions
- GuaranteeInfo: 1:1 (one guarantee per reservation)
- CancellationInfo: 1:1 (only when cancelled, ~10% of reservations)

### 5. Massive Scale
- **147M total records** across 9 tables
- ReservationExtra largest: 51.8M (35.1%)
- ReservationProfile second: 37.4M (25.2%)

### 6. Binary UUID Format
- FixedString(16) binary for all IDs
- Different from String UUID in other databases
- But FKs still work (same format across tables)

### 7. Denormalization Pattern
- Codes + Names stored together (RoomTypeCode + RoomTypeName)
- Optimized for read performance
- Reduces JOIN complexity

### 8. JSON Storage
- Some fields store JSON arrays (RoomTypeCodes, RatePlanCodes)
- Flexible schema for dynamic data

---

## 📋 FK Validation Summary

| Category | Total FKs | Valid | Partial | Invalid | Avg Match Rate |
|----------|-----------|-------|---------|---------|----------------|
| Internal FKs | 8 | 8 | 0 | 0 | **100%** |
| External FKs | 1 | 1 | 0 | 0 | **100%** |
| **Overall** | **9** | **9** | **0** | **0** | **100%** |

---

## 🛠️ Recommended Actions

### No Critical Actions Required

All FKs are valid. Data quality is excellent.

### Minor Recommendations:

1. **Monitor RefID population** - 74.3% NULL in PaymentHistoryInfo
2. **Consider indexing** ReservationID on all child tables
3. **Partition by date** for large tables (ReservationExtra, ReservationProfile)
4. **Archive old data** - 147M records may need archival strategy

---

## 📊 Scale Analysis

| Table | Records | % of DB | Avg per Reservation |
|-------|---------|---------|---------------------|
| ReservationExtra | 51.8M | 35.1% | 6.90 extras |
| ReservationProfile | 37.4M | 25.2% | 4.98 profiles |
| ReservationRoomRate | 16.4M | 11.1% | 2.18 rates |
| ReservationReferenceID | 11.8M | 8.0% | 1.57 refs |
| ReservationRequest | 9.4M | 6.4% | 1.25 requests |
| ReservationPaymentHistoryInfo | 8.0M | 5.4% | 1.06 payments |
| Reservation | 7.5M | 5.1% | CENTER |
| ReservationGuaranteeInfo | 4.6M | 3.1% | 0.62 guarantees |
| ReservationCancellationInfo | 0.75M | 0.5% | ~10% cancelled |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-05-03*  
*Data source: Bytehouse - vp_prod_res_booking (SQL validated)*  
*Total records: 147,485,289 | FK Quality: 100% (Excellent)*  
*Design: Reservation-centric star schema with 8 extension tables*