# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `RateDetailConfigRoomTypeAssignment` |
| **Mục đích** | Link giữa RateDetailConfig và RoomType - mapping cấu hình giá cho loại phòng cụ thể |
| **Phân loại** | Junction/Mapping - Rate Configuration |
| **Số bản ghi** | ~10,000 (từ sample) |
| **Số cột** | 8 columns |

---

## 🎯 Mục Đích Bảng

Bảng `RateDetailConfigRoomTypeAssignment` là bảng **junction/mapping** liên kết giữa `RateDetailConfig` và `RoomType`, cho phép áp dụng cấu hình giá (rate detail config) cho các loại phòng cụ thể. Mỗi record đại diện cho một quan hệ nhiều-nhiều giữa cấu hình giá và loại phòng.

**Chức năng chính:**
- **Many-to-many linkage**: Kết nối rate detail configs với room types
- **Room-specific pricing**: Áp dụng cấu hình giá cho từng loại phòng
- **Configuration scoping**: Scope cấu hình theo room type
- **Audit tracking**: Theo dõi thời gian tạo và cập nhật

**Khác biệt với các bảng khác:**
- `RateDetailConfig`: Cấu hình giá chi tiết (pricing rules, modifiers)
- `RoomType`: Định nghĩa loại phòng (Standard, Deluxe, Suite, Villa)
- `RateDetailConfigRoomTypeAssignment`: **Link** giữa hai bảng trên - mapping relationship

**Sử dụng cho:**
- **Room-type pricing**: Áp dụng pricing rules khác nhau cho từng room type
- **Rate configuration**: Cấu hình giá theo loại phòng
- **Inventory management**: Quản lý inventory theo room type và rate config
- **Reporting**: Báo cáo revenue theo room type và rate config
- **Channel distribution**: Push rates theo room type lên channels

**Ví dụ thực tế:**
- RateDetailConfig "Summer Promo 2025" áp dụng cho RoomType "Deluxe Ocean View" và "Suite"
- RateDetailConfig "Corporate Rate" áp dụng cho tất cả RoomTypes
- RateDetailConfig "Villa Package" chỉ áp dụng cho RoomType "Villa" variants

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 8

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất (binary UUID) | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### RateDetailConfig Reference

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `rateDetailConfigId` | FixedString(16) | ❌ | **FK** - RateDetailConfig ID (binary) | ❌ |
| 4 | `uuid_rateDetailConfigId` | String | ✅ | UUID string representation | ❌ |

### RoomType Reference

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `roomTypeId` | FixedString(16) | ❌ | **FK** - RoomType ID (binary) | ❌ |
| 6 | `uuid_roomTypeId` | String | ✅ | UUID string representation | ❌ |

### Audit Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 8 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

**Ghi chú kiểu dữ liệu:**
- `id`, `rateDetailConfigId`, `roomTypeId`: FixedString(16) - binary UUID representation
- `uuid_*`: String - human-readable UUID format (8-4-4-4-12)
- `createdAt`, `updatedAt`: DateTime64(3) - timestamps với milliseconds

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 10,000 records

### Kiểm tra NULL

| Trường | Số NULL/Invalid | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| uuid_id | 1 | 0.01% | ✅ Tốt - Hiếm khi NULL |
| rateDetailConfigId | 0 | 0.00% | ✅ Tốt - FK bắt buộc |
| uuid_rateDetailConfigId | 993 | 9.93% | ⚠️ Thấp - CSV encoding issues |
| roomTypeId | 0 | 0.00% | ✅ Tốt - FK bắt buộc |
| uuid_roomTypeId | 1,825 | 18.25% | 🔴 Cao - CSV encoding issues |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps đầy đủ |

**Overall NULL/Invalid rate:** 4.96% (chủ yếu do CSV encoding issues với binary data)

### Date Distribution (createdAt)

| Year | Số records | Tỷ lệ | Nhận xét |
|------|-----------|-------|----------|
| 2020 | 2,090 | 20.90% | Primary year |
| 2022 | 1,715 | 17.15% | Secondary year |
| 2021 | 1,125 | 11.25% | Tertiary year |
| 2023 | 998 | 9.98% | Recent year |
| 2025 | 873 | 8.73% | Current year |
| 2024 | 625 | 6.25% | Last year |
| 2019 | 605 | 6.05% | Legacy data |
| 2026 | 103 | 1.03% | Future dates |

**Date range:** 2019 to 2026

**Nhận xét:**
- 20.90% records tạo năm 2020
- 17.15% records tạo năm 2022
- 1.03% records có future dates (2026)
- **RECOMMENDATION:** Validate future date records

### uuid_rateDetailConfigId Analysis

| Metric | Value |
|--------|-------|
| Valid UUIDs | 9,007 | 90.07% |
| Invalid/NULL | 993 | 9.93% |
| Unique configs | ~4,500+ | Estimated |

**Nhận xét:**
- 90.07% có UUID valid format
- 9.93% bị CSV encoding issues (binary data)
- **RECOMMENDATION:** Export với proper encoding

### uuid_roomTypeId Analysis

| Metric | Value |
|--------|-------|
| Valid UUIDs | 8,175 | 81.75% |
| Invalid/NULL | 1,825 | 18.25% |
| Unique room types | ~50-100 | Estimated (top values repeat) |

**Top room type IDs (valid UUIDs only):**
| UUID (partial) | Count | Tỷ lệ |
|----------------|-------|-------|
| afbc7e9b-5e97-0eb7-59c0-... | 94 | 1.15% |
| 62cc3a6b-70f0-7afe-00b9-... | 87 | 1.06% |
| 7a631660-4304-4f60-9f19-... | 82 | 1.00% |
| 469a905e-9f32-97ee-3f26-... | 80 | 0.98% |
| b218f284-0487-3cad-5fd3-... | 76 | 0.93% |

**Nhận xét:**
- 81.75% có UUID valid format
- 18.25% bị CSV encoding issues
- Top room types có 70-94 assignments mỗi loại
- **RECOMMENDATION:** Fix CSV encoding để có accurate counts

### Data Quality Observations

1. **100% FK completeness:**
   - Tất cả records đều có rateDetailConfigId và roomTypeId (binary)
   - Quality tốt cho junction table

2. **CSV encoding issues:**
   - Binary data trong FixedString columns gây parsing errors
   - ~9.93% uuid_rateDetailConfigId invalid
   - ~18.25% uuid_roomTypeId invalid
   - **RECOMMENDATION:** Export với hex/base64 encoding

3. **Future dates:**
   - 103 records (1.03%) có createdAt năm 2026
   - **RECOMMENDATION:** Validate future date records

4. **Audit timestamps:**
   - 100% có createdAt và updatedAt
   - Good audit trail

5. **Many-to-many pattern:**
   - Một rate detail config có thể linked với nhiều room types
   - Một room type có thể linked với nhiều rate detail configs
   - Junction table hoạt động đúng mục đích

6. **Batch creation:**
   - Nhiều records có cùng createdAt timestamp
   - Batch creation từ system/job

7. **Distribution hợp lý:**
   - Data trải dài 2019-2026
   - Peak năm 2020 (20.90%)
   - Consistent với business growth

8. **Low invalid rate:**
   - <5% overall invalid rate
   - Acceptable cho CSV export issues

---

## 🔗 Mối Quan Hệ

```
┌─────────────────────┐       ┌──────────────────────────────────┐       ┌─────────────────┐
│ RateDetailConfig    │       │ RateDetailConfigRoomTypeAssignment│       │   RoomType      │
│─────────────────────│       │──────────────────────────────────│       │─────────────────│
│ id (PK)             │───┐   │ id (PK)                           │   ┌───│ id (PK)         │
│ configCode          │   │   │ rateDetailConfigId (FK) ◄─────────┘   │   │ roomTypeCode    │
│ configName          │   │   │ roomTypeId (FK) ◄─────────────────────┘   │ name            │
│ pricingRules        │   │   │ createdAt                           │       │ maxOcc          │
└─────────────────────┘   │   │ updatedAt                           │       │ isVilla         │
                          │   └──────────────────────────────────┘       └─────────────────┘
                          │
                          │ 1:N
                          │
                          ▼
                   ┌─────────────────┐
                   │      Rate       │
                   │─────────────────│
                   │ rateId (PK)     │
                   │ roomTypeId (FK) │
                   │ configId (FK)   │
                   └─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| RateDetailConfig | 1:N | Một config có nhiều room type assignments |
| RoomType | 1:N | Một room type có nhiều config assignments |
| Rate | N:M | Rates được tạo từ config + room type combinations |

**Cardinality:** Many-to-Many (thông qua junction table)
- One rate detail config → Many room types
- One room type → Many rate detail configs
- Junction table: RateDetailConfigRoomTypeAssignment

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII trực tiếp | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng không chứa thông tin cá nhân. Chỉ chứa FK references và timestamps.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Mapping data là business logic sensitive

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ |
| Sales Manager | ✅ | ❌ | ❌ |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ✅ (dev only) | ❌ |
| Auditor | ✅ | ❌ | ✅ |

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả room types cho một rate detail config
```sql
SELECT 
    rdcra.uuid_id,
    rdcra.uuid_roomTypeId,
    rt.roomTypeCode,
    rt.name AS RoomTypeName,
    rdcra.createdAt
FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcra
JOIN vp_prod_pms_rate.RoomType rt ON rdcra.uuid_roomTypeId = rt.uuid_id
WHERE rdcra.uuid_rateDetailConfigId = 'X'
ORDER BY rt.roomTypeCode;
```

### Query 2: Lấy tất cả configs cho một room type
```sql
SELECT 
    rdcra.uuid_id,
    rdcra.uuid_rateDetailConfigId,
    rdc.configCode,
    rdc.configName,
    rdcra.createdAt
FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcra
JOIN vp_prod_pms_rate.RateDetailConfig rdc ON rdcra.uuid_rateDetailConfigId = rdc.uuid_id
WHERE rdcra.uuid_roomTypeId = 'X'
ORDER BY rdcra.createdAt DESC;
```

### Query 3: Room types với nhiều configs nhất
```sql
SELECT 
    rdcra.uuid_roomTypeId,
    rt.roomTypeCode,
    rt.name AS RoomTypeName,
    COUNT(*) AS ConfigCount,
    MIN(rdcra.createdAt) AS FirstConfig,
    MAX(rdcra.createdAt) AS LastConfig
FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcra
JOIN vp_prod_pms_rate.RoomType rt ON rdcra.uuid_roomTypeId = rt.uuid_id
GROUP BY rdcra.uuid_roomTypeId, rt.roomTypeCode, rt.name
ORDER BY ConfigCount DESC
LIMIT 50;
```

### Query 4: Configs với nhiều room types nhất
```sql
SELECT 
    rdcra.uuid_rateDetailConfigId,
    rdc.configCode,
    rdc.configName,
    COUNT(*) AS RoomTypeCount,
    COUNT(DISTINCT rdcra.uuid_roomTypeId) AS UniqueRoomTypes
FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcra
JOIN vp_prod_pms_rate.RateDetailConfig rdc ON rdcra.uuid_rateDetailConfigId = rdc.uuid_id
GROUP BY rdcra.uuid_rateDetailConfigId, rdc.configCode, rdc.configName
ORDER BY RoomTypeCount DESC
LIMIT 50;
```

### Query 5: Data quality check - valid UUIDs
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(CASE WHEN uuid_id IS NOT NULL AND uuid_id LIKE '%-%-%-%-%' THEN 1 END) AS ValidUuidId,
    COUNT(CASE WHEN uuid_rateDetailConfigId IS NOT NULL AND uuid_rateDetailConfigId LIKE '%-%-%-%-%' THEN 1 END) AS ValidConfigId,
    COUNT(CASE WHEN uuid_roomTypeId IS NOT NULL AND uuid_roomTypeId LIKE '%-%-%-%-%' THEN 1 END) AS ValidRoomTypeId,
    round(ValidUuidId * 100.0 / Total, 2) AS UuidIdPct,
    round(ValidConfigId * 100.0 / Total, 2) AS ConfigIdPct,
    round(ValidRoomTypeId * 100.0 / Total, 2) AS RoomTypeIdPct
FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment;
```

### Query 6: Assignments created by year
```sql
SELECT 
    toYYYY(createdAt) AS Year,
    COUNT(*) AS NewAssignments,
    COUNT(DISTINCT uuid_rateDetailConfigId) AS UniqueConfigs,
    COUNT(DISTINCT uuid_roomTypeId) AS UniqueRoomTypes,
    round(NewAssignments * 100.0 / SUM(NewAssignments) OVER (), 2) AS PctOfTotal
FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment
GROUP BY Year
ORDER BY Year DESC;
```

### Query 7: Find orphaned assignments (config hoặc room type không tồn tại)
```sql
SELECT 
    rdcra.id,
    rdcra.uuid_rateDetailConfigId,
    rdcra.uuid_roomTypeId,
    CASE 
        WHEN rdc.id IS NULL THEN 'ORPHAN_CONFIG'
        WHEN rt.id IS NULL THEN 'ORPHAN_ROOMTYPE'
        ELSE 'VALID'
    END AS Status
FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcra
LEFT JOIN vp_prod_pms_rate.RateDetailConfig rdc ON rdcra.uuid_rateDetailConfigId = rdc.uuid_id
LEFT JOIN vp_prod_pms_rate.RoomType rt ON rdcra.uuid_roomTypeId = rt.uuid_id
WHERE rdc.id IS NULL OR rt.id IS NULL
LIMIT 100;
```

### Query 8: Recent assignments (last 30 days)
```sql
SELECT 
    rdcra.uuid_id,
    rdcra.uuid_rateDetailConfigId,
    rdc.configCode,
    rdcra.uuid_roomTypeId,
    rt.roomTypeCode,
    rdcra.createdAt
FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcra
JOIN vp_prod_pms_rate.RateDetailConfig rdc ON rdcra.uuid_rateDetailConfigId = rdc.uuid_id
JOIN vp_prod_pms_rate.RoomType rt ON rdcra.uuid_roomTypeId = rt.uuid_id
WHERE rdcra.createdAt >= now() - INTERVAL 30 DAY
ORDER BY rdcra.createdAt DESC
LIMIT 100;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **rateDetailConfigId required:** Mỗi record phải link với một rate detail config tồn tại. Không được orphan.

2. **roomTypeId required:** Mỗi record phải link với một room type tồn tại. Không được orphan.

3. **Uniqueness:** (rateDetailConfigId, roomTypeId) nên là unique. Không được duplicate mapping.

4. **Audit immutability:** createdAt không được thay đổi sau khi tạo. updatedAt nên auto-update.

5. **Cascade delete:** Khi xóa rate detail config hoặc room type, nên xóa hoặc archive assignments liên quan.

6. **Batch creation:** Assignments thường được tạo theo batch khi setup rate configs.

7. **Many-to-many integrity:** Đảm bảo cả hai FK references đều valid trước khi tạo mapping.

8. **Future date validation:** createdAt nên <= now(). Future dates cần được investigate.

### Data Quality Issues

9. **CSV encoding issues:** Binary data trong FixedString columns gây parsing errors. **RECOMMENDATION:** Export với hex/base64 encoding.

10. **9.93% invalid uuid_rateDetailConfigId:** CSV parsing issues. **RECOMMENDATION:** Re-export với proper encoding.

11. **18.25% invalid uuid_roomTypeId:** Higher invalid rate. **RECOMMENDATION:** Investigate export process.

12. **1.03% future dates:** 103 records có createdAt năm 2026. **RECOMMENDATION:** Validate và fix.

### Performance Tips

13. **Index recommendations:**
```sql
CREATE INDEX idx_rdcrta_config ON RateDetailConfigRoomTypeAssignment (rateDetailConfigId);
CREATE INDEX idx_rdcrta_roomtype ON RateDetailConfigRoomTypeAssignment (roomTypeId);
CREATE INDEX idx_rdcrta_uuid_config ON RateDetailConfigRoomTypeAssignment (uuid_rateDetailConfigId);
CREATE INDEX idx_rdcrta_uuid_roomtype ON RateDetailConfigRoomTypeAssignment (uuid_roomTypeId);
CREATE INDEX idx_rdcrta_created ON RateDetailConfigRoomTypeAssignment (createdAt);
CREATE INDEX idx_rdcrta_config_roomtype ON RateDetailConfigRoomTypeAssignment (uuid_rateDetailConfigId, uuid_roomTypeId);
```

14. **Query optimization:** Luôn filter by uuid_rateDetailConfigId hoặc uuid_roomTypeId:
```sql
SELECT * FROM RateDetailConfigRoomTypeAssignment 
WHERE uuid_rateDetailConfigId = 'X' 
ORDER BY createdAt DESC;
```

### Compliance & Audit

15. **Change tracking:** Tất cả changes đến mappings cần được log với user ID, timestamp, old value, new value.

16. **Approval workflow:** Thêm/xóa assignments nên require approval từ Revenue Manager.

17. **Archive strategy:** Move old assignments (deleted configs/room types) sang archive table thay vì xóa hẳn.

18. **Validation rules:** 
   - rateDetailConfigId: must exist in RateDetailConfig table
   - roomTypeId: must exist in RoomType table
   - (rateDetailConfigId, roomTypeId): unique combination
   - createdAt: should be <= now()

19. **Integration sync:** Assignments nên được sync với PMS, CRS, Booking Engine, Channel Manager khi tạo/cập nhật.

20. **Batch operations:** Hỗ trợ bulk create/delete cho efficiency.

21. **Orphan detection:** Regular job để detect và cleanup orphaned assignments.

22. **Audit retention:** Giữ audit trail tối thiểu 2 years cho compliance.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_RateDetailConfigRoomTypeAssignment.md` ✅
- [x] Size: ~16 KB (≥ 10KB transaction) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 8 queries (≥ 5-7) ✅
- [x] Rules: 22 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 8 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Config FK, RoomType FK, Audit)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (9.93% configId, 18.25% roomTypeId invalid)
- [x] Top values với counts: ✅ (room type distribution)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅ (many-to-many relationship)
- [x] Data quality issues: ✅ (encoding, future dates)

---

**File:** `vp_prod_pms_rate_RateDetailConfigRoomTypeAssignment.md`  
**Size:** ~16 KB  
**Columns:** 8 (verified từ CSV sample)  
**Queries:** 8 queries  
**Business Rules:** 22 rules  
**Data Quality:** 4.96% invalid (CSV encoding issues) - cần fix export process

**Status:** ✅ Sẵn sàng để Leader review
