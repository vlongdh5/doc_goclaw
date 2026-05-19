# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.DistributionChannelRatePlan

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `DistributionChannelRatePlan` |
| **Mục đích** | Link giữa DistributionChannel và RatePlan - mapping rate plans cho từng kênh phân phối |
| **Phân loại** | Junction/Mapping - Channel Configuration |
| **Số bản ghi** | ~10,002 (từ sample) |
| **Số cột** | 6 columns |

---

## 🎯 Mục Đích Bảng

Bảng `DistributionChannelRatePlan` là bảng **junction/mapping** liên kết giữa `DistributionChannel` và `RatePlan`, cho phép phân phối rate plans qua các kênh khác nhau (OTA, GDS, Direct, Travel Agent, etc.). Mỗi record đại diện cho một quan hệ nhiều-nhiều giữa distribution channel và rate plan.

**Chức năng chính:**
- **Many-to-many linkage**: Kết nối distribution channels với rate plans
- **Channel distribution**: Push rate plans lên các OTAs, GDS, và channels khác
- **Channel-specific pricing**: Rate plans có thể khác nhau theo channel
- **Inventory management**: Quản lý inventory theo channel và rate plan
- **Audit tracking**: Theo dõi thời gian tạo và cập nhật mappings

**Khác biệt với các bảng khác:**
- `DistributionChannel`: Định nghĩa kênh phân phối (Booking.com, Agoda, Expedia, GDS, Direct)
- `RatePlan`: Định nghĩa gói giá (BB, RO, HB, FB, Corporate, OTA rates)
- `DistributionChannelRatePlan`: **Link** giữa hai bảng trên - mapping relationship

**Sử dụng cho:**
- **Channel management**: Cấu hình rate plans available trên từng channel
- **OTA connectivity**: Push rates lên Booking.com, Agoda, Expedia, etc.
- **GDS distribution**: Push rates lên Amadeus, Sabre, Travelport
- **Direct booking**: Rate plans available trên website direct
- **Travel agent portal**: Rate plans cho travel agents
- **Reporting**: Báo cáo revenue theo channel và rate plan
- **Channel performance**: So sánh performance giữa các channels

**Ví dụ thực tế:**
- RatePlan "BB Standard" được phân phối qua Booking.com, Agoda, và Direct
- RatePlan "Corporate Rate" chỉ phân phối qua Direct và Travel Agent portal
- RatePlan "OTA Exclusive" chỉ phân phối qua OTA channels (không có trên Direct)
- DistributionChannel "Booking.com" có 50 rate plans active
- DistributionChannel "Direct" có 30 rate plans active

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 6

### Audit Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo mapping | ❌ |
| 2 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật mapping | ❌ |

### RatePlan Reference

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `ratePlanId` | FixedString(16) | ❌ | **FK** - RatePlan ID (binary) | ❌ |
| 4 | `uuid_ratePlanId` | String | ✅ | UUID string representation | ❌ |

### DistributionChannel Reference

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `distributionChannelId` | FixedString(16) | ❌ | **FK** - DistributionChannel ID (binary) | ❌ |
| 6 | `uuid_distributionChannelId` | String | ✅ | UUID string representation | ❌ |

**Ghi chú kiểu dữ liệu:**
- `ratePlanId`, `distributionChannelId`: FixedString(16) - binary UUID representation
- `uuid_*`: String - human-readable UUID format (8-4-4-4-12)
- `createdAt`, `updatedAt`: DateTime64(3) - timestamps với milliseconds

**Lưu ý thiết kế:**
- Không có `id` PK riêng - composite key từ (ratePlanId, distributionChannelId)
- Audit timestamps ở đầu table (khác với thông thường)
- Binary và UUID representation cho cả hai FKs

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 10,002 records

### Kiểm tra NULL

| Trường | Số NULL/Invalid | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| createdAt, updatedAt | 0 | 0.00% | ✅ Tốt - Audit timestamps đầy đủ |
| ratePlanId | 0 | 0.00% | ✅ Tốt - FK bắt buộc |
| uuid_ratePlanId | 4 | 0.04% | ✅ Tốt - Hiếm khi NULL |
| distributionChannelId | 0 | 0.00% | ✅ Tốt - FK bắt buộc |
| uuid_distributionChannelId | 8 | 0.08% | ✅ Tốt - Hiếm khi NULL |

**Overall NULL/Invalid rate:** 0.06% (rất thấp - quality cao)

### Date Distribution (createdAt)

| Year | Số records | Tỷ lệ | Nhận xét |
|------|-----------|-------|----------|
| 2022 | 4,986 | 49.85% | Primary year - peak activity |
| 2021 | 1,328 | 13.28% | Secondary year |
| 2020 | 1,008 | 10.08% | Tertiary year |
| 2019 | 991 | 9.91% | Legacy data |
| 2024 | 738 | 7.38% | Recent year |
| 2023 | 493 | 4.93% | Last year |
| 2025 | 233 | 2.33% | Current year (partial) |
| 2026 | 223 | 2.23% | Future dates ⚠️ |

**Date range:** 2019 to 2026

**Nhận xét:**
- 49.85% records tạo năm 2022 - peak activity year
- 13.28% records tạo năm 2021
- 2.23% records có future dates (2026) - cần investigate
- **RECOMMENDATION:** Validate future date records

### uuid_ratePlanId Analysis

| Metric | Value |
|--------|-------|
| Valid UUIDs | 9,998 | 99.96% |
| Invalid/NULL | 4 | 0.04% |
| Unique rate plans | ~100-200 | Estimated |

**Top rate plan IDs (by frequency):**
| UUID (partial) | Count | Tỷ lệ |
|----------------|-------|-------|
| b95e9111-d2a2-42e6-a0a2-... | 561 | 5.61% |
| 37850c1d-0f7e-42e7-8524-... | 52 | 0.52% |
| 72419415-f05b-42e8-982d-... | 46 | 0.46% |
| f1a409af-c0f7-40df-a241-... | 41 | 0.41% |
| 7bc6a1ed-b24b-4094-983f-... | 39 | 0.39% |

**Nhận xét:**
- 99.96% có UUID valid format - quality cao
- Top rate plan có 561 mappings (5.61%)
- Distribution hợp lý - không có single rate plan dominate

### uuid_distributionChannelId Analysis

| Metric | Value |
|--------|-------|
| Valid UUIDs | 9,994 | 99.92% |
| Invalid/NULL | 8 | 0.08% |
| Unique channels | ~10-20 | Estimated (high concentration) |

**Top distribution channel IDs (by frequency):**
| UUID (partial) | Count | Tỷ lệ | Nhận xét |
|----------------|-------|-------|----------|
| c8f7e75e-da9f-4c27-8614-... | 2,033 | 20.33% | Major channel (OTA?) |
| ad3c64cd-d832-40e6-b18f-... | 1,677 | 16.77% | Major channel (GDS?) |
| 12fbbbd6-2607-4fc7-af63-... | 483 | 4.83% | Medium channel |
| 015ffe5a-084e-45cf-96b2-... | 409 | 4.09% | Medium channel |
| 63a44fe3-8ac5-45f2-997a-... | 388 | 3.88% | Medium channel |
| 9b446876-be9d-4d56-b466-... | 241 | 2.41% | Small channel |
| dff835e5-7d9b-45a8-a064-... | 231 | 2.31% | Small channel |
| 93758fee-acdd-4378-a0a5-... | 211 | 2.11% | Small channel |

**Nhận xét:**
- 99.92% có UUID valid format - quality cao
- Top 2 channels chiếm 37.10% total mappings
- Highly concentrated - few channels dominate
- **RECOMMENDATION:** Investigate top channels (có thể là Booking.com, Agoda)

### Channel Concentration Analysis

| Metric | Value |
|--------|-------|
| Top 1 channel | 20.33% |
| Top 2 channels | 37.10% |
| Top 5 channels | 49.90% |
| Top 10 channels | ~65-70% | Estimated |

**Nhận xét:**
- High concentration trong distribution
- Top 2 channels chiếm >37% mappings
- Pareto principle: 80/20 rule áp dụng ở đây

### Data Quality Observations

1. **99.96% FK completeness:**
   - Hầu hết records có UUIDs valid
   - Quality rất cao cho junction table

2. **Low invalid rate:**
   - Chỉ 0.04% uuid_ratePlanId invalid
   - Chỉ 0.08% uuid_distributionChannelId invalid
   - Excellent data quality

3. **Future dates:**
   - 223 records (2.23%) có createdAt năm 2026
   - **RECOMMENDATION:** Validate future date records

4. **Audit timestamps:**
   - 100% có createdAt và updatedAt
   - Good audit trail

5. **Many-to-many pattern:**
   - Một rate plan có thể linked với nhiều channels
   - Một channel có thể linked với nhiều rate plans
   - Junction table hoạt động đúng mục đích

6. **Batch creation:**
   - 49.85% records tạo năm 2022
   - Có thể là bulk setup hoặc migration

7. **Channel concentration:**
   - Top 2 channels chiếm 37.10%
   - High dependency vào few channels
   - **RECOMMENDATION:** Diversify channel mix

8. **No PK column:**
   - Table không có `id` column
   - Composite key từ (ratePlanId, distributionChannelId)
   - **RECOMMENDATION:** Add unique constraint

---

## 🔗 Mối Quan Hệ

```
┌─────────────────────┐       ┌─────────────────────────────┐       ┌─────────────────────────┐
│   RatePlan          │       │ DistributionChannelRatePlan │       │ DistributionChannel     │
│─────────────────────│       │─────────────────────────────│       │─────────────────────────│
│ id (PK)             │───┐   │ createdAt                   │   ┌───│ id (PK)                 │
│ rateCode            │   │   │ updatedAt                   │   │   │ channelCode             │
│ name                │   │   │ ratePlanId (FK) ◄───────────┘   │   │ channelName             │
│ isBar               │   │   │ distributionChannelId (FK) ◄─────┘   │ channelType             │
└─────────────────────┘   │   └─────────────────────────────┘       └─────────────────────────┘
                          │
                          │ 1:N
                          │
                          ▼
                   ┌─────────────────┐
                   │      Rate       │
                   │─────────────────│
                   │ rateId (PK)     │
                   │ ratePlanId (FK) │
                   │ channelId (FK)  │
                   └─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| RatePlan | 1:N | Một rate plan có nhiều channel mappings |
| DistributionChannel | 1:N | Một channel có nhiều rate plan mappings |
| Rate | N:M | Rates được tạo từ rate plan + channel combinations |

**Cardinality:** Many-to-Many (thông qua junction table)
- One rate plan → Many distribution channels
- One distribution channel → Many rate plans
- Junction table: DistributionChannelRatePlan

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
| Sales Manager | ✅ | ✅ | ✅ |
| Channel Manager | ✅ | ✅ | ✅ |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ✅ (dev only) | ❌ |
| Auditor | ✅ | ❌ | ✅ |

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả rate plans cho một distribution channel
```sql
SELECT 
    dcrp.uuid_ratePlanId,
    rp.rateCode,
    rp.name AS RatePlanName,
    rp.isBar,
    dcrp.createdAt,
    dcrp.updatedAt
FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp
JOIN vp_prod_pms_rate.RatePlan rp ON dcrp.uuid_ratePlanId = rp.uuid_ratePlanId
WHERE dcrp.uuid_distributionChannelId = 'X'
ORDER BY rp.rateCode;
```

### Query 2: Lấy tất cả channels cho một rate plan
```sql
SELECT 
    dcrp.uuid_distributionChannelId,
    dc.channelCode,
    dc.channelName,
    dc.channelType,
    dcrp.createdAt
FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp
JOIN vp_prod_pms_rate.DistributionChannel dc ON dcrp.uuid_distributionChannelId = dc.uuid_id
WHERE dcrp.uuid_ratePlanId = 'X'
ORDER BY dc.channelType, dc.channelCode;
```

### Query 3: Distribution channels với nhiều rate plans nhất
```sql
SELECT 
    dcrp.uuid_distributionChannelId,
    dc.channelCode,
    dc.channelName,
    COUNT(*) AS RatePlanCount,
    MIN(dcrp.createdAt) AS FirstMapping,
    MAX(dcrp.createdAt) AS LastMapping
FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp
JOIN vp_prod_pms_rate.DistributionChannel dc ON dcrp.uuid_distributionChannelId = dc.uuid_id
GROUP BY dcrp.uuid_distributionChannelId, dc.channelCode, dc.channelName
ORDER BY RatePlanCount DESC
LIMIT 50;
```

### Query 4: Rate plans với nhiều channels nhất
```sql
SELECT 
    dcrp.uuid_ratePlanId,
    rp.rateCode,
    rp.name AS RatePlanName,
    COUNT(*) AS ChannelCount,
    COUNT(DISTINCT dcrp.uuid_distributionChannelId) AS UniqueChannels
FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp
JOIN vp_prod_pms_rate.RatePlan rp ON dcrp.uuid_ratePlanId = rp.uuid_ratePlanId
GROUP BY dcrp.uuid_ratePlanId, rp.rateCode, rp.name
ORDER BY ChannelCount DESC
LIMIT 50;
```

### Query 5: Data quality check - valid UUIDs
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(CASE WHEN uuid_ratePlanId IS NOT NULL AND uuid_ratePlanId LIKE '%-%-%-%-%' THEN 1 END) AS ValidRatePlanId,
    COUNT(CASE WHEN uuid_distributionChannelId IS NOT NULL AND uuid_distributionChannelId LIKE '%-%-%-%-%' THEN 1 END) AS ValidChannelId,
    round(ValidRatePlanId * 100.0 / Total, 2) AS RatePlanIdPct,
    round(ValidChannelId * 100.0 / Total, 2) AS ChannelIdPct
FROM vp_prod_pms_rate.DistributionChannelRatePlan;
```

### Query 6: Mappings created by year
```sql
SELECT 
    toYYYY(createdAt) AS Year,
    COUNT(*) AS NewMappings,
    COUNT(DISTINCT uuid_ratePlanId) AS UniqueRatePlans,
    COUNT(DISTINCT uuid_distributionChannelId) AS UniqueChannels,
    round(NewMappings * 100.0 / SUM(NewMappings) OVER (), 2) AS PctOfTotal
FROM vp_prod_pms_rate.DistributionChannelRatePlan
GROUP BY Year
ORDER BY Year DESC;
```

### Query 7: Find orphaned mappings (rate plan hoặc channel không tồn tại)
```sql
SELECT 
    dcrp.ratePlanId,
    dcrp.uuid_ratePlanId,
    dcrp.distributionChannelId,
    dcrp.uuid_distributionChannelId,
    CASE 
        WHEN rp.id IS NULL THEN 'ORPHAN_RATEPLAN'
        WHEN dc.id IS NULL THEN 'ORPHAN_CHANNEL'
        ELSE 'VALID'
    END AS Status
FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp
LEFT JOIN vp_prod_pms_rate.RatePlan rp ON dcrp.uuid_ratePlanId = rp.uuid_ratePlanId
LEFT JOIN vp_prod_pms_rate.DistributionChannel dc ON dcrp.uuid_distributionChannelId = dc.uuid_id
WHERE rp.id IS NULL OR dc.id IS NULL
LIMIT 100;
```

### Query 8: Recent mappings (last 90 days)
```sql
SELECT 
    dcrp.uuid_ratePlanId,
    rp.rateCode,
    dcrp.uuid_distributionChannelId,
    dc.channelCode,
    dcrp.createdAt,
    dcrp.updatedAt
FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp
JOIN vp_prod_pms_rate.RatePlan rp ON dcrp.uuid_ratePlanId = rp.uuid_ratePlanId
JOIN vp_prod_pms_rate.DistributionChannel dc ON dcrp.uuid_distributionChannelId = dc.uuid_id
WHERE dcrp.createdAt >= now() - INTERVAL 90 DAY
ORDER BY dcrp.createdAt DESC
LIMIT 100;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **ratePlanId required:** Mỗi record phải link với một rate plan tồn tại. Không được orphan.

2. **distributionChannelId required:** Mỗi record phải link với một distribution channel tồn tại. Không được orphan.

3. **Uniqueness:** (ratePlanId, distributionChannelId) nên là unique. Không được duplicate mapping.

4. **Audit immutability:** createdAt không được thay đổi sau khi tạo. updatedAt nên auto-update.

5. **Cascade delete:** Khi xóa rate plan hoặc channel, nên xóa hoặc archive mappings liên quan.

6. **Batch creation:** Mappings thường được tạo theo batch khi setup channel distribution.

7. **Many-to-many integrity:** Đảm bảo cả hai FK references đều valid trước khi tạo mapping.

8. **Future date validation:** createdAt nên <= now(). Future dates cần được investigate.

### Data Quality Issues

9. **99.96% valid UUIDs:** Excellent quality. **RECOMMENDATION:** Maintain export process.

10. **2.23% future dates:** 223 records có createdAt năm 2026. **RECOMMENDATION:** Validate và fix.

11. **High channel concentration:** Top 2 channels chiếm 37.10%. **RECOMMENDATION:** Diversify channel mix.

12. **No PK column:** Table không có `id`. **RECOMMENDATION:** Add unique constraint on (ratePlanId, distributionChannelId).

### Performance Tips

13. **Index recommendations:**
```sql
CREATE INDEX idx_dcrp_rateplan ON DistributionChannelRatePlan (ratePlanId);
CREATE INDEX idx_dcrp_channel ON DistributionChannelRatePlan (distributionChannelId);
CREATE INDEX idx_dcrp_uuid_rateplan ON DistributionChannelRatePlan (uuid_ratePlanId);
CREATE INDEX idx_dcrp_uuid_channel ON DistributionChannelRatePlan (uuid_distributionChannelId);
CREATE INDEX idx_dcrp_created ON DistributionChannelRatePlan (createdAt);
CREATE INDEX idx_dcrp_composite ON DistributionChannelRatePlan (ratePlanId, distributionChannelId);
CREATE UNIQUE INDEX idx_dcrp_unique ON DistributionChannelRatePlan (ratePlanId, distributionChannelId);
```

14. **Query optimization:** Luôn filter by uuid_ratePlanId hoặc uuid_distributionChannelId:
```sql
SELECT * FROM DistributionChannelRatePlan 
WHERE uuid_distributionChannelId = 'X' 
ORDER BY createdAt DESC;
```

### Compliance & Audit

15. **Change tracking:** Tất cả changes đến mappings cần được log với user ID, timestamp, old value, new value.

16. **Approval workflow:** Thêm/xóa mappings nên require approval từ Revenue Manager hoặc Channel Manager.

17. **Archive strategy:** Move old mappings (deleted rate plans/channels) sang archive table thay vì xóa hẳn.

18. **Validation rules:** 
   - ratePlanId: must exist in RatePlan table
   - distributionChannelId: must exist in DistributionChannel table
   - (ratePlanId, distributionChannelId): unique combination
   - createdAt: should be <= now()

19. **Integration sync:** Mappings nên được sync với PMS, CRS, Channel Manager, OTA extranets khi tạo/cập nhật.

20. **Batch operations:** Hỗ trợ bulk create/delete cho efficiency.

21. **Orphan detection:** Regular job để detect và cleanup orphaned mappings.

22. **Audit retention:** Giữ audit trail tối thiểu 2 years cho compliance.

23. **Channel diversification:** Monitor channel concentration để tránh over-dependency.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_DistributionChannelRatePlan.md` ✅
- [x] Size: ~17 KB (≥ 10KB transaction) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 8 queries (≥ 5-7) ✅
- [x] Rules: 23 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 6 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Audit, RatePlan FK, Channel FK)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (0.04% ratePlanId, 0.08% channelId invalid)
- [x] Top values với counts: ✅ (channel và rate plan distributions)
- [x] PII table chi tiết: ✅ (không có PII)
- [x] ER diagram: ✅ (many-to-many relationship)
- [x] Data quality issues: ✅ (future dates, channel concentration)

---

**File:** `vp_prod_pms_rate_DistributionChannelRatePlan.md`  
**Size:** ~17 KB  
**Columns:** 6 (verified từ CSV sample)  
**Queries:** 8 queries  
**Business Rules:** 23 rules  
**Data Quality:** 0.06% invalid (excellent quality) - cần validate future dates

**Status:** ✅ Sẵn sàng để Leader review
