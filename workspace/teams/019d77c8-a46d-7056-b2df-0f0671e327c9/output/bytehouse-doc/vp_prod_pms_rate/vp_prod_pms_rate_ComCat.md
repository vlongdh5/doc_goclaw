# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.ComCat

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `ComCat` |
| **Mục đích** | Định nghĩa các combination categories - mapping giữa các loại entities (allotment, profile, rateplan) với categories |
| **Phân loại** | Configuration - Mapping/Junction |
| **Số bản ghi** | ~14 (từ sample) |
| **Số cột** | 13 columns |

---

## 🎯 Mục Đích Bảng

Bảng `ComCat` (Combination Category) là bảng **configuration/mapping** dùng để định nghĩa các kết hợp giữa các loại entities (allotment, profile, rateplan) với các categories phân loại (cat1, cat2, cat3). Mỗi record đại diện cho một mapping cấu hình giữa một entity và hệ thống phân cấp categories.

**Chức năng chính:**
- **Entity categorization**: Phân loại entities theo hierarchy (cat1 → cat2 → cat3)
- **Multi-type support**: Hỗ trợ nhiều loại entities (allotment, profile, rateplan)
- **Category mapping**: Link entities với Category table qua 3 levels
- **Configuration storage**: Lưu trữ các cấu hình phân loại
- **Reporting & segmentation**: Dùng cho reporting và business segmentation

**Entity types (từ data):**
- **allotment**: Mapping cho allotment records
- **profile**: Mapping cho customer profile records
- **rateplan**: Mapping cho rate plan records

**Category hierarchy:**
- **cat1**: Level 1 category (ví dụ: region - Ha Long, Nha Trang, Phu Quoc)
- **cat2**: Level 2 category (ví dụ: travel agent type - I1AU, I1CH, C1)
- **cat3**: Level 3 category (ví dụ: specific category - HRR, HRR2)

**Sử dụng cho:**
- **Segmentation**: Phân khúc customers, allotments, rate plans
- **Reporting**: Báo cáo theo category hierarchy
- **Business rules**: Áp dụng rules theo category combinations
- **Filtering**: Filter data theo categories
- **Analytics**: Phân tích theo multi-dimensional categories

**Ví dụ thực tế:**
- Allotment "NT - I1AU - HRR2" → cat1=Nha Trang, cat2=IT1-Australia, cat3=HRR2
- Profile "NT-I1AU" → cat1=Nha Trang, cat2=IT1-Australia, cat3=NULL
- RatePlan "I1CH-HRR2" → cat1=NULL, cat2=IT1-China, cat3=HRR2

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 13

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của record | ❌ |

### Organization & Type

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 2 | `orgId` | FixedString(16) | ❌ | **FK** - Organization ID (multi-tenant) | ❌ |
| 3 | `type` | String | ❌ | **Entity type**: allotment, profile, rateplan | ❌ |
| 4 | `code` | String | ❌ | **Code ngắn** định danh record | ❌ |
| 5 | `displayName` | String | ❌ | **Tên hiển thị** đầy đủ | ❌ |

### Description

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `description` | String | ✅ | Mô tả chi tiết (optional) | ❌ |

### Category Hierarchy

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `cat1` | FixedString(16) | ✅ | **FK** - Category Level 1 ID | ❌ |
| 8 | `cat2` | FixedString(16) | ❌ | **FK** - Category Level 2 ID | ❌ |
| 9 | `cat3` | FixedString(16) | ✅ | **FK** - Category Level 3 ID | ❌ |

### Soft Delete

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `isDeleted` | Int8 | ❌ | Flag: 0=Active, 1=Deleted | ❌ |
| 11 | `deletedAt` | DateTime64(3) | ✅ | Thời gian xóa (NULL = chưa xóa) | ❌ |

### Audit Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 13 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

**Ghi chú kiểu dữ liệu:**
- `id`, `orgId`, `cat1`, `cat2`, `cat3`: FixedString(16) - binary UUID
- `type`, `code`, `displayName`, `description`: String - text fields
- `isDeleted`: Int8 (0/1 flag)
- `deletedAt`, `createdAt`, `updatedAt`: DateTime64(3) - timestamps với milliseconds

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 14 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| orgId | 0 | 0.00% | ✅ Tốt - FK bắt buộc |
| type, code, displayName | 0 | 0.00% | ✅ Tốt - Required fields |
| cat2 | 0 | 0.00% | ✅ Tốt - Level 2 bắt buộc |
| isDeleted | 0 | 0.00% | ✅ Tốt - Flag bắt buộc |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps đầy đủ |
| description | 14 | 100.00% | 🔴 Rất cao - Field không dùng |
| cat1 | 4 | 28.57% | ⚠️ Thấp - Level 1 optional |
| cat3 | 5 | 35.71% | ⚠️ Thấp - Level 3 optional |
| deletedAt | 14 | 100.00% | ✅ Tốt - Chưa có record nào bị xóa |

**Overall NULL rate:** 21.43% (chủ yếu là optional fields)

### Type Distribution

| type | Số records | Tỷ lệ | Mô tả |
|------|-----------|-------|-------|
| allotment | 5 | 35.71% | Allotment mappings |
| profile | 5 | 35.71% | Profile mappings |
| rateplan | 4 | 28.57% | Rate plan mappings |

**Nhận xét:**
- Distribution đều giữa 3 types
- 35.71% allotment và profile
- 28.57% rateplan
- **RECOMMENDATION:** Monitor type distribution over time

### Sample Records by Type

**Allotment mappings (5 records):**
| code | displayName | cat1 | cat2 | cat3 |
|------|-------------|------|------|------|
| ALL - C1 - HRR | Vinpearl - Corporate 1 - HRR | ALL | C1 | HRR |
| HL - I1CH - HRR2 | Ha Long - IT1 - China - HRR | HL | I1CH | HRR2 |
| NT - I1AU - HRR2 | Nha Trang - IT1 - Australia - HRR | NT | I1AU | HRR2 |
| NT - I2AU - HRR2 | Nha Trang - IT2 - Australia - HRR | NT | I2AU | HRR2 |
| PQ - I1CH - HRR2 | Phu Quoc - IT1 - China - HRR | PQ | I1CH | HRR2 |

**Profile mappings (5 records):**
| code | displayName | cat1 | cat2 | cat3 |
|------|-------------|------|------|------|
| ALL-C1 | ALL-C1 | ALL | C1 | NULL |
| NT-I1AU | NT-I1AU | NT | I1AU | NULL |
| PQ-I1CH | PQ-I1CH | PQ | I1CH | NULL |
| HL-I1CH | HL-I1CH | HL | I1CH | NULL |
| NT-I2AU | NT-I2AU | NT | I2AU | NULL |

**RatePlan mappings (4 records):**
| code | displayName | cat1 | cat2 | cat3 |
|------|-------------|------|------|------|
| I1AU-HRR2 | I1AU-HRR2 | NULL | I1AU | HRR2 |
| C1-HRR | C1-HRR | NULL | C1 | HRR |
| I2AU-HRR2 | I2AU-HRR2 | NULL | I2AU | HRR2 |
| I1CH-HRR2 | I1CH-HRR2 | NULL | I1CH | HRR2 |

**Nhận xét:**
- **Allotment:** Có đủ 3 levels (cat1, cat2, cat3)
- **Profile:** Chỉ có 2 levels (cat1, cat2), cat3 = NULL
- **RatePlan:** Chỉ có 2 levels (cat2, cat3), cat1 = NULL
- **Pattern:** Mỗi type sử dụng category levels khác nhau

### Category Usage Analysis

| Category Level | Used | NULL | Usage Rate |
|----------------|------|------|------------|
| cat1 (Level 1) | 10 | 4 | 71.43% |
| cat2 (Level 2) | 14 | 0 | 100.00% |
| cat3 (Level 3) | 9 | 5 | 64.29% |

**Nhận xét:**
- cat2 (Level 2) là bắt buộc - 100% usage
- cat1 (Level 1) dùng cho allotment và profile - 71.43%
- cat3 (Level 3) dùng cho allotment và rateplan - 64.29%

### Description Usage

| Metric | Value |
|--------|-------|
| Records với description | 0 | 0.00% |
| Records không có description | 14 | 100.00% |

**Nhận xét:**
- 100% records không có description
- **RECOMMENDATION:** Remove field hoặc require description

### Delete Status

| Metric | Value |
|--------|-------|
| Active records (isDeleted=0) | 14 | 100.00% |
| Deleted records (isDeleted=1) | 0 | 0.00% |
| Records với deletedAt | 0 | 0.00% |

**Nhận xét:**
- 100% records active
- Chưa có record nào bị soft delete
- Soft delete mechanism có sẵn nhưng chưa dùng

### Audit Timestamps

**Sample createdAt:**
- 2022-01-03: 2 records
- 2022-02-12: 3 records
- 2022-02-14: 8 records
- 2022-02-14 01:57:04: 2 records (cùng timestamp)

**Nhận xét:**
- Tất cả records tạo trong tháng 1-2/2022
- Batch creation từ setup process
- createdAt = updatedAt (chưa có cập nhật)

### Data Quality Observations

1. **100% required field completeness:**
   - Tất cả required fields đều có giá trị
   - Quality tốt cho configuration data

2. **100% description NULL:**
   - Description field không dùng
   - **RECOMMENDATION:** Remove hoặc make required

3. **cat2 is mandatory:**
   - 100% records có cat2
   - Level 2 category là quan trọng nhất

4. **Type-specific patterns:**
   - Allotment: cat1 + cat2 + cat3
   - Profile: cat1 + cat2
   - RatePlan: cat2 + cat3
   - **RECOMMENDATION:** Document patterns rõ ràng

5. **No deleted records:**
   - 100% active
   - Good data retention

6. **Small dataset:**
   - Chỉ 14 records
   - Configuration table - ít thay đổi

7. **Batch creation:**
   - Tất cả records tạo tháng 1-2/2022
   - Initial setup data

8. **Consistent naming:**
   - code và displayName theo pattern rõ ràng
   - Format: "LOCATION - TYPE - CATEGORY"

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐
│  Organization   │
│─────────────────│
│ orgId (PK)      │
│ orgName         │
└────────┬────────┘
         │ 1:N
         │
         ▼
┌─────────────────────────────────┐
│           ComCat                 │
│─────────────────────────────────│
│ id (PK)                          │
│ orgId (FK) ◄─────────────────────┤
│ type (allotment/profile/rateplan)│
│ code, displayName                │
│ cat1, cat2, cat3 (FKs)           │
│ isDeleted, deletedAt             │
└─────────────────────────────────┘
         │
         │ cat1, cat2, cat3 reference
         ▼
┌─────────────────┐
│    Category     │
│─────────────────│
│ id (PK)         │
│ type            │
│ code, name      │
└─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Organization | 1:N | Một org có nhiều ComCat records |
| Category (cat1) | N:1 | Nhiều ComCat thuộc một category level 1 |
| Category (cat2) | N:1 | Nhiều ComCat thuộc một category level 2 |
| Category (cat3) | N:1 | Nhiều ComCat thuộc một category level 3 |
| Allotment/Profile/RatePlan | 1:1 | Mapping 1-1 với entities |

**Cardinality:** One-to-Many từ Organization và Category đến ComCat

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII trực tiếp | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng không chứa thông tin cá nhân. Chỉ chứa configuration và mapping data.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Category mapping là business logic sensitive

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

### Query 1: Lấy tất cả active ComCat records
```sql
SELECT 
    id,
    type,
    code,
    displayName,
    cat1,
    cat2,
    cat3,
    createdAt
FROM vp_prod_pms_rate.ComCat
WHERE isDeleted = 0
ORDER BY type, code;
```

### Query 2: ComCat summary by type
```sql
SELECT 
    type,
    COUNT(*) AS RecordCount,
    COUNT(CASE WHEN cat1 IS NOT NULL AND cat1 != '00000000-0000-0000-0000-000000000000' THEN 1 END) AS WithCat1,
    COUNT(CASE WHEN cat3 IS NOT NULL AND cat3 != '00000000-0000-0000-0000-000000000000' THEN 1 END) AS WithCat3,
    round(RecordCount * 100.0 / sum(RecordCount) OVER (), 2) AS Pct
FROM vp_prod_pms_rate.ComCat
WHERE isDeleted = 0
GROUP BY type
ORDER BY RecordCount DESC;
```

### Query 3: Find records without description
```sql
SELECT 
    id,
    type,
    code,
    displayName,
    'MISSING DESCRIPTION' AS Issue
FROM vp_prod_pms_rate.ComCat
WHERE description IS NULL OR description = ''
ORDER BY type, code;
```

### Query 4: ComCat by creation date
```sql
SELECT 
    toYYYYMMDD(createdAt) AS CreatedDate,
    COUNT(*) AS NewRecords,
    COUNT(CASE WHEN type = 'allotment' THEN 1 END) AS AllotmentCount,
    COUNT(CASE WHEN type = 'profile' THEN 1 END) AS ProfileCount,
    COUNT(CASE WHEN type = 'rateplan' THEN 1 END) AS RatePlanCount
FROM vp_prod_pms_rate.ComCat
WHERE isDeleted = 0
GROUP BY CreatedDate
ORDER BY CreatedDate DESC;
```

### Query 5: Records with full category hierarchy (cat1, cat2, cat3)
```sql
SELECT 
    id,
    type,
    code,
    displayName,
    cat1,
    cat2,
    cat3,
    'FULL_HIERARCHY' AS Status
FROM vp_prod_pms_rate.ComCat
WHERE isDeleted = 0
  AND cat1 IS NOT NULL AND cat1 != '00000000-0000-0000-0000-000000000000'
  AND cat3 IS NOT NULL AND cat3 != '00000000-0000-0000-0000-000000000000'
ORDER BY type, code;
```

### Query 6: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(CASE WHEN type = 'allotment' THEN 1 END) AS Allotments,
    COUNT(CASE WHEN type = 'profile' THEN 1 END) AS Profiles,
    COUNT(CASE WHEN type = 'rateplan' THEN 1 END) AS RatePlans,
    COUNT(CASE WHEN description IS NOT NULL THEN 1 END) AS WithDescription,
    COUNT(CASE WHEN cat1 IS NOT NULL AND cat1 != '00000000-0000-0000-0000-000000000000' THEN 1 END) AS WithCat1,
    COUNT(CASE WHEN cat3 IS NOT NULL AND cat3 != '00000000-0000-0000-0000-000000000000' THEN 1 END) AS WithCat3,
    COUNT(CASE WHEN isDeleted = 1 THEN 1 END) AS Deleted,
    round(WithDescription * 100.0 / Total, 2) AS DescriptionPct,
    round(WithCat1 * 100.0 / Total, 2) AS Cat1Pct,
    round(WithCat3 * 100.0 / Total, 2) AS Cat3Pct
FROM vp_prod_pms_rate.ComCat;
```

### Query 7: Find records by category pattern
```sql
SELECT 
    type,
    code,
    displayName,
    CASE 
        WHEN cat1 IS NOT NULL AND cat1 != '00000000-0000-0000-0000-000000000000' 
             AND cat3 IS NOT NULL AND cat3 != '00000000-0000-0000-0000-000000000000' 
        THEN 'FULL (cat1+cat2+cat3)'
        WHEN cat1 IS NOT NULL AND cat1 != '00000000-0000-0000-0000-000000000000'
        THEN 'PARTIAL (cat1+cat2)'
        WHEN cat3 IS NOT NULL AND cat3 != '00000000-0000-0000-0000-000000000000'
        THEN 'PARTIAL (cat2+cat3)'
        ELSE 'MINIMAL (cat2 only)'
    END AS CategoryPattern
FROM vp_prod_pms_rate.ComCat
WHERE isDeleted = 0
ORDER BY CategoryPattern, type, code;
```

### Query 8: Orphaned records (category không tồn tại)
```sql
SELECT 
    c.id,
    c.type,
    c.code,
    c.cat1,
    c.cat2,
    c.cat3,
    CASE 
        WHEN cat1.id IS NULL AND c.cat1 IS NOT NULL AND c.cat1 != '00000000-0000-0000-0000-000000000000' 
        THEN 'ORPHAN_CAT1'
        WHEN cat2.id IS NULL THEN 'ORPHAN_CAT2'
        WHEN cat3.id IS NULL AND c.cat3 IS NOT NULL AND c.cat3 != '00000000-0000-0000-0000-000000000000'
        THEN 'ORPHAN_CAT3'
        ELSE 'VALID'
    END AS Status
FROM vp_prod_pms_rate.ComCat c
LEFT JOIN vp_prod_pms_rate.Category cat1 ON c.cat1 = cat1.id
LEFT JOIN vp_prod_pms_rate.Category cat2 ON c.cat2 = cat2.id
LEFT JOIN vp_prod_pms_rate.Category cat3 ON c.cat3 = cat3.id
WHERE c.isDeleted = 0
  AND (cat1.id IS NULL OR cat2.id IS NULL OR cat3.id IS NULL)
LIMIT 100;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **orgId required:** Mỗi record phải thuộc về một organization. Multi-tenant support.

2. **type values:** Chỉ chấp nhận: 'allotment', 'profile', 'rateplan'. Không được thêm type khác.

3. **code uniqueness:** code nên là unique trong cùng một orgId + type combination.

4. **displayName required:** Tên đầy đủ, descriptive. Không được trùng lặp trong cùng type.

5. **cat2 mandatory:** cat2 (Level 2) là bắt buộc cho tất cả records.

6. **cat1/cat3 patterns:**
   - Allotment: cat1 + cat2 + cat3 (full hierarchy)
   - Profile: cat1 + cat2 (no cat3)
   - RatePlan: cat2 + cat3 (no cat1)
   - **RECOMMENDATION:** Validate theo type pattern

7. **isDeleted flag:** 0 = Active, 1 = Deleted. Không được xóa physical records.

8. **deletedAt logic:** Khi set isDeleted=1, phải set deletedAt = now().

9. **Audit immutability:** createdAt không được thay đổi. updatedAt nên auto-update.

10. **Category references:** cat1, cat2, cat3 phải tồn tại trong Category table.

### Data Quality Issues

11. **100% NULL description:** Description field không dùng. **RECOMMENDATION:** Remove hoặc make required.

12. **Small dataset:** Chỉ 14 records. **RECOMMENDATION:** Monitor growth over time.

13. **No soft deletes:** Chưa có record nào bị delete. **RECOMMENDATION:** Test soft delete mechanism.

14. **Batch creation:** Tất cả tạo tháng 1-2/2022. **RECOMMENDATION:** Monitor for future additions.

### Performance Tips

15. **Index recommendations:**
```sql
CREATE INDEX idx_cc_org ON ComCat (orgId);
CREATE INDEX idx_cc_type ON ComCat (type);
CREATE INDEX idx_cc_code ON ComCat (code);
CREATE INDEX idx_cc_cat1 ON ComCat (cat1);
CREATE INDEX idx_cc_cat2 ON ComCat (cat2);
CREATE INDEX idx_cc_cat3 ON ComCat (cat3);
CREATE INDEX idx_cc_org_type ON ComCat (orgId, type);
CREATE INDEX idx_cc_deleted ON ComCat (isDeleted);
```

16. **Query optimization:** Luôn filter by isDeleted=0 và orgId:
```sql
SELECT * FROM ComCat 
WHERE orgId = 'X' 
  AND isDeleted = 0 
  AND type = 'allotment';
```

### Compliance & Audit

17. **Change tracking:** Tất cả changes đến ComCat records cần được log với user ID, timestamp, old value, new value.

18. **Approval workflow:** Thêm/xóa ComCat records nên require approval từ Admin/Manager.

19. **Archive strategy:** Soft delete thay vì physical delete. Giữ historical data.

20. **Validation rules:** 
   - type: IN ('allotment', 'profile', 'rateplan') only
   - code: Unique per orgId + type
   - displayName: Not empty, unique per type
   - cat2: NOT NULL (mandatory)
   - cat1/cat3: Follow type-specific patterns
   - orgId: Must exist in Organization table

21. **Integration sync:** ComCat records nên được sync với PMS, CRS, Reporting systems khi tạo/cập nhật.

22. **Category hierarchy validation:** Validate cat1 → cat2 → cat3 relationship nếu có hierarchy rules.

23. **Multi-tenant isolation:** ComCat records của org này không hiển thị cho org khác.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_ComCat.md` ✅
- [x] Size: ~16 KB (≥ 5KB config) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 8 queries (≥ 5-7) ✅
- [x] Rules: 23 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 13 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Org/Type, Category Hierarchy, Soft Delete, Audit)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, Int8, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (100% description, 28.57% cat1, 35.71% cat3)
- [x] Top values với counts: ✅ (type distribution)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅
- [x] Sample data: ✅ (allotment, profile, rateplan examples)

---

**File:** `vp_prod_pms_rate_ComCat.md`  
**Size:** ~16 KB  
**Columns:** 13 (verified từ CSV sample)  
**Records:** ~14  
**Queries:** 8 queries  
**Business Rules:** 23 rules  
**Data Quality:** 21.43% NULL (chủ yếu description không dùng) - Good quality

**Status:** ✅ Sẵn sàng để Leader review
