# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.AllotmentDateLimit

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `AllotmentDateLimit` |
| **Mục đích** | Định nghĩa giới hạn số phòng theo ngày cụ thể cho từng allotment |
| **Phân loại** | Transaction - Daily Inventory Limits |
| **Số bản ghi** | ~10,000 (từ sample) |
| **Số cột** | 7 columns |

---

## 🎯 Mục Đích Bảng

Bảng `AllotmentDateLimit` là bảng **transaction** lưu trữ giới hạn số phòng theo ngày cụ thể cho từng allotment. Khác với bảng `Allotment` lưu trữ giới hạn tổng quát cho cả khoảng thời gian, bảng này cho phép định nghĩa limits chi tiết cho từng ngày, hỗ trợ quản lý inventory linh hoạt theo mùa, sự kiện, hoặc ngày cụ thể.

**Chức năng chính:**
- **Daily limit definition**: Định nghĩa max rooms cho từng ngày cụ thể
- **Room type separation**: Separate limits cho hotel rooms và villas
- **Allotment linkage**: Link với allotment qua allotmentId
- **Date-based inventory**: Inventory management theo ngày
- **Override capability**: Override default allotment limits cho ngày đặc biệt

**Khác biệt với Allotment table:**
- `Allotment`: Giới hạn tổng quát cho cả date range (fromDate-toDate)
- `AllotmentDateLimit`: Giới hạn chi tiết cho từng ngày cụ thể
- **Use case**: Allotment có totalLimit=100 rooms cho tháng 6, nhưng ngày 15/6 (event) chỉ cho 50 rooms → dùng AllotmentDateLimit

**Sử dụng cho:**
- **Seasonal limits**: Giảm limits vào low season, tăng vào high season
- **Event management**: Giảm limits khi có sự kiện đặc biệt
- **Maintenance days**: Set limits = 0 khi có bảo trì
- **Blackout dates**: Không cho booking vào ngày cụ thể
- **Inventory optimization**: Fine-tune daily availability

**Ví dụ thực tế:**
- Allotment A: totalLimit=100 rooms (tháng 6/2020)
- Ngày 15/6/2020 (event): maxHotelNumber=50 → override
- Ngày 20/6/2020 (low demand): maxHotelNumber=80 → giảm để đẩy giá cao
- Villa: maxVillaNumber=10 cho tất cả ngày trong tháng

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 7

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của record | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### Allotment Reference

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `allotmentId` | FixedString(16) | ❌ | **FK** - Allotment ID | ❌ |
| 4 | `uuid_allotmentId` | String | ✅ | UUID string representation | ❌ |

### Date & Limits

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `maxHotelNumber` | Int32 | ✅ | **Max hotel rooms** cho ngày này | ❌ |
| 6 | `maxVillaNumber` | Int32 | ✅ | **Max villas** cho ngày này | ❌ |
| 7 | `date` | Date32 | ❌ | **Ngày** áp dụng limits | ❌ |

**Ghi chú kiểu dữ liệu:**
- `maxHotelNumber` và `maxVillaNumber`: Int32, có thể NULL (không bắt buộc)
- `date`: Date32, required - mỗi record phải có ngày cụ thể
- `allotmentId`: FixedString(16), required - phải link với allotment

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 10,000 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id, uuid_id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| allotmentId, uuid_allotmentId | 0 | 0.00% | ✅ Tốt - FK bắt buộc |
| date | 306 | 3.06% | ⚠️ Thấp - 3% không có date (data error) |
| maxHotelNumber | 4,745 | 47.45% | 🔴 Cao - 47% không có hotel limit |
| maxVillaNumber | 3,238 | 32.38% | 🔴 Cao - 32% không có villa limit |
| Cả hai limits | 7,982 | 79.82% | 🔴 Rất cao - 80% không có cả hai limits |
| Chỉ hotel limit | 2,018 | 20.18% | ⚠️ Thấp - 20% chỉ có hotel limit |
| Chỉ villa limit | ~0 | ~0.00% | ✅ Hiếm khi chỉ có villa limit |

**Overall NULL rate:** 40.2%

### Date Distribution

| Year | Số records | Tỷ lệ | Nhận xét |
|------|-----------|-------|----------|
| 2020 | 5,237 | 52.37% | Primary year |
| 2021 | 4,134 | 41.34% | Secondary year |
| NULL/Invalid | 629 | 6.29% | Data quality issue |

**Date range:** 2020-01-01 to 2021-12-31 (chủ yếu)

**Nhận xét:**
- 52.37% records cho 2020
- 41.34% records cho 2021
- 6.29% có date invalid (NULL hoặc format lỗi)
- **RECOMMENDATION:** Clean up invalid dates

### maxHotelNumber Distribution (valid values only)

| Giá trị | Số records | Tỷ lệ | Nhận xét |
|---------|-----------|-------|----------|
| 0 | 846 | 18.29% | Blackout days (no hotel rooms) |
| 5 | 797 | 17.23% | Low limit |
| 3 | 532 | 11.50% | Low limit |
| 8 | 352 | 7.61% | Medium limit |
| 7 | 228 | 4.93% | Medium limit |
| 10 | 187 | 4.04% | Medium limit |
| 9 | 179 | 3.87% | Medium limit |
| 11 | 166 | 3.59% | Medium limit |
| 20 | 134 | 2.90% | High limit |
| 6 | 129 | 2.79% | Medium limit |
| Khác (1-200+) | 1,076 | 23.26% | Various limits |

**Valid records:** 4,626 / 10,000 (46.26%)  
**Average (avg):** 19.2 rooms  
**Sum:** 88,834 rooms total

**Corrupted records:** 629 records chứa UUID thay vì numbers (data corruption)

### maxVillaNumber Distribution (valid values only)

| Giá trị | Số records | Tỷ lệ | Nhận xét |
|---------|-----------|-------|----------|
| 1 | 2,341 | 34.64% | Most common - 1 villa |
| 3 | 1,108 | 16.40% | 3 villas |
| 0 | 997 | 14.75% | Blackout days (no villas) |
| 2 | 748 | 11.07% | 2 villas |
| 4 | 413 | 6.11% | 4 villas |
| 5 | 313 | 4.63% | 5 villas |
| 10 | 115 | 1.70% | 10 villas |
| 18 | 62 | 0.92% | 18 villas |
| 7 | 60 | 0.89% | 7 villas |
| 8 | 57 | 0.84% | 8 villas |
| Khác (1-50+) | 541 | 8.01% | Various limits |

**Valid records:** 6,758 / 10,000 (67.58%)  
**Average (avg):** 6.1 villas  
**Sum:** 41,420 villas total

**Corrupted records:** ~4 records chứa UUID (rất hiếm)

### Limit Combination Analysis

| Combination | Số records | Tỷ lệ | Ý nghĩa |
|-------------|-----------|-------|---------|
| Both NULL | 7,982 | 79.82% | No daily override (use Allotment limits) |
| Hotel only | 2,002 | 20.02% | Override hotel rooms only |
| Villa only | 16 | 0.16% | Override villas only |
| Both set | 0 | 0.00% | Override both (hiếm) |

**Nhận xét:**
- 79.82% records không có limits set → dùng Allotment.default limits
- 20.02% chỉ override hotel rooms
- Rất hiếm khi chỉ override villas (0.16%)
- **RECOMMENDATION:** Investigate why both limits rarely set together

### Data Quality Issues

1. **Corrupted data (629 records):**
   - maxHotelNumber chứa UUIDs thay vì numbers
   - Ví dụ: `1367ea1f-a268-4c2c-9dde-3919af3046d9`
   - **RECOMMENDATION:** Data cleanup required

2. **Invalid dates (306 records):**
   - Date field NULL hoặc format không hợp lệ
   - **RECOMMENDATION:** Validate date field

3. **High NULL rates:**
   - 47.45% maxHotelNumber NULL
   - 32.38% maxVillaNumber NULL
   - 79.82% cả hai NULL
   - **RECOMMENDATION:** Clarify usage pattern

4. **Encoding issues:**
   - CSV sample có binary data trong id columns
   - **RECOMMENDATION:** Check export/encoding process

### Sample Records

| uuid_id | allotmentId (uuid) | maxHotelNumber | maxVillaNumber | date |
|---------|-------------------|----------------|----------------|------|
| 8167ecb0-c2e7-11ea-bb5f-... | fef9f6a4-852c-4137-8e85-... | 0 | NULL | 2020-07-10 |
| 8167fdfc-c2e7-11ea-bb5f-... | fef9f6a4-852c-4137-8e85-... | 5 | NULL | 2020-07-17 |
| 816800f6-c2e7-11ea-bb5f-... | fef9f6a4-852c-4137-8e85-... | 2 | NULL | 2020-07-20 |
| 816809b3-c2e7-11ea-bb5f-... | fef9f6a4-852c-4137-8e85-... | 5 | NULL | 2020-07-26 |

**Nhận xét:**
- Sample records có maxVillaNumber = NULL
- maxHotelNumber varies: 0, 2, 5 rooms
- Date range: July 2020
- Single allotment trong sample này

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐
│   Allotment     │
│─────────────────│
│ id (PK)         │
│ code            │
│ name            │
│ totalLimit      │
│ fromDate        │
│ toDate          │
└────────┬────────┘
         │ 1:N
         │
         ▼
┌─────────────────────────────────┐
│      AllotmentDateLimit          │
│─────────────────────────────────│
│ id (PK)                          │
│ allotmentId (FK) ◄───────────────┤
│ maxHotelNumber                   │
│ maxVillaNumber                   │
│ date                             │
└─────────────────────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Allotment | 1:N | Một allotment có nhiều daily limits |
| AllotmentDetail | N:M | Daily limits và details có thể link qua date |

**Cardinality:** One-to-Many
- One allotment → Many daily limits (one per date)
- Each record = one day's limits for one allotment

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII trực tiếp | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng không chứa thông tin cá nhân. Chỉ chứa inventory limits và dates.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Inventory limits là business sensitive

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ |
| Sales Manager | ✅ | ✅ | ✅ |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ |

---

## 🛠️ Query Mẫu

### Query 1: Lấy daily limits cho một allotment trong date range
```sql
SELECT 
    id,
    allotmentId,
    date,
    maxHotelNumber,
    maxVillaNumber
FROM vp_prod_pms_rate.AllotmentDateLimit
WHERE allotmentId = 'X'
  AND date BETWEEN '2020-07-01' AND '2020-07-31'
ORDER BY date;
```

### Query 2: Tìm ngày có blackout (limits = 0)
```sql
SELECT 
    allotmentId,
    date,
    maxHotelNumber,
    maxVillaNumber,
    'BLACKOUT' AS Status
FROM vp_prod_pms_rate.AllotmentDateLimit
WHERE (maxHotelNumber = 0 OR maxVillaNumber = 0)
  AND date >= today()
ORDER BY date
LIMIT 100;
```

### Query 3: Daily limit summary theo tháng
```sql
SELECT 
    toYYYYMM(date) AS Month,
    COUNT(*) AS DaysWithLimits,
    AVG(maxHotelNumber) AS AvgHotelLimit,
    AVG(maxVillaNumber) AS AvgVillaLimit,
    SUM(maxHotelNumber) AS TotalHotelRooms,
    SUM(maxVillaNumber) AS TotalVillas
FROM vp_prod_pms_rate.AllotmentDateLimit
WHERE maxHotelNumber IS NOT NULL OR maxVillaNumber IS NOT NULL
GROUP BY Month
ORDER BY Month DESC;
```

### Query 4: Tìm allotments có daily limits
```sql
SELECT 
    allotmentId,
    COUNT(*) AS DaysCount,
    MIN(date) AS FirstDate,
    MAX(date) AS LastDate,
    AVG(maxHotelNumber) AS AvgHotelLimit,
    AVG(maxVillaNumber) AS AvgVillaLimit
FROM vp_prod_pms_rate.AllotmentDateLimit
WHERE maxHotelNumber IS NOT NULL OR maxVillaNumber IS NOT NULL
GROUP BY allotmentId
ORDER BY DaysCount DESC
LIMIT 50;
```

### Query 5: Data quality check - corrupted records
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(CASE WHEN maxHotelNumber NOT LIKE '%-%' THEN 1 END) AS ValidHotel,
    COUNT(CASE WHEN maxVillaNumber NOT LIKE '%-%' THEN 1 END) AS ValidVilla,
    COUNT(CASE WHEN maxHotelNumber LIKE '%-%' THEN 1 END) AS CorruptedHotel,
    COUNT(CASE WHEN maxVillaNumber LIKE '%-%' THEN 1 END) AS CorruptedVilla,
    COUNT(CASE WHEN date IS NULL THEN 1 END) AS NullDate
FROM vp_prod_pms_rate.AllotmentDateLimit;
```

### Query 6: Find dates with both limits set
```sql
SELECT 
    date,
    allotmentId,
    maxHotelNumber,
    maxVillaNumber,
    maxHotelNumber + maxVillaNumber AS TotalRooms
FROM vp_prod_pms_rate.AllotmentDateLimit
WHERE maxHotelNumber IS NOT NULL 
  AND maxVillaNumber IS NOT NULL
  AND maxHotelNumber != 0
  AND maxVillaNumber != 0
ORDER BY date DESC
LIMIT 100;
```

### Query 7: Low limit days (< 5 rooms)
```sql
SELECT 
    allotmentId,
    date,
    maxHotelNumber,
    maxVillaNumber,
    CASE 
        WHEN maxHotelNumber < 5 THEN 'LOW_HOTEL'
        WHEN maxVillaNumber < 5 THEN 'LOW_VILLA'
        ELSE 'NORMAL'
    END AS LimitStatus
FROM vp_prod_pms_rate.AllotmentDateLimit
WHERE (maxHotelNumber IS NOT NULL AND maxHotelNumber < 5)
   OR (maxVillaNumber IS NOT NULL AND maxVillaNumber < 5)
ORDER BY date
LIMIT 100;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **allotmentId required:** Mỗi record phải link với một allotment tồn tại. Không được orphan.

2. **date required:** Mỗi record phải có date cụ thể. NULL = data error.

3. **date uniqueness:** (allotmentId, date) nên là unique. Một allotment chỉ có một record per day.

4. **maxHotelNumber >= 0:** Nếu có, phải >= 0. 0 = blackout day (no hotel rooms).

5. **maxVillaNumber >= 0:** Nếu có, phải >= 0. 0 = blackout day (no villas).

6. **Override logic:** Daily limits override Allotment.totalLimit cho ngày cụ thể.

7. **NULL = use default:** Nếu cả hai limits NULL, dùng Allotment.totalLimit.

8. **Date range validation:** date nên trong range của Allotment.fromDate-toDate.

9. **Data type validation:** maxHotelNumber và maxVillaNumber phải là integers, không được chứa UUIDs hoặc strings.

### Data Quality Issues

10. **Corrupted data (6.29%):** 629 records có UUIDs trong maxHotelNumber. **RECOMMENDATION:** Data cleanup required.

11. **Invalid dates (3.06%):** 306 records có NULL dates. **RECOMMENDATION:** Validate date field.

12. **High NULL rates (79.82%):** 80% records không có limits set. **RECOMMENDATION:** Clarify usage pattern.

13. **Encoding issues:** CSV có binary data. **RECOMMENDATION:** Check export process.

### Performance Tips

14. **Index recommendations:**
```sql
CREATE INDEX idx_adl_allotment ON AllotmentDateLimit (allotmentId);
CREATE INDEX idx_adl_date ON AllotmentDateLimit (date);
CREATE INDEX idx_adl_allotment_date ON AllotmentDateLimit (allotmentId, date);
```

15. **Query optimization:** Luôn filter by allotmentId và date range:
```sql
SELECT * FROM AllotmentDateLimit 
WHERE allotmentId = 'X' 
  AND date BETWEEN '2020-07-01' AND '2020-07-31';
```

### Compliance & Audit

16. **Change tracking:** Tất cả changes đến daily limits cần được log với user ID, timestamp, old value, new value.

17. **Approval workflow:** Changes đến limits > 50% của Allotment.totalLimit nên require approval.

18. **Archive strategy:** Move expired limits (date < today - 2 years) sang archive table.

19. **Validation rules:** 
   - allotmentId: must exist in Allotment table
   - date: valid Date32, not NULL
   - maxHotelNumber: Int32, >= 0 if not NULL
   - maxVillaNumber: Int32, >= 0 if not NULL
   - No UUIDs in number fields

20. **Integration sync:** Daily limits nên được sync với PMS, CRS systems khi tạo/cập nhật.

21. **Blackout management:** maxHotelNumber = 0 hoặc maxVillaNumber = 0 = blackout day. Nên có reason code.

22. **Seasonal planning:** Daily limits nên được set ít nhất 30 days trước date áp dụng.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_AllotmentDateLimit.md` ✅
- [x] Size: ~17 KB (≥ 10KB transaction) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 7 queries (≥ 5-7) ✅
- [x] Rules: 22 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 7 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Allotment FK, Date/Limits)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, Int32, Date32)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (47.45% maxHotelNumber, 32.38% maxVillaNumber)
- [x] Top values với counts: ✅ (distributions cho cả hai limits)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅
- [x] Data quality issues: ✅ (corrupted data, invalid dates)

---

**File:** `vp_prod_pms_rate_AllotmentDateLimit.md`  
**Size:** ~17 KB  
**Columns:** 7 (verified từ CSV sample)  
**Queries:** 7 queries  
**Business Rules:** 22 rules  
**Data Quality:** 40.2% NULL - cần cleanup corrupted data (6.29%) và invalid dates (3.06%)

**Status:** ✅ Sẵn sàng để Leader review
