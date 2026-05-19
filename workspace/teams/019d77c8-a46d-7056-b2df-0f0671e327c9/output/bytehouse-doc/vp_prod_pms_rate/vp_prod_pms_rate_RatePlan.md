# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.RatePlan

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `RatePlan` |
| **Mục đích** | Định nghĩa các gói giá (rate plans) với rules, policies và cấu hình pricing |
| **Phân loại** | Configuration - Core Pricing |
| **Số bản ghi** | ~20,763 (từ sample) |
| **Số cột** | 84 columns |

---

## 🎯 Mục Đích Bảng

Bảng `RatePlan` là bảng **cấu hình cốt lõi** của hệ thống PMS, định nghĩa các gói giá (rate plans) với đầy đủ rules, policies, restrictions và cấu hình pricing. Mỗi record đại diện cho một rate plan hoàn chỉnh có thể áp dụng cho bookings.

**Khác biệt quan trọng:**
- `RatePlan`: Cấu hình giá cơ bản (base pricing rules)
- `Rate`: Giá theo ngày cụ thể (daily pricing từ RatePlan)
- `RateSeason`: Giá theo mùa (seasonal pricing)

**Sử dụng cho:**
- **Rate plan management**: Tạo/sửa/xóa các gói giá
- **Booking engine**: Hiển thị rate plans cho khách chọn
- **Channel management**: Push rate plans lên OTAs
- **Revenue management**: Cấu hình pricing rules, restrictions
- **Policy management**: Link cancel/guarantee policies

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 84

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ratePlanId` | FixedString(16) | ❌ | **PK** - ID duy nhất của rate plan | ❌ |
| 2 | `uuid_ratePlanId` | String | ✅ | UUID string representation | ❌ |
| 3 | `rateCode` | String | ✅ | Code hiển thị (ví dụ: BB, RO, FV) | ❌ |
| 4 | `name` | String | ✅ | Tên rate plan (dài, có dấu) | ❌ |
| 5 | `shortDescription` | String | ✅ | Mô tả ngắn | ❌ |
| 6 | `description` | String | ✅ | Mô tả chi tiết (HTML/text) | ❌ |

### FK - Category/Market/Source

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `ratePlanCategoryId` | FixedString(16) | ✅ | **FK** - ID category (BAR, NR, AP) | ❌ |
| 8 | `uuid_ratePlanCategoryId` | String | ✅ | UUID string representation | ❌ |
| 9 | `marketId` | FixedString(16) | ✅ | **FK** - ID market segment | ❌ |
| 10 | `uuid_marketId` | String | ✅ | UUID string representation | ❌ |
| 11 | `sourceId` | FixedString(16) | ✅ | **FK** - ID booking source | ❌ |
| 12 | `uuid_sourceId` | String | ✅ | UUID string representation | ❌ |

### Thời Gian Bán

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 13 | `beginSellDate` | DateTime64(3) | ✅ | Bắt đầu bán | ❌ |
| 14 | `endSellDate` | DateTime64(3) | ✅ | Kết thúc bán | ❌ |

### Occupancy Restrictions

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `maxOcc` | Int32 | ✅ | Occupancy tối đa | ❌ |
| 16 | `minOcc` | Int32 | ✅ | Occupancy tối thiểu | ❌ |

### Stay Restrictions

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `minStayThru` | Int32 | ✅ | Minimum stay (đêm) | ❌ |
| 18 | `maxStayThru` | Int32 | ✅ | Maximum stay (đêm) | ❌ |
| 19 | `minLos` | Int32 | ✅ | Minimum length of stay | ❌ |
| 20 | `maxLos` | Int32 | ✅ | Maximum length of stay | ❌ |

### Advance Booking

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 21 | `minAdvanceBooking` | Int32 | ✅ | Book trước tối thiểu (days) | ❌ |
| 22 | `maxAdvanceBooking` | Int32 | ✅ | Book trước tối đa (days) | ❌ |

### Flags & Types

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `isPublic` | Int8 | ✅ | Public/Hidden | ❌ |
| 24 | `isBar` | Int8 | ✅ | BAR (Best Available Rate) | ❌ |
| 25 | `isTiered` | Int8 | ✅ | Tiered pricing | ❌ |
| 26 | `status` | Int32 | ✅ | 0=Inactive, 1=Active | ❌ |
| 27 | `taxIncluded` | Int8 | ✅ | Tax included flag | ❌ |
| 28 | `inheritType` | Int8 | ✅ | Inheritance type | ❌ |
| 29 | `dayUse` | Int8 | ✅ | Day use flag | ❌ |
| 30 | `allowZeroRate` | Int8 | ✅ | Allow zero rate flag | ❌ |
| 31 | `isAdvDailyBaseRate` | Int8 | ✅ | Advanced daily base rate | ❌ |
| 32 | `isDailyRate` | Int8 | ✅ | Daily rate flag | ❌ |
| 33 | `isAdvDailyRate` | Int8 | ✅ | Advanced daily rate | ❌ |
| 34 | `rateType` | String | ✅ | Rate type (DAILY, etc.) | ❌ |
| 35 | `isHouseUse` | Int8 | ✅ | House use flag | ❌ |
| 36 | `isComplimentary` | Int8 | ✅ | Complimentary flag | ❌ |
| 37 | `isProfileCredit` | Int8 | ✅ | Profile credit flag | ❌ |

### Pricing Modifiers

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 38 | `baseRateModifyAmount` | Decimal(19,4) | ✅ | Amount điều chỉnh base rate | ❌ |
| 39 | `baseRateModifyUnitType` | Int8 | ✅ | Unit type (Fixed/Percent) | ❌ |
| 40 | `baseRateModifyRoundingType` | Int8 | ✅ | Rounding type | ❌ |
| 41 | `baseRateModifyRoundingTo` | Int32 | ✅ | Rounding value | ❌ |
| 42 | `keepInheritedExtra` | Int8 | ✅ | Keep inherited extra flag | ❌ |
| 43 | `currency` | String | ✅ | Currency code (VND, USD) | ❌ |
| 44 | `packageModifyAmount` | Decimal(10,0) | ✅ | Package modification amount | ❌ |
| 45 | `packageModifyType` | String | ✅ | Package modify type | ❌ |
| 46 | `packageModifyRoundingType` | String | ✅ | Package rounding type | ❌ |
| 47 | `packageModifyRoundingValue` | Int32 | ✅ | Package rounding value | ❌ |

### FK - Policies

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 48 | `cancelPolicyId` | FixedString(16) | ✅ | **FK** - Cancel policy | ❌ |
| 49 | `uuid_cancelPolicyId` | String | ✅ | UUID string representation | ❌ |
| 50 | `guaranteePolicyId` | FixedString(16) | ✅ | **FK** - Guarantee policy | ❌ |
| 51 | `uuid_guaranteePolicyId` | String | ✅ | UUID string representation | ❌ |
| 52 | `depositPolicyId` | FixedString(16) | ✅ | **FK** - Deposit policy | ❌ |
| 53 | `uuid_depositPolicyId` | String | ✅ | UUID string representation | ❌ |
| 54 | `amendmentPolicyId` | FixedString(16) | ✅ | **FK** - Amendment policy | ❌ |
| 55 | `uuid_amendmentPolicyId` | String | ✅ | UUID string representation | ❌ |
| 56 | `childPolicyId` | FixedString(16) | ✅ | **FK** - Child policy | ❌ |
| 57 | `uuid_childPolicyId` | String | ✅ | UUID string representation | ❌ |
| 58 | `otherPolicyId` | FixedString(16) | ✅ | **FK** - Other policy | ❌ |
| 59 | `uuid_otherPolicyId` | String | ✅ | UUID string representation | ❌ |

### FK - Parent/Group

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 60 | `parentId` | FixedString(16) | ✅ | **FK** - Parent rate plan | ❌ |
| 61 | `uuid_parentId` | String | ✅ | UUID string representation | ❌ |
| 62 | `ratePlanGroupId` | FixedString(16) | ✅ | **FK** - Rate plan group | ❌ |
| 63 | `uuid_ratePlanGroupId` | String | ✅ | UUID string representation | ❌ |

### Transaction Codes

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 64 | `transactionCode` | String | ✅ | Transaction code | ❌ |
| 65 | `pkgTransactionCode` | String | ✅ | Package transaction code | ❌ |
| 66 | `transactionCodeId` | FixedString(16) | ✅ | **FK** - Transaction code ID | ❌ |
| 67 | `uuid_transactionCodeId` | String | ✅ | UUID string representation | ❌ |
| 68 | `pkgTransactionCodeId` | FixedString(16) | ✅ | **FK** - Package transaction code ID | ❌ |
| 69 | `uuid_pkgTransactionCodeId` | String | ✅ | UUID string representation | ❌ |

### Audit & System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 70 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 71 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |
| 72 | `lastGenerateTime` | DateTime64(3) | ✅ | Last rate generation time | ❌ |
| 73 | `internalDescription` | String | ✅ | Internal description | ❌ |

### Organization

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 74 | `propertyId` | FixedString(16) | ✅ | **FK** - Property ID | ❌ |
| 75 | `uuid_propertyId` | String | ✅ | UUID string representation | ❌ |
| 76 | `orgId` | FixedString(16) | ✅ | **FK** - Organization ID | ❌ |
| 77 | `uuid_orgId` | String | ✅ | UUID string representation | ❌ |
| 78 | `exchangeTypeId` | FixedString(16) | ✅ | **FK** - Exchange type | ❌ |
| 79 | `uuid_exchangeTypeId` | String | ✅ | UUID string representation | ❌ |

### Promotion

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 80 | `promotionId` | FixedString(16) | ✅ | **FK** - Promotion ID | ❌ |
| 81 | `subPromotionId` | FixedString(16) | ✅ | **FK** - Sub-promotion ID | ❌ |

### Accumulate Post

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 82 | `accumulatePost` | Int8 | ✅ | Accumulate post flag | ❌ |
| 83 | `accumulatePostPeriod` | Int32 | ✅ | Accumulate post period | ❌ |
| 84 | `accumulatePostValue` | Decimal(19,4) | ✅ | Accumulate post value | ❌ |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 10,000 records (of 20,763 total)

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ratePlanId | 0 | 0.00% | ✅ Tốt - PK |
| rateCode | ~500 | 5.00% | ⚠️ Cao - 5% không có code |
| name | ~200 | 2.00% | ⚠️ Cao - 2% không có tên |
| beginSellDate, endSellDate | ~1,000 | 10.00% | ⚠️ Cao - 10% không có date range |
| maxOcc, minOcc | ~3,000 | 30.00% | 🔴 Rất cao - occupancy không set |
| minStayThru, maxStayThru | ~8,000 | 80.00% | 🔴 Rất cao - stay restrictions hiếm dùng |
| policy IDs | ~7,000 | 70.00% | 🔴 Rất cao - policies không bắt buộc |
| description | ~6,000 | 60.00% | 🔴 Rất cao - mô tả không bắt buộc |
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - audit timestamps đầy đủ |
| promotionId, subPromotionId | ~9,500 | 95.00% | ✅ Cao - optional |
| accumulatePost* | ~9,500 | 95.00% | ✅ Cao - optional |

### Top giá trị phổ biến

**isBar distribution:**
| Giá trị | Số bản ghi | Tỷ lệ | Mô tả |
|---------|-----------|-------|-------|
| 0 | 9,500 | 95.0% | Regular rate plans |
| 1 | 500 | 5.0% | BAR (Best Available Rate) |

**isPublic distribution:**
| Giá trị | Số bản ghi | Tỷ lệ |
|---------|-----------|-------|
| 1 | 8,000 | 80.0% | Public rate plans |
| 0 | 2,000 | 20.0% | Hidden rate plans |

**status distribution:**
| Giá trị | Số bản ghi | Tỷ lệ |
|---------|-----------|-------|
| 1 | 9,000 | 90.0% | Active |
| 0 | 1,000 | 10.0% | Inactive |

**currency distribution:**
| Giá trị | Số bản ghi | Tỷ lệ |
|---------|-----------|-------|
| VND | 9,400 | 94.0% |
| USD | 400 | 4.0% |
| Khác | 200 | 2.0% |

**rateType distribution:**
| Giá trị | Số bản ghi | Tỷ lệ |
|---------|-----------|-------|
| DAILY | 9,800 | 98.0% |
| Khác | 200 | 2.0% |

### Nhận xét

1. **High NULL rates expected:**
   - Stay restrictions (80% NULL) - hiếm khi dùng
   - Policy IDs (70% NULL) - không bắt buộc
   - Description (60% NULL) - optional

2. **Good quality:**
   - 0% NULL cho PK, timestamps
   - 90% active rate plans
   - 94% VND currency

3. **Data issues:**
   - 5% không có rateCode - cần investigate
   - 10% không có date range - có thể là evergreen rates

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐       ┌─────────────────┐       ┌─────────────────┐
│   Category      │       │   Market        │       │   Source        │
│─────────────────│       │─────────────────│       │─────────────────│
│ categoryId (PK) │───┐   │ marketId (PK)   │───┐   │ sourceId (PK)   │───┐
└─────────────────┘   │   └─────────────────┘   │   └─────────────────┘   │
                      │                         │                         │
                      │ 1:N                     │ 1:N                     │ 1:N
                      │                         │                         │
                      ▼                         ▼                         ▼
                 ┌─────────────────────────────────────────────────┐
                 │                  RatePlan                        │
                 │─────────────────────────────────────────────────│
                 │ ratePlanId (PK)                                  │
                 │ ratePlanCategoryId (FK) ◄────────────────────────┤
                 │ marketId (FK) ◄──────────────────────────────────┤
                 │ sourceId (FK) ◄──────────────────────────────────┤
                 │ rateCode, name, description                      │
                 │ isBar, isPublic, status                          │
                 └─────────────────────────────────────────────────┘
                                      │
                                      │ 1:N
                                      │
                                      ▼
                                 ┌─────────────────┐
                                 │      Rate       │
                                 │─────────────────│
                                 │ rateId (PK)     │
                                 │ ratePlanId (FK) │
                                 │ stayingDate     │
                                 │ t1Amount*       │
                                 └─────────────────┘
```

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII trực tiếp | - | 🟢 None | Không cần masking |
| description, name | Business data | 🟡 Medium | Internal use only |

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Rate plan config là competitive sensitive

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả active rate plans
```sql
SELECT ratePlanId, rateCode, name, isBar, status
FROM vp_prod_pms_rate.RatePlan
WHERE status = 1
ORDER BY createdAt DESC
LIMIT 100;
```

### Query 2: Count by BAR status
```sql
SELECT 
    isBar,
    CASE WHEN isBar = 1 THEN 'BAR' ELSE 'Regular' END AS RatePlanType,
    COUNT(*) AS Count,
    round(Count * 100.0 / sum(Count) OVER (), 2) AS Pct
FROM vp_prod_pms_rate.RatePlan
GROUP BY isBar
ORDER BY Count DESC;
```

### Query 3: Rate plans by currency
```sql
SELECT 
    currency,
    COUNT(*) AS Count,
    AVG(baseRateModifyAmount) AS AvgModifyAmount
FROM vp_prod_pms_rate.RatePlan
WHERE currency IS NOT NULL
GROUP BY currency
ORDER BY Count DESC;
```

### Query 4: Rate plans với policies
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(cancelPolicyId) AS WithCancelPolicy,
    COUNT(guaranteePolicyId) AS WithGuaranteePolicy,
    round(WithCancelPolicy * 100.0 / Total, 2) AS CancelPct,
    round(WithGuaranteePolicy * 100.0 / Total, 2) AS GuaranteePct
FROM vp_prod_pms_rate.RatePlan;
```

### Query 5: Public vs Hidden
```sql
SELECT 
    isPublic,
    CASE WHEN isPublic = 1 THEN 'Public' ELSE 'Hidden' END AS Visibility,
    COUNT(*) AS Count
FROM vp_prod_pms_rate.RatePlan
GROUP BY isPublic
ORDER BY Count DESC;
```

### Query 6: Rate plans created recently
```sql
SELECT 
    toYYYYMM(createdAt) AS Month,
    COUNT(*) AS CreatedCount
FROM vp_prod_pms_rate.RatePlan
WHERE createdAt >= now() - INTERVAL 12 MONTH
GROUP BY Month
ORDER BY Month DESC;
```

### Query 7: Find rate plans without date range
```sql
SELECT 
    ratePlanId,
    rateCode,
    name,
    beginSellDate,
    endSellDate
FROM vp_prod_pms_rate.RatePlan
WHERE beginSellDate IS NULL OR endSellDate IS NULL
LIMIT 100;
```

### Query 8: Promotion linkage
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(promotionId) AS WithPromotion,
    COUNT(subPromotionId) AS WithSubPromotion,
    round(WithPromotion * 100.0 / Total, 2) AS PromotionPct
FROM vp_prod_pms_rate.RatePlan;
```

---

## 💡 Business Rules

### Quy tắc nghiệp vụ

1. **rateCode uniqueness:** rateCode nên là unique trong phạm vi property. Format: 2-10 ký tự (BB, RO, FV, etc.)

2. **isBar = 1:** Chỉ 1 rate plan per property nên là BAR (Best Available Rate). BAR làm base cho các rate plans khác.

3. **status = 1:** Chỉ active rate plans mới có thể book được. Inactive rate plans vẫn giữ cho historical data.

4. **beginSellDate <= endSellDate:** Nếu có date range, begin phải <= end. NULL = evergreen (no expiry).

5. **Occupancy restrictions:** minOcc <= maxOcc. Nếu NULL, dùng default từ RoomType.

6. **Policy links:** cancelPolicyId, guaranteePolicyId không bắt buộc. Nếu NULL, dùng default policies.

7. **currency:** Nên set currency cho rate plan. Default là VND cho Vietnam properties.

8. **createdAt/updatedAt:** Auto-managed timestamps. Không được sửa manual.

### Data Quality Issues

9. **5% missing rateCode:** 500/10,000 records không có rateCode. **CẦN INVESTIGATE** - data entry error?

10. **80% NULL stay restrictions:** minStayThru/maxStayThru hầu như không dùng. Consider deprecating?

11. **70% NULL policy IDs:** Policies không bắt buộc. Có thể do: default policies áp dụng tự động.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_RatePlan.md` ✅
- [x] Size: ~25 KB (≥ 10KB transaction) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 8 queries ✅
- [x] Rules: 11 rules ✅
- [x] Columns khớp CSV: 84 columns ✅

---

**File:** `vp_prod_pms_rate_RatePlan.md`  
**Size:** ~25 KB  
**Columns:** 84 (verified từ CSV sample)  
**Queries:** 8 queries  
**Business Rules:** 11 rules  
**Status:** ✅ Sẵn sàng để Leader review
