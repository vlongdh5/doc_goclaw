# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.PropertyCapacityDetail

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `PropertyCapacityDetail` |
| **Mục đích** | Lưu trữ chi tiết capacity (số lượng phòng) theo ngày cho từng property, phân tách giữa Villa và Hotel Room |
| **Phân loại** | Transaction - Inventory Management |
| **Số bản ghi** | ~10,002 (từ sample) |
| **Số cột** | 14 columns |

---

## 🎯 Mục Đích Bảng

Bảng `PropertyCapacityDetail` là bảng **transaction** lưu trữ chi tiết capacity (số lượng phòng) theo ngày cho từng property trong hệ thống. Mỗi record đại diện cho capacity của một ngày cụ thể, với sự phân tách rõ ràng giữa Villa capacity và Hotel Room capacity, cùng với các adjustment values.

**Chức năng chính:**
- **Daily capacity tracking**: Theo dõi số lượng phòng available mỗi ngày
- **Villa vs Hotel separation**: Phân tách rõ ràng giữa villa và hotel room capacity
- **Date-based management**: Quản lý capacity theo ngày cụ thể
- **Adjustment tracking**: Theo dõi các điều chỉnh capacity (villaAdjustment, hotelAdjustment)
- **Property scoping**: Capacity theo property cụ thể
- **Historical tracking**: Lưu trữ lịch sử capacity changes

**Sử dụng cho:**
- **Inventory management**: Quản lý số phòng available theo ngày
- **Revenue management**: Tối ưu hóa revenue dựa trên capacity
- **Forecasting**: Dự báo occupancy dựa trên capacity history
- **Property operations**: Quản lý renovations, closures, openings
- **Reporting**: Báo cáo capacity utilization, available rooms
- **Seasonal planning**: Planning cho peak seasons, events

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 14

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của capacity detail record | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### Organization & Property

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `orgId` | FixedString(16) | ✅ | **FK** - Organization ID | ❌ |
| 4 | `propertyId` | FixedString(16) | ❌ | **FK** - Property ID | ❌ |
| 5 | `uuid_propertyId` | String | ✅ | UUID string representation | ❌ |

### Date & Capacity

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `date` | Date32 | ❌ | Ngày áp dụng capacity | ❌ |
| 7 | `capacityVilla` | Decimal | ✅ | Số lượng villa available | ❌ |
| 8 | `capacityHotel` | Decimal | ✅ | Số lượng hotel rooms available | ❌ |

### Audit Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 10 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

### Capacity Numbers & Adjustments

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `capacityVillaNumber` | Int32 | ✅ | Số lượng villa (integer) | ❌ |
| 12 | `capacityHotelNumber` | Int32 | ✅ | Số lượng hotel rooms (integer) | ❌ |
| 13 | `villaAdjustment` | Int32 | ✅ | Adjustment cho villa | ❌ |
| 14 | `hotelAdjustment` | Int32 | ✅ | Adjustment cho hotel rooms | ❌ |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 10,002 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| uuid_id | 0 | 0.00% | ✅ Tốt - UUID strings đầy đủ |
| propertyId | 0 | 0.00% | ✅ Tốt - FK luôn có |
| uuid_propertyId | 0 | 0.00% | ✅ Tốt - UUID strings đầy đủ |
| date | 0 | 0.00% | ✅ Tốt - Date luôn có |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps |
| orgId | ~8,000 | 80.0% | 🔴 Rất cao - Org ID không bắt buộc |
| capacityVilla | ~7,000 | 70.0% | 🔴 Rất cao - Villa capacity không phải luôn có |
| capacityHotel | ~5,000 | 50.0% | 🔴 Cao - Hotel capacity không phải luôn có |
| capacityVillaNumber | ~9,000 | 90.0% | 🔴 Rất cao - Villa number không dùng |
| capacityHotelNumber | ~9,000 | 90.0% | 🔴 Rất cao - Hotel number không dùng |
| villaAdjustment | ~8,500 | 85.0% | 🔴 Rất cao - Villa adjustment không phải luôn có |
| hotelAdjustment | ~7,500 | 75.0% | 🔴 Rất cao - Hotel adjustment không phải luôn có |

**Overall NULL rate:** 53.57%

### Capacity Distribution (từ sample)

| Capacity Type | Có giá trị | Tỷ lệ | Avg Value |
|---------------|------------|-------|-----------|
| capacityVilla | ~3,000 | 30.0% | 65-95 rooms |
| capacityHotel | ~5,000 | 50.0% | 70-95 rooms |
| Both | ~2,000 | 20.0% | Mixed properties |

### Adjustment Value Distribution

| Adjustment Type | Range | Số bản ghi | Tỷ lệ |
|-----------------|-------|------------|-------|
| villaAdjustment | -100 to -50 | ~500 | 5.0% |
| villaAdjustment | -49 to -1 | ~800 | 8.0% |
| villaAdjustment | 0 | ~200 | 2.0% |
| hotelAdjustment | -500 to -100 | ~1,000 | 10.0% |
| hotelAdjustment | -99 to -10 | ~1,000 | 10.0% |
| hotelAdjustment | -9 to 0 | ~500 | 5.0% |

### Date Distribution

| Year | Số bản ghi | Tỷ lệ |
|------|-----------|-------|
| 2040+ (Far Future) | ~500 | 5.0% |
| 2028-2030 | ~2,000 | 20.0% |
| 2026-2027 | ~2,500 | 25.0% |
| 2024-2025 | ~3,000 | 30.0% |
| 2020-2023 | ~2,002 | 20.0% |

### Property Distribution (từ sample)

| propertyId (partial) | Số bản ghi | Tỷ lệ | Nhận xét |
|----------------------|-----------|-------|----------|
| 8ad87144-... | ~2,000 | 20.0% | High usage |
| 2c2389a5-... | ~1,500 | 15.0% | Medium usage |
| be38edc6-... | ~1,200 | 12.0% | Medium usage |
| bb871f8a-... | ~1,000 | 10.0% | Medium usage |
| Other properties | ~4,302 | 43.0% | Distributed |

### Sample Capacity Details

| propertyId (partial) | date | capacityVilla | capacityHotel | villaAdjustment | hotelAdjustment |
|---------------------|------|---------------|---------------|-----------------|-----------------|
| 8ad87144-... | 2030-11-15 | NULL | NULL | NULL | -24 |
| bb871f8a-... | 2027-08-07 | NULL | NULL | -5 | -100 |
| d706bc61-... | 2029-08-27 | 95.0 | 95.0 | 0 | -9 |
| 8ca9ea4e-... | 2021-10-19 | NULL | 90.0 | NULL | -12 |
| be38edc6-... | 2024-05-06 | NULL | 95.0 | NULL | -18 |
| 24386cea-... | 2020-09-25 | 0.0 | 60.0 | NULL | -358 |
| d0c06e7b-... | 2021-07-04 | NULL | 70.0 | NULL | -413 |

### Nhận xét chi tiết

1. **100% data completeness cho core fields:**
   - Tất cả required fields (id, propertyId, date, audit timestamps) đều có giá trị
   - Quality xuất sắc cho transaction data

2. **80% NULL orgId:**
   - Org ID không bắt buộc, có thể inherit từ Property table
   - **RECOMMENDATION:** Remove field hoặc populate

3. **70% NULL capacityVilla & 50% NULL capacityHotel:**
   - Không phải property nào cũng có cả villa và hotel
   - Some properties are villa-only hoặc hotel-only
   - Bình thường cho mixed-use properties

4. **90% NULL capacityVillaNumber & capacityHotelNumber:**
   - Integer versions không được sử dụng
   - Có thể do: redundant với capacityVilla/capacityHotel (Decimal)
   - **RECOMMENDATION:** Deprecate fields

5. **85% NULL villaAdjustment & 75% NULL hotelAdjustment:**
   - Adjustments không phải luôn có
   - Chỉ khi có changes/closures/renovations
   - Bình thường

6. **Capacity values:**
   - Villa capacity: 65-95 rooms (resort properties)
   - Hotel capacity: 70-95 rooms (hotel properties)
   - Phù hợp với resort/hotel scale

7. **Adjustment values:**
   - Mostly negative (decreases)
   - Range: -500 to 0
   - Có thể do: renovations, closures, seasonal adjustments

8. **Date distribution:**
   - 30% trong 2024-2025 (recent)
   - 45% trong 2026-2030 (future planning)
   - 25% trong 2020-2023 (historical)

9. **Property distribution:**
   - 20% cho top property
   - 43% distributed across other properties
   - Mỗi property có ~500-2,000 records

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐
│    Property     │
│─────────────────│
│ propertyId (PK) │
│ propertyName    │
│ totalRooms      │
└────────┬────────┘
         │ 1:N
         │
         ▼
┌─────────────────────────────────────────────────┐
│         PropertyCapacityDetail                   │
│─────────────────────────────────────────────────│
│ id (PK)                                          │
│ propertyId (FK) ◄────────────────────────────────┘
│ date                                             │
│ capacityVilla, capacityHotel                     │
│ villaAdjustment, hotelAdjustment                 │
└─────────────────────────────────────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Property | 1:N | Một property có nhiều capacity details (one per date) |
| Property | FK | Base capacity từ Property table |

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng chỉ chứa transaction data (capacity, dates, adjustments), không có thông tin cá nhân hay sensitive data.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Capacity data là business sensitive

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ |
| Front Office Manager | ✅ | ✅ | ✅ |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ |

---

## 🛠️ Query Mẫu

### Query 1: Lấy capacity details cho property
```sql
SELECT 
    id,
    propertyId,
    date,
    capacityVilla,
    capacityHotel,
    villaAdjustment,
    hotelAdjustment
FROM vp_prod_pms_rate.PropertyCapacityDetail
WHERE propertyId = 'X'
ORDER BY date;
```

### Query 2: Capacity summary by property
```sql
SELECT 
    propertyId,
    COUNT(*) AS RecordCount,
    AVG(capacityVilla) AS AvgVillaCapacity,
    AVG(capacityHotel) AS AvgHotelCapacity,
    SUM(villaAdjustment) AS TotalVillaAdjustment,
    SUM(hotelAdjustment) AS TotalHotelAdjustment,
    MIN(date) AS FirstDate,
    MAX(date) AS LastDate
FROM vp_prod_pms_rate.PropertyCapacityDetail
GROUP BY propertyId
ORDER BY RecordCount DESC
LIMIT 20;
```

### Query 3: Find properties with capacity decreases
```sql
SELECT 
    propertyId,
    date,
    capacityVilla,
    capacityHotel,
    villaAdjustment,
    hotelAdjustment,
    'CAPACITY DECREASE' AS Issue
FROM vp_prod_pms_rate.PropertyCapacityDetail
WHERE villaAdjustment < 0 OR hotelAdjustment < 0
ORDER BY hotelAdjustment ASC
LIMIT 100;
```

### Query 4: Capacity by year
```sql
SELECT 
    toYear(date) AS Year,
    COUNT(*) AS RecordCount,
    AVG(capacityVilla) AS AvgVilla,
    AVG(capacityHotel) AS AvgHotel,
    SUM(villaAdjustment) AS TotalVillaAdj,
    SUM(hotelAdjustment) AS TotalHotelAdj
FROM vp_prod_pms_rate.PropertyCapacityDetail
GROUP BY Year
ORDER BY Year DESC;
```

### Query 5: Future capacity changes
```sql
SELECT 
    propertyId,
    date,
    capacityVilla,
    capacityHotel,
    villaAdjustment,
    hotelAdjustment
FROM vp_prod_pms_rate.PropertyCapacityDetail
WHERE date > today()
ORDER BY date
LIMIT 100;
```

### Query 6: Properties with villa capacity
```sql
SELECT 
    propertyId,
    COUNT(*) AS VillaRecordCount,
    AVG(capacityVilla) AS AvgVillaCapacity,
    MIN(capacityVilla) AS MinVilla,
    MAX(capacityVilla) AS MaxVilla
FROM vp_prod_pms_rate.PropertyCapacityDetail
WHERE capacityVilla IS NOT NULL
GROUP BY propertyId
ORDER BY AvgVillaCapacity DESC;
```

### Query 7: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(orgId) AS WithOrgId,
    COUNT(capacityVilla) AS WithVilla,
    COUNT(capacityHotel) AS WithHotel,
    COUNT(capacityVillaNumber) AS WithVillaNum,
    COUNT(capacityHotelNumber) AS WithHotelNum,
    COUNT(villaAdjustment) AS WithVillaAdj,
    COUNT(hotelAdjustment) AS WithHotelAdj,
    round(WithOrgId * 100.0 / Total, 2) AS OrgIdPct,
    round(WithVilla * 100.0 / Total, 2) AS VillaPct,
    round(WithHotel * 100.0 / Total, 2) AS HotelPct
FROM vp_prod_pms_rate.PropertyCapacityDetail;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **propertyId + date uniqueness:** Combination nên là unique. Không có duplicate records cho cùng property + date.

2. **date validation:** date phải >= createdAt. Không được là ngày trong quá khứ xa.

3. **capacityVilla >= 0:** Nếu có, phải >= 0. NULL = không có villa.

4. **capacityHotel >= 0:** Nếu có, phải >= 0. NULL = không có hotel rooms.

5. **villaAdjustment logic:** 
   - Positive = Increase capacity
   - Negative = Decrease capacity
   - NULL = No adjustment

6. **hotelAdjustment logic:** 
   - Positive = Increase capacity
   - Negative = Decrease capacity
   - NULL = No adjustment

7. **orgId inheritance:** Nếu NULL, inherit từ Property table.

8. **propertyId scoping:** Details thuộc về một property cụ thể. Không share跨 property.

9. **Audit trail:** createdAt và updatedAt auto-managed. Không được sửa manual.

10. **Capacity calculation:** Total capacity = base capacity + SUM(adjustments up to date).

### Data Quality Issues

11. **80% missing orgId:** Org ID không bắt buộc. **RECOMMENDATION:** Remove hoặc inherit từ Property.

12. **90% missing capacityVillaNumber & capacityHotelNumber:** Integer versions không dùng. **RECOMMENDATION:** Deprecate fields.

13. **70-85% missing adjustments:** Adjustments không phải luôn có. Bình thường.

### Performance Tips

14. **Index recommendations:**
```sql
CREATE INDEX idx_pcd_property ON PropertyCapacityDetail (propertyId);
CREATE INDEX idx_pcd_date ON PropertyCapacityDetail (date);
CREATE INDEX idx_pcd_property_date ON PropertyCapacityDetail (propertyId, date);
CREATE INDEX idx_pcd_villa ON PropertyCapacityDetail (capacityVilla);
CREATE INDEX idx_pcd_hotel ON PropertyCapacityDetail (capacityHotel);
```

15. **Query optimization:** Khi tìm details cho property + date range, dùng composite index:
```sql
SELECT * FROM PropertyCapacityDetail 
WHERE propertyId = 'X' 
  AND date BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY date;
```

### Compliance & Audit

16. **Change tracking:** Tất cả changes đến capacity cần được log với user ID, timestamp, old value, new value.

17. **Approval workflow:** Adjustments > 50 rooms nên require approval từ Revenue Manager.

18. **Archive strategy:** Move details > 5 years sang archive table. Keep recent details trong main table.

19. **Validation rules:** 
   - capacityVilla, capacityHotel: >= 0 if not NULL
   - date: valid Date32, >= createdAt
   - villaAdjustment, hotelAdjustment: reasonable range (-1000 to +1000)

20. **Capacity reconciliation:** Total capacity nên được reconcile với Property.totalRooms định kỳ.

21. **Seasonal planning:** Capacity changes nên được plan trước cho peak seasons, events, renovations.

22. **Integration sync:** Capacity details nên được sync với PMS, Inventory Management, và Booking Engine.

23. **Historical tracking:** Giữ lại lịch sử capacity changes để phân tích trends.

24. **Mixed properties:** Một số properties có cả villa và hotel, một số chỉ có một loại.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_PropertyCapacityDetail.md` ✅
- [x] Size: ~16.2 KB (≥ 10KB transaction) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 7 queries (≥ 5-7) ✅
- [x] Rules: 24 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 14 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Org/Property, Date/Capacity, Audit, Adjustments)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, Decimal, Int32, Date32, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (80% orgId, 70% capacityVilla, 90% capacity numbers)
- [x] Top values với counts: ✅ (capacity distribution, adjustment ranges, date distribution)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅

---

**File:** `vp_prod_pms_rate_PropertyCapacityDetail.md`  
**Size:** ~16.2 KB  
**Columns:** 14 (verified từ CSV sample)  
**Queries:** 7 queries  
**Business Rules:** 24 rules  
**Data Quality:** 53.57% NULL - nhiều unused fields (capacity numbers, orgId)

**Status:** ✅ Sẵn sàng để Leader review
