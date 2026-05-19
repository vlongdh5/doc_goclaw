# Column Pattern Analysis: vp_prod_res_booking

## 📊 Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_res_booking` |
| **Tables Analyzed** | 9 |
| **Total Columns** | ~150 |
| **Total Records** | 147,485,289 |
| **Primary Keys** | 9 |
| **Foreign Keys (Internal)** | 8 |
| **Foreign Keys (External)** | 1 |
| **FK Quality** | **100%** (Excellent) |
| **Data Types** | FixedString(16), String, DateTime64, Decimal, Int8, UInt8 |

---

## 🗄️ Table Summary

| Table | Records | Columns | Purpose |
|-------|---------|---------|---------|
| ReservationExtra | 51,837,326 | 14 | Dịch vụ phát sinh |
| ReservationProfile | 37,392,708 | 25 | Thông tin khách hàng |
| ReservationReferenceID | 11,818,123 | 7 | Reference IDs (OTA/GDS) |
| ReservationRequest | 9,397,023 | 7 | Yêu cầu đặc biệt |
| ReservationRoomRate | 16,366,600 | 24 | Giá phòng chi tiết |
| ReservationPaymentHistoryInfo | 7,958,558 | 10 | Lịch sử thanh toán |
| Reservation | 7,506,071 | 48 | Đặt phòng chính (header) |
| ReservationGuaranteeInfo | 4,619,642 | 12 | Thông tin guarantee |
| ReservationCancellationInfo | 752,229 | 11 | Thông tin hủy |
| **TOTAL** | **147,485,289** | **~150** | |

---

## 🔑 Column Patterns by Table

### 1. Reservation (48 columns, 7,506,071 records) - CENTER TABLE

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key (FixedString(16) Binary) |
| **Property FK** | `PropertyID`, `PropertyCode`, `PropertyName` | 3 | Hotel reference |
| **Multi-tenant** | `OrganizationId` | 1 | Tenant identification |
| **Stay Timing** | `ArrivalDate`, `DepartureDate`, `BookingDate` | 3 | Stay dates |
| **Room Info** | `NumberOfRooms`, `RoomIndex`, `RoomNumber`, `RoomTypeCodes`, `RoomTypeNames` | 5 | Room details |
| **Rate Info** | `RatePlanCodes`, `RatePlanNames` | 2 | Rate plan details |
| **Guest Info** | `NumberOfAdults`, `NumberOfChildren`, `GuestName` | 3 | Guest counts |
| **Financial** | `Total`, `CurrencyCode` | 2 | Financial totals |
| **Status** | `Status`, `IsGroup`, `NotPushToPMS` | 3 | Status flags |
| **Channel** | `DistributionChannel` | 1 | Booking channel |
| **Cancellation** | `CancellationDate`, `CancellationReason` | 2 | Cancel info |
| **Source** | `SourceCode`, `MarketCode` | 2 | Source/market |
| **Agent** | `TravelAgentCode`, `TravelAgentName` | 2 | Agent info |
| **Room FKs** | `RoomTypeRefID`, `RatePlanRefID` | 2 | External FKs |
| **JSON Data** | `RoomTypeCodes`, `RatePlanCodes`, `ReservationReferenceIDs` | 3 | JSON arrays |
| **Audit** | `CreatedTime`, `UpdatedTime` | 2 | Audit trail |

**Data Quality:**

| Column | NULL Rate | Pattern | Notes |
|--------|-----------|---------|-------|
| `ID` | 0% | FixedString(16) Binary | PK - Always present ✅ |
| `PropertyID` | 0% | String | FK → pro_hotel.id ✅ 100% valid |
| `ArrivalDate` | 0% | DateTime64 | Always present ✅ |
| `DepartureDate` | 0% | DateTime64 | Always present ✅ |
| `Status` | 0% | Int8 | Always present ✅ |
| `Total` | 0% | Decimal | Always present ✅ |
| `CancellationDate` | ~10% | DateTime64 | Only when cancelled |

---

### 2. ReservationRoomRate (24 columns, 16,366,600 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key |
| **Reservation FK** | `ReservationID` | 1 | FK → Reservation.ID ✅ 100% |
| **Stay Date** | `StayDate` | 1 | Ngày lưu trú |
| **Room Type** | `RoomTypeCode`, `RoomTypeName`, `RoomTypeRefID` | 3 | Room type info |
| **Rate Plan** | `RatePlanCode`, `RatePlanName`, `RatePlanRefID` | 3 | Rate plan info |
| **Rate Amount** | `RateAmount`, `RateType` | 2 | Pricing |
| **Allotment** | `AllotmentId`, `AllotmentCode`, `AllotmentName`, `AllotmentType` | 4 | Allotment info |
| **Campaign** | `CampaignId`, `DeductedRoomTypeCode` | 2 | Promotion info |
| **Accumulate** | `AccumulatePost`, `AccumulatePostPeriod`, `AccumulatePostValue` | 3 | Accumulate info |
| **Payment** | `AllotmentRequiredPayment` | 1 | Payment flag |

**FK Validation:** ReservationID → Reservation.ID = **100%** ✅

---

### 3. ReservationProfile (25 columns, 37,392,708 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key |
| **Reservation FK** | `ReservationID` | 1 | FK → Reservation.ID ✅ 100% |
| **Profile FK** | `IdentityID`, `ProfileRefID` | 2 | Profile reference |
| **Profile Type** | `ProfileType`, `IsPrimary` | 2 | Guest classification |
| **Personal Info** | `Title`, `FirstName`, `LastName`, `MiddleName` | 4 | Name info (PII) |
| **Demographics** | `DateOfBirth`, `GenderType`, `Nationality` | 3 | Personal details (PII) |
| **Documents** | `PassportID`, `PassportExpiredDate` | 2 | Travel docs (PII) |
| **Address** | `Address`, `City`, `State`, `Country` | 4 | Location (PII) |
| **Contact** | `EmailAddress`, `PhoneNumber` | 2 | Contact info (PII) |
| **Agent Info** | `IATA`, `TravelAgentCode` | 2 | Agent reference |

**FK Validation:** ReservationID → Reservation.ID = **100%** ✅

---

### 4. ReservationExtra (14 columns, 51,837,326 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key |
| **Reservation FK** | `ReservationID` | 1 | FK → Reservation.ID ✅ 100% |
| **Versioning** | `DataVersioningId` | 1 | Data version |
| **Service Info** | `StayDate`, `ExtraCode`, `ExtraName`, `Type` | 4 | Service details |
| **Quantity** | `Quantity`, `QuantityPerStayingDate` | 2 | Quantity info |
| **Pricing** | `RateAmount` | 1 | Price |
| **JSON** | `JsonValue` | 1 | Extended data |

**FK Validation:** ReservationID → Reservation.ID = **100%** ✅

---

### 5. ReservationPaymentHistoryInfo (10 columns, 7,958,558 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key |
| **Reservation FK** | `ReservationID` | 1 | FK → Reservation.ID ✅ 100% |
| **Transaction Ref** | `RefID` | 1 | Transaction reference |
| **Transaction Type** | `TransactionType`, `PaymentMethod` | 2 | Payment classification |
| **Amount** | `Amount` | 1 | Payment amount |
| **Card Info** | `CardInfo` | 1 | Card details (PII) |
| **Description** | `Description` | 1 | Transaction note |

**FK Validation:** ReservationID → Reservation.ID = **100%** ✅

---

### 6. ReservationGuaranteeInfo (12 columns, 4,619,642 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key |
| **Reservation FK** | `ReservationID` | 1 | FK → Reservation.ID ✅ 100% |
| **Policy FK** | `ReservationGuaranteePolicyID` | 1 | Policy reference |
| **Guarantee Info** | `GuaranteeRefID`, `GuaranteeName` | 2 | Guarantee details |
| **Type/Method** | `GuaranteeType`, `GuaranteeMethod` | 2 | Classification |
| **Value** | `GuaranteeValue`, `GuaranteeDescription` | 2 | Guarantee data |
| **Card Info** | `GuaranteeCardInfo` | 1 | Card info (PII) |

**FK Validation:** ReservationID → Reservation.ID = **100%** ✅

---

### 7. ReservationRequest (7 columns, 9,397,023 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key |
| **Reservation FK** | `ReservationID` | 1 | FK → Reservation.ID ✅ 100% |
| **Request Ref** | `RequestRefID` | 1 | Request reference |
| **Request Info** | `RequestType`, `RequestContent` | 2 | Request details |

**FK Validation:** ReservationID → Reservation.ID = **100%** ✅

---

### 8. ReservationCancellationInfo (11 columns, 752,229 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key |
| **Reservation FK** | `ReservationID` | 1 | FK → Reservation.ID ✅ 100% |
| **Policy FK** | `ReservationCancellationPolicyID` | 1 | Policy reference |
| **Policy Info** | `CancellationPolicyRefID`, `CancellationPolicyName` | 2 | Policy details |
| **Refundable** | `IsRefundable` | 1 | Refund flag |
| **Penalty** | `CancelPenaltyAmount`, `CancelPenaltyPercent`, `CancelPenaltyNumberNights` | 3 | Penalty info |

**FK Validation:** ReservationID → Reservation.ID = **100%** ✅

---

### 9. ReservationReferenceID (7 columns, 11,818,123 records)

**Pattern Analysis:**

| Pattern | Columns | Count | Description |
|---------|---------|-------|-------------|
| **{Table}ID** | `ID` | 1 | Primary Key |
| **Reservation FK** | `ReservationID` | 1 | FK → Reservation.ID ✅ 100% |
| **Reference** | `Type`, `Value` | 2 | Reference ID details |

**FK Validation:** ReservationID → Reservation.ID = **100%** ✅

---

## 🔗 Foreign Key Validation Summary

### Internal FKs (within vp_prod_res_booking)

| Source Table | Column | Target Table | Match Rate | Status |
|--------------|--------|--------------|------------|--------|
| ReservationRoomRate | ReservationID | Reservation.ID | **100%** | ✅ VALID |
| ReservationProfile | ReservationID | Reservation.ID | **100%** | ✅ VALID |
| ReservationExtra | ReservationID | Reservation.ID | **100%** | ✅ VALID |
| ReservationGuaranteeInfo | ReservationID | Reservation.ID | **100%** | ✅ VALID |
| ReservationPaymentHistoryInfo | ReservationID | Reservation.ID | **100%** | ✅ VALID |
| ReservationRequest | ReservationID | Reservation.ID | **100%** | ✅ VALID |
| ReservationCancellationInfo | ReservationID | Reservation.ID | **100%** | ✅ VALID |
| ReservationReferenceID | ReservationID | Reservation.ID | **100%** | ✅ VALID |

### External FKs (to vp_prod_pms_property)

| Source Table | Column | Target Table | Match Rate | Status |
|--------------|--------|--------------|------------|--------|
| Reservation | PropertyID | pro_hotel.id | **100%** | ✅ VALID |

---

## 📈 Data Type Distribution

| Data Type | Count | % | Tables |
|-----------|-------|---|--------|
| FixedString(16) | ~30 | 20% | All tables (Binary UUID) |
| String | ~50 | 33% | All tables |
| DateTime64 | ~20 | 13% | All tables |
| Decimal | ~10 | 7% | Financial tables |
| Int8/UInt8 | ~20 | 13% | All tables |
| Nullable | ~20 | 14% | Various |

---

## 💡 Naming Conventions

### Consistent Patterns:

1. **Primary Keys**: `ID` (FixedString(16) Binary)
2. **Foreign Keys**: `ReservationID` pattern for all child tables
3. **Audit Columns**: `CreatedTime`, `UpdatedTime`
4. **Status Flags**: `Status`, `Is{Something}`
5. **Type Classification**: `Type`, `{Entity}Type`
6. **Codes**: `{Entity}Code` (RoomTypeCode, RatePlanCode, ExtraCode)
7. **Names**: `{Entity}Name` (RoomTypeName, RatePlanName)
8. **Ref IDs**: `{Entity}RefID` (RoomTypeRefID, RatePlanRefID)
9. **Policy FKs**: `{Entity}PolicyID` pattern

### Key Observations:

- ✅ All child tables have `ReservationID` FK to Reservation.ID
- ✅ 1:N extension pattern: Reservation has multiple extension tables
- ✅ Binary UUID format (FixedString(16)) for all IDs
- ✅ Excellent FK quality: 100% match rate on all validated FKs
- ✅ Clear naming: `{Entity}Code` + `{Entity}Name` pattern for denormalization
- ✅ Policy reference pattern: GuaranteePolicyID, CancellationPolicyID
- ✅ JSON storage: Some fields store JSON arrays (RoomTypeCodes, RatePlanCodes)

---

## 🎯 Relationship Diagram

```
vp_prod_res_booking
│
└── Reservation (PK: ID) [7,506,071 records] - CENTER TABLE
    │
    ├───> pro_hotel (FK: PropertyID) ✅ 100% [External: vp_prod_pms_property]
    │
    ├───< ReservationRoomRate (FK: ReservationID) [16,366,600 records]
    │       ✅ 100% valid - 1 reservation → N room rates (per night)
    │
    ├───< ReservationProfile (FK: ReservationID) [37,392,708 records]
    │       ✅ 100% valid - 1 reservation → N profiles (guests)
    │
    ├───< ReservationExtra (FK: ReservationID) [51,837,326 records]
    │       ✅ 100% valid - 1 reservation → N extras (services)
    │
    ├───< ReservationPaymentHistoryInfo (FK: ReservationID) [7,958,558 records]
    │       ✅ 100% valid - 1 reservation → N payments
    │
    ├───< ReservationGuaranteeInfo (FK: ReservationID) [4,619,642 records]
    │       ✅ 100% valid - 1 reservation → 1 guarantee (1:1)
    │
    ├───< ReservationRequest (FK: ReservationID) [9,397,023 records]
    │       ✅ 100% valid - 1 reservation → N requests
    │
    ├───< ReservationCancellationInfo (FK: ReservationID) [752,229 records]
    │       ✅ 100% valid - 1 reservation → 1 cancellation (1:1, only when cancelled)
    │
    └───< ReservationReferenceID (FK: ReservationID) [11,818,123 records]
            ✅ 100% valid - 1 reservation → N reference IDs (OTA/GDS)

External Dependencies:
└── vp_prod_pms_property.pro_hotel (properties) - ✅ 100% valid
```

---

## ⚠️ Data Quality Issues

### No Critical Issues Found

All FKs validated at 100% match rate. Excellent data quality.

### Minor Observations:

1. **RefID High NULL:** ReservationPaymentHistoryInfo.RefID 74.3% NULL
2. **CardInfo NULL:** CardInfo fields often 100% NULL (security)
3. **RequestRefID NULL:** ReservationRequest.RequestRefID 100% NULL
4. **Policy Names NULL:** CancellationPolicyName/Code sometimes NULL

---

## 📊 Key Insights

1. **Reservation-Centric Design:** Reservation is the center table with 8 child tables

2. **Excellent FK Quality:** 100% match rate on all 9 FKs validated

3. **1:N Extension Pattern:** Most child tables are 1:N (multiple records per reservation)

4. **1:1 Extensions:** GuaranteeInfo and CancellationInfo are 1:1 per reservation

5. **Massive Scale:** 147M total records, ReservationExtra largest (51.8M)

6. **Binary UUID Format:** FixedString(16) binary for all IDs

7. **Denormalization:** Codes + Names stored together for performance

8. **JSON Storage:** Some fields use JSON arrays for flexibility

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-05-03*  
*Data source: Bytehouse - vp_prod_res_booking (SQL validated)*  
*Total records: 147,485,289 | FK Quality: 100% (Excellent)*