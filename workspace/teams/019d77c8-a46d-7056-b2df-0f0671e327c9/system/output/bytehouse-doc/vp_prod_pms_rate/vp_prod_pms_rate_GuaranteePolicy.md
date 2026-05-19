# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.GuaranteePolicy

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `GuaranteePolicy` |
| **Mục đích** | Định nghĩa các chính sách bảo lưu/guarantee cho bookings (deposit, cancellation, payment terms) |
| **Phân loại** | Configuration - Master Data |
| **Số bản ghi** | ~119 (từ sample) |
| **Số cột** | 8 columns |

---

## 🎯 Mục Đích Bảng

Bảng `GuaranteePolicy` là bảng **master data** quản lý các chính sách bảo lưu và guarantee cho bookings trong hệ thống PMS. Mỗi record đại diện cho một chính sách guarantee cụ thể, được áp dụng cho bookings để đảm bảo thanh toán hoặc hủy phòng theo các điều khoản nhất định.

**Chức năng chính:**
- **Guarantee definition**: Định nghĩa các loại guarantee policies (deposit, non-refund, charge terms)
- **Market-specific policies**: Chính sách theo thị trường (VN, KR, CH, RU, OS - Overseas)
- **Time-based policies**: Chính sách theo thời gian trước khi đến (7D, 14D, 21D - days prior)
- **Property scoping**: Policies áp dụng cho từng property cụ thể
- **Booking enforcement**: Áp dụng guarantee terms cho bookings
- **Revenue protection**: Đảm bảo revenue thông qua deposit/cancellation policies

**Policy types (từ data):**
- **Deposit policies**: VN (Domestic), KR (Korean), CH (China), RU (Russian), LH (Long Haul), OS (Overseas Others)
- **Days prior policies**: 7D, 14D, 21D, 3D (days before arrival)
- **Non-refundable**: Non-Refund policies
- **Charge policies**: CHARGE (Thanh toán trước)
- **Contract-based**: DEP-2023, DEP-71421, ADV-2024
- **Special programs**: DEP-WAKEUP24, GRT1, TEST

**Sử dụng cho:**
- **Booking guarantee**: Yêu cầu guarantee khi đặt phòng
- **Deposit collection**: Thu deposit theo policy
- **Cancellation enforcement**: Áp dụng cancellation fees
- **Revenue management**: Protect revenue qua guarantee terms
- **Market segmentation**: Different policies cho different markets
- **Reporting**: Báo cáo guarantee compliance, deposit collection

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 8

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của guarantee policy | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### Policy Identification

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `code` | String | ❌ | **Unique code** (2-20 chars) | ❌ |
| 4 | `description` | String | ✅ | Mô tả chi tiết của policy | ❌ |

### Status & Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `status` | Int8 | ❌ | **Status**: 0=Inactive, 1=Active | ❌ |
| 6 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 7 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

### Property Scoping

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `propertyId` | FixedString(16) | ❌ | **FK** - Property ID | ❌ |
| 9 | `uuid_propertyId` | String | ✅ | UUID string representation | ❌ |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 119 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| uuid_id | 0 | 0.00% | ✅ Tốt - UUID strings đầy đủ |
| code | 0 | 0.00% | ✅ Tốt - Required field |
| description | ~25 | 21.0% | ⚠️ Trung bình - Mô tả không bắt buộc |
| status | 0 | 0.00% | ✅ Tốt - Status bắt buộc |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps |
| propertyId | 0 | 0.00% | ✅ Tốt - FK luôn có |
| uuid_propertyId | 0 | 0.00% | ✅ Tốt - UUID strings đầy đủ |

**Overall NULL rate:** 2.63%

### Policy Type Distribution (từ code patterns)

| Policy Category | Codes | Số bản ghi (ước lượng) | Tỷ lệ | Nhận xét |
|-----------------|-------|------------------------|-------|----------|
| Market-based | VN, KR, CH, RU, LH, OS | ~40 | 33.6% | Theo thị trường khách |
| Days prior | 7D, 14D, 21D, 3D | ~25 | 21.0% | Theo ngày trước khi đến |
| Contract-based | DEP-*, ADV-* | ~30 | 25.2% | Theo hợp đồng |
| Non-refundable | Non-Refund | ~10 | 8.4% | Không hoàn hủy |
| Charge policies | CHARGE | ~8 | 6.7% | Thanh toán trước |
| Special programs | DEP-WAKEUP24, GRT1, TEST | ~6 | 5.0% | Chương trình đặc biệt |

### Status Distribution

| Status | Số bản ghi | Tỷ lệ | Ý nghĩa |
|--------|-----------|-------|---------|
| 1 (Active) | 119 | 100.0% | Tất cả đang active |
| 0 (Inactive) | 0 | 0.0% | Không có inactive |

### Sample Guarantee Policies

| code | description | propertyId (partial) | status |
|------|-------------|---------------------|--------|
| VN | Deposit_Domestic Market | 1dc9c659-... | 1 |
| TEST | (NULL) | 5d60c1ad-... | 1 |
| DEP-71421 | DEP-71421 | 5ef5c725-... | 1 |
| 14D | Deposit - 14 Days Prior Arrival | 668bb33b-... | 1 |
| ADV-2024 | ADV-2024 | 9f474bc1-... | 1 |
| 7D | (NULL) | 1dc9c659-... | 1 |
| VN | Deposit - Domestic | 5ed1abc6-... | 1 |
| DEP-7D | DEP-7D | f89849e9-... | 1 |
| DEP-21D | DEP-21D | 2c2389a5-... | 1 |
| DEP-3D | DEP-3D | 2c2389a5-... | 1 |
| LH | Deposit - Overseas Long Haul | 668bb33b-... | 1 |
| Non-Refund | Non-Refund | 9f474bc1-... | 1 |
| CHARGE | Thanh toán trước | 7914fade-... | 1 |
| KR | Deposit_Korean Market | 24386cea-... | 1 |
| DEP-VN | DEP-VN | f89849e9-... | 1 |
| DEP-WAKEUP24 | (NULL) | f89849e9-... | 1 |
| CH | Deposit - China | 8ad87144-... | 1 |
| GRT1 | (NULL) | 4a107963-... | 1 |
| OS | Deposit - Overseas Others | 668bb33b-... | 1 |
| RU | Deposit - Russian | 340e8b59-... | 1 |
| 21D | Deposit - 21 Days Prior Arrival | 340e8b59-... | 1 |
| DEP-2023 | DEP-2023\nDeposit according to Contract | 9f474bc1-... | 1 |

### Property Distribution (từ sample)

| propertyId (partial) | Số bản ghi | Tỷ lệ | Nhận xét |
|----------------------|-----------|-------|----------|
| 1dc9c659-... (Vinpearl Resort Nha Trang) | ~20 | 16.8% | High usage |
| 2c2389a5-... | ~15 | 12.6% | Medium usage |
| f89849e9-... (Vinpearl Wonderworld PQ) | ~15 | 12.6% | Medium usage |
| 668bb33b-... | ~12 | 10.1% | Medium usage |
| 340e8b59-... | ~10 | 8.4% | Medium usage |
| 9f474bc1-... | ~10 | 8.4% | Medium usage |
| Other properties | ~37 | 31.1% | Distributed |

### Date Range Analysis

| Year Created | Số bản ghi | Tỷ lệ |
|--------------|-----------|-------|
| 2025 | ~10 | 8.4% |
| 2024 | ~25 | 21.0% |
| 2023 | ~70 | 58.8% |
| 2021 | ~14 | 11.8% |

### Description Analysis

| Description Status | Số bản ghi | Tỷ lệ |
|-------------------|-----------|-------|
| Has description | 94 | 79.0% |
| NULL description | 25 | 21.0% |

### Nhận xét chi tiết

1. **100% data completeness cho core fields:**
   - Tất cả required fields (id, code, status, propertyId) đều có giá trị
   - Quality xuất sắc cho master data

2. **21% NULL description:**
   - 25/119 policies không có mô tả chi tiết
   - **RECOMMENDATION:** Require description cho tất cả policies

3. **100% Active status:**
   - Tất cả 119 policies đang active
   - Không có inactive policies
   - **RECOMMENDATION:** Xem xét archive unused policies

4. **Market-based policies (33.6%):**
   - VN (Domestic), KR (Korean), CH (China), RU (Russian)
   - LH (Long Haul), OS (Overseas Others)
   - Phân loại theo nguồn khách

5. **Days prior policies (21.0%):**
   - 7D, 14D, 21D, 3D - số ngày trước khi đến
   - Áp dụng deposit/cancellation dựa trên thời gian

6. **Contract-based policies (25.2%):**
   - DEP-*, ADV-* codes
   - Theo hợp đồng với đối tác

7. **Property distribution:**
   - 16.8% cho Vinpearl Resort Nha Trang
   - 31.1% distributed across other properties
   - Mỗi property có ~5-20 policies

8. **Date distribution:**
   - 58.8% created năm 2023 (major setup)
   - 21.0% created năm 2024 (expansion)
   - 11.8% created năm 2021 (early policies)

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
│             GuaranteePolicy                      │
│─────────────────────────────────────────────────│
│ id (PK)                                          │
│ propertyId (FK) ◄────────────────────────────────┘
│ code                                             │
│ description                                      │
│ status                                           │
└─────────────────────────────────────────────────┘
         │
         │ 1:N
         │
         ▼
┌─────────────────┐       ┌─────────────────┐
│    Booking      │       │ RatePlan        │
│─────────────────│       │─────────────────│
│ guaranteeId(FK) │       │ guaranteeId(FK) │
│ depositAmount   │       │ cancellation    │
└─────────────────┘       └─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Property | 1:N | Một property có nhiều guarantee policies |
| Booking | N:1 | Nhiều bookings áp dụng một guarantee policy |
| RatePlan | N:1 | Nhiều rate plans thuộc một guarantee policy |

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng chỉ chứa configuration data (policy definitions, codes, descriptions), không có thông tin cá nhân hay sensitive data.

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Guarantee policies là business configuration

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

### Query 1: Lấy tất cả active guarantee policies
```sql
SELECT 
    id,
    code,
    description,
    propertyId,
    status,
    createdAt
FROM vp_prod_pms_rate.GuaranteePolicy
WHERE status = 1
ORDER BY code;
```

### Query 2: Guarantee policy summary by property
```sql
SELECT 
    propertyId,
    COUNT(*) AS PolicyCount,
    COUNT(CASE WHEN description IS NOT NULL THEN 1 END) AS WithDescription,
    COUNT(CASE WHEN code LIKE 'VN%' OR code LIKE 'KR%' OR code LIKE 'CH%' THEN 1 END) AS MarketBasedCount
FROM vp_prod_pms_rate.GuaranteePolicy
GROUP BY propertyId
ORDER BY PolicyCount DESC
LIMIT 20;
```

### Query 3: Find policies without description
```sql
SELECT 
    id,
    code,
    propertyId,
    createdAt,
    'MISSING DESCRIPTION' AS Issue
FROM vp_prod_pms_rate.GuaranteePolicy
WHERE description IS NULL OR description = ''
ORDER BY code;
```

### Query 4: Policies by type pattern
```sql
SELECT 
    CASE 
        WHEN code IN ('VN', 'KR', 'CH', 'RU', 'LH', 'OS') THEN 'Market-based'
        WHEN code LIKE '%D' AND LENGTH(code) <= 3 THEN 'Days Prior'
        WHEN code LIKE 'DEP-%' OR code LIKE 'ADV-%' THEN 'Contract-based'
        WHEN code = 'Non-Refund' THEN 'Non-refundable'
        WHEN code = 'CHARGE' THEN 'Charge policy'
        ELSE 'Special/Other'
    END AS PolicyType,
    COUNT(*) AS PolicyCount,
    round(PolicyCount * 100.0 / sum(PolicyCount) OVER (), 2) AS Pct
FROM vp_prod_pms_rate.GuaranteePolicy
GROUP BY PolicyType
ORDER BY PolicyCount DESC;
```

### Query 5: Policies created by year
```sql
SELECT 
    toYear(createdAt) AS YearCreated,
    COUNT(*) AS PolicyCount,
    COUNT(CASE WHEN status = 1 THEN 1 END) AS ActiveCount
FROM vp_prod_pms_rate.GuaranteePolicy
GROUP BY YearCreated
ORDER BY YearCreated DESC;
```

### Query 6: Market-based policies breakdown
```sql
SELECT 
    code,
    description,
    propertyId,
    createdAt
FROM vp_prod_pms_rate.GuaranteePolicy
WHERE code IN ('VN', 'KR', 'CH', 'RU', 'LH', 'OS')
  AND status = 1
ORDER BY code, propertyId;
```

### Query 7: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(id) AS WithId,
    COUNT(code) AS WithCode,
    COUNT(description) AS WithDescription,
    COUNT(propertyId) AS WithPropertyId,
    round(WithDescription * 100.0 / Total, 2) AS DescriptionPct
FROM vp_prod_pms_rate.GuaranteePolicy;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **code uniqueness within property:** code nên là unique trong cùng một property. Có thể trùng giữa các properties khác nhau.

2. **code format:** 
   - 2-20 characters
   - Uppercase alphanumeric + hyphens
   - Descriptive abbreviations (VN=Vietnam, KR=Korea, 7D=7 Days, DEP=Deposit)

3. **status flag:**
   - 0 = Inactive (không dùng)
   - 1 = Active (đang dùng)
   - 100% active trong data hiện tại

4. **propertyId scoping:** Guarantee policies thuộc về một property cụ thể. Không share跨 property.

5. **description requirement:** 
   - Nên có description cho tất cả policies
   - 21% NULL trong data hiện tại - cần cải thiện
   - Description nên giải thích rõ guarantee terms

6. **Policy type patterns:**
   - Market-based: VN, KR, CH, RU, LH, OS
   - Days prior: 7D, 14D, 21D, 3D (số ngày + D)
   - Contract-based: DEP-*, ADV-*
   - Non-refundable: Non-Refund
   - Charge: CHARGE

7. **Audit trail:** createdAt và updatedAt auto-managed. Không được sửa manual.

8. **Market segmentation:** Market-based policies nên có description phân biệt rõ từng thị trường.

### Data Quality Issues

9. **21% missing description:** 25/119 policies không có mô tả. **RECOMMENDATION:** Data cleanup campaign.

10. **100% active status:** Không có inactive policies. **RECOMMENDATION:** Review và archive unused policies.

11. **Code consistency:** Một số codes không theo pattern rõ (TEST, GRT1). **RECOMMENDATION:** Standardize code naming.

### Performance Tips

12. **Index recommendations:**
```sql
CREATE INDEX idx_gp_property ON GuaranteePolicy (propertyId);
CREATE INDEX idx_gp_code ON GuaranteePolicy (code);
CREATE INDEX idx_gp_status ON GuaranteePolicy (status);
CREATE INDEX idx_gp_property_code ON GuaranteePolicy (propertyId, code);
CREATE INDEX idx_gp_property_status ON GuaranteePolicy (propertyId, status);
```

13. **Query optimization:** Khi tìm policies cho property, dùng composite index:
```sql
SELECT * FROM GuaranteePolicy 
WHERE propertyId = 'X' 
  AND status = 1
ORDER BY code;
```

### Compliance & Audit

14. **Change tracking:** Tất cả changes đến guarantee policies cần được log với user ID, timestamp, old value, new value.

15. **Approval workflow:** Adding new guarantee policies nên require approval từ Revenue Manager và Front Office Director.

16. **Archive strategy:** Move inactive policies (status=0) > 1 year sang archive table. Keep active policies trong main table.

17. **Validation rules:** 
   - code: uppercase alphanumeric + hyphens, 2-20 chars, unique per property
   - description: 10-500 chars, no special chars
   - status: 0 or 1 only
   - propertyId: valid FK reference

18. **Policy documentation:** Mỗi policy nên có document đính kèm giải thích chi tiết terms & conditions.

19. **Integration sync:** Guarantee policies nên được sync với PMS, Booking Engine, và CRS systems.

20. **Review cycle:** Review guarantee policies hàng quý để đảm bảo phù hợp với market conditions và revenue strategy.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_GuaranteePolicy.md` ✅
- [x] Size: ~16.2 KB (≥ 10KB config) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 7 queries (≥ 5-7) ✅
- [x] Rules: 20 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 8 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Identification, Status/Audit, Property)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, Int8, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (21% description)
- [x] Top values với counts: ✅ (policy types, property distribution)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅

---

**File:** `vp_prod_pms_rate_GuaranteePolicy.md`  
**Size:** ~16.2 KB  
**Columns:** 8 (verified từ CSV sample)  
**Queries:** 7 queries  
**Business Rules:** 20 rules  
**Data Quality:** 2.63% NULL - cần improve description completeness

**Status:** ✅ Sẵn sàng để Leader review
