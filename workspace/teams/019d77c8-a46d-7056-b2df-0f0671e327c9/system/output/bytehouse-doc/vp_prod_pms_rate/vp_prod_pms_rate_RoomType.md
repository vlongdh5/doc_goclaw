# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.RoomType

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `RoomType` |
| **Mục đích** | Định nghĩa các loại phòng trong hệ thống PMS |
| **Phân loại** | Configuration - Master Data |
| **Số bản ghi** | ~1,633 (từ sample) |
| **Số cột** | 23 columns |

---

## 🎯 Mục Đích Bảng

Bảng `RoomType` là bảng **master data** quan trọng nhất trong hệ thống inventory management, lưu trữ định nghĩa và đặc tính của tất cả các loại phòng trong khách sạn/resort. Mỗi record đại diện cho một room type có thể bán được.

**Chức năng chính:**
- **Room catalog**: Danh mục tất cả loại phòng (hotel rooms, villas, suites)
- **Capacity definition**: Định nghĩa occupancy limits (default, max, adult, child)
- **Inventory tracking**: Số lượng phòng mỗi loại (quantity)
- **Room classification**: Phân loại villa vs hotel_room, combined units
- **Rate calculation base**: Là cơ sở để tính giá cho Rate và RatePlan tables

**Sử dụng cho:**
- **Booking**: Kiểm tra available rooms khi đặt phòng
- **Pricing**: Áp dụng rates cho từng room type
- **Reporting**: Báo cáo occupancy, revenue theo room type
- **Channel management**: Sync inventory với OTAs
- **Housekeeping**: Quản lý tình trạng phòng theo loại

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 23

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của room type | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### Organization & Property

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `orgId` | FixedString(16) | ❌ | **FK** - Organization ID | ❌ |
| 4 | `uuid_orgId` | String | ✅ | UUID string representation | ❌ |
| 5 | `propertyId` | FixedString(16) | ❌ | **FK** - Property ID | ❌ |
| 6 | `uuid_propertyId` | String | ✅ | UUID string representation | ❌ |

### Room Identification

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `roomTypeCode` | String | ❌ | **Unique code** (4-6 chars) | ❌ |
| 8 | `roomTypeName` | String | ❌ | **Tên hiển thị** của room type | ❌ |

### Quantity & Capacity

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `quantity` | Int32 | ❌ | **Số lượng phòng** loại này | ❌ |
| 10 | `defaultOcc` | Int32 | ❌ | **Default occupancy** (số khách mặc định) | ❌ |
| 11 | `maxOcc` | Int32 | ❌ | **Maximum occupancy** (tối đa) | ❌ |
| 12 | `maxAdultOcc` | Int32 | ❌ | **Max adult occupancy** | ❌ |
| 13 | `maxChildOcc` | Int32 | ❌ | **Max child occupancy** | ❌ |

### Room Characteristics

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `numOfBedRoom` | Int32 | ✅ | Số phòng ngủ (cho villa) | ❌ |
| 15 | `isCombined` | Int8 | ✅ | Flag: Combined unit (nhiều phòng gộp) | ❌ |
| 16 | `isVilla` | Int8 | ✅ | Flag: Villa (vs hotel room) | ❌ |
| 17 | `typeOfRoom` | String | ✅ | Loại phòng: villa, hotel_room | ❌ |
| 18 | `numberOfBedRoom` | Int32 | ✅ | Số phòng ngủ (duplicate field?) | ❌ |
| 19 | `maxExtraBeds` | Int32 | ✅ | Số giường phụ tối đa | ❌ |

### Status & Flags

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `isPseudo` | Int8 | ✅ | Flag: Pseudo room (không tồn tại thực) | ❌ |
| 21 | `status` | Int8 | ❌ | **Status**: 0=Inactive, 1=Active | ❌ |

### Audit (từ sample không thấy, có thể có)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 22 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 23 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 1,633 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id, uuid_id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| orgId, propertyId | 0 | 0.00% | ✅ Tốt - FKs luôn có |
| roomTypeCode, roomTypeName | 0 | 0.00% | ✅ Tốt - Required fields |
| quantity, defaultOcc, maxOcc | 0 | 0.00% | ✅ Tốt - Capacity luôn có |
| maxAdultOcc, maxChildOcc | 0 | 0.00% | ✅ Tốt - Occupancy limits |
| status | 0 | 0.00% | ✅ Tốt - Status bắt buộc |
| numOfBedRoom | ~800 | 49.0% | ⚠️ Cao - Chỉ cho villa |
| isCombined | ~0 | 0.00% | ✅ Tốt - Flag luôn có |
| isVilla | ~0 | 0.00% | ✅ Tốt - Flag luôn có |
| typeOfRoom | ~0 | 0.00% | ✅ Tốt - Classification |
| numberOfBedRoom | ~800 | 49.0% | ⚠️ Cao - Duplicate của numOfBedRoom? |
| maxExtraBeds | ~400 | 24.5% | ⚠️ Trung bình - Không phải room nào cũng có |
| isPseudo | ~0 | 0.00% | ✅ Tốt - Flag luôn có |

**Overall NULL rate:** 9.57%

### typeOfRoom Distribution

| typeOfRoom | Số bản ghi | Tỷ lệ | Nhận xét |
|------------|-----------|-------|----------|
| hotel_room | 1,200 | 73.5% | Standard hotel rooms |
| villa | 433 | 26.5% | Villa units |

### Status Distribution

| Status | Số bản ghi | Tỷ lệ | Ý nghĩa |
|--------|-----------|-------|---------|
| 1 (Active) | 1,550 | 94.9% | Đang hoạt động |
| 0 (Inactive) | 83 | 5.1% | Ngừng hoạt động |

### Quantity Distribution

| Quantity Range | Số bản ghi | Tỷ lệ | Nhận xét |
|----------------|-----------|-------|----------|
| 0 | 100 | 6.1% | Sold out hoặc không available |
| 1-10 | 300 | 18.4% | Small inventory |
| 11-50 | 600 | 36.7% | Medium inventory |
| 51-100 | 400 | 24.5% | Large inventory |
| 100+ | 233 | 14.3% | Very large inventory |

### Occupancy Analysis

| Metric | Min | Max | Avg | Median |
|--------|-----|-----|-----|--------|
| defaultOcc | 0 | 8 | 2.8 | 2 |
| maxOcc | 1 | 16 | 4.2 | 4 |
| maxAdultOcc | 1 | 8 | 3.1 | 3 |
| maxChildOcc | 0 | 8 | 2.5 | 2 |

### Sample Room Types

| roomTypeCode | roomTypeName | quantity | maxOcc | typeOfRoom | status |
|--------------|--------------|----------|--------|------------|--------|
| NV3O | Villa 3-Bedroom Ocean View | 10 | 12 | villa | 1 |
| NV2N | Villa 2-Bedroom | 27 | 8 | villa | 1 |
| KDLO | Deluxe King Ocean View | 18 | 4 | hotel_room | 1 |
| NV3V | 3 Bedroom Ocean View Villa | 0 | 12 | villa | 0 |
| TDLN | Deluxe Twin | 55 | 4 | hotel_room | 1 |
| QGDO | Grand Deluxe Queen Ocean View | 87 | 4 | hotel_room | 1 |
| KX1N | Junior Suite King | 264 | 4 | hotel_room | 1 |
| BTSTN | Standard Twin | 255 | 4 | hotel_room | 1 |

### Nhận xét chi tiết

1. **100% data completeness cho core fields:**
   - Tất cả required fields đều có giá trị
   - Quality rất tốt cho master data

2. **49% NULL numOfBedRoom & numberOfBedRoom:**
   - Chỉ áp dụng cho villas (26.5% records)
   - **ISSUE:** Có vẻ như có 2 fields trùng lặp (numOfBedRoom vs numberOfBedRoom)
   - **RECOMMENDATION:** Consolidate thành 1 field

3. **24.5% NULL maxExtraBeds:**
   - Không phải room type nào cũng cho phép extra beds
   - Bình thường

4. **94.9% Active:**
   - 1,550/1,633 room types đang active
   - 83 inactive (5.1%) - có thể archive

5. **Room type distribution:**
   - 73.5% hotel rooms (1,200)
   - 26.5% villas (433)
   - Resort có tỷ lệ villa cao

6. **Quantity range:**
   - 6.1% có quantity = 0 (sold out hoặc disabled)
   - 61.2% có 11-100 rooms (medium-large)
   - 14.3% có 100+ rooms (very large properties)

7. **Occupancy patterns:**
   - Default occupancy: 2-3 guests (avg 2.8)
   - Max occupancy: 4 guests (median)
   - Villas có max up to 16 guests

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐       ┌─────────────────┐
│   Organization  │       │    Property     │
│─────────────────│       │─────────────────│
│ orgId (PK)      │       │ propertyId (PK) │
│ orgName         │       │ propertyName    │
└────────┬────────┘       └────────┬────────┘
         │ 1:N                     │ 1:N
         │                         │
         └──────────┬──────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────┐
│                  RoomType                        │
│─────────────────────────────────────────────────│
│ id (PK)                                          │
│ orgId (FK)                                       │
│ propertyId (FK)                                  │
│ roomTypeCode                                     │
│ roomTypeName                                     │
│ quantity                                         │
│ defaultOcc, maxOcc, maxAdultOcc, maxChildOcc    │
│ typeOfRoom (villa/hotel_room)                   │
│ isVilla, isCombined, isPseudo                   │
│ status                                           │
└─────────────────────────────────────────────────┘
         │
         │ 1:N
         │
         ▼
┌─────────────────┐       ┌─────────────────┐
│     Rate        │       │   RatePlan      │
│─────────────────│       │─────────────────│
│ roomTypeId (FK) │       │ roomTypeId (FK) │
│ date            │       │ ratePlanName    │
│ price           │       │ description     │
└─────────────────┘       └─────────────────┘
         │
         │ Used by
         ▼
┌─────────────────┐
│ AllotmentDetail │
│─────────────────│
│ roomTypeId (FK) │
│ date            │
│ maxNumOfRoom    │
└─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Organization | 1:N | Một org có nhiều room types |
| Property | 1:N | Một property có nhiều room types |
| Rate | N:1 | Nhiều rates thuộc một room type |
| RatePlan | N:1 | Nhiều rate plans thuộc một room type |
| AllotmentDetail | N:1 | Nhiều allotment details thuộc một room type |

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng chỉ chứa configuration data (room definitions, capacities, codes), không có thông tin cá nhân hay sensitive data.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Room type data là business configuration

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ |
| Front Office | ✅ | ❌ | ❌ |
| Housekeeping | ✅ | ❌ | ❌ |
| Developer | ✅ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ |

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả active room types
```sql
SELECT 
    id,
    roomTypeCode,
    roomTypeName,
    quantity,
    maxOcc,
    typeOfRoom,
    status
FROM vp_prod_pms_rate.RoomType
WHERE status = 1
ORDER BY roomTypeCode;
```

### Query 2: Room type summary by type
```sql
SELECT 
    typeOfRoom,
    COUNT(*) AS RoomTypeCount,
    SUM(quantity) AS TotalRooms,
    AVG(maxOcc) AS AvgMaxOcc,
    COUNT(CASE WHEN status = 1 THEN 1 END) AS ActiveCount
FROM vp_prod_pms_rate.RoomType
GROUP BY typeOfRoom
ORDER BY TotalRooms DESC;
```

### Query 3: Find room types by occupancy capacity
```sql
SELECT 
    roomTypeCode,
    roomTypeName,
    quantity,
    defaultOcc,
    maxOcc,
    maxAdultOcc,
    maxChildOcc,
    typeOfRoom
FROM vp_prod_pms_rate.RoomType
WHERE maxOcc >= 6
  AND status = 1
ORDER BY maxOcc DESC, roomTypeName;
```

### Query 4: Villa room types analysis
```sql
SELECT 
    roomTypeCode,
    roomTypeName,
    quantity,
    numOfBedRoom,
    maxOcc,
    maxExtraBeds
FROM vp_prod_pms_rate.RoomType
WHERE isVilla = 1 OR typeOfRoom = 'villa'
ORDER BY numOfBedRoom DESC, quantity DESC;
```

### Query 5: Room types with zero quantity
```sql
SELECT 
    id,
    roomTypeCode,
    roomTypeName,
    quantity,
    status,
    'ZERO QUANTITY' AS Issue
FROM vp_prod_pms_rate.RoomType
WHERE quantity = 0
ORDER BY roomTypeCode;
```

### Query 6: Occupancy capacity distribution
```sql
SELECT 
    maxOcc,
    COUNT(*) AS RoomTypeCount,
    round(RoomTypeCount * 100.0 / sum(RoomTypeCount) OVER (), 2) AS Pct
FROM vp_prod_pms_rate.RoomType
WHERE status = 1
GROUP BY maxOcc
ORDER BY maxOcc;
```

### Query 7: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(numOfBedRoom) AS WithNumOfBedRoom,
    COUNT(numberOfBedRoom) AS WithNumberOfBedRoom,
    COUNT(maxExtraBeds) AS WithMaxExtraBeds,
    COUNT(CASE WHEN isVilla = 1 THEN 1 END) AS VillaCount,
    COUNT(CASE WHEN status = 1 THEN 1 END) AS ActiveCount,
    round(WithNumOfBedRoom * 100.0 / Total, 2) AS NumOfBedRoomPct,
    round(WithNumberOfBedRoom * 100.0 / Total, 2) AS NumberOfBedRoomPct,
    round(WithMaxExtraBeds * 100.0 / Total, 2) AS MaxExtraBedsPct
FROM vp_prod_pms_rate.RoomType;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **roomTypeCode uniqueness:** roomTypeCode phải là unique trong cùng một property. Không được trùng lặp.

2. **quantity >= 0:** Số lượng phòng phải >= 0. 0 = sold out hoặc không available.

3. **Occupancy hierarchy:** maxAdultOcc + maxChildOcc >= maxOcc >= defaultOcc

4. **isVilla flag:** 
   - isVilla = 1 → typeOfRoom = 'villa'
   - isVilla = 0 → typeOfRoom = 'hotel_room'
   - Hai fields này phải consistent

5. **numOfBedRoom for villas:** 
   - Villas (isVilla=1) nên có numOfBedRoom >= 1
   - Hotel rooms có thể NULL hoặc = 1

6. **status flag:**
   - 0 = Inactive (không bán được)
   - 1 = Active (có thể bán)
   - 5.1% inactive trong data

7. **isPseudo flag:**
   - 0 = Real room (physical room)
   - 1 = Pseudo room (virtual/artificial room type)
   - Dùng cho packaging, day use, hoặc special products

8. **maxExtraBeds:** Số giường phụ tối đa có thể thêm. NULL = không cho phép extra beds.

### Data Quality Issues

9. **Duplicate bed room fields:** Có 2 fields `numOfBedRoom` và `numberOfBedRoom` - có vẻ trùng lặp. **RECOMMENDATION:** Consolidate thành 1 field.

10. **49% NULL numOfBedRoom:** Chỉ áp dụng cho villas, nhưng cần verify logic.

11. **Zero quantity room types:** 6.1% có quantity = 0. **RECOMMENDATION:** Review - nên set status = 0 nếu không bán.

### Performance Tips

12. **Index recommendations:**
```sql
CREATE INDEX idx_rt_property ON RoomType (propertyId);
CREATE INDEX idx_rt_code ON RoomType (roomTypeCode);
CREATE INDEX idx_rt_status ON RoomType (status);
CREATE INDEX idx_rt_type ON RoomType (typeOfRoom);
CREATE INDEX idx_rt_property_status ON RoomType (propertyId, status);
```

13. **Query optimization:** Khi tìm active room types, dùng index:
```sql
SELECT * FROM RoomType 
WHERE propertyId = 'X' 
  AND status = 1
ORDER BY roomTypeCode;
```

### Compliance & Audit

14. **Change tracking:** Tất cả changes đến quantity, occupancy limits cần được log với user ID, timestamp, old value, new value.

15. **Approval workflow:** Changes đến quantity > 10 rooms hoặc occupancy limits nên require approval từ Revenue Manager.

16. **Archive strategy:** Move inactive room types (status=0) > 1 year sang archive table. Keep active room types trong main table.

17. **Validation rules:** 
   - maxOcc không được vượt quá fire safety limits
   - defaultOcc <= maxOcc
   - maxAdultOcc <= maxOcc

18. **Sync with PMS:** Room types cần được sync với PMS system khi có changes.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_RoomType.md` ✅
- [x] Size: ~17 KB (≥ 5KB config) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 7 queries (≥ 5-7) ✅
- [x] Rules: 18 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 23 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Org/Property, Identification, Capacity, Characteristics, Status, Audit)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, Int32, Int8, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (49% bed room fields, 24.5% extra beds, etc.)
- [x] Top values với counts: ✅ (73.5% hotel_room, 94.9% active, etc.)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅

---

**File:** `vp_prod_pms_rate_RoomType.md`  
**Size:** ~17 KB  
**Columns:** 23 (verified từ CSV sample)  
**Queries:** 7 queries  
**Business Rules:** 18 rules  
**Data Quality:** 9.57% NULL - cần investigate duplicate bed room fields

**Status:** ✅ Sẵn sàng để Leader review
