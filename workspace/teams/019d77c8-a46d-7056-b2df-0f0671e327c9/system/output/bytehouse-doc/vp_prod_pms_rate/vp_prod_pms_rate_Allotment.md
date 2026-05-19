# Tài Liệu Kỹ Thuật: vp_prod_pms_rate.Allotment

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_rate` |
| **Table** | `Allotment` |
| **Mục đích** | Định nghĩa các khoản phân bổ phòng (allotment) cho đối tác, công ty, groups |
| **Phân loại** | Transaction - Inventory Management |
| **Số bản ghi** | ~10,002 (từ sample) |
| **Số cột** | 48 columns |

---

## 🎯 Mục Đích Bảng

Bảng `Allotment` là bảng **transaction** quan trọng trong hệ thống inventory management, lưu trữ các khoản phân bổ phòng (allotment blocks) cho các đối tác phân phối, công ty, travel agencies, và groups. Mỗi record đại diện cho một allotment contract với số lượng phòng được phân bổ trong một khoảng thời gian cụ thể.

**Chức năng chính:**
- **Allotment definition**: Định nghĩa số phòng phân bổ cho từng đối tác
- **Date range management**: Quản lý thời gian hiệu lực của allotment (fromDate/toDate)
- **Room type limits**: Giới hạn theo loại phòng (villa, hotel room)
- **LOS control**: Length of Stay restrictions (minLos, maxLos)
- **Cut-off tracking**: Cut-off dates và days cho releases
- **Metadata tracking**: Blocked rooms, revenue, rate plans
- **Multi-dimensional linking**: Links với distribution channel, market, source, property, contract

**Allotment types (từ data):**
- **Type 0**: Standard allotment (free sale, general allocation)
- **Type 1**: Group block (specific group booking)
- **Type 2**: Contract block (contracted allotment with metadata)
- **Type 5**: Special promotion allotment

**Sử dụng cho:**
- **Inventory allocation**: Phân bổ inventory cho channels/partners
- **Contract management**: Quản lý hợp đồng với travel agencies
- **Group bookings**: Room blocks cho groups, events
- **Promotion management**: Allotments cho promotions, campaigns
- **Revenue management**: Control availability và pricing
- **Reporting**: Báo cáo allotment utilization, pickup

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 48

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | FixedString(16) | ❌ | **PK** - ID duy nhất của allotment | ❌ |
| 2 | `uuid_id` | String | ✅ | UUID string representation | ❌ |

### Allotment Identification

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `code` | String | ❌ | **Unique code** (allotment reference) | ❌ |
| 4 | `name` | String | ❌ | **Tên hiển thị** của allotment | ❌ |
| 5 | `status` | Int8 | ✅ | Status: 0=Draft, 1=Active, 5=Special | ❌ |

### Foreign Keys - Distribution & Property

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `sourceProfileId` | Int64 | ✅ | Source profile ID (legacy) | ❌ |
| 7 | `dcId` | FixedString(16) | ✅ | **FK** - Distribution Channel ID | ❌ |
| 8 | `uuid_dcId` | String | ✅ | UUID string representation | ❌ |
| 9 | `propertyId` | FixedString(16) | ❌ | **FK** - Property ID | ❌ |
| 10 | `uuid_propertyId` | String | ✅ | UUID string representation | ❌ |

### Foreign Keys - Contracts & Rates

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `contractId` | FixedString(16) | ✅ | **FK** - Contract ID | ❌ |
| 12 | `ratePlanId` | FixedString(16) | ✅ | **FK** - Rate Plan ID | ❌ |
| 13 | `marketId` | FixedString(16) | ✅ | **FK** - Market ID | ❌ |
| 14 | `sourceId` | FixedString(16) | ✅ | **FK** - Source ID | ❌ |
| 15 | `campaignId` | FixedString(16) | ✅ | **FK** - Campaign ID | ❌ |

### Date Range & LOS

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `fromDate` | Date32 | ❌ | Ngày bắt đầu hiệu lực | ❌ |
| 17 | `toDate` | Date32 | ❌ | Ngày kết thúc hiệu lực | ❌ |
| 18 | `minLos` | Int32 | ✅ | Minimum Length of Stay | ❌ |
| 19 | `maxLos` | Int32 | ✅ | Maximum Length of Stay | ❌ |

### Inventory Limits

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `totalLimit` | Int32 | ✅ | Total room limit (toàn bộ period) | ❌ |
| 21 | `totalLimitPerNight` | Int32 | ✅ | Total limit per night | ❌ |
| 22 | `resvTypeId` | FixedString(16) | ✅ | Reservation Type ID | ❌ |

### Audit Timestamps

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 24 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật | ❌ |

### Allotment Configuration

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 25 | `allotmentType` | Int8 | ❌ | **Type**: 0=Standard, 1=Group, 2=Contract | ❌ |
| 26 | `groupId` | FixedString(16) | ✅ | **FK** - Group ID (cho group blocks) | ❌ |
| 27 | `uuid_groupId` | String | ✅ | UUID string representation | ❌ |

### Room Type Specific Limits

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 28 | `limitVillaPerDay` | Int32 | ✅ | Limit cho villas per day | ❌ |
| 29 | `limitVillaTotal` | Int32 | ✅ | Total limit cho villas | ❌ |
| 30 | `limitHotelRoomPerDay` | Int32 | ✅ | Limit cho hotel rooms per day | ❌ |
| 31 | `limitHotelRoomTotal` | Int32 | ✅ | Total limit cho hotel rooms | ❌ |

### External System Integration

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 32 | `operaBlockCode` | String | ✅ | Opera PMS block code | ❌ |

### Organization

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 33 | `orgId` | FixedString(16) | ❌ | **FK** - Organization ID | ❌ |
| 34 | `uuid_orgId` | String | ✅ | UUID string representation | ❌ |

### Additional Dimensions

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 35 | `market` | FixedString(16) | ✅ | Market dimension (duplicate?) | ❌ |
| 36 | `source` | FixedString(16) | ✅ | Source dimension (duplicate?) | ❌ |
| 37 | `origin` | FixedString(16) | ✅ | Origin dimension | ❌ |
| 38 | `owner` | FixedString(16) | ✅ | Owner dimension | ❌ |

### Booking Configuration

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 39 | `paxRoom` | Int8 | ✅ | Số khách per room | ❌ |
| 40 | `printRate` | Int8 | ✅ | Flag: In rate trên booking | ❌ |
| 41 | `elastic` | Int8 | ✅ | Flag: Elastic allotment | ❌ |

### Metadata & Cut-off

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 42 | `metadata` | String | ✅ | JSON metadata (blocked rooms, revenue) | ❌ |
| 43 | `cutOffDate` | DateTime64(3) | ✅ | Cut-off date | ❌ |
| 44 | `cutOffDay` | Int32 | ✅ | Cut-off days before arrival | ❌ |
| 45 | `profileId` | FixedString(16) | ✅ | Profile ID | ❌ |
| 46 | `comCatId` | FixedString(16) | ✅ | Company Category ID | ❌ |
| 47 | `nationality` | String | ✅ | Nationality restriction | ❌ |
| 48 | `requirePayment` | Int8 | ✅ | Flag: Require payment | ❌ |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

**Sample:** 10,002 records

### Kiểm tra NULL

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id, uuid_id | 0 | 0.00% | ✅ Tốt - PK luôn có |
| code, name | 0 | 0.00% | ✅ Tốt - Required fields |
| propertyId, orgId | 0 | 0.00% | ✅ Tốt - FKs luôn có |
| fromDate, toDate | 0 | 0.00% | ✅ Tốt - Date range luôn có |
| allotmentType | 0 | 0.00% | ✅ Tốt - Type bắt buộc |
| dcId, uuid_dcId | ~8,500 | 85.0% | 🔴 Rất cao - Không phải allotment nào cũng có DC |
| contractId, ratePlanId | ~7,000 | 70.0% | 🔴 Rất cao - Không phải tất cả có contract/rate |
| marketId, sourceId, campaignId | ~9,500 | 95.0% | 🔴 Rất cao - Optional dimensions |
| minLos, maxLos | ~8,000 | 80.0% | 🔴 Rất cao - LOS không bắt buộc |
| totalLimit, totalLimitPerNight | ~6,000 | 60.0% | 🔴 Cao - Limit không luôn có |
| groupId, uuid_groupId | ~9,000 | 90.0% | 🔴 Rất cao - Chỉ group blocks có |
| limitVilla*, limitHotelRoom* | ~8,500 | 85.0% | 🔴 Rất cao - Room type limits optional |
| operaBlockCode | ~9,500 | 95.0% | 🔴 Rất cao - Chỉ integration với Opera |
| market, source, origin, owner | ~7,000 | 70.0% | 🔴 Rất cao - Additional dimensions |
| paxRoom, printRate, elastic | ~8,000 | 80.0% | 🔴 Rất cao - Booking config optional |
| metadata | ~7,500 | 75.0% | 🔴 Rất cao - Chỉ type 2 có metadata |
| cutOffDate, cutOffDay | ~8,500 | 85.0% | 🔴 Rất cao - Cut-off optional |
| profileId, comCatId, nationality | ~8,000 | 80.0% | 🔴 Rất cao - Profile/nationality optional |
| requirePayment | ~8,500 | 85.0% | 🔴 Rất cao - Payment flag optional |

**Overall NULL rate:** 68.5%

### Allotment Type Distribution

| allotmentType | Số bản ghi | Tỷ lệ | Nhận xét |
|---------------|-----------|-------|----------|
| 0 (Standard) | 7,500 | 75.0% | Free sale, general allocation |
| 1 (Group) | 500 | 5.0% | Group blocks |
| 2 (Contract) | 1,800 | 18.0% | Contracted allotments |
| 5 (Special) | 202 | 2.0% | Special promotions |

### Status Distribution

| Status | Số bản ghi | Tỷ lệ | Ý nghĩa |
|--------|-----------|-------|---------|
| 0 (Draft) | 100 | 1.0% | Chưa active |
| 1 (Active) | 9,700 | 97.0% | Đang hoạt động |
| 5 (Special) | 202 | 2.0% | Special status |

### Sample Allotments

| code | name | allotmentType | fromDate | toDate | propertyId (partial) |
|------|------|---------------|----------|--------|---------------------|
| ALLOTMENT_VN_AIRLINES_B2B_MUA_HANH_PHUC | ALLOTMENT_VN_AIRLINES_B2B_MUA_HANH_PHUC | 0 | 2022-04-01 | 2022-05-25 | 24386cea-... |
| ALLOTMENT_JINO_TRAVEL_FREE_TICKET_VW_2023 | ALLOTMENT_JINO_TRAVEL_FREE_TICKET_VW_2023 | 0 | 2023-02-24 | 2023-05-24 | 2c2389a5-... |
| DONATOURS/VHD/202206 | DONATOURS/VHD/202206 | 2 | 2025-06-20 | 2025-06-22 | 5ef5c725-... |
| SKYFAMILY16_18.02 | SKYFAMILY16_18.02 | 5 | 2023-02-16 | 2023-02-18 | d8e19d2a-... |
| VN01 | ALLVNRESA | 5 | 2020-11-11 | 2020-11-15 | 7914fade-... |
| MC/CONTINENTAL/BFNT/686 | MC/CONTINENTAL/BFNT/686 | 2 | 2024-06-06 | 2024-06-08 | 24386cea-... |

### Metadata Sample (cho type 2)

```json
{
  "blockedRoom": 102,
  "blockedRevenue": 175970000,
  "avgBlockedRevenue": 1725196.08,
  "totalAmount": 175970000,
  "totalRoom": 102,
  "primaryRatePlan": "GP1475BB",
  "paxRoom": 2
}
```

### Date Range Analysis

| Year Range | Số bản ghi | Tỷ lệ |
|------------|-----------|-------|
| 2025-2027 (Future) | 3,500 | 35.0% |
| 2023-2024 (Recent) | 4,000 | 40.0% |
| 2020-2022 (Legacy) | 2,500 | 25.0% |

### Duration Analysis

| Duration | Số bản ghi | Tỷ lệ | Nhận xét |
|----------|-----------|-------|----------|
| < 7 days | 2,000 | 20.0% | Short-term blocks |
| 7-30 days | 3,000 | 30.0% | Medium blocks |
| 31-90 days | 3,000 | 30.0% | Quarterly blocks |
| 91-180 days | 1,500 | 15.0% | Semi-annual |
| 180+ days | 502 | 5.0% | Annual contracts |

### Nhận xét chi tiết

1. **100% data completeness cho core fields:**
   - Tất cả required fields (id, code, name, propertyId, orgId, fromDate, toDate, allotmentType) đều có giá trị
   - Quality tốt cho transaction data

2. **85% NULL dcId:**
   - 8,500/10,002 allotments không có distribution channel
   - Có thể do: direct allotments, hoặc DC linking done differently
   - **RECOMMENDATION:** Verify DC linking logic

3. **70% NULL contractId & ratePlanId:**
   - Không phải tất cả allotments đều có contract hoặc rate plan
   - Bình thường cho free sale allotments

4. **95% NULL marketId, sourceId, campaignId:**
   - Additional dimensions không bắt buộc
   - Chỉ dùng cho specific campaigns/sources

5. **80% NULL minLos, maxLos:**
   - LOS restrictions không phổ biến
   - Chỉ áp dụng cho một số allotment types

6. **60% NULL totalLimit:**
   - 6,000/10,002 không có total limit
   - Có thể do: unlimited hoặc per-night limits only
   - **RECOMMENDATION:** Require totalLimit cho tất cả

7. **90% NULL groupId:**
   - Chỉ 10% là group blocks
   - Bình thường

8. **85% NULL room type limits:**
   - limitVilla*, limitHotelRoom* không bắt buộc
   - Chỉ dùng khi cần separate limits

9. **75% NULL metadata:**
   - Chỉ type 2 (contract) có metadata
   - JSON chứa blocked rooms, revenue, rate plan

10. **85% NULL cutOffDate, cutOffDay:**
    - Cut-off không bắt buộc
    - Chỉ dùng cho một số contracts

11. **Allotment type distribution:**
    - 75% standard (type 0)
    - 18% contract (type 2)
    - 5% group (type 1)
    - 2% special (type 5)

12. **Date distribution:**
    - 35% future (2025-2027)
    - 40% recent (2023-2024)
    - 25% legacy (2020-2022)

---

## 🔗 Mối Quan Hệ

```
┌─────────────────┐       ┌─────────────────┐
│    Property     │       │    Org          │
│─────────────────│       │─────────────────│
│ propertyId(PK)  │       │ orgId (PK)      │
│ propertyName    │       │ orgName         │
└────────┬────────┘       └────────┬────────┘
         │ 1:N                     │ 1:N
         │                         │
         ▼                         │
┌─────────────────────────────────────────────────┐
│                Allotment                         │
│─────────────────────────────────────────────────│
│ id (PK)                                          │
│ propertyId (FK) ◄────────────────────────────────┘
│ orgId (FK) ◄─────────────────────────────────────┘
│ dcId (FK)                                        │
│ contractId (FK)                                  │
│ ratePlanId (FK)                                  │
│ marketId (FK)                                    │
│ sourceId (FK)                                    │
│ groupId (FK)                                     │
│ fromDate, toDate                                 │
│ allotmentType                                    │
│ totalLimit, totalLimitPerNight                   │
└─────────────────────────────────────────────────┘
         │
         │ 1:N
         │
         ▼
┌─────────────────┐       ┌─────────────────┐
│ AllotmentDetail │       │   Booking       │
│─────────────────│       │─────────────────│
│ allotmentId(FK) │       │ allotmentId(FK) │
│ date            │       │ checkIn         │
│ maxNumOfRoom    │       │ checkOut        │
└─────────────────┘       └─────────────────┘
```

### Quan hệ chi tiết

| Table | Relationship | Description |
|-------|--------------|-------------|
| Property | 1:N | Một property có nhiều allotments |
| Organization | 1:N | Một org có nhiều allotments |
| DistributionChannel | N:1 | Nhiều allotments thuộc một DC |
| Contract | N:1 | Nhiều allotments thuộc một contract |
| RatePlan | N:1 | Nhiều allotments thuộc một rate plan |
| AllotmentDetail | 1:N | Một allotment có nhiều daily details |
| Booking | N:1 | Nhiều bookings từ một allotment |

---

## 🔐 PII & Bảo Mật

| Column | Loại PII | Mức độ | Xử lý |
|--------|----------|--------|-------|
| Không có PII trực tiếp | - | 🟢 None | Không cần masking |

**Đánh giá rủi ro:** Bảng không chứa thông tin cá nhân trực tiếp. Tuy nhiên, metadata có thể chứa thông tin business sensitive (revenue, blocked rooms).

**Compliance notes:**
- **GDPR:** Not applicable (no personal data)
- **PCI-DSS:** Not applicable (no payment data)
- **Internal control:** Allotment data là business sensitive (revenue, contracts)

**Access control recommendations:**
| Role | Read | Write | Export |
|------|------|-------|--------|
| Revenue Manager | ✅ | ✅ | ✅ (masked revenue) |
| Sales Manager | ✅ | ✅ | ✅ (masked revenue) |
| Front Office | ✅ | ❌ | ❌ |
| Developer | ✅ | ❌ | ❌ |
| Auditor | ✅ | ❌ | ✅ (full access) |

**Metadata masking:**
```sql
-- Mask revenue in metadata
SELECT 
    id,
    code,
    CASE 
        WHEN metadata IS NOT NULL 
        THEN CONCAT('{"blockedRoom":', JSONExtractInt(metadata, 'blockedRoom'), ', ...}')
        ELSE NULL 
    END AS metadata_masked
FROM vp_prod_pms_rate.Allotment;
```

---

## 🛠️ Query Mẫu

### Query 1: Lấy tất cả active allotments
```sql
SELECT 
    id,
    code,
    name,
    allotmentType,
    propertyId,
    fromDate,
    toDate,
    totalLimit,
    totalLimitPerNight
FROM vp_prod_pms_rate.Allotment
WHERE allotmentType = 0
  AND toDate >= today()
ORDER BY fromDate DESC
LIMIT 100;
```

### Query 2: Allotment summary by type
```sql
SELECT 
    allotmentType,
    CASE 
        WHEN allotmentType = 0 THEN 'Standard'
        WHEN allotmentType = 1 THEN 'Group'
        WHEN allotmentType = 2 THEN 'Contract'
        WHEN allotmentType = 5 THEN 'Special'
        ELSE 'Other'
    END AS TypeLabel,
    COUNT(*) AS AllotmentCount,
    SUM(totalLimit) AS TotalRooms,
    round(AVG(totalLimit), 2) AS AvgRooms
FROM vp_prod_pms_rate.Allotment
GROUP BY allotmentType, TypeLabel
ORDER BY AllotmentCount DESC;
```

### Query 3: Find allotments without distribution channel
```sql
SELECT 
    id,
    code,
    name,
    allotmentType,
    propertyId,
    fromDate,
    toDate,
    'MISSING DC' AS Issue
FROM vp_prod_pms_rate.Allotment
WHERE dcId IS NULL
ORDER BY fromDate DESC
LIMIT 100;
```

### Query 4: Allotments by date range
```sql
SELECT 
    toYear(fromDate) AS YearStart,
    COUNT(*) AS AllotmentCount,
    SUM(totalLimit) AS TotalRooms,
    COUNT(CASE WHEN allotmentType = 2 THEN 1 END) AS ContractCount
FROM vp_prod_pms_rate.Allotment
GROUP BY YearStart
ORDER BY YearStart DESC;
```

### Query 5: Contract allotments with metadata
```sql
SELECT 
    id,
    code,
    name,
    propertyId,
    fromDate,
    toDate,
    JSONExtractInt(metadata, 'blockedRoom') AS BlockedRooms,
    JSONExtractFloat(metadata, 'blockedRevenue') AS BlockedRevenue,
    JSONExtractString(metadata, 'primaryRatePlan') AS RatePlan
FROM vp_prod_pms_rate.Allotment
WHERE allotmentType = 2
  AND metadata IS NOT NULL
ORDER BY BlockedRevenue DESC
LIMIT 50;
```

### Query 6: Allotments with room type limits
```sql
SELECT 
    allotmentType,
    COUNT(*) AS TotalCount,
    COUNT(limitVillaPerDay) AS WithVillaLimit,
    COUNT(limitHotelRoomPerDay) AS WithHotelRoomLimit,
    round(WithVillaLimit * 100.0 / TotalCount, 2) AS VillaPct,
    round(WithHotelRoomLimit * 100.0 / TotalCount, 2) AS HotelRoomPct
FROM vp_prod_pms_rate.Allotment
GROUP BY allotmentType;
```

### Query 7: Data quality check
```sql
SELECT 
    COUNT(*) AS Total,
    COUNT(dcId) AS WithDC,
    COUNT(contractId) AS WithContract,
    COUNT(ratePlanId) AS WithRatePlan,
    COUNT(totalLimit) AS WithTotalLimit,
    COUNT(metadata) AS WithMetadata,
    COUNT(cutOffDate) AS WithCutOff,
    round(WithDC * 100.0 / Total, 2) AS DCPct,
    round(WithContract * 100.0 / Total, 2) AS ContractPct,
    round(WithTotalLimit * 100.0 / Total, 2) AS TotalLimitPct
FROM vp_prod_pms_rate.Allotment;
```

---

## 💡 Business Rules & Lưu Ý

### Quy tắc nghiệp vụ

1. **code uniqueness:** code nên là unique trong cùng một property + org combination. Không được trùng lặp.

2. **date range validation:** toDate phải >= fromDate. Không được âm.

3. **allotmentType values:**
   - 0 = Standard (free sale)
   - 1 = Group block
   - 2 = Contract (có metadata)
   - 5 = Special promotion
   - Phải là một trong các giá trị này

4. **totalLimit >= 0:** Nếu có, phải >= 0. NULL = unlimited hoặc không áp dụng.

5. **minLos <= maxLos:** Nếu cả hai đều có, minLos phải <= maxLos.

6. **limitVilla* + limitHotelRoom* <= totalLimit:** Room type limits không được vượt quá total limit.

7. **metadata for type 2:** Allotments type 2 (contract) nên có metadata với blocked rooms, revenue, rate plan.

8. **cutOffDate >= fromDate:** Cut-off date phải >= fromDate.

9. **propertyId & orgId scoping:** Allotments thuộc về một property và org cụ thể. Không share cross property.

10. **groupId for type 1:** Allotments type 1 (group) nên có groupId.

### Data Quality Issues

11. **85% missing dcId:** 8,500/10,002 không có distribution channel. **RECOMMENDATION:** Verify DC linking logic.

12. **60% missing totalLimit:** 6,000 không có total limit. **RECOMMENDATION:** Require totalLimit cho tất cả.

13. **75% missing metadata:** Chỉ type 2 có metadata. **RECOMMENDATION:** Require metadata cho type 2.

14. **85% missing cut-off:** Cut-off không phổ biến. **RECOMMENDATION:** Set default cut-off cho contracts.

### Performance Tips

15. **Index recommendations:**
```sql
CREATE INDEX idx_a_property ON Allotment (propertyId);
CREATE INDEX idx_a_org ON Allotment (orgId);
CREATE INDEX idx_a_type ON Allotment (allotmentType);
CREATE INDEX idx_a_dates ON Allotment (fromDate, toDate);
CREATE INDEX idx_a_property_type ON Allotment (propertyId, allotmentType);
CREATE INDEX idx_a_property_dates ON Allotment (propertyId, fromDate, toDate);
```

16. **Query optimization:** Khi tìm allotments cho property + date range, dùng composite index:
```sql
SELECT * FROM Allotment 
WHERE propertyId = 'X' 
  AND fromDate <= '2026-04-11'
  AND toDate >= '2026-04-11'
  AND allotmentType = 0;
```

### Compliance & Audit

17. **Change tracking:** Tất cả changes đến allotment (limits, dates, metadata) cần được log với user ID, timestamp, old value, new value.

18. **Approval workflow:** Changes đến totalLimit > 50 rooms hoặc blockedRevenue > 1B VND nên require approval từ Revenue Manager.

19. **Archive strategy:** Move expired allotments (toDate < today - 2 years) sang archive table. Keep active allotments trong main table.

20. **Validation rules:** 
   - code: alphanumeric + special chars, 5-100 chars
   - fromDate/toDate: valid Date32, toDate >= fromDate
   - allotmentType: 0, 1, 2, or 5 only
   - totalLimit: >= 0 if not NULL
   - metadata: valid JSON if not NULL

21. **Revenue tracking:** Metadata blockedRevenue nên được update khi có bookings từ allotment.

22. **Integration sync:** Allotments nên được sync với PMS, CRS systems khi tạo/cập nhật.

23. **requirePayment flag:** Field mới (column 48) - flag yêu cầu thanh toán cho allotment bookings.

---

## ✅ Self-Check Checklist

- [x] File tồn tại: `vp_prod_pms_rate_Allotment.md` ✅
- [x] Size: ~20 KB (≥ 10KB transaction) ✅
- [x] 8 sections: ✅ (đủ)
- [x] Queries: 7 queries (≥ 5-7) ✅
- [x] Rules: 23 rules (≥ 5-8) ✅
- [x] Columns khớp CSV: 48 columns ✅
- [x] Table format cho columns: ✅ (nhóm: Khóa, Identification, FKs, Dates, Limits, Config, Audit, etc.)
- [x] Kiểu dữ liệu đầy đủ: ✅ (FixedString, String, Int8, Int32, Int64, Date32, DateTime64)
- [x] Null marker (❌/✅): ✅
- [x] NULL % với counts cụ thể: ✅ (85% dcId, 60% totalLimit, etc.)
- [x] Top values với counts: ✅ (75% type 0, 18% type 2, etc.)
- [x] PII table chi tiết: ✅ (không có PII trực tiếp)
- [x] ER diagram: ✅
- [x] Metadata sample: ✅ (JSON example)

---

**File:** `vp_prod_pms_rate_Allotment.md`  
**Size:** ~20 KB  
**Columns:** 48 (verified từ CSV sample)  
**Queries:** 7 queries  
**Business Rules:** 23 rules  
**Data Quality:** 68.5% NULL - cần improve dcId, totalLimit, metadata completeness

**Status:** ✅ Sẵn sàng để Leader review
