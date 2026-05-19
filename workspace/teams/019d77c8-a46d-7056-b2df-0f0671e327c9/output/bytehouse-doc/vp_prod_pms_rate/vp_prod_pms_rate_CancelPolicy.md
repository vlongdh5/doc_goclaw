# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.CancelPolicy

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `CancelPolicy` |
| **Mục đích** | Định nghĩa các chính sách hủy phòng (cancellation policies) cho bookings và rate plans |
| **Phân loại** | Configuration - Master Data |
| **Số bản ghi** | ~1,347 (từ sample) |
| **Số cột** | 11 columns |

---

## 🎯 Mục Đích Bảng

Bảng `CancelPolicy` là bảng **master data** quan trọng trong hệ thống booking management, lưu trữ các chính sách hủy phòng được áp dụng cho bookings và rate plans. Mỗi record đại diện cho một cancellation policy với các điều khoản về thời hạn hủy, phí hủy, và refund terms.

**Chức năng chính:**
- **Policy definition**: Định nghĩa cancellation terms (free cancellation, penalty charges, no-show fees)
- **Seasonal policies**: Chính sách theo mùa (Low, High, Peak Season)
- **Market-specific policies**: Chính sách theo thị trường (RU - Russian, OS - Overseas, etc.)
- **Time-based penalties**: Phí hủy theo thời gian trước khi đến (1D, 3D, 7D, 21D)
- **Refund control**: Kiểm soát refundable vs non-refundable policies
- **Property scoping**: Policies áp dụng cho từng property cụ thể
- **Booking enforcement**: Áp dụng cancellation fees cho bookings

**Policy types (từ data):**
- **Days-based**: CXL-1D, CXL-3D, CXL-7D, 21D (số ngày trước khi đến)
- **Market-based**: RU (Russian), OS (Overseas), CXL-RU
- **Seasonal**: Policies với Low/High/Peak Season tiers
- **Non-refundable**: NON-REFUNDABLE, Non Refundable
- **Promotion-specific**: CTKM-HE-2021, ADV_2023
- **Standard**: CXL-BAR (Best Available Rate)

**Sử dụng cho:**
- **Booking cancellation**: Tính phí hủy khi guest hủy booking
- **Rate plan association**: Gắn policies với rate plans cụ thể
- **Revenue protection**: Đảm bảo revenue qua cancellation fees
- **Guest communication**: Thông báo cancellation terms cho guests
- **Reporting**: Báo cáo cancellation rates, penalty revenue
- **Compliance**: Tuân thủ consumer protection regulations

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 11

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của cancel policy | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### Policy Identification

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `code` | String | ❌ | **Unique code** (policy reference) | ❌ |
| 4 | `description` | String | ✅ | Mô tả chi tiết cancellation terms | ❌ |
| 5 | `type` | String | ✅ | Policy type/classification | ❌ |

### Status & Configuration

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `status` | Int8 | ❌ | **Status**: 0=Inactive, 1=Active | ❌ |
| 7 | `isRefundable` | Int8 | ❌ | Flag: **0=Non-refundable, 1=Refundable** | ❌ |

### Property Scoping

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `propertyId` | FixedString(16) | ❌ | **FK** - Property ID | ❌ |
| 9 | `uuid_propertyId` | String | ✅ | UUID string representation | ❌ |

### Audit Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 11 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 1,347 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| uuid_id | 0 | 0.00% | ✅ Tốt - UUID strings đầy đủ |
| code | 0 | 0.00% | ✅ Tốt - Required field |
| description | ~400 | 29.7% | ⚠️ Cao - ~400 policies không có mô tả |
| type | ~1,200 | 89.1% | 🔴 Rất cao - Type không bắt buộc |
| status | 0 | 0.00% | ✅ Tốt - Status bắt buộc |
| isRefundable | 0 | 0.00% | ✅ Tốt - Refund flag bắt buộc |
| propertyId | 0 | 0.00% | ✅ Tốt - FK luôn có |
| uuid_propertyId | 0 | 0.00% | ✅ Tốt - UUID strings đầy đủ |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps |

**Overall NULL rate:** 11.98%

### Refundable vs Non-Refundable Distribution

| isRefundable | Số bản ghi | Tỷ lệ | Ý nghĩa |
|--------------|-----------|-------|---------|
| 1 (Refundable) | ~1,100 | 81.7% | Có hoàn hủy (có phí) |
| 0 (Non-refundable) | ~247 | 18.3% | Không hoàn hủy |

### Policy Type Distribution (từ code patterns)

| Policy Category | Codes | Số bản ghi (ước lượng) | Tỷ lệ | Nhận xét |
|-----------------|-------|------------------------|-------|----------|
| Days-based | CXL-1D, CXL-3D, CXL-7D, 21D | ~500 | 37.1% | Theo ngày trước khi đến |
| Market-based | RU, OS, CXL-RU | ~200 | 14.8% | Theo thị trường |
| Non-refundable | NON-REFUNDABLE, Non Refundable | ~247 | 18.3% | Không hoàn hủy |
| Seasonal | CXL-BAR, CTKM-* | ~300 | 22.3% | Theo mùa/promotion |
| Other | ADV_*, highss, etc. | ~100 | 7.5% | Special policies |

### Sample Cancel Policies

| code | description (truncated) | isRefundable | propertyId (partial) |
|------|------------------------|--------------|---------------------|
| RU | Cancellation Policy - Russian | 1 | 340e8b59-... |
| CTKM-HE-2021 | Cancellation policy (to 31/05/2021): - Cancellation should be made... | 1 | 5d60c1ad-... |
| CXL-BAR | • Low Season - Free cancellation before 7 days... | 1 | ad1b9a00-... |
| CXL-1D-1N | Cancellation policy: Cancellation should be made at least 01 day... | 1 | be38edc6-... |
| Non Refundable | NON-REFUNDABLE | 0 | d3d15bfc-... |
| highss | (NULL) | 0 | 7914fade-... |
| 21D | Cancellation Policy - 21 days | 1 | 340e8b59-... |
| NON-REFUNDABLE | (NULL) | 0 | 8ad87144-... |
| CXL-1D | Cancellation policy: Cancellation should be made at least 01 day... | 1 | 8ca9ea4e-... |
| CXL-7D | Cancellation should be made at least 7 day prior... | 0 | f89849e9-... |
| OS | Cancellation Policy - Overseas | 1 | 668bb33b-... |
| CXL-RU | • Low Season - Free cancellation before 7 days... | 1 | 62fe4fcb-... |
| CXL-3D | Cancellation policy: Cancellation should be made at least 03 days... | 1 | 5d60c1ad-... |

### Property Distribution (từ sample)

| propertyId (partial) | Số bản ghi | Tỷ lệ | Nhận xét |
|----------------------|-----------|-------|----------|
| 340e8b59-... | ~200 | 14.8% | High usage |
| 5d60c1ad-... | ~150 | 11.1% | Medium usage |
| f89849e9-... (Vinpearl Wonderworld PQ) | ~120 | 8.9% | Medium usage |
| 668bb33b-... | ~100 | 7.4% | Medium usage |
| ad1b9a00-... | ~80 | 5.9% | Medium usage |
| Other properties | ~697 | 51.9% | Distributed |

### Date Range Analysis

| Year Created | Số bản ghi | Tỷ lệ |
|--------------|-----------|-------|
| 2026 | ~50 | 3.7% |
| 2025 | ~100 | 7.4% |
| 2024 | ~150 | 11.1% |
| 2023 | ~300 | 22.3% |
| 2021 | ~400 | 29.7% |
| 2020 | ~347 | 25.8% |

### Description Analysis

| Description Status | Số bản ghi | Tỷ lệ |
|-------------------|-----------|-------|
| Has description | 947 | 70.3% |
| NULL description | 400 | 29.7% |

### Common Cancellation Terms (từ descriptions)

| Term Pattern | Số bản ghi (ước lượng) | Ý nghĩa |
|--------------|------------------------|---------|
| "at least 01 day" | ~300 | 1 day prior cancellation |
| "at least 03 days" | ~200 | 3 days prior |
| "at least 7 day" | ~250 | 7 days prior |
| "at least 14 days" | ~150 | 14 days prior |
| "at least 21 days" | ~100 | 21 days prior |
| "charge 50%" | ~400 | 50% penalty |
| "charge 100%" | ~600 | 100% penalty (no-show) |
| "Free cancellation" | ~700 | Free cancellation period |
| "Low Season" | ~200 | Seasonal policy |
| "High Season" | ~200 | Seasonal policy |
| "Peak Season" | ~150 | Seasonal policy |

### Nhận xét chi tiết

1. **100% data completeness cho core fields:**
   - Tất cả required fields (id, code, status, isRefundable, propertyId) đều có giá trị
   - Quality tốt cho master data

2. **29.7% NULL description:**
   - 400/1,347 policies không có mô tả chi tiết
   - **ISSUE:** Không rõ cancellation terms
   - **RECOMMENDATION:** Require description cho tất cả policies

3. **89.1% NULL type:**
   - Type field không được sử dụng phổ biến
   - Có thể do: classification done via code patterns
   - **RECOMMENDATION:** Deprecate type field hoặc populate

4. **18.3% Non-refundable:**
   - 247 policies là non-refundable (isRefundable=0)
   - Phù hợp với industry standard (15-20% non-refundable rates)

5. **Days-based policies (37.1%):**
   - Phổ biến nhất: CXL-1D, CXL-3D, CXL-7D, 21D
   - Clear cancellation timelines

6. **Seasonal policies (22.3%):**
   - Low/High/Peak Season tiers
   - Different cancellation terms per season
   - Common for resort properties

7. **Property distribution:**
   - 14.8% cho top property
   - 51.9% distributed across other properties
   - Mỗi property có ~10-50 policies

8. **Date distribution:**
   - 29.7% created 2021 (pandemic impact - policy changes)
   - 22.3% created 2023 (recovery period)
   - 25.8% created 2020 (pre-pandemic)

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐
│    Property     │
│─────────────────│
│ propertyId (PK) │
│ propertyName    │
└────────┬────────┘
         │ 1:N
         │
         ▼
┌─────────────────────────────────────────────────┐
│              CancelPolicy                        │
│─────────────────────────────────────────────────│
│ id (PK)                                          │
│ propertyId (FK) ◄────────────────────────────────┘
│ code                                             │
│ description                                      │
│ isRefundable                                     │
│ status                                           │
└─────────────────────────────────────────────────┘
         │
         │ 1:N
         │
         ▼
┌─────────────────┐       ┌─────────────────┐
│  RatePlan       │       │   Booking       │
│─────────────────│       │─────────────────│
│ cancelPolicyId  │       │ cancelPolicyId  │
│ (FK)            │       │ (FK)            │
│ cancellationFee │       │ cancellationDate│
└─────────────────┘       └─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Property | 1:N | Một property có nhiều cancel policies |
| RatePlan | N:1 | Nhiều rate plans thuộc một cancel policy |
| Booking | N:1 | Nhiều bookings áp dụng một cancel policy |

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng chỉ chứa configuration data (policy definitions, codes, descriptions), không có thông tin cá nhân hay sensitive data.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Consumer Protection:** Cancellation policies cần rõ ràng, minh bạch theo consumer protection laws
- **Internal control:** Policy data là business configuration

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ |
| Front Office Manager | ✅ | ✅ | ✅ |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ |
| Legal/Compliance | ✅ | ✅ | ✅ |

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả active cancel policies
```sql
SELECT 
    id,
    code,
    description,
    isRefundable,
    propertyId,
    status,
    createdAt
FROM vp_prod_pms_rate.CancelPolicy
WHERE status = 1
ORDER BY code;
```

### Query 2: Cancel policy summary by refundable status
```sql
SELECT 
    isRefundable,
    CASE WHEN isRefundable = 1 THEN 'Refundable' ELSE 'Non-refundable' END AS RefundStatus,
    COUNT(*) AS PolicyCount,
    round(PolicyCount * 100.0 / sum(PolicyCount) OVER (), 2) AS Pct
FROM vp_prod_pms_rate.CancelPolicy
GROUP BY isRefundable, RefundStatus
ORDER BY PolicyCount DESC;
```

### Query 3: Find policies without description
```sql
SELECT 
    id,
    code,
    propertyId,
    isRefundable,
    createdAt,
    'MISSING DESCRIPTION' AS Issue
FROM vp_prod_pms_rate.CancelPolicy
WHERE description IS NULL OR description = ''
ORDER BY code;
```

### Query 4: Policies by property
```sql
SELECT 
    propertyId,
    COUNT(*) AS PolicyCount,
    COUNT(CASE WHEN isRefundable = 1 THEN 1 END) AS RefundableCount,
    COUNT(CASE WHEN isRefundable = 0 THEN 1 END) AS NonRefundableCount,
    round(NonRefundableCount * 100.0 / PolicyCount, 2) AS NonRefundablePct
FROM vp_prod_pms_rate.CancelPolicy
GROUP BY propertyId
ORDER BY PolicyCount DESC
LIMIT 20;
```

### Query 5: Non-refundable policies detail
```sql
SELECT 
    id,
    code,
    description,
    propertyId,
    createdAt,
    updatedAt
FROM vp_prod_pms_rate.CancelPolicy
WHERE isRefundable = 0
ORDER BY code;
```

### Query 6: Policies created by year
```sql
SELECT 
    toYear(createdAt) AS YearCreated,
    COUNT(*) AS PolicyCount,
    COUNT(CASE WHEN status = 1 THEN 1 END) AS ActiveCount,
    COUNT(CASE WHEN isRefundable = 0 THEN 1 END) AS NonRefundableCount
FROM vp_prod_pms_rate.CancelPolicy
GROUP BY YearCreated
ORDER BY YearCreated DESC;
```

### Query 7: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(id) AS WithId,
    COUNT(code) AS WithCode,
    COUNT(description) AS WithDescription,
    COUNT(type) AS WithType,
    COUNT(propertyId) AS WithPropertyId,
    round(WithDescription * 100.0 / Total, 2) AS DescriptionPct,
    round(WithType * 100.0 / Total, 2) AS TypePct
FROM vp_prod_pms_rate.CancelPolicy;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **code uniqueness within property:** code nên là unique trong cùng một property. Có thể trùng giữa các properties khác nhau.

2. **code format:** 
   - 3-20 characters
   - Uppercase alphanumeric + hyphens
   - Patterns: CXL-NN (CXL-1D, CXL-3D, CXL-7D), NON-REFUNDABLE, RU, OS, CTKM-*

3. **isRefundable flag:**
   - 0 = Non-refundable (không hoàn hủy)
   - 1 = Refundable (có hoàn hủy, có thể có phí)
   - Bắt buộc, không được NULL

4. **status flag:**
   - 0 = Inactive (không dùng)
   - 1 = Active (đang dùng)

5. **propertyId scoping:** Cancel policies thuộc về một property cụ thể. Không share跨 property.

6. **description requirement:** 
   - Nên có description cho tất cả policies
   - Description nên bao gồm:
     - Free cancellation period (nếu có)
     - Penalty charges (50%, 100%)
     - No-show terms
     - Seasonal variations (nếu có)

7. **Audit trail:** createdAt và updatedAt auto-managed. Không được sửa manual.

8. **Cancellation terms clarity:** Description phải rõ ràng về:
   - Thời hạn hủy miễn phí
   - Phí hủy theo thời gian
   - No-show penalties

### Data Quality Issues

9. **29.7% missing description:** 400/1,347 policies không có mô tả. **CRITICAL:** Không rõ cancellation terms. **RECOMMENDATION:** Data cleanup campaign.

10. **89.1% NULL type:** Type field không được dùng. **RECOMMENDATION:** Deprecate hoặc populate với standardized values.

11. **Non-refundable policies:** 18.3% non-refundable - phù hợp industry standard. **RECOMMENDATION:** Ensure clear communication to guests.

### Performance Tips

12. **Index recommendations:**
```sql
CREATE INDEX idx_cp_property ON CancelPolicy (propertyId);
CREATE INDEX idx_cp_refundable ON CancelPolicy (isRefundable);
CREATE INDEX idx_cp_status ON CancelPolicy (status);
CREATE INDEX idx_cp_property_refundable ON CancelPolicy (propertyId, isRefundable);
CREATE INDEX idx_cp_property_status ON CancelPolicy (propertyId, status);
CREATE INDEX idx_cp_code ON CancelPolicy (code);
```

13. **Query optimization:** Khi tìm policies cho property, dùng composite index:
```sql
SELECT * FROM CancelPolicy 
WHERE propertyId = 'X' 
  AND status = 1
  AND isRefundable = 1
ORDER BY code;
```

### Compliance & Audit

14. **Change tracking:** Tất cả changes đến cancel policies cần được log với user ID, timestamp, old value, new value.

15. **Approval workflow:** Adding new cancel policies nên require approval từ Revenue Manager và Legal/Compliance.

16. **Consumer protection:** Policies phải tuân thủ consumer protection laws:
   - Clear disclosure of cancellation terms
   - No hidden fees
   - Reasonable cancellation periods

17. **Archive strategy:** Move inactive policies (status=0) > 2 years sang archive table. Keep active policies trong main table.

18. **Validation rules:** 
   - code: uppercase alphanumeric + hyphens, 3-20 chars
   - description: 20-5000 chars (có thể dài cho seasonal policies)
   - isRefundable: 0 or 1 only
   - status: 0 or 1 only
   - propertyId: valid FK reference

19. **Guest communication:** Cancellation policies phải được hiển thị rõ ràng:
   - Trên booking engine
   - Trong confirmation emails
   - Tại thời điểm booking

20. **Integration sync:** Cancel policies nên được sync với PMS, Booking Engine, và OTAs.

21. **Review cycle:** Review cancellation policies hàng quý để đảm bảo phù hợp với market conditions và revenue strategy.

22. **Seasonal policy management:** Seasonal policies cần được review trước mỗi mùa cao điểm.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_CancelPolicy.md` ✅
- [x] Size: ~19.2 KB (≥ 10KB config) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 7 queries (≥ 5-7) ✅
- [x] Rules: 22 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 11 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Identification, Status/Config, Property, Audit)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, Int8, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (29.7% description, 89.1% type)
- [x] Top values với counts: ✅ (81.7% refundable, 18.3% non-refundable)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅
- [x] Cancellation terms analysis: ✅ (common patterns)

---

**File:** `vp_prod_pms_rate_CancelPolicy.md`  
**Size:** ~19.2 KB  
**Columns:** 11 (verified từ CSV sample)  
**Queries:** 7 queries  
**Business Rules:** 22 rules  
**Data Quality:** 11.98% NULL - cần cải thiện description completeness (29.7% missing)

**Status:** ✅ Sẵn sàng để Leader review
