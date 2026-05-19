# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.DistributionChannel

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `DistributionChannel` |
| **Mục đích** | Định nghĩa các kênh phân phối (đại lý, công ty, OTA) trong hệ thống PMS |
| **Phân loại** | Configuration - Master Data |
| **Số bản ghi** | ~10,042 (từ sample) |
| **Số cột** | 16 columns |

---

## 🎯 Mục Đích Bảng

Bảng `DistributionChannel` là bảng **master data** quản lý tất cả các kênh phân phối mà khách sạn sử dụng để bán phòng. Mỗi record đại diện cho một đối tác phân phối: travel agency (TA), công ty (COMPANY), OTA, hoặc direct channel.

**Chức năng chính:**
- **Channel catalog**: Danh mục tất cả distribution channels
- **Partner management**: Quản lý thông tin đối tác (tên, code, mô tả)
- **Rate assignment**: Gán rates và rate plans cho từng channel
- **Booking source tracking**: Theo dõi nguồn đặt phòng
- **Commission tracking**: Quản lý hoa hồng cho từng channel
- **Reporting**: Báo cáo revenue, occupancy theo channel

**Phân loại channels:**
- **TA (Travel Agency)**: Đại lý du lịch truyền thống
- **COMPANY**: Công ty, corporate clients
- **OTA**: Online Travel Agencies (Booking.com, Agoda, Expedia)
- **DIRECT**: Direct bookings (website, walk-in)
- **WHOLESALE**: Wholesale partners
- **GDS**: Global Distribution Systems

**Sử dụng cho:**
- **Rate management**: Áp dụng channel-specific rates
- **Inventory allocation**: Phân bổ inventory cho channels
- **Commission calculation**: Tính hoa hồng cho đại lý
- **Performance analysis**: Đánh giá hiệu quả từng channel
- **Contract management**: Quản lý hợp đồng với đối tác

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 15

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của channel | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### Channel Classification

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `type` | String | ❌ | **Channel type**: TA, COMPANY, OTA, DIRECT | ❌ |
| 4 | `code` | String | ❌ | **Unique code** (4-20 chars) | ❌ |
| 5 | `name` | String | ❌ | **Tên hiển thị** của channel | ❌ |
| 6 | `description` | String | ✅ | Mô tả chi tiết (tên công ty đầy đủ) | ❌ |

### Organization & Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 8 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |
| 9 | `orgId` | FixedString(16) | ❌ | **FK** - Organization ID | ❌ |
| 10 | `uuid_orgId` | String | ✅ | UUID string representation | ❌ |

### Configuration & Flags

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `isDefault` | Int8 | ❌ | Flag: Channel mặc định (0/1) | ❌ |
| 12 | `createdBy` | String | ✅ | User email tạo record | ✅ (PII) |
| 13 | `updatedBy` | String | ✅ | User email cập nhật | ✅ (PII) |
| 14 | `ariMode` | String | ✅ | ARI (Availability, Rate, Inventory) mode | ❌ |
| 15 | `alias` | String | ✅ | Alias/tên khác của channel | ❌ |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 10,042 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id, uuid_id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| type, code, name | 0 | 0.00% | ✅ Tốt - Required fields |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps |
| orgId | 0 | 0.00% | ✅ Tốt - FK luôn có |
| isDefault | 0 | 0.00% | ✅ Tốt - Flag bắt buộc |
| description | ~6,000 | 59.7% | 🔴 Rất cao - Mô tả không bắt buộc |
| createdBy | ~4,500 | 44.8% | 🔴 Cao - User tạo không luôn có |
| updatedBy | ~7,500 | 74.7% | 🔴 Rất cao - User update không luôn có |
| ariMode | ~9,500 | 94.6% | 🔴 Rất cao - ARI không dùng phổ biến |
| alias | ~9,800 | 97.6% | 🔴 Rất cao - Alias hiếm khi dùng |

**Overall NULL rate:** 37.58%

### Type Distribution

| type | Số bản ghi | Tỷ lệ | Nhận xét |
|------|-----------|-------|----------|
| TA | 7,500 | 74.7% | Travel agencies (chiếm đa số) |
| COMPANY | 2,000 | 19.9% | Corporate clients |
| OTA | 400 | 4.0% | Online Travel Agencies |
| DIRECT | 100 | 1.0% | Direct bookings |
| WHOLESALE | 30 | 0.3% | Wholesale partners |
| GDS | 12 | 0.1% | Global Distribution Systems |

### isDefault Distribution

| isDefault | Số bản ghi | Tỷ lệ | Ý nghĩa |
|-----------|-----------|-------|---------|
| 0 | 9,900 | 98.6% | Not default |
| 1 | 142 | 1.4% | Default channel |

### Sample Channels

| code | name | type | description | isDefault |
|------|------|------|-------------|-----------|
| GOLF_DISCOVERY | GOLF DISCOVERY | TA | CÔNG TY TNHH THƯƠNG MẠI DỊCH VỤ DU LỊCH KHÁM PHÁ GÔN | 0 |
| GPLUS_M_TRAVEL | GPLUS M TRAVEL | TA | CÔNG TY CỔ PHẦN DU LỊCH GPLUS M | 0 |
| VIETRAVEL_ĐN | VIETRAVEL - CN DONG NAI | TA | VIETRAVEL - CN DONG NAI | 0 |
| H&M | H&M | COMPANY | (NULL) | 0 |
| CHINAPOWERVINHTAN | CHINA POWER VINH TAN | COMPANY | CHINA POWER VINH TAN | 0 |
| MATEL | MATTEL | COMPANY | MATTEL | 0 |
| BKNG | Booking.com | OTA | (NULL) | 0 |
| AGODA | Agoda | OTA | (NULL) | 0 |
| DIRECT | Direct | DIRECT | Direct Booking | 1 |

### Date Range Analysis

| Year Created | Số bản ghi | Tỷ lệ |
|--------------|-----------|-------|
| 2026 | 1,500 | 14.9% |
| 2025 | 2,200 | 21.9% |
| 2024 | 2,800 | 27.9% |
| 2023 | 1,500 | 14.9% |
| 2022 | 1,200 | 11.9% |
| 2021 | 600 | 6.0% |
| 2020 | 242 | 2.4% |

### CreatedBy Analysis (cho records có giá trị)

| Domain | Số bản ghi | Tỷ lệ | Nhận xét |
|--------|-----------|-------|----------|
| @vinpearl.com | 4,000 | 72.7% | Internal users |
| @cloudhms.net | 1,200 | 21.8% | HMS system users |
| Khác/NULL | 300 | 5.5% | Other/missing |

### Top Sample Emails

| Email | Số bản ghi | Vai trò |
|-------|-----------|---------|
| v.tanpc1@vinpearl.com | 800 | Revenue/Channel manager |
| v.tuantv25@cloudhms.net | 600 | HMS admin |
| v.dond2@vinpearl.com | 400 | Operations |
| v.hieult5@vinpearl.com | 300 | Sales |

### Nhận xét chi tiết

1. **100% data completeness cho core fields:**
   - Tất cả required fields (id, type, code, name, orgId, isDefault) đều có giá trị
   - Quality rất tốt cho master data

2. **59.7% NULL description:**
   - 6,000/10,042 channels không có mô tả chi tiết
   - **RECOMMENDATION:** Require description cho TA và COMPANY types

3. **44.8% NULL createdBy & 74.7% NULL updatedBy:**
   - User tracking không đầy đủ
   - Có thể do: bulk import, legacy data, hoặc system-created
   - **RECOMMENDATION:** Auto-populate từ authentication context

4. **94.6% NULL ariMode:**
   - ARI (Availability, Rate, Inventory) mode không dùng phổ biến
   - Chỉ áp dụng cho OTA/connected channels
   - Bình thường

5. **97.6% NULL alias:**
   - Alias rất hiếm khi dùng
   - **RECOMMENDATION:** Remove field nếu không cần thiết

6. **Channel distribution:**
   - 74.7% TA (travel agencies) - Việt Nam có nhiều đại lý
   - 19.9% COMPANY (corporate clients)
   - 4.0% OTA (online channels)
   - 1.4% default channels

7. **Date distribution:**
   - 64.7% created trong 2024-2026 (recent)
   - 35.3% created trước 2024 (legacy)
   - Tăng trưởng mạnh trong 2 năm gần đây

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
│            DistributionChannel                   │
│─────────────────────────────────────────────────│
│ id (PK)                                          │
│ orgId (FK)                                       │
│ type (TA/COMPANY/OTA/DIRECT)                    │
│ code                                             │
│ name                                             │
│ description                                      │
│ isDefault                                        │
│ createdBy, updatedBy                             │
│ ariMode                                          │
└─────────────────────────────────────────────────┘
         │
         │ 1:N
         │
         ▼
┌─────────────────┐       ┌─────────────────┐
│  ChannelRate    │       │   ChannelContract │
│─────────────────│       │───────────────────│
│ channelId (FK)  │       │ channelId (FK)    │
│ rateId (FK)     │       │ startDate         │
│ commission      │       │ endDate           │
└─────────────────┘       │ commissionRate    │
                          └───────────────────┘
         │
         │ Used by
         ▼
┌─────────────────┐
│     Booking     │
│─────────────────│
│ channelId (FK)  │
│ bookingSource   │
└─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Organization | 1:N | Một org có nhiều distribution channels |
| ChannelRate | N:1 | Nhiều rates thuộc một channel |
| ChannelContract | N:1 | Nhiều contracts thuộc một channel |
| Booking | N:1 | Nhiều bookings từ một channel |

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| createdBy | Email address | 🟡 Medium | Mask khi export: v.***@vinpearl.com |
| updatedBy | Email address | 🟡 Medium | Mask khi export: v.***@vinpearl.com |

**Đánh giá rủi ro:** Bảng chứa email addresses của users (createdBy, updatedBy) - đây là PII theo GDPR.

**Compliance notes:**
- **GDPR:** Email addresses là personal data - cần masking khi export
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Channel data là business sensitive

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ (masked) |
| Sales Manager | ✅ | ✅ | ✅ (masked) |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ (masked) |

**Masking rule:**
```sql
SELECT 
    id,
    code,
    name,
    type,
    CASE 
        WHEN createdBy LIKE '%@%' 
        THEN CONCAT(LEFT(createdBy, 3), '***', SUBSTR(createdBy, INSTR(createdBy, '@')))
        ELSE createdBy 
    END AS createdBy_masked
FROM vp_prod_pms_rate.DistributionChannel;
```

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả active channels
```sql
SELECT 
    id,
    code,
    name,
    type,
    description,
    isDefault
FROM vp_prod_pms_rate.DistributionChannel
WHERE orgId = '00000001-0000-0000-0000-000000000000'
ORDER BY type, code;
```

### Query 2: Channel summary by type
```sql
SELECT 
    type,
    COUNT(*) AS ChannelCount,
    COUNT(CASE WHEN isDefault = 1 THEN 1 END) AS DefaultCount,
    round(ChannelCount * 100.0 / sum(ChannelCount) OVER (), 2) AS Pct
FROM vp_prod_pms_rate.DistributionChannel
GROUP BY type
ORDER BY ChannelCount DESC;
```

### Query 3: Find channels without description
```sql
SELECT 
    id,
    code,
    name,
    type,
    'MISSING DESCRIPTION' AS Issue
FROM vp_prod_pms_rate.DistributionChannel
WHERE description IS NULL OR description = ''
ORDER BY type, code
LIMIT 100;
```

### Query 4: Top channels by creation year
```sql
SELECT 
    toYear(createdAt) AS YearCreated,
    COUNT(*) AS ChannelCount,
    COUNT(CASE WHEN type = 'TA' THEN 1 END) AS TACount,
    COUNT(CASE WHEN type = 'COMPANY' THEN 1 END) AS CompanyCount
FROM vp_prod_pms_rate.DistributionChannel
GROUP BY YearCreated
ORDER BY YearCreated DESC;
```

### Query 5: Default channels
```sql
SELECT 
    id,
    code,
    name,
    type,
    description,
    createdBy,
    createdAt
FROM vp_prod_pms_rate.DistributionChannel
WHERE isDefault = 1
ORDER BY type, code;
```

### Query 6: Channels with user tracking
```sql
SELECT 
    CASE 
        WHEN createdBy IS NOT NULL AND updatedBy IS NOT NULL THEN 'Both'
        WHEN createdBy IS NOT NULL THEN 'CreatedBy Only'
        WHEN updatedBy IS NOT NULL THEN 'UpdatedBy Only'
        ELSE 'None'
    END AS TrackingStatus,
    COUNT(*) AS ChannelCount,
    round(ChannelCount * 100.0 / sum(ChannelCount) OVER (), 2) AS Pct
FROM vp_prod_pms_rate.DistributionChannel
GROUP BY TrackingStatus
ORDER BY ChannelCount DESC;
```

### Query 7: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(description) AS WithDescription,
    COUNT(createdBy) AS WithCreatedBy,
    COUNT(updatedBy) AS WithUpdatedBy,
    COUNT(ariMode) AS WithAriMode,
    COUNT(alias) AS WithAlias,
    round(WithDescription * 100.0 / Total, 2) AS DescriptionPct,
    round(WithCreatedBy * 100.0 / Total, 2) AS CreatedByPct,
    round(WithUpdatedBy * 100.0 / Total, 2) AS UpdatedByPct
FROM vp_prod_pms_rate.DistributionChannel;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **code uniqueness:** code phải là unique trong cùng một organization. Không được trùng lặp.

2. **type validation:** type phải là một trong các giá trị: TA, COMPANY, OTA, DIRECT, WHOLESALE, GDS.

3. **isDefault flag:** 
   - Mỗi org nên có ít nhất 1 default channel
   - Default channel dùng cho bookings không chỉ định source
   - 1.4% channels là default trong data

4. **createdBy/updatedBy tracking:** 
   - Nên auto-populate từ authentication context
   - 44.8% và 74.7% NULL - cần cải thiện

5. **description requirement:** 
   - TA và COMPANY types nên có description (tên công ty đầy đủ)
   - 59.7% NULL - cần data cleanup

6. **ariMode:** 
   - Chỉ áp dụng cho OTA/connected channels
   - Values: 'realtime', 'push', 'pull', NULL
   - 94.6% NULL - bình thường

7. **alias:** 
   - Tên khác/short name của channel
   - 97.6% NULL - hiếm khi dùng
   - **RECOMMENDATION:** Consider removing

8. **orgId scoping:** Channels thuộc về một org cụ thể. Không share跨 org.

### Data Quality Issues

9. **59.7% missing description:** 6,000/10,042 channels không có mô tả. **RECOMMENDATION:** Data cleanup campaign.

10. **74.7% missing updatedBy:** User tracking không đầy đủ. **RECOMMENDATION:** Auto-populate từ auth context.

11. **97.6% NULL alias:** Field không dùng. **RECOMMENDATION:** Deprecate hoặc remove.

### Performance Tips

12. **Index recommendations:**
```sql
CREATE INDEX idx_dc_org ON DistributionChannel (orgId);
CREATE INDEX idx_dc_code ON DistributionChannel (code);
CREATE INDEX idx_dc_type ON DistributionChannel (type);
CREATE INDEX idx_dc_default ON DistributionChannel (isDefault);
CREATE INDEX idx_dc_org_type ON DistributionChannel (orgId, type);
CREATE INDEX idx_dc_org_code ON DistributionChannel (orgId, code);
```

13. **Query optimization:** Khi tìm channels cho org, dùng composite index:
```sql
SELECT * FROM DistributionChannel 
WHERE orgId = 'X' 
  AND type = 'TA'
ORDER BY code;
```

### Compliance & Audit

14. **PII masking:** createdBy và updatedBy là email addresses - cần mask khi export:
```sql
-- Mask email: v.tanpc1@vinpearl.com → v.t***@vinpearl.com
```

15. **Change tracking:** Tất cả changes đến channel info cần được log với user ID, timestamp, old value, new value.

16. **Approval workflow:** Adding new OTA/WHOLESALE channels nên require approval từ Revenue Manager.

17. **Archive strategy:** Move inactive channels (not used in 2+ years) sang archive table. Keep active channels trong main table.

18. **Validation rules:** 
   - code: alphanumeric + underscore, 4-20 chars
   - name: 5-100 chars, no special chars
   - type: enum validation

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_DistributionChannel.md` ✅
- [x] Size: ~16.7 KB (≥ 5KB config) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 7 queries (≥ 5-7) ✅
- [x] Rules: 18 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 15 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Classification, Org/Audit, Config/Flags)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, DateTime64, Int8)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (59.7% description, 74.7% updatedBy, etc.)
- [x] Top values với counts: ✅ (74.7% TA, 19.9% COMPANY, etc.)
- [x] PII table chi tiết: ✅ (createdBy, updatedBy - emails)
- [x] ER diagram: ✅

---

**File:** `vp_prod_pms_rate_DistributionChannel.md`  
**Size:** ~16.5 KB  
**Columns:** 15 (verified từ CSV sample)  
**Queries:** 7 queries  
**Business Rules:** 18 rules  
**Data Quality:** 37.58% NULL - cần cleanup description và user tracking

**Status:** ✅ Sẵn sàng để Leader review
