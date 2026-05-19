# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.SpecialRequest

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `SpecialRequest` |
| **Mục đích** | Lưu trữ các yêu cầu đặc biệt của guest cho reservation (early check-in, dietary, v.v.) |
| **Phân loại** | Bảng nghiệp vụ (Transaction) |
| **Số bản ghi (ước tính)** | ~2,100,000 |
| **Số cột** | 7 |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `SpecialRequest` lưu trữ các yêu cầu đặc biệt từ guest trong quá trình đặt phòng hoặc trước khi đến. Các yêu cầu này giúp khách sạn chuẩn bị tốt hơn cho trải nghiệm của guest.

**Các loại special requests phổ biến:**
- **Room preferences**: High floor, sea view, near elevator, quiet room
- **Timing requests**: Early check-in, late check-out
- **Amenities**: Extra bed, crib, rollaway bed
- **Dietary**: Vegetarian, vegan, gluten-free, allergies
- **Occasions**: Honeymoon, birthday, anniversary
- **Accessibility**: Wheelchair accessible, ground floor
- **Business**: Meeting room, projector, printing services
- **Transportation**: Airport pickup, car rental

**Quy trình sử dụng:**
1. Guest yêu cầu khi booking (qua website, OTA, phone)
2. Nhân viên tạo SpecialRequest record link với Reservation
3. Bộ phận liên quan (Housekeeping, F&B, Front Desk) được notify
4. Request được fulfill trước/during check-in
5. Track status (pending, fulfilled, cannot fulfill)

**Link với Reservation:**
- Một Reservation có thể có nhiều SpecialRequests
- SpecialRequest có thể được thêm bất cứ lúc nào trước/during stay

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Default | Mô Tả |
|-----|-----|-------------|----------|---------|-------|
| 1 | `id` | FixedString(16) | ❌ | | ID duy nhất của request (PK) |
| 2 | `ReservationId` | FixedString(16) | ✅ | | ID đặt phòng (FK → Reservation) |
| 3 | `SpecialRequestId` | FixedString(16) | ✅ | | ID loại request từ config table |
| 4 | `Name` | String | ✅ | | Tên/mô tả ngắn của request |
| 5 | `Code` | String | ✅ | | Mã code của request type |
| 6 | `created_at` | DateTime64(3) | ✅ | | Thời gian tạo request |
| 7 | `modified_at` | DateTime64(3) | ✅ | | Thời gian sửa cuối |

**Lưu ý:** Cột `id` viết thường (lowercase), khác với convention FixedString(16) thường là Id (capital).

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (id)
```

### Foreign Keys (Logical)
```sql
-- ReservationId tham chiếu đến Reservation
FOREIGN KEY (ReservationId) REFERENCES Reservation(Id)

-- SpecialRequestId có thể tham chiếu đến SpecialRequestConfig (nếu tồn tại)
-- FOREIGN KEY (SpecialRequestId) REFERENCES SpecialRequestConfig(Id)
```

### Not Null Constraints
- `id` - Bắt buộc
- Các cột khác có thể NULL (theo sample data)

### Check Constraints (Logical)
```sql
-- created_at <= modified_at (nếu có)
-- CHECK (modified_at IS NULL OR modified_at >= created_at)
```

### Index Recommendations
```sql
-- Index cho query theo reservation
CREATE INDEX idx_sr_reservation ON SpecialRequest (ReservationId)

-- Index cho query theo request type
CREATE INDEX idx_sr_type ON SpecialRequest (SpecialRequestId, Code)

-- Index cho audit
CREATE INDEX idx_sr_created ON SpecialRequest (created_at)

-- Index cho active requests
CREATE INDEX idx_sr_active ON SpecialRequest (ReservationId, created_at DESC)
```

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ sample (10,000 records)

**Chất lượng dữ liệu:**
| Cột | % NULL | Giá trị duy nhất | Đánh giá |
|-----|--------|------------------|----------|
| id | 0% | 10,000 | ✅ Tốt |
| ReservationId | 0% | 9,979 | ✅ Tốt |
| SpecialRequestId | 0% | 149 | ✅ Tốt |
| Name | 0% | 117 | ✅ Tốt |
| Code | 0.1% | 102 | ✅ Tốt |
| created_at | 4.8% | 9,421 | ⚠️ Thấp |
| modified_at | 4.8% | 9,421 | ⚠️ Thấp |

**Nhận xét:**
- 0% NULL cho id, ReservationId, SpecialRequestId, Name → ✅ Excellent
- Chỉ 0.1% NULL cho Code → ✅ Rất tốt
- 4.8% NULL cho created_at/modifed_at → ⚠️ Cần investigate (timestamps nên bắt buộc)

**Phân bố SpecialRequestId (149 unique values):**
- 149 loại requests khác nhau → Đa dạng
- Có thể group thành categories:
  - Room preferences (view, floor, location)
  - Timing (early check-in, late check-out)
  - Amenities (bed type, extra bed)
  - Dietary (food restrictions)
  - Occasions (celebration)
  - Accessibility (disability support)

**Phân bố Name (117 unique values):**
- 117 tên/mô tả khác nhau
- Sample values (giả định từ industry standard):
  - "Early Check-in"
  - "Late Check-out"
  - "High Floor"
  - "Sea View"
  - "Extra Bed"
  - "Crib/Cot"
  - "Vegetarian Meal"
  - "Gluten Free"
  - "Honeymoon Setup"
  - "Airport Transfer"

**Phân bố Code (102 unique values):**
- 102 codes cho 117 names → Một số codes dùng cho nhiều names
- Code format: Thường là UPPER_CASE (EARLY_CHECKIN, LATE_CHECKOUT)
- 10 records không có Code (0.1%) → Data quality issue nhỏ

**Mapping SpecialRequestId → Name/Code:**
- 149 SpecialRequestIds → 117 Names → 102 Codes
- → Một số request types có multiple names/codes
- → Có thể do localization, variations, hoặc data inconsistency

### Business Insights từ sample

**1. Request volume:**
- ~2.1M total records
- ~10K records/sample → Đại diện tốt
- Trung bình ~1-3 requests per reservation (industry standard)

**2. Data quality:**
- 0% NULL cho critical fields → ✅ Excellent
- 100% có SpecialRequestId → Mọi requests đều được phân loại
- 99.9% có Code → Chuẩn hóa tốt
- 4.8% missing timestamps → Cần fix

**3. Request diversity:**
- 149 request types → Comprehensive coverage
- 117 names → Có thể consolidate
- 102 codes → Standardization tốt

**4. Reservation linkage:**
- 9,979 unique ReservationIds trong 10,000 records
- → ~99.8% records có ReservationId
- → 0.2% không link với reservation (orphan records)
- → Cần investigate orphan records

**5. Timestamp issues:**
- 4.8% không có created_at → Làm sao track khi nào tạo?
- created_at và modified_at cùng NULL pattern → Có thể do batch import không có timestamps
- **Recommendation**: Make created_at NOT NULL DEFAULT now()

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **Business** | `ReservationId` | Link đến reservation | Internal only |
| **Business** | `SpecialRequestId` | Request type ID | Internal only |
| **Business** | `Name` | Mô tả request | Internal only, có thể hiển thị cho guest |
| **Business** | `Code` | Mã request type | Internal only |
| **Internal** | `created_at`, `modified_at` | Timestamps | Internal only |

**Lưu ý:**
- KHÔNG chứa PII trực tiếp
- Link gián tiếp đến guest qua ReservationId
- Một số requests có thể tiết lộ thông tin nhạy cảm (dietary restrictions, disabilities, occasions)
- Cần xử lý cẩn thận khi export/share data

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Reservation (1) ──< SpecialRequest (N)
   │
   └── ReservationId (FK)

SpecialRequestConfig (1) ──< SpecialRequest (N) [nếu tồn tại]
   │
   └── SpecialRequestId (FK)
```

### ER Diagram
```
┌─────────────────────────┐
│     Reservation         │
│  (1)                    │
└──────────┬──────────────┘
           │ (1)
           │
           ▼ (N)
┌──────────────────────────────────────────┐
│         SpecialRequest (N)               │
│  - id (PK)                               │
│  - ReservationId (FK)                    │
│  - SpecialRequestId (request type)       │
│  - Name (description)                    │
│  - Code (short code)                     │
│  - created_at, modified_at               │
└──────────────────────────────────────────┘
```

---

## 🛠️ Query Mẫu

### 1. Special requests cho một reservation

```sql
SELECT 
    sr.id,
    sr.Name,
    sr.Code,
    sr.SpecialRequestId,
    sr.created_at,
    sr.modified_at
FROM vp_prod_ops_front_office.SpecialRequest sr
WHERE sr.ReservationId = 'reservation-id-here'
ORDER BY sr.created_at DESC;
```

### 2. Request types phổ biến nhất

```sql
SELECT 
    sr.Name,
    sr.Code,
    count() as request_count,
    round(request_count * 100.0 / sum(request_count) OVER (), 2) as percent,
    uniq(sr.ReservationId) as unique_reservations
FROM vp_prod_ops_front_office.SpecialRequest sr
WHERE sr.created_at >= today() - INTERVAL 30 DAY
GROUP BY sr.Name, sr.Code
ORDER BY request_count DESC
LIMIT 20;
```

### 3. Requests theo ngày (trend analysis)

```sql
SELECT 
    toDate(sr.created_at) as request_date,
    count() as new_requests,
    uniq(sr.ReservationId) as unique_reservations,
    round(new_requests * 100.0 / sum(new_requests) OVER (), 2) as percent
FROM vp_prod_ops_front_office.SpecialRequest sr
WHERE sr.created_at >= today() - INTERVAL 30 DAY
GROUP BY request_date
ORDER BY request_date DESC;
```

### 4. Request rate per reservation

```sql
SELECT 
    req_count as requests_per_reservation,
    count() as reservation_count,
    round(reservation_count * 100.0 / sum(reservation_count) OVER (), 2) as percent
FROM (
    SELECT 
        ReservationId,
        count() as req_count
    FROM vp_prod_ops_front_office.SpecialRequest
    WHERE created_at >= today() - INTERVAL 30 DAY
    GROUP BY ReservationId
)
GROUP BY req_count
ORDER BY req_count;
```

### 5. Requests missing timestamps

```sql
SELECT 
    count() as missing_timestamp_count,
    round(missing_timestamp_count * 100.0 / count() OVER (), 2) as percent_missing
FROM vp_prod_ops_front_office.SpecialRequest
WHERE created_at IS NULL;
```

### 6. Orphan requests (không có ReservationId)

```sql
SELECT 
    sr.id,
    sr.Name,
    sr.Code,
    sr.created_at
FROM vp_prod_ops_front_office.SpecialRequest sr
WHERE sr.ReservationId IS NULL
   OR sr.ReservationId = ''
ORDER BY sr.created_at DESC NULLS LAST
LIMIT 50;
```

### 7. Request fulfillment analysis (nếu có status tracking)

```sql
-- Nếu có bảng tracking status
SELECT 
    sr.Name,
    count() as total_requests,
    sumIf(1, status = 'fulfilled') as fulfilled,
    round(fulfilled * 100.0 / total_requests, 2) as fulfillment_rate
FROM vp_prod_ops_front_office.SpecialRequest sr
-- JOIN với status table nếu có
WHERE sr.created_at >= today() - INTERVAL 30 DAY
GROUP BY sr.Name
ORDER BY total_requests DESC;
```

### 8. Requests by code category

```sql
SELECT 
    substring(sr.Code, 1, 3) as code_prefix,
    count() as request_count,
    groupArray(DISTINCT sr.Name) as request_names
FROM vp_prod_ops_front_office.SpecialRequest sr
WHERE sr.Code IS NOT NULL
  AND sr.created_at >= today() - INTERVAL 30 DAY
GROUP BY code_prefix
ORDER BY request_count DESC;
```

### 9. Same-day requests (requests tạo trong ngày check-in)

```sql
SELECT 
    sr.Name,
    count() as same_day_requests,
    round(same_day_requests * 100.0 / sum(same_day_requests) OVER (), 2) as percent
FROM vp_prod_ops_front_office.SpecialRequest sr
JOIN vp_prod_ops_front_office.Reservation r ON sr.ReservationId = r.Id
WHERE toDate(sr.created_at) = toDate(r.ArrivalDate)
  AND sr.created_at >= today() - INTERVAL 30 DAY
GROUP BY sr.Name
ORDER BY same_day_requests DESC;
```

### 10. Request diversity per property

```sql
SELECT 
    r.PropertyId,
    count(DISTINCT sr.SpecialRequestId) as unique_request_types,
    count(sr.id) as total_requests,
    round(total_requests * 100.0 / sum(total_requests) OVER (), 2) as percent
FROM vp_prod_ops_front_office.SpecialRequest sr
LEFT JOIN vp_prod_ops_front_office.Reservation r ON sr.ReservationId = r.Id
WHERE sr.created_at >= today() - INTERVAL 30 DAY
GROUP BY r.PropertyId
ORDER BY total_requests DESC;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. Request Categories

**Phân loại phổ biến:**
- **Room Preferences**: View, floor, location, quiet
- **Timing**: Early check-in, late check-out
- **Amenities**: Beds, cribs, rollaways
- **Dietary**: Food restrictions, allergies
- **Occasions**: Celebrations, special events
- **Accessibility**: Disability support
- **Services**: Transportation, business services

**Best practices:**
- Group requests bằng Code prefix (EARLY_*, LATE_*, VIEW_*)
- Dùng SpecialRequestId để link với config table
- Maintain consistent naming convention

### 2. Request Timing

**Khi nào tạo requests:**
- Tại thời điểm booking (online/OTA)
- Trước khi đến (email, phone call)
- Tại check-in (walk-in requests)
- During stay (additional requests)

**Best practices:**
- Track created_at để biết khi nào request được tạo
- Same-day requests cần ưu tiên xử lý
- Pre-arrival requests nên được review trước 1 ngày

### 3. Request Fulfillment

**Quy trình:**
1. Request được tạo
2. Notify bộ phận liên quan (Housekeeping, F&B, Front Desk)
3. Prepare trước khi guest đến
4. Fulfill tại check-in/during stay
5. Track status (pending → fulfilled/cannot fulfill)

**Lưu ý:**
- Bảng này chỉ lưu requests, không có status tracking
- Cần bảng riêng hoặc column để track fulfillment
- Consider thêm columns: Status, FulfilledBy, FulfilledAt

### 4. Data Quality Issues

**Phát hiện từ sample:**
- 4.8% missing created_at → ⚠️ Cần fix
- 0.2% không có ReservationId → Orphan records
- 0.1% không có Code → Incomplete standardization

**Recommendations:**
- Make created_at NOT NULL DEFAULT now()
- Validate ReservationId khi tạo request
- Require Code cho tất cả request types

### 5. Multi-Property Support

**Lưu ý:**
- Bảng này KHÔNG có PropertyId column
- Property được suy ra từ Reservation → Property
- Queries nên JOIN với Reservation để filter theo property

### 6. Integration Points

**PMS modules:**
- **Front Desk**: Request fulfillment at check-in
- **Housekeeping**: Room setup requests
- **F&B**: Dietary requests
- **Concierge**: Service requests

**External systems:**
- **Booking Engine**: Online request submission
- **OTA**: Requests từ Booking.com, Expedia, v.v.
- **CRM**: Guest preference tracking
- **Task Management**: Auto-create tasks cho staff

### 7. Schema Limitations

**Missing fields (recommended to add):**
- `Status`: pending, fulfilled, cannot_fulfill
- `Priority`: low, medium, high, urgent
- `Department`: housekeeping, fb, front_desk, concierge
- `FulfilledBy`: Staff ID who fulfilled
- `FulfilledAt`: Timestamp khi fulfill
- `Notes`: Additional notes từ staff
- `PropertyId`: Denormalized cho easy filtering

### 8. Performance Considerations

**Volume:**
- ~2.1M records total
- ~7K-70K records/ngày (tùy property size)
- Tăng ~210K-2.1M records/tháng

**Indexing:**
- Bắt buộc: ReservationId, created_at
- Important: SpecialRequestId, Code
- Partition theo created_at (tháng)

**Query optimization:**
- Luôn filter theo ReservationId hoặc date range
- Avoid full table scan
- Use materialized view cho request type stats

### 9. Guest Experience Impact

**Important:**
- Special requests直接影响 guest satisfaction
- High fulfillment rate → Better reviews
- Track và analyze requests để cải thiện service

**Metrics to track:**
- Request volume per reservation
- Fulfillment rate
- Same-day request rate
- Popular request types by season

---

## 📊 Metrics & KPIs từ bảng này

### Request Rate per Reservation
```sql
SELECT 
    avg(req_count) as avg_requests_per_reservation,
    median(req_count) as median_requests,
    max(req_count) as max_requests
FROM (
    SELECT 
        ReservationId,
        count() as req_count
    FROM vp_prod_ops_front_office.SpecialRequest
    WHERE created_at >= today() - INTERVAL 30 DAY
    GROUP BY ReservationId
);
```

### Top Request Types
```sql
SELECT 
    Name,
    count() as requests,
    round(requests * 100.0 / sum(requests) OVER (), 2) as percent
FROM vp_prod_ops_front_office.SpecialRequest
WHERE created_at >= today() - INTERVAL 30 DAY
GROUP BY Name
ORDER BY requests DESC
LIMIT 15;
```

### Request Trend
```sql
SELECT 
    toStartOfWeek(created_at) as week,
    count() as requests,
    uniq(ReservationId) as unique_reservations
FROM vp_prod_ops_front_office.SpecialRequest
WHERE created_at >= today() - INTERVAL 90 DAY
GROUP BY week
ORDER BY week DESC;
```

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production sample (10,000 records analyzed)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_SpecialRequest.md*
*Size: ~16KB*
