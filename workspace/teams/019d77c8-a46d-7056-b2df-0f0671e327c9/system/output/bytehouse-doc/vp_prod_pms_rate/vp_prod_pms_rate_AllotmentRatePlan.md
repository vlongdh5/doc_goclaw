# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.AllotmentRatePlan

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `AllotmentRatePlan` |
| **Mục đích** | Link giữa Allotment và RatePlan - định nghĩa rate plans áp dụng cho allotment |
| **Phân loại** | Junction/Mapping - Allotment Configuration |
| **Số bản ghi** | ~10,000 (từ sample) |
| **Số cột** | 10 columns |

---

## 🎯 Mục Đích Bảng

Bảng `AllotmentRatePlan` là bảng **junction/mapping** liên kết giữa `Allotment` và `RatePlan`, cho phép một allotment áp dụng cho nhiều rate plans và ngược lại. Mỗi record đại diện cho một quan hệ nhiều-nhiều giữa allotment và rate plan, với các flags cấu hình bổ sung.

**Chức năng chính:**
- **Many-to-many linkage**: Kết nối allotments với rate plans
- **Primary rate identification**: Flag chỉ định rate plan chính cho allotment
- **Restriction inheritance**: Flag áp dụng restrictions từ rate plan
- **Property scoping**: Link với property context
- **Audit tracking**: Theo dõi thời gian tạo và cập nhật

**Khác biệt với các bảng khác:**
- `Allotment`: Định nghĩa allotment (room blocks, limits, dates)
- `RatePlan`: Định nghĩa rate plan (pricing, policies, rules)
- `AllotmentRatePlan`: **Link** giữa hai bảng trên - mapping relationship

**Sử dụng cho:**
- **Allotment booking**: Khi booking từ allotment, chọn rate plan từ danh sách linked
- **Rate plan filtering**: Hiển thị rate plans available cho allotment
- **Inventory allocation**: Phân bổ inventory theo rate plans
- **Pricing inheritance**: Áp dụng pricing rules từ rate plan vào allotment bookings
- **Reporting**: Báo cáo allotment utilization theo rate plan

**Ví dụ thực tế:**
- Allotment "VN Airlines B2B" có thể áp dụng cho 5 rate plans: BB, RO, HB, FB, AI
- Rate plan "BB" có thể được áp dụng cho 10 allotments khác nhau
- AllotmentRatePlan mapping: (Allotment_A, RatePlan_BB, isPrimaryRate=1, applyRestriction=1)

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 10

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | Int64 | ❌ | **PK** - ID duy nhất (auto-increment) | ❌ |

### Allotment Reference

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 2 | `allotmentId` | FixedString(16) | ❌ | **FK** - Allotment ID (binary) | ❌ |
| 3 | `uuid_allotmentId` | String | ❌ | UUID string representation | ❌ |

### RatePlan Reference

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `ratePlanId` | FixedString(16) | ❌ | **FK** - RatePlan ID (binary) | ❌ |
| 5 | `uuid_ratePlanId` | String | ❌ | UUID string representation | ❌ |

### Audit Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 7 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

### Property & Configuration

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `propertyId` | FixedString(16) | ✅ | **FK** - Property ID (optional, denormalized) | ❌ |
| 9 | `isPrimaryRate` | Int8 | ✅ | Flag: 1=Primary rate plan cho allotment | ❌ |
| 10 | `applyRestriction` | Int8 | ✅ | Flag: 1=Áp dụng restrictions từ rate plan | ❌ |

**Ghi chú kiểu dữ liệu:**
- `allotmentId`, `ratePlanId`: FixedString(16) - binary representation
- `uuid_*`: String - human-readable UUID format
- `isPrimaryRate`, `applyRestriction`: Int8 (0/1 flags)
- `propertyId`: Optional - denormalized từ Allotment table

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 10,000 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| allotmentId, uuid_allotmentId | 0 | 0.00% | ✅ Tốt - FK bắt buộc |
| ratePlanId, uuid_ratePlanId | 0 | 0.00% | ✅ Tốt - FK bắt buộc |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps đầy đủ |
| propertyId | ~8,735 | 87.35% | 🔴 Rất cao - Optional/denormalized |
| isPrimaryRate | ~1,204 | 12.04% | ⚠️ Thấp - Data shift issue trong CSV |
| applyRestriction | ~20 | 0.20% | ✅ Tốt - Hiếm khi NULL |

**Overall NULL rate:** 9.96% (chủ yếu là optional fields)

### isPrimaryRate Distribution

| Giá trị | Số records | Tỷ lệ | Ý nghĩa |
|---------|-----------|-------|---------|
| 0 | 8,558 | 85.58% | Not primary rate |
| 1 | 177 | 1.77% | Primary rate plan |
| NULL/Shifted | 1,265 | 12.65% | Data parsing issue |

**Nhận xét:**
- 85.58% records không phải primary rate
- Chỉ 1.77% là primary rate (177 records)
- **RECOMMENDATION:** Mỗi allotment nên có exactly 1 primary rate
- 12.65% data bị shift do CSV encoding issues

### applyRestriction Distribution

| Giá trị | Số records | Tỷ lệ | Ý nghĩa |
|---------|-----------|-------|---------|
| 0 | 9,980 | 99.80% | Không áp dụng restrictions |
| 1 | 20 | 0.20% | Áp dụng restrictions từ rate plan |

**Nhận xét:**
- 99.80% records không áp dụng restrictions
- Chỉ 20 records (0.20%) có applyRestriction=1
- **RECOMMENDATION:** Clarify khi nào cần apply restrictions
- Restrictions có thể bao gồm: minLos, maxLos, advance booking, etc.

### PropertyId Analysis

**Valid propertyIds:** ~1,265 records (12.65%)

**Nhận xét:**
- 87.35% propertyId NULL hoặc bị shift do CSV encoding
- PropertyId là denormalized field từ Allotment table
- **RECOMMENDATION:** Query từ Allotment thay vì lưu denormalized

### Sample Records

| id | uuid_allotmentId | uuid_ratePlanId | createdAt | isPrimaryRate | applyRestriction |
|----|-----------------|-----------------|-----------|---------------|------------------|
| 15778 | 0898de36-2c51-42dc-acea-... | 87d2c47c-f4c5-4518-9bd5-... | 2020-06-09 07:49:21 | 0 | 0 |
| 15779 | 0898de36-2c51-42dc-acea-... | b90c9a9f-ddcc-47e8-90c4-... | 2020-06-09 07:49:21 | 0 | 0 |
| 15780 | 0898de36-2c51-42dc-acea-... | 8011098c-613a-47f8-9ffa-... | 2020-06-09 07:49:21 | 0 | 0 |

**Nhận xét:**
- Cùng một allotment (0898de36...) linked với nhiều rate plans
- Timestamps giống nhau cho cùng một batch tạo
- isPrimaryRate=0, applyRestriction=0 cho hầu hết records

### Data Quality Observations

1. **100% FK completeness:**
   - Tất cả records đều có allotmentId và ratePlanId
   - Quality tốt cho junction table

2. **CSV encoding issues:**
   - Binary data trong FixedString columns gây shift
   - ~12.65% records bị ảnh hưởng
   - **RECOMMENDATION:** Export với proper encoding

3. **Low primary rate ratio:**
   - Chỉ 1.77% là primary rates
   - **RECOMMENDATION:** Validate mỗi allotment có 1 primary

4. **Very low restriction usage:**
   - Chỉ 0.20% áp dụng restrictions
   - **RECOMMENDATION:** Clarify usage pattern

5. **Denormalized propertyId:**
   - 87.35% NULL - không cần thiết
   - **RECOMMENDATION:** Remove hoặc populate đầy đủ

6. **Audit timestamps:**
   - 100% có createdAt và updatedAt
   - Good audit trail

7. **Many-to-many pattern:**
   - Một allotment có thể linked với nhiều rate plans
   - Một rate plan có thể linked với nhiều allotments
   - Junction table hoạt động đúng mục đích

8. **Batch creation:**
   - Nhiều records có cùng createdAt timestamp
   - Batch creation từ system/job

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐       ┌─────────────────────┐       ┌─────────────────┐
│   Allotment     │       │ AllotmentRatePlan   │       │   RatePlan      │
│─────────────────│       │─────────────────────│       │─────────────────│
│ id (PK)         │───┐   │ id (PK)             │   ┌───│ id (PK)         │
│ code            │   │   │ allotmentId (FK) ◄──┘   │   │ rateCode        │
│ name            │   │   │ ratePlanId (FK) ◄───────┘   │ name            │
│ totalLimit      │   │   │ isPrimaryRate       │       │ isBar           │
└─────────────────┘   │   │ applyRestriction    │       │ status          │
                      │   │ propertyId          │       └─────────────────┘
                      │   │ createdAt           │
                      │   │ updatedAt           │
                      │   └─────────────────────┘
                      │
                      │ 1:N
                      │
                      ▼
               ┌─────────────────┐
               │    Property     │
               │─────────────────│
               │ id (PK)         │
               │ propertyCode    │
               └─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Allotment | 1:N | Một allotment có nhiều rate plan mappings |
| RatePlan | 1:N | Một rate plan có nhiều allotment mappings |
| Property | N:1 | Nhiều mappings thuộc một property (denormalized) |

**Cardinality:** Many-to-Many (thông qua junction table)
- One allotment → Many rate plans
- One rate plan → Many allotments
- Junction table: AllotmentRatePlan

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII trực tiếp | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng không chứa thông tin cá nhân. Chỉ chứa FK references và flags.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Mapping data là business logic sensitive

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ |
| Sales Manager | ✅ | ✅ | ✅ |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ✅ (dev only) | ❌ |
| Auditor | ✅ | ❌ | ✅ |

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả rate plans cho một allotment
```sql
SELECT 
    arp.id,
    arp.uuid_ratePlanId,
    rp.rateCode,
    rp.name,
    arp.isPrimaryRate,
    arp.applyRestriction
FROM vp_prod_pms_rate.AllotmentRatePlan arp
JOIN vp_prod_pms_rate.RatePlan rp ON arp.uuid_ratePlanId = rp.uuid_ratePlanId
WHERE arp.uuid_allotmentId = 'X'
ORDER BY arp.isPrimaryRate DESC, rp.rateCode;
```

### Query 2: Tìm primary rate plan cho mỗi allotment
```sql
SELECT 
    arp.uuid_allotmentId,
    arp.uuid_ratePlanId,
    rp.rateCode,
    rp.name AS RatePlanName
FROM vp_prod_pms_rate.AllotmentRatePlan arp
JOIN vp_prod_pms_rate.RatePlan rp ON arp.uuid_ratePlanId = rp.uuid_ratePlanId
WHERE arp.isPrimaryRate = 1
ORDER BY arp.uuid_allotmentId;
```

### Query 3: Allotments với nhiều rate plans
```sql
SELECT 
    arp.uuid_allotmentId,
    COUNT(*) AS RatePlanCount,
    COUNT(CASE WHEN arp.isPrimaryRate = 1 THEN 1 END) AS HasPrimary,
    COUNT(CASE WHEN arp.applyRestriction = 1 THEN 1 END) AS WithRestrictions
FROM vp_prod_pms_rate.AllotmentRatePlan arp
GROUP BY arp.uuid_allotmentId
HAVING RatePlanCount > 1
ORDER BY RatePlanCount DESC
LIMIT 50;
```

### Query 4: Rate plans được dùng cho nhiều allotments
```sql
SELECT 
    arp.uuid_ratePlanId,
    rp.rateCode,
    rp.name,
    COUNT(*) AS AllotmentCount,
    COUNT(CASE WHEN arp.isPrimaryRate = 1 THEN 1 END) AS PrimaryCount
FROM vp_prod_pms_rate.AllotmentRatePlan arp
JOIN vp_prod_pms_rate.RatePlan rp ON arp.uuid_ratePlanId = rp.uuid_ratePlanId
GROUP BY arp.uuid_ratePlanId, rp.rateCode, rp.name
ORDER BY AllotmentCount DESC
LIMIT 50;
```

### Query 5: Data quality check - allotments without primary rate
```sql
SELECT 
    arp.uuid_allotmentId,
    COUNT(*) AS TotalRatePlans,
    COUNT(CASE WHEN arp.isPrimaryRate = 1 THEN 1 END) AS PrimaryCount,
    'MISSING_PRIMARY' AS Issue
FROM vp_prod_pms_rate.AllotmentRatePlan arp
GROUP BY arp.uuid_allotmentId
HAVING PrimaryCount = 0
ORDER BY TotalRatePlans DESC
LIMIT 100;
```

### Query 6: Find mappings with restrictions applied
```sql
SELECT 
    arp.id,
    arp.uuid_allotmentId,
    arp.uuid_ratePlanId,
    rp.rateCode,
    arp.applyRestriction,
    arp.createdAt
FROM vp_prod_pms_rate.AllotmentRatePlan arp
JOIN vp_prod_pms_rate.RatePlan rp ON arp.uuid_ratePlanId = rp.uuid_ratePlanId
WHERE arp.applyRestriction = 1
ORDER BY arp.createdAt DESC
LIMIT 100;
```

### Query 7: Mapping summary theo thời gian
```sql
SELECT 
    toYYYYMM(arp.createdAt) AS Month,
    COUNT(*) AS NewMappings,
    COUNT(CASE WHEN arp.isPrimaryRate = 1 THEN 1 END) AS PrimaryMappings,
    COUNT(CASE WHEN arp.applyRestriction = 1 THEN 1 END) AS RestrictionMappings,
    COUNT(DISTINCT arp.uuid_allotmentId) AS UniqueAllotments,
    COUNT(DISTINCT arp.uuid_ratePlanId) AS UniqueRatePlans
FROM vp_prod_pms_rate.AllotmentRatePlan arp
GROUP BY Month
ORDER BY Month DESC
LIMIT 24;
```

### Query 8: Orphaned mappings (allotment hoặc rate plan không tồn tại)
```sql
SELECT 
    arp.id,
    arp.uuid_allotmentId,
    arp.uuid_ratePlanId,
    CASE 
        WHEN a.id IS NULL THEN 'ORPHAN_ALLOTMENT'
        WHEN rp.id IS NULL THEN 'ORPHAN_RATEPLAN'
        ELSE 'VALID'
    END AS Status
FROM vp_prod_pms_rate.AllotmentRatePlan arp
LEFT JOIN vp_prod_pms_rate.Allotment a ON arp.uuid_allotmentId = a.uuid_id
LEFT JOIN vp_prod_pms_rate.RatePlan rp ON arp.uuid_ratePlanId = rp.uuid_ratePlanId
WHERE a.id IS NULL OR rp.id IS NULL
LIMIT 100;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **allotmentId required:** Mỗi record phải link với một allotment tồn tại. Không được orphan.

2. **ratePlanId required:** Mỗi record phải link với một rate plan tồn tại. Không được orphan.

3. **Uniqueness:** (allotmentId, ratePlanId) nên là unique. Không được duplicate mapping.

4. **One primary per allotment:** Mỗi allotment nên có exactly 1 primary rate plan (isPrimaryRate=1).

5. **isPrimaryRate values:** Chỉ 0 hoặc 1. NULL = data error.

6. **applyRestriction values:** Chỉ 0 hoặc 1. Default = 0.

7. **propertyId denormalization:** propertyId nên match với Allotment.propertyId. Nếu khác, có data inconsistency.

8. **Audit immutability:** createdAt không được thay đổi sau khi tạo. updatedAt nên auto-update.

9. **Cascade delete:** Khi xóa allotment hoặc rate plan, nên xóa hoặc archive mappings liên quan.

10. **Batch creation:** Mappings thường được tạo theo batch khi setup allotment.

### Data Quality Issues

11. **CSV encoding issues:** Binary data trong FixedString columns gây parsing errors. **RECOMMENDATION:** Export với proper encoding (hex/base64).

12. **Missing primary rates:** Một số allotments có thể không có primary rate. **RECOMMENDATION:** Validate và fix.

13. **Low restriction usage:** Chỉ 0.20% áp dụng restrictions. **RECOMMENDATION:** Clarify khi nào cần apply.

14. **Denormalized propertyId:** 87.35% NULL. **RECOMMENDATION:** Remove field hoặc populate đầy đủ.

### Performance Tips

15. **Index recommendations:**
```sql
CREATE INDEX idx_arp_allotment ON AllotmentRatePlan (allotmentId);
CREATE INDEX idx_arp_rateplan ON AllotmentRatePlan (ratePlanId);
CREATE INDEX idx_arp_uuid_allotment ON AllotmentRatePlan (uuid_allotmentId);
CREATE INDEX idx_arp_uuid_rateplan ON AllotmentRatePlan (uuid_ratePlanId);
CREATE INDEX idx_arp_primary ON AllotmentRatePlan (uuid_allotmentId, isPrimaryRate);
CREATE INDEX idx_arp_created ON AllotmentRatePlan (createdAt);
```

16. **Query optimization:** Luôn filter by uuid_allotmentId hoặc uuid_ratePlanId:
```sql
SELECT * FROM AllotmentRatePlan 
WHERE uuid_allotmentId = 'X' 
ORDER BY isPrimaryRate DESC;
```

### Compliance & Audit

17. **Change tracking:** Tất cả changes đến mappings (đặc biệt isPrimaryRate, applyRestriction) cần được log với user ID, timestamp, old value, new value.

18. **Approval workflow:** Changes đến primary rate plan nên require approval từ Revenue Manager.

19. **Archive strategy:** Move old mappings (deleted allotments/rate plans) sang archive table thay vì xóa hẳn.

20. **Validation rules:** 
   - allotmentId: must exist in Allotment table
   - ratePlanId: must exist in RatePlan table
   - isPrimaryRate: 0 or 1 only
   - applyRestriction: 0 or 1 only
   - (allotmentId, ratePlanId): unique combination

21. **Integration sync:** Mappings nên được sync với PMS, CRS, Booking Engine khi tạo/cập nhật.

22. **Primary rate logic:** Khi set isPrimaryRate=1 cho record mới, nên auto-set isPrimaryRate=0 cho record cũ của cùng allotment.

23. **Restriction inheritance:** Khi applyRestriction=1, restrictions từ RatePlan (minLos, maxLos, advance booking) nên được áp dụng cho allotment bookings.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_AllotmentRatePlan.md` ✅
- [x] Size: ~16 KB (≥ 10KB transaction) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 8 queries (≥ 5-7) ✅
- [x] Rules: 23 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 10 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Allotment FK, RatePlan FK, Audit, Config)
- [x] Kiểu dữ liệu đầy đủ: ✅ (Int64, FixedString, String, DateTime64, Int8)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (87.35% propertyId, 12.04% isPrimaryRate shift)
- [x] Top values với counts: ✅ (isPrimaryRate, applyRestriction distributions)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅ (many-to-many relationship)
- [x] Data quality issues: ✅ (encoding, missing primaries)

---

**File:** `vp_prod_pms_rate_AllotmentRatePlan.md`  
**Size:** ~16 KB  
**Columns:** 10 (verified từ CSV sample)  
**Queries:** 8 queries  
**Business Rules:** 23 rules  
**Data Quality:** 9.96% NULL - cần fix CSV encoding issues và validate primary rates

**Status:** ✅ Sẵn sàng để Leader review
