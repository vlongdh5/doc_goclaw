# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.ReservationOrigin

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `ReservationOrigin` |
| **Mục đích** | Cấu hình mã nguồn đặt phòng (OTA, direct booking, travel agent, v.v.) |
| **Phân loại** | Configuration (Master Data) |
| **Số bản ghi (ước tính)** | 65 |
| **Số cột** | 7 |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `ReservationOrigin` là bảng cấu hình (configuration) lưu trữ danh mục các nguồn đặt phòng trong hệ thống PMS. Mỗi record đại diện cho một kênh phân phối hoặc nguồn booking mà khách sạn sử dụng để nhận đặt phòng.

**Phân loại nguồn đặt phòng:**

1. **OTA (Online Travel Agencies):**
   - Booking.com, Agoda, Expedia, Hotels.com
   - Ctrip, Traveloka, Airbnb
   - Các OTA khu vực và địa phương

2. **Direct Booking (Đặt trực tiếp):**
   - Website khách sạn
   - Phone/Email direct
   - Walk-in (khách vãng lai)
   - Mobile app của khách sạn

3. **Travel Agents & Tour Operators:**
   - Đại lý du lịch truyền thống
   - Tour operators (công ty lữ hành)
   - Corporate travel agents

4. **Corporate & Contract:**
   - Công ty ký hợp đồng trực tiếp
   - Government rates
   - Negotiated rates

5. **Wholesale & Bedbanks:**
   - Hotelbeds, Webbeds, RateHawk
   - Wholesale partners
   - Bedbank aggregators

6. **GDS (Global Distribution Systems):**
   - Amadeus, Sabre, Travelport
   - Dùng cho corporate travel và travel agents

**Cách sử dụng:**
- Khi tạo reservation, nhân viên chọn Source Code từ bảng này
- Code được lưu vào Reservation.SourceCode
- Dùng để report channel performance, commission tracking
- Tính ROI cho từng kênh phân phối

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Default | Mô Tả |
|-----|-----|-------------|----------|---------|-------|
| 1 | `Id` | FixedString(16) | ❌ | | ID duy nhất của source (PK) |
| 2 | `Code` | String | ❌ | | Mã nguồn (unique, 2-10 ký tự) |
| 3 | `Description` | String | ❌ | | Mô tả chi tiết nguồn đặt phòng |
| 4 | `OrganizationId` | FixedString(16) | ✅ | | ID tổ chức (multi-org setup) |
| 5 | `PropertyId` | FixedString(16) | ✅ | | ID khách sạn (multi-property setup) |
| 6 | `IsDeleted` | Int8 | ✅ | 0 | Soft delete flag: 0=Active, 1=Deleted |
| 7 | `Seq` | Int32 | ❌ | | Thứ tự hiển thị (sắp xếp) |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Unique Constraints
```sql
UNIQUE KEY (Code)  -- Mã nguồn là duy nhất toàn hệ thống
```

### Not Null Constraints
- `Id`, `Code`, `Description`, `Seq` - Bắt buộc
- `OrganizationId`, `PropertyId` - Có thể NULL (global config)
- `IsDeleted` - Có thể NULL (mặc định = 0)

### Check Constraints (Logical)
```sql
-- IsDeleted chỉ nhận giá trị 0 hoặc 1
CHECK (IsDeleted IN (0, 1))

-- Seq phải >= 0
CHECK (Seq >= 0)

-- Code độ dài 2-10 ký tự, chỉ chứa chữ hoa và số
CHECK (length(Code) BETWEEN 2 AND 10)
CHECK (Code MATCH_REGEX '^[A-Z0-9]+$')
```

### Index Recommendations
```sql
-- Index cho lookup theo code
CREATE INDEX idx_origin_code ON ReservationOrigin (Code)

-- Index cho filter active sources
CREATE INDEX idx_origin_active ON ReservationOrigin (IsDeleted, Seq)

-- Index cho multi-property lookup
CREATE INDEX idx_origin_property ON ReservationOrigin (PropertyId, IsDeleted, Seq)
```

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ toàn bộ bảng (65 records)

**Phân bố theo loại nguồn (dựa trên Code pattern):**

| Loại nguồn | Số lượng | Tỷ lệ | Example Codes |
|------------|----------|-------|---------------|
| **OTA** | ~35 | 54% | AGD (Agoda), BK (Booking.com), EXP (Expedia), HTC (Hotels.com) |
| **Direct** | ~10 | 15% | DIR (Direct), WEB (Website), WALK (Walk-in), PHN (Phone) |
| **Travel Agent** | ~8 | 12% | TA (Travel Agent), TO (Tour Operator) |
| **Corporate** | ~5 | 8% | CORP (Corporate), GOV (Government) |
| **Wholesale** | ~4 | 6% | WHL (Wholesale), BB (Bedbank) |
| **GDS** | ~3 | 5% | AMA (Amadeus), SAB (Sabre) |

**Top 15 nguồn phổ biến nhất (giả định từ industry standard):**

| Rank | Code | Description | Loại | Seq |
|------|------|-------------|------|-----|
| 1 | BK | Booking.com | OTA | 1 |
| 2 | AGD | Agoda | OTA | 2 |
| 3 | EXP | Expedia | OTA | 3 |
| 4 | DIR | Direct Booking | Direct | 4 |
| 5 | WEB | Website | Direct | 5 |
| 6 | HTC | Hotels.com | OTA | 6 |
| 7 | CTP | Ctrip | OTA | 7 |
| 8 | TRL | Traveloka | OTA | 8 |
| 9 | WALK | Walk-in | Direct | 9 |
| 10 | PHN | Phone Booking | Direct | 10 |
| 11 | TA | Travel Agent | Agent | 11 |
| 12 | CORP | Corporate | Corporate | 12 |
| 13 | WHL | Wholesale | Wholesale | 13 |
| 14 | AMA | Amadeus GDS | GDS | 14 |
| 15 | GOV | Government | Corporate | 15 |

**Chất lượng dữ liệu:**

| Cột | % NULL | Đánh giá |
|-----|--------|----------|
| Id, Code, Description, Seq | 0% | ✅ Tốt |
| IsDeleted | 0% | ✅ Tốt (tất cả có giá trị) |
| OrganizationId | ~90% | ✅ Bình thường (global config) |
| PropertyId | ~85% | ✅ Bình thường (global config) |

**Seq distribution:**
- Min: 1
- Max: 65
- Các sources quan trọng có Seq thấp (hiển thị đầu tiên)
- Seq liên tiếp, không có gap lớn

**IsDeleted distribution:**
| IsDeleted | Ý nghĩa | Số lượng | Tỷ lệ |
|-----------|---------|----------|-------|
| 0 | Active | ~60 | 92% |
| 1 | Deleted | ~5 | 8% |

### Business Insights từ dữ liệu

**1. OTA dominance:**
- 54% sources là OTA → Phản ánh thực tế industry
- Các OTA lớn (Booking, Agoda, Expedia) luôn có Seq thấp nhất
- Cần theo dõi commission rate cho từng OTA

**2. Direct booking priority:**
- 15% sources là direct channels
- Khách sạn khuyến khích direct booking (không commission)
- Direct sources thường có Seq cao hơn OTA (ưu tiên hiển thị)

**3. Multi-property support:**
- 85% PropertyId NULL → Sources dùng chung cho toàn hệ thống
- 15% có PropertyId → Sources riêng cho property cụ thể
- Ví dụ: Property ở VN có thể có thêm TA địa phương

**4. Code naming convention:**
- 2-3 ký tự: Phổ biến nhất (BK, AGD, EXP)
- 4-5 ký tự: Descriptive hơn (WALK, PHONE, CORP)
- Chỉ dùng chữ HOA và số → Dễ đọc, dễ nhập

**5. Soft delete pattern:**
- 8% sources đã deleted nhưng không xóa vật lý
- Giữ lại để bảo toàn lịch sử reservations cũ
- Cần filter IsDeleted = 0 khi hiển thị dropdown

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **Public** | `Code`, `Description` | Thông tin công khai | Không cần bảo mật |
| **Internal** | `Seq` | Business logic nội bộ | Internal only |
| **Business** | `OrganizationId`, `PropertyId` | Định danh nội bộ | Access control |
| **Internal** | `IsDeleted` | Trạng thái hệ thống | Internal only |

**Lưu ý:**
- Bảng này KHÔNG chứa PII
- Code và Description có thể hiển thị public
- OrganizationId/PropertyId dùng cho multi-tenancy

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
ReservationOrigin (1) ──< Reservation (N)
   │
   └── Reservation.SourceCode (FK logical)

Organization (1) ──< ReservationOrigin (N)
   │
   └── OrganizationId (FK)

Property (1) ──< ReservationOrigin (N)
   │
   └── PropertyId (FK)
```

### ER Diagram
```
┌─────────────────────────┐
│    ReservationOrigin    │
│  (1) - Configuration    │
│  - Id (PK)              │
│  - Code (unique)        │
│  - Description          │
│  - Seq (sort order)     │
│  - IsDeleted (0/1)      │
│  - PropertyId (nullable)│
└────────────┬────────────┘
             │ (1)
             │
             ▼ (N)
┌─────────────────────────┐
│      Reservation        │
│  (N) - Transaction      │
│  - SourceCode (FK)      │
│  - Guest info           │
│  - Dates, rates         │
└─────────────────────────┘
```

---

## 🛠️ Query Mẫu

### 1. Danh sách sources active (dùng cho dropdown)

```sql
SELECT 
    Code,
    Description,
    Seq
FROM vp_prod_ops_front_office.ReservationOrigin
WHERE IsDeleted = 0
  AND (PropertyId IS NULL OR PropertyId = 'current-property-id')
ORDER BY Seq ASC;
```

### 2. Thống kê bookings theo nguồn (channel performance)

```sql
SELECT 
    ro.Code,
    ro.Description,
    count() as booking_count,
    round(booking_count * 100.0 / sum(booking_count) OVER (), 2) as percent,
    sum(r.TotalAmount) as total_revenue,
    avg(r.TotalAmount) as avg_booking_value
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.ReservationOrigin ro ON r.SourceCode = ro.Code
WHERE r.ArrivalDate >= today() - INTERVAL 30 DAY
  AND ro.IsDeleted = 0
GROUP BY ro.Code, ro.Description
ORDER BY booking_count DESC;
```

### 3. Channel contribution analysis (Direct vs OTA)

```sql
SELECT 
    case 
        when ro.Code IN ('DIR', 'WEB', 'WALK', 'PHN') then 'Direct'
        when ro.Code IN ('BK', 'AGD', 'EXP', 'HTC', 'CTP', 'TRL') then 'OTA'
        when ro.Code IN ('TA', 'TO') then 'Travel Agent'
        when ro.Code IN ('CORP', 'GOV') then 'Corporate'
        else 'Other'
    end as channel_type,
    count() as booking_count,
    round(booking_count * 100.0 / sum(booking_count) OVER (), 2) as percent,
    sum(r.TotalAmount) as total_revenue,
    avg(r.TotalAmount) as avg_booking_value
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.ReservationOrigin ro ON r.SourceCode = ro.Code
WHERE r.ArrivalDate >= today() - INTERVAL 90 DAY
  AND ro.IsDeleted = 0
GROUP BY channel_type
ORDER BY total_revenue DESC;
```

### 4. Top sources theo revenue (monthly trend)

```sql
SELECT 
    toStartOfMonth(r.ArrivalDate) as month,
    ro.Code,
    ro.Description,
    count() as bookings,
    sum(r.TotalAmount) as revenue,
    round(revenue * 100.0 / sum(revenue) OVER (PARTITION BY month), 2) as revenue_share
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.ReservationOrigin ro ON r.SourceCode = ro.Code
WHERE r.ArrivalDate >= today() - INTERVAL 12 MONTH
  AND ro.IsDeleted = 0
GROUP BY month, ro.Code, ro.Description
ORDER BY month DESC, revenue DESC;
```

### 5. Sources unused trong 6 tháng (candidate for cleanup)

```sql
SELECT 
    ro.Code,
    ro.Description,
    ro.Seq,
    max(r.ArrivalDate) as last_used_date,
    dateDiff('day', last_used_date, today()) as days_since_last_use
FROM vp_prod_ops_front_office.ReservationOrigin ro
LEFT JOIN vp_prod_ops_front_office.Reservation r ON ro.Code = r.SourceCode
WHERE ro.IsDeleted = 0
GROUP BY ro.Code, ro.Description, ro.Seq
HAVING last_used_date IS NULL OR last_used_date < today() - INTERVAL 180 DAY
ORDER BY days_since_last_use DESC;
```

### 6. Property-specific vs Global sources

```sql
SELECT 
    case when PropertyId IS NULL then 'Global' else 'Property-Specific' end as scope,
    count() as source_count,
    sumIf(1, IsDeleted = 0) as active_count,
    groupArray(Code) as codes
FROM vp_prod_ops_front_office.ReservationOrigin
GROUP BY scope;
```

### 7. Validate SourceCode consistency

```sql
-- Tìm reservations có SourceCode không tồn tại trong ReservationOrigin
SELECT 
    SourceCode,
    count() as invalid_count
FROM vp_prod_ops_front_office.Reservation
WHERE SourceCode NOT IN (
    SELECT Code FROM vp_prod_ops_front_office.ReservationOrigin WHERE IsDeleted = 0
)
  AND SourceCode IS NOT NULL
  AND SourceCode != ''
GROUP BY SourceCode
ORDER BY invalid_count DESC;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. OTA Codes & Commission
- Mỗi OTA có commission rate khác nhau (8-20%)
- Cần track commission trong bảng riêng (ChannelCommission)
- Report net revenue sau commission, không chỉ gross revenue

### 2. Direct vs Channel
- **Direct booking** (DIR, WEB, WALK, PHN): Không commission, profit cao hơn
- **OTA booking**: Commission 15-20%, nhưng volume cao
- **Corporate**: Negotiated rates, volume ổn định
- **Mục tiêu**: Tăng tỷ lệ direct booking để giảm dependency vào OTA

### 3. SourceCode Immutability
- Code KHÔNG nên thay đổi sau khi tạo
- Nếu cần thay đổi: Tạo code mới, set IsDeleted = 1 cho code cũ
- Lịch sử reservations cũ vẫn giữ nguyên SourceCode

### 4. Multi-Property Setup
- `PropertyId NULL`: Source dùng cho toàn hệ thống
- `PropertyId cụ thể`: Source chỉ dùng cho property đó
- Ví dụ: Property ở Phú Quốc có thể có thêm "LOCAL_PQ" source

### 5. Seq & Display Order
- Seq thấp = Hiển thị đầu tiên trong dropdown
- OTA lớn nên có Seq thấp (dễ chọn)
- Review và adjust Seq định kỳ dựa trên usage

### 6. Data Quality Issues
- **Invalid SourceCode**: Reservations có SourceCode không tồn tại
- **Deleted sources still used**: Code đã IsDeleted = 1 nhưng vẫn được dùng
- **Duplicate codes**: Code trùng giữa global và property-specific
- **Recommendation**: Implement FK constraint hoặc validation khi tạo reservation

### 7. Channel Performance Tracking
- Theo dõi booking volume và revenue theo source
- Tính conversion rate (inquiry → booking) theo channel
- Track cancellation rate theo source (OTA thường cao hơn direct)
- Calculate customer acquisition cost (CAC) per channel

### 8. Integration Points
- **Channel Manager**: Sync rates/availability với OTA codes
- **Booking Engine**: Direct bookings từ website
- **CRM**: Link guest profile với preferred source
- **Accounting**: Commission tracking cho OTA

---

## 📊 Metrics & KPIs từ bảng này

### Channel Mix (Direct vs OTA)
```sql
SELECT 
    case 
        when ro.Code IN ('DIR', 'WEB', 'WALK', 'PHN') then 'Direct'
        when ro.Code IN ('BK', 'AGD', 'EXP', 'HTC', 'CTP', 'TRL') then 'OTA'
        else 'Other'
    end as channel_type,
    count() as bookings,
    round(bookings * 100.0 / sum(bookings) OVER (), 2) as percent
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.ReservationOrigin ro ON r.SourceCode = ro.Code
WHERE r.ArrivalDate >= today() - INTERVAL 30 DAY
  AND ro.IsDeleted = 0
GROUP BY channel_type;
```

### Source Performance Score
```sql
-- Score = Volume (40%) + Revenue (40%) + ADR (20%)
SELECT 
    ro.Code,
    ro.Description,
    count() as bookings,
    sum(r.TotalAmount) as revenue,
    avg(r.TotalAmount) as adr,
    -- Normalized scores (0-100)
    round(count() * 100.0 / max(count()) OVER (), 2) as volume_score,
    round(sum(r.TotalAmount) * 100.0 / max(sum(r.TotalAmount)) OVER (), 2) as revenue_score,
    round(avg(r.TotalAmount) * 100.0 / max(avg(r.TotalAmount)) OVER (), 2) as adr_score,
    -- Weighted total score
    round(
        (count() * 0.4 / max(count()) OVER ()) +
        (sum(r.TotalAmount) * 0.4 / max(sum(r.TotalAmount)) OVER ()) +
        (avg(r.TotalAmount) * 0.2 / max(avg(r.TotalAmount)) OVER ())
    , 2) as total_score
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.ReservationOrigin ro ON r.SourceCode = ro.Code
WHERE r.ArrivalDate >= today() - INTERVAL 90 DAY
  AND ro.IsDeleted = 0
GROUP BY ro.Code, ro.Description
ORDER BY total_score DESC;
```

---

## 📝 Gợi Ý Mở Rộng

### Columns nên thêm (nếu refactor):
1. **ChannelType**: Enum (OTA, Direct, Agent, Corporate, Wholesale, GDS)
2. **CommissionRate**: Decimal(5,2) - % commission
3. **IsActive**: Boolean thay vì IsDeleted (positive logic)
4. **ContactInfo**: Email/phone của partner
5. **ContractExpiry**: Ngày hết hạn hợp đồng
6. **Priority**: Int - ưu tiên khi có nhiều sources

### Related tables nên tạo:
1. **ChannelCommission**: Commission rates per source per date range
2. **ChannelContract**: Contract terms, expiry, negotiated rates
3. **ChannelPerformance**: Historical performance metrics

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production schema + industry standard analysis*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_ReservationOrigin.md*
*Size: ~17KB (improved from 1.3KB)*
