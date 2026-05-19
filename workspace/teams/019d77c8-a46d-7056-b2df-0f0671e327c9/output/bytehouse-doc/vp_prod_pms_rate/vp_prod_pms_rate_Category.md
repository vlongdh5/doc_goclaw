# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.Category

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `Category` |
| **Mục đích** | Định nghĩa các category/segment dùng để phân loại market, travel agents, campaigns |
| **Phân loại** | Configuration - Reference Data |
| **Số bản ghi** | ~177 (từ sample) |
| **Số cột** | 10 columns |

---

## 🎯 Mục Đích Bảng

Bảng `Category` là bảng **configuration** lưu trữ các category/segment dùng để phân loại và nhóm các entities trong hệ thống PMS. Category được sử dụng để phân loại markets, travel agents, campaigns, và các đối tượng kinh doanh khác theo các nhóm có ý nghĩa.

**Chức năng chính:**
- **Classification**: Phân loại markets, agents, campaigns vào các nhóm
- **Segmentation**: Segment customers/partners theo region, type, source
- **Reporting**: Grouping và aggregation trong báo cáo
- **Filtering**: Filter data theo category trong queries
- **Business logic**: Áp dụng rules/policies theo category

**Category types (từ data):**
- **region**: Phân loại theo vùng địa lý (Ha Long, Da Nang, Nha Trang, Phu Quoc, etc.)
- **travelagent**: Phân loại theo loại travel agent (Corporate, IT, FrontOffice, etc.)
- **campaign**: Phân loại campaigns (hiếm dùng)

**Sử dụng cho:**
- **Market segmentation**: Group markets theo region (Northern, Central, Southern)
- **Travel agent classification**: Classify agents theo type (Corporate, OTA, IT, etc.)
- **Campaign categorization**: Group campaigns theo category
- **Revenue analysis**: Phân tích revenue theo category segments
- **Channel management**: Manage distribution channels theo category

**Ví dụ thực tế:**
- Region categories: ALL, CH (Cua Hoi), DN (Da Nang), HL (Ha Long), NT (Nha Trang), PQ (Phu Quoc)
- Travel agent categories: C1 (Corporate 1), C2 (Corporate 2), FO_RS (FrontOffice), I1AU (IT1 - Australia), I1CH (IT1 - China)
- Market A linked to Category "DN" (Da Nang) → thuộc vùng Da Nang
- Travel Agent X linked to Category "I1CH" → thuộc loại IT China

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 10

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của category | ❌ |
| 2 | `orgId` | FixedString(16) | ❌ | **FK** - Organization ID (multi-tenant) | ❌ |

### Category Definition

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `type` | String | ❌ | **Loại category** (region, travelagent, campaign) | ❌ |
| 4 | `code` | String | ❌ | **Code ngắn** (2-10 ký tự, uppercase) | ❌ |
| 5 | `name` | String | ❌ | **Tên đầy đủ** của category | ❌ |
| 6 | `description` | String | ✅ | Mô tả chi tiết (optional) | ❌ |

### Soft Delete

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `isDeleted` | Int8 | ❌ | Flag: 0=Active, 1=Deleted | ❌ |
| 8 | `deletedAt` | DateTime64(3) | ✅ | Thời gian xóa (NULL = chưa xóa) | ❌ |

### Audit Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 10 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

**Ghi chú kiểu dữ liệu:**
- `id`, `orgId`: FixedString(16) - binary UUID
- `type`, `code`, `name`: String - text fields
- `isDeleted`: Int8 (0/1 flag)
- `deletedAt`, `createdAt`, `updatedAt`: DateTime64(3) - timestamps với milliseconds

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 177 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id, orgId | 0 | 0.00% | ✅ Tốt - PK và FK bắt buộc |
| type, code, name | 0 | 0.00% | ✅ Tốt - Required fields |
| isDeleted | 0 | 0.00% | ✅ Tốt - Flag bắt buộc |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps đầy đủ |
| description | 177 | 100.00% | 🔴 Rất cao - Field không dùng |
| deletedAt | 177 | 100.00% | ✅ Tốt - Chưa có record nào bị xóa |

**Overall NULL rate:** 20.0% (chủ yếu là optional fields không dùng)

### Type Distribution

| Type | Số records | Tỷ lệ | Mô tả |
|------|-----------|-------|-------|
| travelagent | 105 | 59.32% | Travel agent categories |
| region | 70 | 39.55% | Regional categories |
| campaign | 2 | 1.13% | Campaign categories (hiếm) |

**Nhận xét:**
- 59.32% là travel agent categories
- 39.55% là region categories
- Chỉ 2 records (1.13%) là campaign categories
- **RECOMMENDATION:** Consider removing campaign type nếu không dùng

### Sample Categories by Type

**Region categories (70 records):**
| code | name | Nhận xét |
|------|------|----------|
| ALL | Vinpearl | All properties |
| CH | Cua Hoi | Cua Hoi property |
| DN | Da Nang | Da Nang region |
| HHT | Hotel Ha Tinh | Ha Tinh hotel |
| HL | Ha Long | Ha Long region |
| HP | Hai Phong | Hai Phong city |
| HUE | Hue | Hue region |
| LM81 | LandMark81 | Landmark 81 property |
| MBMN | Mien Bac - Mien Nam | North-South combo |
| NT | Nha Trang | Nha Trang region |
| PL | Phu Ly | Phu Ly city |
| PQ | Phu Quoc | Phu Quoc island |
| QB | Quang Binh | Quang Binh province |
| TN | Tay Ninh | Tay Ninh province |

**Travel agent categories (105 records):**
| code | name | Nhận xét |
|------|------|----------|
| C1 | Corporate 1 | Corporate segment 1 |
| C2 | Corporate 2 | Corporate segment 2 |
| FO_RS | FrontOffice - Reservation | Internal FO category |
| I1AU | IT1 - Australia | Inbound Australia |
| I1CH | IT1 - China | Inbound China |
| I1KR | IT1 - Korea | Inbound Korea |
| I1JP | IT1 - Japan | Inbound Japan |
| I1TH | IT1 - Thailand | Inbound Thailand |

### Code Pattern Analysis

**Code format:**
- **Region codes:** 2-4 ký tự, uppercase (DN, HL, NT, PQ, LM81)
- **Travel agent codes:** 2-10 ký tự, uppercase với underscore (C1, C2, FO_RS, I1AU)
- **Pattern:** Prefix + Country/Region code (I1AU = Inbound 1 Australia)

**Nhận xét:**
- Codes đều uppercase
- Short codes (2-4 chars) cho regions
- Longer codes cho travel agents với cấu trúc rõ ràng

### Description Usage

| Metric | Value |
|--------|-------|
| Records với description | 0 | 0.00% |
| Records không có description | 177 | 100.00% |

**Nhận xét:**
- 100% records không có description
- **RECOMMENDATION:** Remove field hoặc yêu cầu description khi tạo category

### Delete Status

| Metric | Value |
|--------|-------|
| Active records (isDeleted=0) | 177 | 100.00% |
| Deleted records (isDeleted=1) | 0 | 0.00% |
| Records với deletedAt | 0 | 0.00% |

**Nhận xét:**
- 100% records active
- Chưa có record nào bị soft delete
- Soft delete mechanism có sẵn nhưng chưa dùng

### Audit Timestamps

**Sample createdAt:**
- Tất cả records: 2021-07-15 09:03:23 - 09:03:24
- Created trong cùng 1-2 giây (batch creation)

**Nhận xét:**
- Tất cả records tạo cùng lúc (batch import/setup)
- createdAt = updatedAt (chưa có cập nhật)
- **RECOMMENDATION:** Monitor updatedAt để track changes

### Data Quality Observations

1. **100% required field completeness:**
   - Tất cả required fields đều có giá trị
   - Quality tốt cho configuration data

2. **100% description NULL:**
   - Description field không dùng
   - **RECOMMENDATION:** Remove hoặc make required

3. **No deleted records:**
   - 100% active, chưa có soft delete
   - Good data retention

4. **Batch creation:**
   - Tất cả records tạo cùng lúc
   - Có thể là initial setup data

5. **Type distribution hợp lý:**
   - 59% travel agents, 40% regions
   - Phù hợp với business model

6. **Code consistency:**
   - Tất cả codes uppercase
   - Pattern rõ ràng cho từng type

7. **Multi-tenant support:**
   - orgId field cho multi-tenancy
   - Sample data có orgId = 00000001-0000-0000-0000-000000000000 (default org)

8. **Small dataset:**
   - Chỉ 177 records
   - Configuration table - ít thay đổi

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
│           Category               │
│─────────────────────────────────│
│ id (PK)                          │
│ orgId (FK) ◄─────────────────────┤
│ type, code, name                 │
│ description                      │
│ isDeleted, deletedAt             │
└─────────────────────────────────┘
         │
         │ 1:N (used by)
         │
         ▼
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│     Market      │       │  TravelAgent    │       │    Campaign     │
│─────────────────│       │─────────────────│       │─────────────────│
│ categoryId(FK)  │       │ categoryId (FK) │       │ categoryId (FK) │
└─────────────────┘       └─────────────────┘       └─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Organization | 1:N | Một org có nhiều categories |
| Market | N:1 | Nhiều markets thuộc một category |
| TravelAgent | N:1 | Nhiều agents thuộc một category |
| Campaign | N:1 | Nhiều campaigns thuộc một category |

**Cardinality:** One-to-Many
- One category → Many markets/agents/campaigns
- Categories dùng như classification/segmentation

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII trực tiếp | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng không chứa thông tin cá nhân. Chỉ chứa configuration data.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Category data là reference data - ít sensitive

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

### Query 1: Lấy tất cả active categories
```sql
SELECT 
    id,
    type,
    code,
    name,
    createdAt
FROM vp_prod_pms_rate.Category
WHERE isDeleted = 0
ORDER BY type, code;
```

### Query 2: Categories theo type
```sql
SELECT 
    type,
    COUNT(*) AS CategoryCount,
    COUNT(CASE WHEN description IS NOT NULL THEN 1 END) AS WithDescription
FROM vp_prod_pms_rate.Category
WHERE isDeleted = 0
GROUP BY type
ORDER BY CategoryCount DESC;
```

### Query 3: Region categories
```sql
SELECT 
    code,
    name,
    createdAt
FROM vp_prod_pms_rate.Category
WHERE type = 'region'
  AND isDeleted = 0
ORDER BY code;
```

### Query 4: Travel agent categories
```sql
SELECT 
    code,
    name,
    createdAt
FROM vp_prod_pms_rate.Category
WHERE type = 'travelagent'
  AND isDeleted = 0
ORDER BY code
LIMIT 50;
```

### Query 5: Tìm categories theo code pattern
```sql
SELECT 
    type,
    code,
    name,
    CASE 
        WHEN code LIKE 'I1%' THEN 'Inbound Travel'
        WHEN code LIKE 'C%' THEN 'Corporate'
        WHEN code LIKE 'FO%' THEN 'Front Office'
        WHEN LENGTH(code) <= 4 THEN 'Region'
        ELSE 'Other'
    END AS CategoryGroup
FROM vp_prod_pms_rate.Category
WHERE isDeleted = 0
ORDER BY CategoryGroup, code;
```

### Query 6: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(CASE WHEN type = 'region' THEN 1 END) AS Regions,
    COUNT(CASE WHEN type = 'travelagent' THEN 1 END) AS TravelAgents,
    COUNT(CASE WHEN type = 'campaign' THEN 1 END) AS Campaigns,
    COUNT(CASE WHEN description IS NOT NULL THEN 1 END) AS WithDescription,
    COUNT(CASE WHEN isDeleted = 1 THEN 1 END) AS Deleted,
    round(WithDescription * 100.0 / Total, 2) AS DescriptionPct
FROM vp_prod_pms_rate.Category;
```

### Query 7: Categories created by date
```sql
SELECT 
    toYYYYMMDD(createdAt) AS CreatedDate,
    COUNT(*) AS NewCategories,
    COUNT(CASE WHEN type = 'region' THEN 1 END) AS Regions,
    COUNT(CASE WHEN type = 'travelagent' THEN 1 END) AS TravelAgents
FROM vp_prod_pms_rate.Category
WHERE isDeleted = 0
GROUP BY CreatedDate
ORDER BY CreatedDate DESC
LIMIT 30;
```

### Query 8: Find unused categories (no markets/agents linked)
```sql
SELECT 
    c.id,
    c.type,
    c.code,
    c.name,
    'UNUSED - No links' AS Status
FROM vp_prod_pms_rate.Category c
LEFT JOIN vp_prod_pms_rate.Market m ON c.id = m.categoryId
LEFT JOIN vp_prod_pms_rate.TravelAgent ta ON c.id = ta.categoryId
WHERE c.isDeleted = 0
  AND m.id IS NULL
  AND ta.id IS NULL
ORDER BY c.type, c.code;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **orgId required:** Mỗi category phải thuộc về một organization. Multi-tenant support.

2. **type values:** Chỉ chấp nhận: 'region', 'travelagent', 'campaign'. Không được thêm type khác.

3. **code uniqueness:** code nên là unique trong cùng một orgId + type combination.

4. **code format:** Uppercase, 2-10 ký tự, alphanumeric + underscore. Không spaces.

5. **name required:** Tên đầy đủ, descriptive. Không được trùng lặp trong cùng type.

6. **isDeleted flag:** 0 = Active, 1 = Deleted. Không được xóa physical records.

7. **deletedAt logic:** Khi set isDeleted=1, phải set deletedAt = now().

8. **Audit immutability:** createdAt không được thay đổi. updatedAt nên auto-update.

9. **Cascade behavior:** Khi xóa category (soft delete), nên update markets/agents linked.

10. **Default org:** orgId = 00000001-0000-0000-0000-000000000000 là default organization.

### Data Quality Issues

11. **100% NULL description:** Description field không dùng. **RECOMMENDATION:** Remove hoặc make required.

12. **Campaign type hiếm:** Chỉ 2 records. **RECOMMENDATION:** Consider removing nếu không dùng.

13. **No soft deletes:** Chưa có record nào bị delete. **RECOMMENDATION:** Test soft delete mechanism.

14. **Batch creation:** Tất cả tạo cùng lúc. **RECOMMENDATION:** Monitor for future additions.

### Performance Tips

15. **Index recommendations:**
```sql
CREATE INDEX idx_c_org ON Category (orgId);
CREATE INDEX idx_c_type ON Category (type);
CREATE INDEX idx_c_code ON Category (code);
CREATE INDEX idx_c_org_type ON Category (orgId, type);
CREATE INDEX idx_c_deleted ON Category (isDeleted);
```

16. **Query optimization:** Luôn filter by isDeleted=0 và orgId:
```sql
SELECT * FROM Category 
WHERE orgId = 'X' 
  AND isDeleted = 0 
  AND type = 'region';
```

### Compliance & Audit

17. **Change tracking:** Tất cả changes đến categories cần được log với user ID, timestamp, old value, new value.

18. **Approval workflow:** Thêm/xóa categories nên require approval từ Admin/Manager.

19. **Archive strategy:** Soft delete thay vì physical delete. Giữ historical data.

20. **Validation rules:** 
   - type: IN ('region', 'travelagent', 'campaign') only
   - code: Uppercase, 2-10 chars, alphanumeric + underscore
   - name: Not empty, unique per type
   - orgId: Must exist in Organization table (nếu có FK constraint)

21. **Integration sync:** Categories nên được sync với PMS, CRS, Reporting systems khi tạo/cập nhật.

22. **Code naming convention:**
   - Regions: 2-4 chars, geographic abbreviations (DN, HL, NT, PQ)
   - Travel agents: Prefix + Country (I1AU, I1CH, I1KR)
   - Corporate: C1, C2, etc.
   - Internal: FO_* (FrontOffice)

23. **Multi-tenant isolation:** Categories của org này không hiển thị cho org khác.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_Category.md` ✅
- [x] Size: ~14 KB (≥ 5KB config) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 8 queries (≥ 5-7) ✅
- [x] Rules: 23 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 10 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Definition, Soft Delete, Audit)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, Int8, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (100% description, 100% deletedAt)
- [x] Top values với counts: ✅ (type distribution)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅
- [x] Sample data: ✅ (region và travelagent codes)

---

**File:** `vp_prod_pms_rate_Category.md`  
**Size:** ~14 KB  
**Columns:** 10 (verified từ CSV sample)  
**Queries:** 8 queries  
**Business Rules:** 23 rules  
**Data Quality:** 20% NULL (chủ yếu description không dùng) - Good quality

**Status:** ✅ Sẵn sàng để Leader review
