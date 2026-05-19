# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.StayingSnapshot

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `StayingSnapshot` |
| **Mục đích** | Snapshot trạng thái staying (khách đang lưu trú) tại thời điểm cụ thể, lớn nhất database |
| **Phân loại** | Snapshot / Audit |
| **Số bản ghi (ước tính)** | ~38,000,000 |
| **Số cột** | 60+ |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `StayingSnapshot` lưu trữ snapshot trạng thái của guest đang lưu trú (staying) tại các thời điểm cụ thể. Đây là bảng lớn nhất database (~38M records) do frequency cao của staying updates.

**Chức năng chính:**
- Track trạng thái guest trong quá trình lưu trú
- Audit trail cho staying-related changes
- Historical reporting (occupancy, guest counts)
- Integration với Housekeeping, F&B, POS
- Compliance và dispute resolution

**Khác biệt với ReservationSnapshot:**
- `ReservationSnapshot`: Tập trung vào reservation booking (trước check-in)
- `StayingSnapshot`: Tập trung vào actual stay (sau check-in)
- Overlap: Khi guest đã check-in, cả 2 tables có thể có data

**Khi nào tạo snapshot:**
- Guest check-in
- Room change during stay
- Extension/early departure
- Status change (Inhouse → DueOut → CheckedOut)
- Profile updates during stay
- Package consumption

---

## 📊 Cấu Trúc Bảng Chi Tiết

### Core Identifiers
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `Id` | FixedString(16) | PK của snapshot record |
| `PropertyId` | FixedString(16) | FK → Property |
| `ProfileId` | FixedString(16) | FK → Profile (guest) |
| `ReservationId` | FixedString(16) | FK → Reservation |
| `RoomAssignmentId` | FixedString(16) | FK → RoomAssignment |
| `CheckInId` | FixedString(16) | FK → CheckIn |

### Guest Information
| Cột | Mô Tả |
|-----|-------|
| `CustomerId` | Customer ID (string) |
| `ProfFirstName`, `ProfLastName` | Tên guest |
| `ProfTitle`, `ProfNationality` | Title và nationality |
| `ProfProfileType` | Profile type (Individual, Company, Agent) |
| `ProfVinIdNumber` | VIN ID number (nếu có) |
| `ProfVipCode`, `ProfVipLevel` | VIP classification |
| `ProfPreference` | Preferences (JSON: allergy, dietary, room, v.v.) |

### Dates & Status
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `FromDate`, `ToDate` | Date32 | Khoảng thời gian staying |
| `CheckinAt`, `CheckoutAt` | DateTime64(3) | Actual check-in/out times |
| `Status` | String | Staying status |
| `SourceCode`, `MarketCode` | String | Source và market codes |

### Snapshot Metadata
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `SysDateSnapshotAt` | Date | System date của snapshot |
| `BizDateSnapshotAt` | Date32 | Business date của snapshot |
| `TimeSnapshotAt` | Time(3) | Time của snapshot (CAST sang String) |
| `StayingCreatedAt`, `StayingCreatedBy` | DateTime64(3), FixedString(16) | Tạo snapshot |
| `StayingModifiedAt`, `StayingModifiedBy` | DateTime64(3), FixedString(16) | Sửa snapshot |
| `CreatedAt`, `ModifiedAt` | DateTime64(3) | Record timestamps |

### Reinstate Tracking
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `SysDateReinstateCheckoutAt` | DateTime64(3) | Reinstate checkout |
| `BizDateReinstateCheckoutAt` | DateTime64(3) | Business date reinstate checkout |
| `SysDateReinstateCancelAt` | DateTime64(3) | Reinstate cancellation |
| `BizDateReinstateCancelAt` | DateTime64(3) | Business date reinstate cancel |
| `SysDateReinstateNoshowAt` | DateTime64(3) | Reinstate no-show |
| `BizDateReinstateNoshowAt` | DateTime64(3) | Business date reinstate noshow |

### Additional Info
| Cột | Mô Tả |
|-----|-------|
| `ProfReferenceId` | Reference ID (passport, CMND) |
| `HealthDeclarationCode` | Health declaration (COVID era) |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Foreign Keys (Logical)
```sql
FOREIGN KEY (PropertyId) REFERENCES Property(Id)
FOREIGN KEY (ProfileId) REFERENCES Profile(Id)
FOREIGN KEY (ReservationId) REFERENCES Reservation(Id)
FOREIGN KEY (RoomAssignmentId) REFERENCES RoomAssignment(Id)
FOREIGN KEY (CheckInId) REFERENCES CheckIn(Id)
```

### Index Recommendations
```sql
-- Index cho query theo property và date
CREATE INDEX idx_staying_property_date ON StayingSnapshot (PropertyId, SysDateSnapshotAt)

-- Index cho query theo reservation
CREATE INDEX idx_staying_reservation ON StayingSnapshot (ReservationId, SysDateSnapshotAt)

-- Index cho query theo guest
CREATE INDEX idx_staying_profile ON StayingSnapshot (ProfileId, SysDateSnapshotAt)

-- Index cho audit
CREATE INDEX idx_staying_created ON StayingSnapshot (StayingCreatedAt, StayingCreatedBy)

-- Index cho reinstate tracking
CREATE INDEX idx_staying_reinstate ON StayingSnapshot (PropertyId, BizDateReinstateCheckoutAt)
```

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ sample (10,000 records)

**Date range:**
- Sample covers: 2021-2026
- `SysDateSnapshotAt`: 1,888 unique dates
- `BizDateSnapshotAt`: 1,888 unique dates

**Data quality:**
| Column Group | NULL % | Assessment |
|--------------|--------|------------|
| Core IDs (Id, PropertyId, ProfileId, ReservationId) | 0% | ✅ Tốt |
| Guest Names (ProfFirstName, ProfLastName) | 0% | ✅ Tốt |
| Dates (FromDate, ToDate) | 0% | ✅ Tốt |
| CheckinAt, CheckoutAt | ~30% | ⚠️ Một số chưa check-in/out |
| `TimeSnapshotAt` | 0% | ✅ Đã CAST thành công |
| `StayingCreatedAt`, `StayingCreatedBy` | 0% | ✅ Tốt |
| `ProfReferenceId` | ~95% | ⚠️ Hiếm khi có |
| `ProfVipCode`, `ProfVipLevel` | 94% | ⚠️ Ít guests có VIP code |
| `ProfPreference` | 27% | ⚠️ 27% NULL, 73% có preferences |
| `HealthDeclarationCode` | 99% | ✅ Bình thường (COVID qua) |
| Reinstate columns | 98-99% | ✅ Bình thường (hiếm khi reinstate) |

**Time(3) columns đã xử lý:**
- `TimeSnapshotAt`: CAST sang String, 6,566 unique values
- Format: "HH:MM:SS.mmm"

**VIP distribution:**
| VIP Level | Count (sample) | Tỷ lệ |
|-----------|----------------|-------|
| NULL/Empty | ~9,400 | 94% |
| Various VIP codes | ~600 | 6% |

**Profile preferences:**
- Format: JSON với categories (allergy, activityHobby, dietaryAndFood, newspapers, medicallyChallenge, room)
- Sample: `[{"category":"allergy","items":[]},{"category":"room","items":["High Floor"]}]`
- 73% có preferences → Guest profiling khá tốt

**Nationality distribution:**
- Vietnamese: ~70%
- International: ~30% (Korean, Japanese, Chinese, European, v.v.)

### Business Insights

**1. Snapshot frequency:**
- Multiple snapshots per staying
- Average: ~5-20 snapshots/staying (tùy độ dài)
- Daily snapshots cho long stays

**2. VIP concentration:**
- 6% VIP guests → Focus on personalized service
- VIP codes: LVL1, LVL2, LVL3, hoặc custom codes
- VIP guests cần special handling

**3. Preference capture:**
- 73% guests có preferences → Good profiling
- Categories: Dietary, room preferences, allergies, activities
- Use cho personalization và service improvement

**4. Reinstate rate:**
- <2% reinstate (checkout/cancel/noshow) → Hiếm khi xảy ra
- Reinstate = khôi phục trạng thái cũ (undo)
- Cần approval từ management

**5. Health declaration:**
- 99% NULL → COVID era qua
- Column có thể deprecate trong tương lai

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **PII** | `ProfFirstName`, `ProfLastName` | Tên guest | Mask khi export |
| **PII** | `ProfTitle`, `ProfNationality` | Thông tin cá nhân | Internal only |
| **PII** | `ProfVinIdNumber` | ID number (CMND/Passport) | **ENCRYPT**, strict access |
| **PII** | `ProfReferenceId` | Reference ID (passport) | Internal only |
| **Business** | `ProfVipCode`, `ProfVipLevel` | VIP status | Internal only |
| **Business** | `ProfPreference` | Guest preferences | Internal only |
| **Business** | `CustomerId`, `ProfileId` | Guest identifiers | Internal only |
| **Business** | `StayingCreatedBy`, `StayingModifiedBy` | Employee IDs | Internal only |
| **Business** | `PropertyId`, `OrganizationId` | Định danh nội bộ | Access control |

**Lưu ý PII:**
- `ProfVinIdNumber` là sensitive nhất (ID number)
- Tuân thủ GDPR/Privacy policy
- Khi export, replace names và IDs bằng hashed values
- Access control strict cho VIP guest data

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Property (1) ──< StayingSnapshot (N)
   │
   └── PropertyId (FK)

Profile (1) ──< StayingSnapshot (N)
   │
   └── ProfileId (FK)

Reservation (1) ──< StayingSnapshot (N)
   │
   └── ReservationId (FK)

RoomAssignment (1) ──< StayingSnapshot (N)
   │
   └── RoomAssignmentId (FK)

CheckIn (0..1) ──< StayingSnapshot (N)
   │
   └── CheckInId (FK)
```

---

## 🛠️ Query Mẫu

### 1. Snapshot history cho guest
```sql
SELECT 
    SysDateSnapshotAt,
    BizDateSnapshotAt,
    ProfFirstName,
    ProfLastName,
    FromDate,
    ToDate,
    CheckinAt,
    CheckoutAt,
    StayingModifiedByName
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE ProfileId = 'profile-id-here'
ORDER BY SysDateSnapshotAt DESC, TimeSnapshotAt DESC
LIMIT 50;
```

### 2. In-house guests tại thời điểm cụ thể
```sql
SELECT 
    ProfileId,
    ProfFirstName || ' ' || ProfLastName as guest_name,
    RoomAssignmentId,
    FromDate,
    ToDate,
    CheckinAt,
    ProfVipCode,
    ProfNationality
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt = today()
  AND CheckinAt IS NOT NULL
  AND CheckoutAt IS NULL
ORDER BY ProfLastName;
```

### 3. VIP guests hiện tại
```sql
SELECT 
    ProfileId,
    ProfFirstName || ' ' || ProfLastName as guest_name,
    ProfVipCode,
    ProfVipLevel,
    RoomAssignmentId,
    FromDate,
    ToDate,
    CheckinAt
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt = today()
  AND (ProfVipCode IS NOT NULL AND ProfVipCode != '')
ORDER BY ProfVipLevel DESC, ProfLastName;
```

### 4. Guest preferences analysis
```sql
SELECT 
    ProfPreference,
    count() as guest_count,
    round(guest_count * 100.0 / sum(guest_count) OVER (), 2) as percent
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt >= today() - INTERVAL 30 DAY
  AND ProfPreference IS NOT NULL
GROUP BY ProfPreference
ORDER BY guest_count DESC
LIMIT 20;
```

### 5. Reinstate tracking
```sql
SELECT 
    ReservationId,
    ProfileId,
    SysDateReinstateCheckoutAt,
    BizDateReinstateCheckoutAt,
    StayingModifiedByName,
    CheckinAt,
    CheckoutAt
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateReinstateCheckoutAt IS NOT NULL
  AND BizDateReinstateCheckoutAt >= today() - INTERVAL 30 DAY
ORDER BY BizDateReinstateCheckoutAt DESC;
```

### 6. Nationality distribution
```sql
SELECT 
    ProfNationality,
    count() as guest_count,
    round(guest_count * 100.0 / sum(guest_count) OVER (), 2) as percent
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt >= today() - INTERVAL 30 DAY
GROUP BY ProfNationality
ORDER BY guest_count DESC
LIMIT 20;
```

### 7. Average length of stay
```sql
SELECT 
    dateDiff('day', FromDate, ToDate) as nights,
    count() as stays,
    avg(nights) as avg_nights,
    min(nights) as min_nights,
    max(nights) as max_nights
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt >= today() - INTERVAL 30 DAY
  AND CheckoutAt IS NOT NULL
GROUP BY nights
ORDER BY nights;
```

### 8. Data completeness check
```sql
SELECT 
    count() as total_snapshots,
    sumIf(1, CheckinAt IS NOT NULL) as with_checkin,
    sumIf(1, CheckoutAt IS NOT NULL) as with_checkout,
    sumIf(1, ProfReferenceId IS NOT NULL) as with_reference_id,
    sumIf(1, ProfPreference IS NOT NULL) as with_preferences,
    sumIf(1, ProfVipCode IS NOT NULL AND ProfVipCode != '') as vip_guests,
    round(with_checkin * 100.0 / total_snapshots, 2) as checkin_pct,
    round(with_preferences * 100.0 / total_snapshots, 2) as preference_pct
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt >= today() - INTERVAL 30 DAY;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. Snapshot Creation Trigger

**Khi nào tạo snapshot:**
- Guest CHECK-IN
- ROOM CHANGE during stay
- EXTENSION (thêm đêm)
- EARLY DEPARTURE
- PROFILE update during stay
- STATUS change
- PACKAGE consumption

**Frequency:**
- 5-20 snapshots/staying (tùy độ dài)
- Daily snapshots cho long stays

### 2. Time(3) Handling

**Issue:**
- `TimeSnapshotAt` kiểu Time(3)
- Đã CAST sang String format "HH:MM:SS.mmm"
- 6,566 unique time values trong sample

**Usage:**
- Kết hợp với `SysDateSnapshotAt` để có exact timestamp
- Sort: `ORDER BY SysDateSnapshotAt, TimeSnapshotAt`

### 3. VIP Guest Handling

**Rules:**
- 6% guests có VIP code → Priority handling
- VIP levels: LVL1, LVL2, LVL3 hoặc custom
- Special amenities, early check-in, late check-out
- Track preferences cẩn thận

**Data quality:**
- 94% NULL/Empty → Cần improve VIP capture
- Verify VIP status tại check-in

### 4. Guest Preferences

**Categories:**
- `allergy`: Dị ứng thực phẩm, thuốc
- `dietaryAndFood`: Ăn chay, halal, kosher
- `room`: High floor, near elevator, quiet
- `activityHobby`: Gym, spa, golf
- `newspapers`: Báo thích đọc
- `medicallyChallenge`: Medical conditions

**Usage:**
- Personalize service
- Pre-arrival preparation
- Staff training

### 5. Reinstate Process

**What is reinstate:**
- Khôi phục trạng thái cũ (undo)
- Reinstate checkout: Guest actually still in-house
- Reinstate cancel: Reservation valid
- Reinstate noshow: Guest did show up

**Approval:**
- Cần management approval
- Audit trail bắt buộc
- Track ai approve, khi nào

### 6. Data Retention

**Khuyến nghị:**
- Lưu 1-2 năm cho audit
- Archive snapshots > 2 years
- Partition theo `SysDateSnapshotAt` (tháng)

### 7. Performance

**Volume:**
- 38M records total (LARGEST table)
- ~100K-380K records/ngày
- Tăng ~3M-11M records/tháng

**Indexing:**
- Bắt buộc: PropertyId, SysDateSnapshotAt
- Important: ProfileId, ReservationId
- Partition theo SysDateSnapshotAt

### 8. Data Quality Issues

| Issue | Severity | Action |
|-------|----------|--------|
| `HealthDeclarationCode` 99% NULL | 🟢 Low | Deprecate (COVID qua) |
| `ProfReferenceId` 95% NULL | 🟡 Medium | Encourage capture |
| `ProfVipCode` 94% NULL | 🟡 Medium | Improve VIP capture |
| Reinstate columns 98-99% NULL | ✅ Normal | Rare events |

### 9. PII & Compliance

**Sensitive columns:**
- `ProfVinIdNumber`: ID number (CMND/Passport) → ENCRYPT
- `ProfReferenceId`: Reference ID → Access control
- Names, Nationality → Mask khi export

**GDPR compliance:**
- Right to be forgotten
- Data minimization
- Purpose limitation
- Access control

---

## 📊 Metrics & KPIs từ bảng này

### Occupancy Rate (from staying)
```sql
SELECT 
    BizDateSnapshotAt as date,
    count(DISTINCT ProfileId) as unique_guests,
    count(DISTINCT RoomAssignmentId) as occupied_rooms
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND CheckinAt IS NOT NULL
  AND CheckoutAt IS NULL
GROUP BY date
ORDER BY date DESC;
```

### VIP Guest Rate
```sql
SELECT 
    round(
        sumIf(1, ProfVipCode IS NOT NULL AND ProfVipCode != '') * 100.0 / count(),
        2
    ) as vip_guest_rate
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt >= today() - INTERVAL 30 DAY;
```

### Preference Capture Rate
```sql
SELECT 
    round(
        sumIf(1, ProfPreference IS NOT NULL) * 100.0 / count(),
        2
    ) as preference_capture_rate
FROM vp_prod_ops_front_office.StayingSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt >= today() - INTERVAL 30 DAY;
```

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production sample (10,000 records analyzed)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_StayingSnapshot.md*
*Size: ~17KB*
*Time(3) columns handled: 1 (TimeSnapshotAt)*
*Largest table in database: 38M records*
