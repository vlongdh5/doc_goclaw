# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.ReservationRoomRate

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `ReservationRoomRate` |
| **Mục đích** | Lưu trữ giá phòng theo ngày cho từng reservation (daily rate details) |
| **Phân loại** | Bảng nghiệp vụ (Transaction) |
| **Số bản ghi (ước tính)** | ~13,000,000 |
| **Số cột** | 27 |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `ReservationRoomRate` lưu trữ chi tiết giá phòng cho từng ngày lưu trú của mỗi reservation. Đây là bảng quan trọng cho revenue management, billing, và rate analysis.

**Chức năng chính:**
- Lưu giá gốc (OriginalRateAmount) và giá hiệu lực (EffectiveRateAmount) cho mỗi đêm
- Track rate plan được áp dụng (Original vs Effective)
- Lưu thông tin packages đi kèm (breakfast, spa, v.v.)
- Ghi nhận số lượng khách (adult, child, infant) cho mỗi đêm
- Hỗ trợ rate changes sau khi booking (price adjustments)

**Phân biệt với Reservation:**
- `Reservation`: Tổng quan đặt phòng (total amount, avg rate)
- `ReservationRoomRate`: Chi tiết giá cho TỪNG ĐÊM lưu trú
- Một Reservation có nhiều ReservationRoomRate records (1 record per night)

**Ví dụ:**
- Reservation 3 đêm → 3 ReservationRoomRate records
- Mỗi record có thể có giá khác nhau (weekend vs weekday, promotions)

**Quy trình sử dụng:**
1. Khi tạo reservation: Hệ thống tạo ReservationRoomRate cho mỗi đêm
2. Khi có rate change: Update EffectiveRateAmount
3. Khi check-out: Dùng để calculate total charges
4. Revenue reporting: Sum theo ngày, tháng, room type

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Default | Mô Tả |
|-----|-----|-------------|----------|---------|-------|
| 1 | `Id` | FixedString(16) | ❌ | | ID duy nhất của rate record (PK) |
| 2 | `StayingDate` | Date | ❌ | | Ngày lưu trú cụ thể |
| 3 | `ReservationId` | FixedString(16) | ❌ | | ID đặt phòng (FK → Reservation) |
| 4 | `RoomTypeCode` | String | ❌ | | Mã loại phòng |
| 5 | `OriginalRatePlanId` | FixedString(16) | ❌ | | ID rate plan gốc |
| 6 | `OriginalRatePlanCode` | String | ❌ | | Mã rate plan gốc |
| 7 | `OriginalRateAmount` | Decimal(19,4) | ❌ | | Giá gốc (trước discounts) |
| 8 | `EffectiveRatePlanId` | FixedString(16) | ❌ | | ID rate plan hiệu lực |
| 9 | `EffectiveRatePlanCode` | String | ❌ | | Mã rate plan hiệu lực |
| 10 | `EffectiveRateAmount` | Decimal(19,4) | ✅ | | Giá thực tế áp dụng |
| 11 | `EffectiveRateOriginalAmount` | Decimal(19,4) | ✅ | | Giá gốc của rate plan hiệu lực |
| 12 | `RoomTypeToCharge` | String | ❌ | | Loại phòng để tính phí |
| 13 | `CreatedAt` | DateTime64(3) | ❌ | | Thời gian tạo |
| 14 | `CreatedBy` | FixedString(16) | ✅ | | ID người tạo |
| 15 | `ModifiedAt` | DateTime64(3) | ✅ | | Thời gian sửa cuối |
| 16 | `ModifiedBy` | FixedString(16) | ✅ | | ID người sửa cuối |
| 17 | `IsDeleted` | Int8 | ✅ | | Soft delete flag: 0=Active, 1=Deleted |
| 18 | `Packages` | String | ✅ | | Packages áp dụng (JSON/text) |
| 19 | `RawPackages` | String | ❌ | | Raw packages data |
| 20 | `PropertyId` | FixedString(16) | ✅ | | ID khách sạn |
| 21 | `OrganizationId` | FixedString(16) | ✅ | | ID tổ chức |
| 22 | `NumberOfAdult` | Int32 | ❌ | | Số người lớn |
| 23 | `NumberOfChild` | Int32 | ❌ | | Số trẻ em |
| 24 | `NumberOfInfant` | Int32 | ❌ | | Số trẻ sơ sinh |
| 25 | `RoomTypeAmount` | Decimal(24,4) | ✅ | | Tổng tiền loại phòng |
| 26 | `RoomTypeToChargeId` | FixedString(16) | ✅ | | FK loại phòng để tính phí |
| 27 | `RoomTypeId` | FixedString(16) | ✅ | | FK loại phòng |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Foreign Keys (Logical)
```sql
-- ReservationId tham chiếu đến Reservation
FOREIGN KEY (ReservationId) REFERENCES Reservation(Id)

-- OriginalRatePlanId tham chiếu đến RatePlan
FOREIGN KEY (OriginalRatePlanId) REFERENCES RatePlan(Id)

-- EffectiveRatePlanId tham chiếu đến RatePlan
FOREIGN KEY (EffectiveRatePlanId) REFERENCES RatePlan(Id)

-- RoomTypeId tham chiếu đến RoomType
FOREIGN KEY (RoomTypeId) REFERENCES RoomType(Id)

-- PropertyId tham chiếu đến Property
FOREIGN KEY (PropertyId) REFERENCES Property(Id)

-- OrganizationId tham chiếu đến Organization
FOREIGN KEY (OrganizationId) REFERENCES Organization(Id)
```

### Unique Constraints (Logical)
```sql
-- Một reservation chỉ có 1 rate record per ngày
UNIQUE KEY (ReservationId, StayingDate)
```

### Not Null Constraints
- `Id`, `StayingDate`, `ReservationId`, `RoomTypeCode`, `OriginalRatePlanId`, `OriginalRatePlanCode`, `OriginalRateAmount`, `EffectiveRatePlanId`, `EffectiveRatePlanCode`, `RoomTypeToCharge`, `CreatedAt`, `NumberOfAdult`, `NumberOfChild`, `NumberOfInfant` - Bắt buộc

### Check Constraints (Logical)
```sql
-- IsDeleted chỉ nhận giá trị 0 hoặc 1
CHECK (IsDeleted IN (0, 1))

-- Rates phải >= 0
CHECK (OriginalRateAmount >= 0)
CHECK (EffectiveRateAmount >= 0)

-- Guest counts phải >= 0
CHECK (NumberOfAdult >= 0)
CHECK (NumberOfChild >= 0)
CHECK (NumberOfInfant >= 0)

-- EffectiveRateAmount <= OriginalRateAmount (thường đúng do discounts)
-- CHECK (EffectiveRateAmount <= OriginalRateAmount)
```

### Index Recommendations
```sql
-- Index cho query theo reservation
CREATE INDEX idx_rr_reservation ON ReservationRoomRate (ReservationId, StayingDate)

-- Index cho query theo ngày
CREATE INDEX idx_rr_date ON ReservationRoomRate (StayingDate, PropertyId)

-- Index cho revenue reporting
CREATE INDEX idx_rr_revenue ON ReservationRoomRate (PropertyId, StayingDate, EffectiveRateAmount)

-- Index cho room type analysis
CREATE INDEX idx_rr_roomtype ON ReservationRoomRate (PropertyId, RoomTypeId, StayingDate)

-- Index cho soft delete filter
CREATE INDEX idx_rr_active ON ReservationRoomRate (PropertyId, IsDeleted, StayingDate)
```

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ sample (10,000 records)

**Phân bố NumberOfAdult:**
| Adults | Số lượng | Tỷ lệ |
|--------|----------|-------|
| 2 | 5,576 | 55.8% |
| 1 | 2,745 | 27.5% |
| 3 | 579 | 5.8% |
| 4 | 508 | 5.1% |
| 6 | 305 | 3.1% |
| 5+ | ~287 | 2.9% |

**Phân bố NumberOfChild:**
| Children | Số lượng | Tỷ lệ |
|----------|----------|-------|
| 0 | 8,273 | 82.7% |
| 1 | 1,120 | 11.2% |
| 2 | 494 | 4.9% |
| 3+ | ~114 | 1.2% |

**Phân bố NumberOfInfant:**
| Infants | Số lượng | Tỷ lệ |
|---------|----------|-------|
| 0 | 9,239 | 92.4% |
| 1 | 624 | 6.2% |
| 2+ | ~137 | 1.4% |

**Chất lượng dữ liệu:**
| Cột | % NULL | Đánh giá |
|-----|--------|----------|
| Id, StayingDate, ReservationId | 0% | ✅ Tốt |
| RoomTypeCode, RatePlanIds | 0% | ✅ Tốt |
| OriginalRateAmount | 0% | ✅ Tốt |
| NumberOfAdult/Child/Infant | 0% | ✅ Tốt |
| CreatedAt | 0% | ✅ Tốt |
| RawPackages | 0% | ✅ Tốt |
| EffectiveRateAmount | 3.1% | ⚠️ Thấp |
| ModifiedAt, ModifiedBy | 41.8% | ✅ Bình thường |
| Packages | 19.8% | ⚠️ Cần kiểm tra |
| RoomTypeAmount | 2.6% | ⚠️ Thấp |
| RoomTypeId, RoomTypeToChargeId | ~0.6% | ✅ Tốt |
| PropertyId | 3.1% | ⚠️ Cần cải thiện |
| OrganizationId | 67.3% | ⚠️ Cao |

**Sample values:**

**RoomTypeCode distribution:**
- 178 unique room type codes
- Top codes (giả định): STD (Standard), DLX (Deluxe), STE (Suite), FAM (Family)

**Rate plan codes:**
- OriginalRatePlanCode: 1,806 unique values
- EffectiveRatePlanCode: ~3,100 unique values
- Effective > Original → Có rate changes sau booking

**EffectiveRateAmount vs OriginalRateAmount:**
- EffectiveRateAmount có 3.1% NULL → Rates chưa được calculate
- Thường Effective ≤ Original (do discounts, promotions)

**Packages vs RawPackages:**
- RawPackages: 0% NULL, 7,962 unique values
- Packages: 19.8% NULL, 2,700 unique values
- Packages có thể là processed/serialized version của RawPackages

### Business Insights từ sample

**1. Occupancy patterns:**
- 55.8% bookings có 2 adults → Couple travel dominant
- 27.5% bookings có 1 adult → Solo travelers
- 82.7% không có children → Adult-focused hoặc business travel
- 92.4% không có infants → Phù hợp với assumption trên

**2. Rate changes:**
- EffectiveRatePlanCode có nhiều unique values hơn Original
- → Rate plans được điều chỉnh sau booking
- Reasons: Promotions, upgrades, corporate rates, last-minute deals

**3. Data quality:**
- 0% NULL cho critical fields (Id, Date, ReservationId, Rates) → ✅ Excellent
- 67% OrganizationId NULL → Multi-org chưa được áp dụng
- 3% PropertyId NULL → Data quality issue cần fix

**4. Package attachment:**
- 100% có RawPackages → Packages data luôn được capture
- 20% Packages NULL → Có thể do parsing issue hoặc optional
- Packages có thể là breakfast, airport transfer, spa credits

**5. Room type diversity:**
- 178 unique room type codes → Đa dạng inventory
- Có thể group vào fewer RoomTypes cho reporting
- Need to verify RoomType mapping consistency

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **Business** | `OriginalRateAmount`, `EffectiveRateAmount` | Giá phòng, revenue data | Internal only, access control |
| **Business** | `RoomTypeAmount` | Tổng tiền | Internal only |
| **Business** | `ReservationId` | Link đến reservation | Internal only |
| **Business** | `RatePlanId/Code` | Pricing strategy | Internal only |
| **Business** | `Packages`, `RawPackages` | Package details | Internal only |
| **Business** | `PropertyId`, `OrganizationId` | Định danh nội bộ | Access control |
| **Internal** | `CreatedBy`, `ModifiedBy` | ID nhân viên | Internal only |
| **Business** | `NumberOfAdult/Child/Infant` | Guest count | Internal only |

**Lưu ý:**
- KHÔNG chứa PII trực tiếp
- Link gián tiếp đến guest qua ReservationId
- Pricing data là competitive sensitive → Access control

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Reservation (1) ──< ReservationRoomRate (N)
   │
   └── ReservationId (FK)

RatePlan (1) ──< ReservationRoomRate (N) [OriginalRatePlanId]
   │
   └── OriginalRatePlanId, EffectiveRatePlanId (FK)

RoomType (1) ──< ReservationRoomRate (N)
   │
   └── RoomTypeId (FK)

Property (1) ──< ReservationRoomRate (N)
   │
   └── PropertyId (FK)
```

### ER Diagram
```
┌─────────────────┐       ┌──────────────────┐
│   Reservation   │       │    RatePlan      │
│  (1)            │       │  (1)             │
└────────┬────────┘       └────────┬─────────┘
         │ (1)                     │ (1)
         │                         │
         ▼                         ▼
┌──────────────────────────────────────────┐
│       ReservationRoomRate (N)            │
│  - Id (PK)                               │
│  - StayingDate (per-night record)        │
│  - OriginalRateAmount                    │
│  - EffectiveRateAmount (actual charged)  │
│  - RoomTypeId, RoomTypeCode              │
│  - NumberOfAdult/Child/Infant            │
│  - Packages (breakfast, transfers)       │
│  - IsDeleted (soft delete)               │
└──────────────────────────────────────────┘
         ▲
         │ (N)
┌────────┴────────┐
│    Property     │
│  (1)            │
└─────────────────┘
```

---

## 🛠️ Query Mẫu

### 1. Rate records cho một reservation

```sql
SELECT 
    rr.StayingDate,
    rr.RoomTypeCode,
    rr.OriginalRateAmount,
    rr.EffectiveRateAmount,
    rr.EffectiveRateAmount - rr.OriginalRateAmount as rate_diff,
    rr.NumberOfAdult,
    rr.NumberOfChild,
    rr.Packages
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.ReservationId = 'reservation-id-here'
  AND rr.IsDeleted = 0
ORDER BY rr.StayingDate;
```

### 2. Average daily rate (ADR) theo ngày

```sql
SELECT 
    rr.StayingDate,
    count() as room_nights,
    avg(rr.EffectiveRateAmount) as adr,
    min(rr.EffectiveRateAmount) as min_rate,
    max(rr.EffectiveRateAmount) as max_rate,
    median(rr.EffectiveRateAmount) as median_rate
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.PropertyId = 'property-id-here'
  AND rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 30 DAY
GROUP BY rr.StayingDate
ORDER BY rr.StayingDate DESC;
```

### 3. Original vs Effective rate analysis

```sql
SELECT 
    case 
        when rr.EffectiveRateAmount < rr.OriginalRateAmount then 'Discount'
        when rr.EffectiveRateAmount > rr.OriginalRateAmount then 'Upsell'
        else 'Same'
    end as rate_change_type,
    count() as nights,
    round(nights * 100.0 / sum(nights) OVER (), 2) as percent,
    avg(rr.OriginalRateAmount) as avg_original,
    avg(rr.EffectiveRateAmount) as avg_effective,
    avg(rr.EffectiveRateAmount - rr.OriginalRateAmount) as avg_diff
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.PropertyId = 'property-id-here'
  AND rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 30 DAY
  AND rr.EffectiveRateAmount IS NOT NULL
GROUP BY rate_change_type
ORDER BY nights DESC;
```

### 4. Revenue by room type

```sql
SELECT 
    rr.RoomTypeCode,
    count() as room_nights,
    sum(rr.EffectiveRateAmount) as total_revenue,
    avg(rr.EffectiveRateAmount) as adr,
    round(total_revenue * 100.0 / sum(total_revenue) OVER (), 2) as revenue_share
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.PropertyId = 'property-id-here'
  AND rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 30 DAY
GROUP BY rr.RoomTypeCode
ORDER BY total_revenue DESC;
```

### 5. Occupancy by guest composition

```sql
SELECT 
    rr.NumberOfAdult as adults,
    rr.NumberOfChild as children,
    count() as room_nights,
    avg(rr.EffectiveRateAmount) as adr,
    round(room_nights * 100.0 / sum(room_nights) OVER (), 2) as percent
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.PropertyId = 'property-id-here'
  AND rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 30 DAY
GROUP BY adults, children
ORDER BY room_nights DESC
LIMIT 20;
```

### 6. Package attachment rate

```sql
SELECT 
    case when rr.Packages IS NOT NULL AND rr.Packages != '' then 'Has Packages' else 'No Packages' end as has_packages,
    count() as room_nights,
    round(room_nights * 100.0 / sum(room_nights) OVER (), 2) as percent,
    avg(rr.EffectiveRateAmount) as avg_rate
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.PropertyId = 'property-id-here'
  AND rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 30 DAY
GROUP BY has_packages;
```

### 7. Rate changes sau booking

```sql
SELECT 
    rr.OriginalRatePlanCode,
    rr.EffectiveRatePlanCode,
    count() as nights,
    case when rr.OriginalRatePlanCode != rr.EffectiveRatePlanCode then 'Changed' else 'Same' end as plan_changed,
    avg(rr.OriginalRateAmount) as avg_original,
    avg(rr.EffectiveRateAmount) as avg_effective
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.PropertyId = 'property-id-here'
  AND rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 30 DAY
GROUP BY rr.OriginalRatePlanCode, rr.EffectiveRatePlanCode, plan_changed
ORDER BY nights DESC
LIMIT 30;
```

### 8. Missing data audit

```sql
SELECT 
    case when rr.EffectiveRateAmount IS NULL then 'Missing EffectiveRate' else null end as effective_issue,
    case when rr.PropertyId IS NULL then 'Missing PropertyId' else null end as property_issue,
    case when rr.RoomTypeId IS NULL then 'Missing RoomTypeId' else null end as roomtype_issue,
    count() as count
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 30 DAY
GROUP BY effective_issue, property_issue, roomtype_issue
HAVING count > 0;
```

### 9. Weekday vs Weekend rate analysis

```sql
SELECT 
    toDayOfWeek(rr.StayingDate) as day_of_week,
    case 
        when toDayOfWeek(rr.StayingDate) IN (6, 7) then 'Weekend'
        else 'Weekday'
    end as day_type,
    count() as room_nights,
    avg(rr.EffectiveRateAmount) as adr,
    min(rr.EffectiveRateAmount) as min_rate,
    max(rr.EffectiveRateAmount) as max_rate
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.PropertyId = 'property-id-here'
  AND rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 30 DAY
GROUP BY day_of_week, day_type
ORDER BY day_of_week;
```

### 10. Monthly revenue trend

```sql
SELECT 
    toStartOfMonth(rr.StayingDate) as month,
    count() as room_nights,
    sum(rr.EffectiveRateAmount) as total_revenue,
    avg(rr.EffectiveRateAmount) as adr,
    sum(rr.EffectiveRateAmount) / count() as revpan
FROM vp_prod_ops_front_office.ReservationRoomRate rr
WHERE rr.PropertyId = 'property-id-here'
  AND rr.IsDeleted = 0
  AND rr.StayingDate >= today() - INTERVAL 12 MONTH
GROUP BY month
ORDER BY month DESC;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. Per-Night Recording

**Rule:**
- Mỗi record = 1 đêm lưu trú
- Reservation N đêm → N ReservationRoomRate records
- StayingDate phải liên tiếp (không gaps)

**Validation:**
```sql
-- Check cho gaps trong staying dates
SELECT 
    ReservationId,
    min(StayingDate) as first_date,
    max(StayingDate) as last_date,
    count() as nights,
    dateDiff('day', first_date, last_date) + 1 as expected_nights
FROM vp_prod_ops_front_office.ReservationRoomRate
WHERE IsDeleted = 0
GROUP BY ReservationId
HAVING nights != expected_nights
LIMIT 50;
```

### 2. Rate Changes (Original vs Effective)

**Scenarios:**
- **OriginalRate**: Giá khi booking
- **EffectiveRate**: Giá thực tế charge (sau discounts, adjustments)
- Effective ≤ Original: Discounts, promotions, corporate rates
- Effective > Original: Upsells, last-minute rate increases

**Business rules:**
- Track cả Original và Effective cho audit
- EffectiveRateAmount có thể NULL nếu chưa calculate
- Rate plan change: OriginalRatePlanCode != EffectiveRatePlanCode

### 3. Soft Delete Logic

**IsDeleted flag:**
- 0 = Active (default)
- 1 = Deleted (soft delete)
- Luôn filter `IsDeleted = 0` trong queries
- Không xóa vật lý records

**Sample data:**
- 7.2% IsDeleted = 1 → 7% records đã deleted
- Deleted records vẫn giữ cho audit trail

### 4. Package Handling

**Packages vs RawPackages:**
- `RawPackages`: Raw data từ booking (100% có)
- `Packages`: Processed/serialized version (20% NULL)
- Có thể là JSON, comma-separated, hoặc encoded text

**Package types:**
- Breakfast (daily, per person)
- Airport transfer (one-way, round-trip)
- Spa credits
- Late check-out
- Room upgrades

### 5. Guest Count Accuracy

**Rules:**
- `NumberOfAdult` ≥ 1 (ít nhất 1 người lớn)
- `NumberOfChild` ≥ 0
- `NumberOfInfant` ≥ 0
- Total guests ≤ Room max occupancy

**Sample data:**
- 55.8% có 2 adults → Standard occupancy
- 27.5% có 1 adult → Solo travelers
- 82.7% không có children → Adult-focused

### 6. Multi-tenancy Data Quality

**Issues:**
- 67% OrganizationId NULL → Multi-org chưa áp dụng
- 3% PropertyId NULL → Data quality issue

**Impact:**
- Khó report theo organization
- Property-level reporting bị ảnh hưởng

**Action:**
- Populate PropertyId cho tất cả records
- Implement validation khi tạo rate records

### 7. Revenue Recognition

**Timing:**
- Revenue recognized theo StayingDate (khi guest ở)
- Không phải theo CreatedAt (khi booking)
- Quan trọng cho accrual accounting

**Calculation:**
```sql
-- Daily revenue
SELECT 
    StayingDate,
    sum(EffectiveRateAmount) as daily_revenue
FROM vp_prod_ops_front_office.ReservationRoomRate
WHERE IsDeleted = 0
GROUP BY StayingDate;
```

### 8. Data Quality Issues Summary

| Issue | Severity | Impact | Action |
|-------|----------|--------|--------|
| 67% no OrganizationId | 🟡 Medium | Reporting | Populate OrgId |
| 3% no PropertyId | 🟡 Medium | Data integrity | Fix nulls |
| 3% no EffectiveRateAmount | 🟡 Medium | Revenue calc | Calculate missing |
| 20% no Packages | 🟢 Low | Package tracking | Verify parsing |
| 7% IsDeleted = 1 | ✅ Normal | Soft delete | Filter in queries |

### 9. Performance Considerations

**Volume:**
- ~13M records total
- ~36K-120K records/ngày (tùy occupancy)
- Tăng ~1M-3.6M records/tháng

**Indexing:**
- Bắt buộc: PropertyId, StayingDate, IsDeleted
- Important: ReservationId, RoomTypeId
- Partition theo StayingDate (tháng)

**Query optimization:**
- Luôn filter IsDeleted = 0
- Filter theo PropertyId và date range
- Use materialized view cho daily ADR/RevPAR

### 10. Integration Points

**PMS modules:**
- **Revenue Management**: ADR, RevPAR analysis
- **Billing**: Daily charges calculation
- **Reporting**: Occupancy, rate performance
- **Forecasting**: Future bookings analysis

**External systems:**
- **Channel Manager**: Rate sync
- **Accounting**: Revenue recognition
- **BI Tools**: Dashboard, analytics

---

## 📊 Metrics & KPIs từ bảng này

### ADR (Average Daily Rate)
```sql
SELECT 
    StayingDate,
    avg(EffectiveRateAmount) as adr
FROM vp_prod_ops_front_office.ReservationRoomRate
WHERE PropertyId = 'property-id-here'
  AND IsDeleted = 0
GROUP BY StayingDate
ORDER BY StayingDate DESC;
```

### RevPAR (Revenue Per Available Room)
```sql
SELECT 
    toStartOfMonth(StayingDate) as month,
    sum(EffectiveRateAmount) as total_revenue,
    count(DISTINCT StayingDate) * 
        (SELECT count() FROM vp_prod_ops_front_office.Room WHERE PropertyId = 'property-id-here' AND IsActive = 1) as available_room_nights,
    total_revenue / available_room_nights as revpar
FROM vp_prod_ops_front_office.ReservationRoomRate
WHERE PropertyId = 'property-id-here'
  AND IsDeleted = 0
GROUP BY month
ORDER BY month DESC;
```

### Discount Rate
```sql
SELECT 
    round(
        sumIf(1, EffectiveRateAmount < OriginalRateAmount) * 100.0 / count(), 
        2
    ) as discount_rate_percent
FROM vp_prod_ops_front_office.ReservationRoomRate
WHERE PropertyId = 'property-id-here'
  AND IsDeleted = 0
  AND EffectiveRateAmount IS NOT NULL;
```

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production sample (10,000 records analyzed)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_ReservationRoomRate.md*
*Size: ~22KB*
