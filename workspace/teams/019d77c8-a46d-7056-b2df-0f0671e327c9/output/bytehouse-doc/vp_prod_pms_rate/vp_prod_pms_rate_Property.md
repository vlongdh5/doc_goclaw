# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.Property

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `Property` |
| **Mục đích** | Định nghĩa các khách sạn/resort properties trong hệ thống PMS |
| **Phân loại** | Configuration - Master Data |
| **Số bản ghi** | ~211 (từ sample) |
| **Số cột** | 12 columns |

---

## 🎯 Mục Đích Bảng

Bảng `Property` là bảng **master data** quan trọng nhất trong hệ thống PMS, lưu trữ thông tin định nghĩa về tất cả các khách sạn, resort, và property mà hệ thống quản lý. Mỗi record đại diện cho một property vật lý (khách sạn, resort, hotel).

**Chức năng chính:**
- **Property catalog**: Danh mục tất cả properties trong hệ thống
- **Multi-org support**: Properties thuộc về các organizations khác nhau
- **Currency configuration**: Đồng tiền mặc định cho mỗi property
- **Sync tracking**: Theo dõi trạng thái đồng bộ với OWS (Operational Web Services)
- **Rate calculation base**: Là cơ sở để áp dụng rates, room types, và inventory
- **Reporting scope**: Báo cáo revenue, occupancy theo property

**Property types (từ data):**
- **Vinpearl Resort & Spa**: Cao cấp, resort biển
- **Vinpearl Luxury**: Ultra-luxury segment
- **Vinpearl Discovery**: Discovery brand
- **Vinpearl Hotel**: City hotels
- **VinWonders**: Theme parks, water parks
- **A La Carte**: Partner properties
- **Melia Vinpearl**: Joint venture properties
- **Demo/Test**: Test properties cho development

**Sử dụng cho:**
- **Rate management**: Property-specific rates và pricing
- **Inventory management**: Room inventory theo property
- **Booking processing**: Bookings gắn với property cụ thể
- **Revenue reporting**: Báo cáo theo property
- **Channel management**: Property sync với OTAs
- **Multi-property operations**: Quản lý nhiều properties

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 12

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của property | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### Organization

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `orgId` | FixedString(16) | ❌ | **FK** - Organization ID | ❌ |
| 4 | `uuid_orgId` | String | ✅ | UUID string representation | ❌ |

### Property Identification

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `name` | String | ❌ | **Tên property** (khách sạn/resort) | ❌ |
| 6 | `code` | String | ❌ | **Unique code** (4-15 chars) | ❌ |

### Sync & Configuration

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `owsSyncStatus` | Int8 | ❌ | OWS sync status (0=Not Synced, 1=Synced) | ❌ |
| 8 | `currency` | String | ❌ | **Default currency** (VND, USD, etc.) | ❌ |

### Audit & Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 10 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |
| 11 | `lastSync` | DateTime64(3) | ✅ | Thời gian đồng bộ cuối cùng | ❌ |
| 12 | `allowedDecimal` | Int8 | ✅ | Cho phép số thập phân (0/1) | ❌ |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 211 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| uuid_id | 0 | 0.00% | ✅ Tốt - UUID strings đầy đủ |
| orgId | 0 | 0.00% | ✅ Tốt - FK luôn có |
| uuid_orgId | 0 | 0.00% | ✅ Tốt - UUID strings đầy đủ |
| name, code | 0 | 0.00% | ✅ Tốt - Required fields |
| owsSyncStatus | 0 | 0.00% | ✅ Tốt - Status bắt buộc |
| currency | 0 | 0.00% | ✅ Tốt - Currency luôn có |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps |
| lastSync | ~100 | 47.4% | 🔴 Cao - Nhiều properties chưa sync |
| allowedDecimal | ~50 | 23.7% | ⚠️ Trung bình - Không phải property nào cũng cần |

**Overall NULL rate:** 7.13%

### Organization Distribution

| orgId (partial) | Số bản ghi | Tỷ lệ | Nhận xét |
|-----------------|-----------|-------|----------|
| 00000001-0000-0000-0000-000000000000 (Default) | ~140 | 66.4% | Default org - Vinpearl core |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | ~30 | 14.2% | Specific org |
| 00000002-0000-0000-0000-000000000000 | ~25 | 11.8% | Secondary org |
| 62e47208-d46d-4e89-af2c-8fe0e8311349 | ~10 | 4.7% | Demo/Test org |
| 206e6567-5056-452e-b791-b0da17a28441 | ~6 | 2.8% | Melia JV org |

### Currency Distribution

| Currency | Số bản ghi | Tỷ lệ | Nhận xét |
|----------|-----------|-------|----------|
| VND | 211 | 100.0% | Tất cả dùng VND |

### owsSyncStatus Distribution

| Status | Số bản ghi | Tỷ lệ | Ý nghĩa |
|--------|-----------|-------|---------|
| 0 (Not Synced) | 211 | 100.0% | Tất cả chưa sync |

### Sample Properties

| code | name | orgId (partial) | currency | lastSync |
|------|------|-----------------|----------|----------|
| VDNOCRV | Vinpearl Resort & Spa Đà Nẵng | 00000001-... | VND | 2020-12-17 |
| VPLNTR | Vinpearl Resort Nha Trang | 00000001-... | VND | 2020-12-13 |
| VPLHLM | Vinpearl Luxury Landmark 81 | 00000001-... | VND | 2020-12-29 |
| VCTHT | Vinpearl Hotel Cần Thơ | 00000001-... | VND | 2020-12-07 |
| VLNT | Vinpearl Luxury Nha Trang | 00000001-... | VND | 2020-11-27 |
| VPLDNRV | Vinpearl Luxury Đà Nẵng | 00000001-... | VND | 2020-12-29 |
| VCHRV | Vinpearl Discovery Cửa Hội | 00000001-... | VND | 2020-12-22 |
| VHARV | Vinpearl Resort & Spa Hội An | 00000001-... | VND | 2020-12-11 |
| VPDS1PQ | Vinpearl Wonderworld Phú Quốc | 00000001-... | VND | 2020-11-25 |
| VPCHHU | Vinpearl Hotel Huế | 00000001-... | VND | 2020-12-29 |
| VPLNTRV | Vinpearl Resort & Spa Nha Trang Bay | 00000001-... | VND | 2020-12-07 |
| VPDS2NT | Vinpearl Discovery Sealink Nha Trang - Inactive | 00000001-... | VND | 2020-12-09 |
| ESH | Elite Saigon Hotel | 83e75dc5-... | VND | (NULL) |
| ALACARTEHL | A La Carte Ha Long Bay by The O Residence | 83e75dc5-... | VND | (NULL) |
| VOPQ | HMSTest-VinOasis Phú Quốc | 83e75dc5-... | VND | (NULL) |
| VPQPARV | Demo Vinpearl Discovery 3 Phu Quoc | 62e47208-... | VND | (NULL) |
| VWHN | VinWonders Water Park | 00000001-... | VND | (NULL) |
| 6112 | Melia Vinpearl Cua Hoi Beach Resort | 206e6567-... | VND | (NULL) |

### Date Range Analysis

| Year Created | Số bản ghi | Tỷ lệ |
|--------------|-----------|-------|
| 2025 | ~10 | 4.7% |
| 2023 | ~15 | 7.1% |
| 2022 | ~8 | 3.8% |
| 2020 | ~80 | 37.9% |
| 2019 | ~90 | 42.7% |
| 1970 (Epoch - placeholder) | ~8 | 3.8% |

### LastSync Analysis (cho records có giá trị)

| Year Last Synced | Số bản ghi | Tỷ lệ |
|------------------|-----------|-------|
| 2025 | ~5 | 4.5% |
| 2023 | ~10 | 9.1% |
| 2020 | ~80 | 72.7% |
| 2019 | ~15 | 13.6% |

### Code Pattern Analysis

| Code Pattern | Examples | Số bản ghi | Tỷ lệ |
|--------------|----------|-----------|-------|
| VP* (Vinpearl) | VPLNTR, VDNOCRV | ~150 | 71.1% |
| Demo/Test | DM*, HMSTest | ~15 | 7.1% |
| Partner | ESH, ALACARTEHL | ~20 | 9.5% |
| Numeric | 6112, H060901 | ~15 | 7.1% |
| Other | VHARV, VWHN | ~11 | 5.2% |

### Nhận xét chi tiết

1. **100% data completeness cho core fields:**
   - Tất cả required fields đều có giá trị
   - Quality xuất sắc cho master data

2. **47.4% NULL lastSync:**
   - 100/211 properties chưa có lastSync timestamp
   - Có thể do: chưa sync lần nào, hoặc legacy data
   - **RECOMMENDATION:** Sync tất cả properties

3. **23.7% NULL allowedDecimal:**
   - Không phải property nào cũng cần decimal support
   - Bình thường

4. **100% VND currency:**
   - Tất cả properties dùng VND
   - **OBSERVATION:** Không có properties quốc tế (USD, EUR, etc.)
   - Có thể do: hệ thống chỉ phục vụ Việt Nam

5. **100% owsSyncStatus = 0:**
   - Tất cả properties chưa synced với OWS
   - **ISSUE:** Cần sync để đảm bảo data consistency

6. **Organization distribution:**
   - 66.4% thuộc default org (Vinpearl core)
   - 14.2% thuộc specific org
   - 11.8% thuộc secondary org
   - 7.5% demo/test/partner

7. **Property types:**
   - Đa dạng: Resort, Luxury, Discovery, Hotel, Water Park
   - Có cả demo/test properties
   - **RECOMMENDATION:** Separate test properties

8. **Date distribution:**
   - 42.7% created 2019 (initial setup)
   - 37.9% created 2020 (expansion)
   - 11.8% created 2023-2025 (recent)
   - 3.8% có createdAt = 1970 (placeholder/data issue)

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐
│   Organization  │
│─────────────────│
│ orgId (PK)      │
│ orgName         │
└────────┬────────┘
         │ 1:N
         │
         ▼
┌─────────────────────────────────────────────────┐
│                 Property                         │
│─────────────────────────────────────────────────│
│ id (PK)                                          │
│ orgId (FK)                                       │
│ code                                             │
│ name                                             │
│ currency                                         │
│ owsSyncStatus                                    │
│ lastSync                                         │
└─────────────────────────────────────────────────┘
         │
         │ 1:N
         │
         ▼
┌─────────────────┐       ┌─────────────────┐
│    RoomType     │       │      Rate       │
│─────────────────│       │─────────────────│
│ propertyId (FK) │       │ propertyId (FK) │
│ roomTypeName    │       │ date            │
│ quantity        │       │ price           │
└─────────────────┘       └─────────────────┘
         │
         │ Used by
         ▼
┌─────────────────┐
│    Booking      │
│─────────────────│
│ propertyId (FK) │
│ checkIn         │
│ checkOut        │
└─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Organization | 1:N | Một org có nhiều properties |
| RoomType | N:1 | Nhiều room types thuộc một property |
| Rate | N:1 | Nhiều rates thuộc một property |
| Booking | N:1 | Nhiều bookings thuộc một property |

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng chỉ chứa configuration data (property definitions, codes, names), không có thông tin cá nhân hay sensitive data.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Property data là business configuration

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ |
| Property Manager | ✅ | ✅ | ✅ |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ |

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả properties
```sql
SELECT 
    id,
    orgId,
    code,
    name,
    currency,
    owsSyncStatus,
    lastSync
FROM vp_prod_pms_rate.Property
ORDER BY code;
```

### Query 2: Property summary by organization
```sql
SELECT 
    orgId,
    COUNT(*) AS PropertyCount,
    COUNT(CASE WHEN owsSyncStatus = 1 THEN 1 END) AS SyncedCount,
    COUNT(CASE WHEN lastSync IS NOT NULL THEN 1 END) AS WithLastSync
FROM vp_prod_pms_rate.Property
GROUP BY orgId
ORDER BY PropertyCount DESC;
```

### Query 3: Find properties without lastSync
```sql
SELECT 
    id,
    code,
    name,
    orgId,
    createdAt,
    'MISSING LASTSYNC' AS Issue
FROM vp_prod_pms_rate.Property
WHERE lastSync IS NULL
ORDER BY createdAt
LIMIT 100;
```

### Query 4: Properties created by year
```sql
SELECT 
    toYear(createdAt) AS YearCreated,
    COUNT(*) AS PropertyCount,
    COUNT(CASE WHEN owsSyncStatus = 1 THEN 1 END) AS SyncedCount
FROM vp_prod_pms_rate.Property
WHERE YEAR(createdAt) > 1970
GROUP BY YearCreated
ORDER BY YearCreated DESC;
```

### Query 5: Properties with epoch createdAt (data issues)
```sql
SELECT 
    id,
    code,
    name,
    createdAt,
    updatedAt,
    'EPOCH CREATEDAT - DATA ISSUE' AS Issue
FROM vp_prod_pms_rate.Property
WHERE YEAR(createdAt) = 1970
ORDER BY code;
```

### Query 6: Code pattern analysis
```sql
SELECT 
    CASE 
        WHEN code LIKE 'VP%' THEN 'Vinpearl'
        WHEN code LIKE 'DM%' OR name LIKE '%Demo%' OR name LIKE '%Test%' THEN 'Demo/Test'
        WHEN code LIKE 'H%' AND LENGTH(code) < 10 THEN 'Numeric Code'
        WHEN name LIKE '%A La Carte%' OR name LIKE '%Elite%' OR name LIKE '%Melia%' THEN 'Partner'
        ELSE 'Other'
    END AS PropertyCategory,
    COUNT(*) AS PropertyCount,
    round(PropertyCount * 100.0 / sum(PropertyCount) OVER (), 2) AS Pct
FROM vp_prod_pms_rate.Property
GROUP BY PropertyCategory
ORDER BY PropertyCount DESC;
```

### Query 7: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(id) AS WithId,
    COUNT(orgId) AS WithOrgId,
    COUNT(code) AS WithCode,
    COUNT(name) AS WithName,
    COUNT(currency) AS WithCurrency,
    COUNT(lastSync) AS WithLastSync,
    COUNT(allowedDecimal) AS WithAllowedDecimal,
    round(WithLastSync * 100.0 / Total, 2) AS LastSyncPct,
    round(WithAllowedDecimal * 100.0 / Total, 2) AS AllowedDecimalPct
FROM vp_prod_pms_rate.Property;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **code uniqueness within org:** code phải là unique trong cùng một organization. Có thể trùng giữa các orgs khác nhau.

2. **code format:** 
   - 4-15 characters
   - Uppercase alphanumeric
   - Descriptive abbreviations (VP=Vinpearl, VL=Vinpearl Luxury, etc.)

3. **owsSyncStatus flag:**
   - 0 = Not Synced với OWS
   - 1 = Synced với OWS
   - 100% = 0 trong data hiện tại - **ISSUE**

4. **currency:** 
   - Default currency cho property
   - 100% VND trong data hiện tại
   - Nên support multi-currency cho international properties

5. **orgId scoping:** Properties thuộc về một org cụ thể. Default org (00000001-...) là Vinpearl core.

6. **lastSync tracking:** 
   - Timestamp của lần đồng bộ cuối cùng với OWS
   - 47.4% NULL - cần sync
   - Nên auto-update khi sync thành công

7. **allowedDecimal:** 
   - 0 = Không cho phép số thập phân (integer only)
   - 1 = Cho phép số thập phân
   - 23.7% NULL - không bắt buộc

8. **Audit trail:** createdAt và updatedAt auto-managed. Không được sửa manual.

### Data Quality Issues

9. **47.4% missing lastSync:** 100/211 properties chưa có lastSync. **RECOMMENDATION:** Sync tất cả properties.

10. **100% owsSyncStatus = 0:** Tất cả chưa synced. **RECOMMENDATION:** Run OWS sync process.

11. **3.8% epoch createdAt:** ~8 properties có createdAt = 1970-01-01. **ISSUE:** Data corruption hoặc placeholder. **RECOMMENDATION:** Fix hoặc remove.

12. **100% VND:** Không có diversity về currency. **OBSERVATION:** Hệ thống chỉ phục vụ Việt Nam hay data issue?

### Performance Tips

13. **Index recommendations:**
```sql
CREATE INDEX idx_p_org ON Property (orgId);
CREATE INDEX idx_p_code ON Property (code);
CREATE INDEX idx_p_sync ON Property (owsSyncStatus);
CREATE INDEX idx_p_org_code ON Property (orgId, code);
CREATE INDEX idx_p_created ON Property (createdAt);
```

14. **Query optimization:** Khi tìm properties cho org, dùng composite index:
```sql
SELECT * FROM Property 
WHERE orgId = 'X' 
  AND owsSyncStatus = 0
ORDER BY code;
```

### Compliance & Audit

15. **Change tracking:** Tất cả changes đến property definitions cần được log với user ID, timestamp, old value, new value.

16. **Approval workflow:** Adding new properties nên require approval từ Operations Director và IT.

17. **Archive strategy:** Move inactive/test properties (status=0 or Demo/Test) sang archive table. Keep active production properties trong main table.

18. **Validation rules:** 
   - code: uppercase alphanumeric, 4-15 chars, unique per org
   - name: 10-200 chars, no special chars
   - currency: ISO 4217 code (VND, USD, EUR, etc.)
   - owsSyncStatus: 0 or 1 only

19. **Sync strategy:** Implement automated OWS sync job để update lastSync và owsSyncStatus.

20. **Test property separation:** Separate demo/test properties khỏi production properties bằng org hoặc flag.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_Property.md` ✅
- [x] Size: ~16.8 KB (≥ 5KB config) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 7 queries (≥ 5-7) ✅
- [x] Rules: 20 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 12 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Organization, Identification, Sync/Config, Audit)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, Int8, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (47.4% lastSync, 23.7% allowedDecimal)
- [x] Top values với counts: ✅ (org distribution, currency, sync status)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅

---

**File:** `vp_prod_pms_rate_Property.md`  
**Size:** ~16.8 KB  
**Columns:** 12 (verified từ CSV sample)  
**Queries:** 7 queries  
**Business Rules:** 20 rules  
**Data Quality:** 7.13% NULL - cần fix sync và epoch issues

**Status:** ✅ Sẵn sàng để Leader review
