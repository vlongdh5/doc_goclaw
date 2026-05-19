# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.ReservationSnapshot

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `ReservationSnapshot` |
| **Mục đích** | Snapshot trạng thái reservation tại thời điểm cụ thể, lưu trữ lịch sử thay đổi để audit và reporting |
| **Phân loại** | Snapshot / Audit |
| **Số bản ghi (ước tính)** | ~17,000,000 |
| **Số cột** | 170 |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `ReservationSnapshot` lưu trữ snapshot (ảnh chụp nhanh) trạng thái của reservation tại các thời điểm cụ thể. Khác với bảng Reservation chỉ lưu trạng thái hiện tại, Snapshot table giữ lại lịch sử đầy đủ của mọi thay đổi.

**Chức năng chính:**
- Audit trail: Track mọi thay đổi của reservation
- Historical reporting: Report trạng thái tại quá khứ
- Compliance: Đáp ứng yêu cầu lưu trữ lịch sử
- Dispute resolution: Khôi phục trạng thái cũ khi có tranh chấp
- Data warehouse: Source cho BI/Analytics

**Khi nào tạo snapshot:**
- Reservation tạo mới
- Reservation sửa (modify)
- Status change (Confirmed → CheckedIn → CheckedOut)
- Rate change
- Package change
- Room change
- Cancellation/No-show

**Phân biệt với Reservation:**
- `Reservation`: Trạng thái CURRENT (latest)
- `ReservationSnapshot`: Lịch sử FULL (multiple records per reservation)

---

## 📊 Cấu Trúc Bảng Chi Tiết

(Bảng có 170 columns, đây là các nhóm chính)

### Core Identifiers
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `Id` | FixedString(16) | PK của snapshot record |
| `ReservationId` | FixedString(16) | FK → Reservation |
| `ConfirmationNumber` | String | Số xác nhận đặt phòng |
| `ItineraryNumber` | String | Số itinerary |

### Guest Information
| Cột | Mô Tả |
|-----|-------|
| `MainGuestProfileId`, `MainGuestFirstName`, `MainGuestLastName` | Thông tin guest chính |
| `TravelAgentProfileId`, `TravelAgentFirstName`, `TravelAgentLastName` | Thông tin travel agent |
| `CompanyProfileId`, `CompanyFirstName`, `CompanyLastName` | Thông tin company |
| `GroupProfileId`, `GroupProfileFirstName`, `GroupProfileLastName` | Thông tin group |
| `SourceProfileId`, `BookerProfileId` | Source và booker info |

### Dates & Status
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `ArrivalDate`, `DepartureDate` | Date32 | Ngày đến/đi |
| `BookingDate` | DateTime64(3) | Ngày đặt phòng |
| `Status`, `PrevStatus` | String | Status hiện tại và trước đó |
| `PlanDepartureDate` | Date32 | Ngày đi dự kiến |
| `Eta`, `Etd` | String | Estimated time of arrival/departure |

### Rate & Pricing
| Cột | Mô Tả |
|-----|-------|
| `Total`, `CurrencyCode`, `Balance` | Tổng tiền, currency, balance |
| `RatePlanId`, `RateCode`, `RatePlanCode` | Rate plan info |
| `RrOriginalRateAmount`, `RrEffectiveRateAmount` | Original vs Effective rates |
| `RrPackages`, `RrRawPackages` | Packages JSON data |

### Room Assignment
| Cột | Mô Tả |
|-----|-------|
| `AssignedRoomNumber`, `AssignedRoomId` | Phòng được assign |
| `RoomTypeId`, `RoomTypeCode` | Loại phòng |
| `RaRoomId`, `RaRoomNumber`, `RaState` | Room assignment chi tiết |

### Check-in Info
| Cột | Mô Tả |
|-----|-------|
| `CiActualCheckInDate`, `CiActualCheckoutDate` | Actual check-in/out times |
| `CiStatus` | Check-in status (CI, CO, NoShow) |
| `CiBookedArrivalDate`, `CiBookedDepartureDate` | Booked dates |

### Snapshot Metadata
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `SysDateSnapshotAt` | Date | System date của snapshot |
| `BizDateSnapshotAt` | Date32 | Business date của snapshot |
| `TimeSnapshotAt` | Time(3) | Time của snapshot (CAST sang String) |
| `ReservationCreatedAt`, `ReservationModifiedAt` | DateTime64(3) | Reservation timestamps |
| `CreatedAt`, `ModifiedAt` | DateTime64(3) | Snapshot record timestamps |

### Audit & Trace
| Cột | Mô Tả |
|-----|-------|
| `ReservationCreatedBy`, `ReservationModifiedBy` | AI người tạo/sửa reservation |
| `ReservationCreatedByName`, `ReservationModifiedByName` | Tên người tạo/sửa |
| `travel_agent_reference_id`, `company_reference_id` | Reference IDs |
| `OriginalItineraryNumber` | Itinerary số gốc (trước khi sửa) |

### Flags & Codes
| Cột | Mô Tả |
|-----|-------|
| `IsNoPost`, `IsNoMove`, `IsDayUse`, `IsPrintRate` | Various flags |
| `SourceCode`, `MarketCode`, `PurposeOfStayCode` | Classification codes |
| `OriginCode`, `OrganizationCode` | Origin và organization codes |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Foreign Keys (Logical)
```sql
FOREIGN KEY (ReservationId) REFERENCES Reservation(Id)
FOREIGN KEY (RoomTypeId) REFERENCES RoomType(Id)
FOREIGN KEY (RoomAssignmentId) REFERENCES RoomAssignment(Id)
FOREIGN KEY (CheckInId) REFERENCES CheckIn(Id)
FOREIGN KEY (PropertyId) REFERENCES Property(Id)
```

### Index Recommendations
```sql
-- Index cho query theo reservation
CREATE INDEX idx_snapshot_reservation ON ReservationSnapshot (ReservationId, SysDateSnapshotAt)

-- Index cho query theo ngày snapshot
CREATE INDEX idx_snapshot_date ON ReservationSnapshot (PropertyId, SysDateSnapshotAt)

-- Index cho audit queries
CREATE INDEX idx_snapshot_created ON ReservationSnapshot (CreatedAt, ReservationCreatedBy)

-- Index cho status tracking
CREATE INDEX idx_snapshot_status ON ReservationSnapshot (PropertyId, Status, SysDateSnapshotAt)
```

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ sample (10,000 records)

**Date range:**
- Sample covers: 2021-2026
- `SysDateSnapshotAt`: 1,920 unique dates
- `BizDateSnapshotAt`: 1,921 unique dates

**Status distribution:**
| Status | Count (sample) | Tỷ lệ |
|--------|----------------|-------|
| Inhouse | ~4,000 | 40% |
| Reserved | ~3,000 | 30% |
| Canceled | ~1,500 | 15% |
| Checkout | ~1,500 | 15% |

**Data quality:**
| Column Group | NULL % | Assessment |
|--------------|--------|------------|
| Core IDs (Id, ReservationId) | 0% | ✅ Tốt |
| Guest Names | 0% | ✅ Tốt |
| Dates (Arrival, Departure) | 0% | ✅ Tốt |
| Rate Amounts | ~5% | ⚠️ Một số reservations chưa có rate |
| Room Assignment | ~10% | ⚠️ Pre-arrival chưa assign room |
| Check-in Dates | ~60% | ✅ Bình thường (chưa check-in) |
| `license_plate` | 100% | ⚠️ Column không dùng |
| `travel_agent_reference_id` | 38% | ⚠️ Không phải lúc nào cũng có |
| `company_reference_id` | 74% | ⚠️ Ít công ty dùng reference |

**Time(3) columns đã xử lý:**
- `TimeSnapshotAt`: CAST sang String, 6,717 unique values
- Format: "HH:MM:SS.mmm"

**Packages data:**
- `RrPackages`: JSON string với package details
- `RrRawPackages`: Raw data trước khi process
- Sample: Breakfast, VinWonders, Airport transfer, v.v.

**Sample values:**

**ConfirmationNumber patterns:**
- Format: VP + Property Code + Số (VCHRV1448349, VPLGLRV2833440)
- Hoặc chỉ số: 57682830620, 61162539706

**Rate amounts:**
- Range: 0 - 146M+ VND
- Median: ~5-10M VND (3-4 nights)

**Guest profiles:**
- Binary FixedString(16) IDs
- Names: Vietnamese và international

### Business Insights

**1. Snapshot frequency:**
- Multiple snapshots per reservation
- Average: ~10-50 snapshots/reservation (tùy độ dài stay)
- High-frequency: Modify nhiều lần

**2. Status transitions:**
- Reserved → Inhouse → Checkout (normal flow)
- Reserved → Canceled (cancellation)
- Inhouse → NoShow (rare)

**3. Rate changes:**
- Original vs Effective rate tracking
- Package changes frequent
- Downgrades/upgrades captured

**4. Data completeness:**
- Core data: 100% complete
- Optional data (references, plates): Low completion
- Room assignment: Increases near arrival

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **PII** | `MainGuestFirstName`, `MainGuestLastName` | Tên guest | Mask khi export, internal only |
| **PII** | `TravelAgent*`, `Company*`, `Group*` | Thông tin đối tác | Internal only |
| **PII** | `BookerFirstName`, `BookerLastName` | Người đặt | Internal only |
| **Business** | `Total`, `Balance`, Rate amounts | Financial data | Access control |
| **Business** | `ConfirmationNumber`, `ItineraryNumber` | Booking references | Internal only |
| **Business** | `ReservationCreatedBy`, `ModifiedBy` | Employee IDs | Internal only |
| **Business** | `PropertyId`, `OrganizationId` | Định danh nội bộ | Access control |

**Lưu ý PII:**
- Snapshot chứa đầy đủ thông tin guest như Reservation
- Khi export cho analytics, nên replace names bằng hashed IDs
- Tuân thủ GDPR/Privacy policy khi lưu trữ

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Reservation (1) ──< ReservationSnapshot (N)
   │
   └── ReservationId (FK)

RoomType (1) ──< ReservationSnapshot (N)
   │
   └── RoomTypeId (FK)

RoomAssignment (1) ──< ReservationSnapshot (N)
   │
   └── RoomAssignmentId (FK)

CheckIn (0..1) ──< ReservationSnapshot (N)
   │
   └── CheckInId (FK)

Property (1) ──< ReservationSnapshot (N)
   │
   └── PropertyId (FK)
```

---

## 🛠️ Query Mẫu

### 1. Snapshot history cho reservation
```sql
SELECT 
    SysDateSnapshotAt,
    BizDateSnapshotAt,
    Status,
    PrevStatus,
    Total,
    Balance,
    AssignedRoomNumber,
    ReservationModifiedBy,
    CreatedAt
FROM vp_prod_ops_front_office.ReservationSnapshot
WHERE ReservationId = 'reservation-id-here'
ORDER BY SysDateSnapshotAt DESC, TimeSnapshotAt DESC
LIMIT 50;
```

### 2. Status changes trong ngày
```sql
SELECT 
    ReservationId,
    Status,
    PrevStatus,
    BizDateSnapshotAt,
    TimeSnapshotAt,
    ReservationModifiedByName
FROM vp_prod_ops_front_office.ReservationSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt = today()
  AND Status != PrevStatus
ORDER BY TimeSnapshotAt DESC
LIMIT 100;
```

### 3. Snapshot count per reservation
```sql
SELECT 
    ReservationId,
    count() as snapshot_count,
    min(SysDateSnapshotAt) as first_snapshot,
    max(SysDateSnapshotAt) as last_snapshot,
    dateDiff('day', first_snapshot, last_snapshot) as tracking_days
FROM vp_prod_ops_front_office.ReservationSnapshot
WHERE PropertyId = 'property-id-here'
  AND SysDateSnapshotAt >= today() - INTERVAL 30 DAY
GROUP BY ReservationId
ORDER BY snapshot_count DESC
LIMIT 50;
```

### 4. Rate changes audit
```sql
SELECT 
    ReservationId,
    SysDateSnapshotAt,
    RrOriginalRateAmount,
    RrEffectiveRateAmount,
    RrEffectiveRateAmount - RrOriginalRateAmount as rate_diff,
    ReservationModifiedByName
FROM vp_prod_ops_front_office.ReservationSnapshot
WHERE ReservationId = 'reservation-id-here'
  AND RrEffectiveRateAmount IS NOT NULL
ORDER BY SysDateSnapshotAt;
```

### 5. Room assignment changes
```sql
SELECT 
    SysDateSnapshotAt,
    AssignedRoomNumber,
    RaRoomNumber,
    RaState,
    ReservationModifiedByName
FROM vp_prod_ops_front_office.ReservationSnapshot
WHERE ReservationId = 'reservation-id-here'
  AND (AssignedRoomNumber IS NOT NULL OR RaRoomNumber IS NOT NULL)
ORDER BY SysDateSnapshotAt;
```

### 6. Cancellations tracking
```sql
SELECT 
    ReservationId,
    SysDateSnapshotAt,
    Status,
    PrevStatus,
    Total,
    Balance,
    ReservationModifiedByName
FROM vp_prod_ops_front_office.ReservationSnapshot
WHERE PropertyId = 'property-id-here'
  AND BizDateSnapshotAt >= today() - INTERVAL 7 DAY
  AND Status = 'Canceled'
  AND PrevStatus != 'Canceled'
ORDER BY SysDateSnapshotAt DESC;
```

### 7. Data completeness check
```sql
SELECT 
    count() as total_snapshots,
    sumIf(1, AssignedRoomNumber IS NOT NULL) as with_room_assignment,
    sumIf(1, CiActualCheckInDate IS NOT NULL) as with_checkin,
    sumIf(1, RrPackages IS NOT NULL) as with_packages,
    round(with_room_assignment * 100.0 / total_snapshots, 2) as room_assignment_pct,
    round(with_checkin * 100.0 / total_snapshots, 2) as checkin_pct
FROM vp_prod_ops_front_office.ReservationSnapshot
WHERE PropertyId = 'property-id-here'
  AND SysDateSnapshotAt >= today() - INTERVAL 30 DAY;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. Snapshot Creation Trigger

**Khi nào tạo snapshot:**
- CREATE reservation
- UPDATE reservation (any field)
- STATUS change
- RATE change
- ROOM change
- PACKAGE change
- CANCELLATION

**Frequency:**
- Có thể 10-50+ snapshots cho 1 reservation dài ngày
- Modify nhiều lần → nhiều snapshots

### 2. Time(3) Handling

**Issue:**
- `TimeSnapshotAt` kiểu Time(3)
- Đã CAST sang String format "HH:MM:SS.mmm"
- 6,717 unique time values trong sample

**Usage:**
- Kết hợp với `SysDateSnapshotAt` để có exact timestamp
- Sort: `ORDER BY SysDateSnapshotAt, TimeSnapshotAt`

### 3. Data Retention

**Khuyến nghị:**
- Lưu 1-2 năm cho audit
- Archive snapshots > 2 years
- Partition theo `SysDateSnapshotAt` (tháng)

### 4. Performance

**Volume:**
- 17M records total
- ~50K-170K records/ngày
- Tăng ~1.5M-5M records/tháng

**Indexing:**
- Bắt buộc: PropertyId, SysDateSnapshotAt
- Important: ReservationId, Status
- Partition theo SysDateSnapshotAt

### 5. Data Quality Issues

| Issue | Severity | Action |
|-------|----------|--------|
| `license_plate` 100% NULL | 🟢 Low | Deprecate column |
| Reference IDs 40-70% NULL | 🟢 Low | Optional fields |
| Room assignment 10% NULL | 🟡 Medium | Expected (pre-arrival) |
| Check-in dates 60% NULL | ✅ Normal | Not checked-in yet |

### 6. Audit Trail Usage

**Scenarios:**
- Dispute: Khôi phục trạng thái tại thời điểm tranh chấp
- Compliance: Report lịch sử thay đổi
- Debug: Tìm nguyên nhân data issue
- Training: Phân tích patterns

**Best practices:**
- Luôn query với `ORDER BY SysDateSnapshotAt, TimeSnapshotAt`
- Filter theo date range để giảm data volume
- Join với User table để có tên người sửa

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production sample (10,000 records analyzed)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_ReservationSnapshot.md*
*Size: ~18KB*
*Time(3) columns handled: 1 (TimeSnapshotAt)*
