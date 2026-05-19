# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.OrderDetails

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `OrderDetails` |
| **Mục đích** | Lưu trữ chi tiết từng món hàng trong đơn hàng F&B |
| **Phân loại** | Bảng nghiệp vụ Secondary F&B - Order Line Items |
| **Cập nhật** | Real-time (mọi thay đổi món hàng đều ghi nhận ngay) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `OrderDetails` là **bảng chi tiết món hàng** của module F&B POS, ghi nhận từng món hàng cụ thể trong mỗi đơn hàng. Mỗi record trong bảng này đại diện cho một dòng món hàng với đầy đủ thông tin về số lượng, đơn giá, thành tiền, thuế, phí dịch vụ, giảm giá và các metadata liên quan.

Vai trò của bảng này trong F&B flow: khi một đơn hàng được tạo trong bảng `Orders`, các món hàng được thêm vào sẽ tạo ra nhiều records trong bảng này. Đây là **source of truth** cho báo cáo chi tiết doanh thu theo món, phân tích hiệu suất menu, tracking nguyên liệu, và tính giá vốn.

**Use cases chính:**
- **Order line items**: Chi tiết từng món hàng trong đơn hàng
- **Menu item performance**: Phân tích món hàng bán chạy, doanh thu theo món
- **Recipe cost analysis**: Link với nguyên liệu để tính giá vốn
- **Kitchen operations**: Theo dõi trạng thái chế biến từng món
- **Inventory integration**: Trừ kho nguyên liệu dựa trên số lượng bán
- **Combo/Condiment tracking**: Quản lý món kèm, gia vị, tùy chọn

**Khác biệt với bảng khác:**
- `Orders`: Header đơn hàng → `OrderDetails`: Chi tiết món hàng
- `MenuItems`: Master data món → `OrderDetails`: Instance bán thực tế
- `OrderPayments`: Thanh toán → `OrderDetails`: Doanh thu chi tiết

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 94  
**Tổng số bản ghi:** ~80M+ (estimated từ sample 10K)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của order detail | ❌ |
| 2 | `RootId` | FixedString(16) | ✅ | ID gốc (split orders) | ❌ |
| 3 | `ParentId` | FixedString(16) | ✅ | ID order detail cha (combo) | ❌ |
| 4 | `OrderId` | FixedString(16) | ❌ | FK - ID đơn hàng | ❌ |
| 5 | `IsDelete` | Int8 | ❌ | Flag: Đã xóa | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `CreatedDate` | DateTime64(6) | ❌ | Thời điểm tạo | ❌ |
| 7 | `ModifiedDate` | DateTime64(6) | ✅ | Thời điểm sửa cuối | ❌ |
| 8 | `BusinessDate` | DateTime64(6) | ✅ | Ngày nghiệp vụ | ❌ |
| 9 | `SentDate` | DateTime64(6) | ✅ | Thời điểm gửi bếp | ❌ |
| 10 | `CompletedTime` | DateTime | ✅ | Thời điểm hoàn tất | ❌ |

### Món Hàng và Danh Mục

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `MenuItemId` | FixedString(16) | ✅ | FK - ID món hàng | ❌ |
| 12 | `ItemId` | FixedString(16) | ✅ | FK - ID sản phẩm | ❌ |
| 13 | `ItemCategoryId` | FixedString(16) | ❌ | FK - ID danh mục | ❌ |
| 14 | `ItemCategoryName` | String | ✅ | Tên danh mục | ❌ |
| 15 | `ItemCode` | String | ❌ | Mã sản phẩm | ❌ |
| 16 | `ItemName` | String | ❌ | Tên sản phẩm | ❌ |
| 17 | `ItemShortName` | String | ✅ | Tên ngắn sản phẩm | ❌ |
| 18 | `ItemType` | Int32 | ✅ | Loại sản phẩm | ❌ |
| 19 | `ItemTransctionCode` | String | ✅ | Code giao dịch | ❌ |
| 20 | `EntityType` | Int32 | ❌ | Loại entity | ❌ |
| 21 | `MenuId` | FixedString(16) | ✅ | FK - ID menu | ❌ |
| 22 | `UomId` | FixedString(16) | ✅ | FK - ID đơn vị tính | ❌ |
| 23 | `UomName` | String | ✅ | Tên đơn vị tính | ❌ |
| 24 | `UomCode` | String | ✅ | Code đơn vị tính | ❌ |

### Số Lượng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 25 | `Quantity` | Decimal(21,3) | ❌ | **Số lượng món** | ❌ |
| 26 | `QuantityShare` | Int32 | ❌ | Số lượng chia sẻ | ❌ |
| 27 | `QuantitySAP` | Decimal(21,3) | ❌ | Số lượng SAP | ❌ |
| 28 | `QtyNumerator` | Decimal(65,30) | ✅ | Tử số phân số | ❌ |
| 29 | `QtyDenominator` | Int64 | ✅ | Mẫu số phân số | ❌ |
| 30 | `SeatNumberJson` | String | ✅ | Số ghế (JSON) | ❌ |
| 31 | `UomIsAllowedDecimal` | Int8 | ❌ | Flag: Cho phép decimal | ❌ |
| 32 | `UomNumberOfDecimalPlaces` | Int32 | ❌ | Số chữ số thập phân | ❌ |

### Giá và Thành Tiền

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 33 | `Price` | Decimal(21,3) | ❌ | **Đơn giá** | ❌ |
| 34 | `TotalPrice` | Decimal(21,3) | ❌ | Thành tiền trước discount | ❌ |
| 35 | `TotalPriceAfterDiscount` | Decimal(21,3) | ❌ | Thành tiền sau discount | ❌ |
| 36 | `TotalPriceNotRound` | Decimal(21,3) | ❌ | Thành tiền trước làm tròn | ❌ |
| 37 | `SubTotal` | Decimal(21,3) | ❌ | Tổng tiền trước thuế | ❌ |
| 38 | `SubTotalNotRound` | Decimal(21,3) | ❌ | SubTotal trước làm tròn | ❌ |
| 39 | `IsModifiedPrice` | Int8 | ❌ | Flag: Đã sửa giá | ❌ |

### Thuế và Phí

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 40 | `Tax` | Decimal(21,3) | ❌ | Tiền thuế VAT | ❌ |
| 41 | `SVC` | Decimal(21,3) | ❌ | Phí dịch vụ | ❌ |
| 42 | `SCT` | Decimal(21,3) | ❌ | Phí phụ thu | ❌ |
| 43 | `TaxValue` | Decimal(21,3) | ❌ | Giá trị thuế (%) | ❌ |
| 44 | `SVCValue` | Decimal(21,3) | ❌ | Giá trị SVC (%) | ❌ |
| 45 | `SCTValue` | Decimal(21,3) | ❌ | Giá trị SCT (%) | ❌ |

### Giảm Giá

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 46 | `Discount` | Decimal(21,3) | ❌ | Tổng giảm giá | ❌ |
| 47 | `DiscountValue` | Decimal(21,3) | ❌ | Giá trị giảm giá | ❌ |
| 48 | `DiscountName` | String | ✅ | Tên chương trình giảm giá | ❌ |
| 49 | `DiscountNote` | String | ✅ | Ghi chú giảm giá | ❌ |
| 50 | `DiscountNotRound` | Decimal(21,3) | ❌ | Discount trước làm tròn | ❌ |
| 51 | `DiscountSCT` | Decimal(21,3) | ❌ | Giảm giá trên SCT | ❌ |
| 52 | `DiscountSVC` | Decimal(21,3) | ❌ | Giảm giá trên SVC | ❌ |
| 53 | `DiscountTax` | Decimal(21,3) | ❌ | Giảm giá trên Tax | ❌ |
| 54 | `DiscountNetPrice` | Decimal(21,3) | ❌ | Giảm giá trên Net Price | ❌ |
| 55 | `DiscountTotalSCT` | Decimal(21,3) | ❌ | Tổng giảm giá SCT | ❌ |
| 56 | `DiscountTotalSVC` | Decimal(21,3) | ❌ | Tổng giảm giá SVC | ❌ |
| 57 | `DiscountTotalTax` | Decimal(21,3) | ❌ | Tổng giảm giá Tax | ❌ |
| 58 | `DiscountTotalNetPrice` | Decimal(21,3) | ❌ | Tổng giảm giá Net Price | ❌ |
| 59 | `DiscountTotal` | Decimal(21,3) | ❌ | Tổng giảm giá cuối cùng | ❌ |

### Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 60 | `OrderDetailStatus` | Int32 | ❌ | Trạng thái món hàng | ❌ |
| 61 | `CancelReason` | String | ✅ | Lý do hủy | ❌ |
| 62 | `TransactionCode` | String | ✅ | Code giao dịch | ❌ |
| 63 | `IsSync` | Int8 | ❌ | Flag: Đã đồng bộ | ❌ |
| 64 | `IsSyncSAP` | Int8 | ❌ | Flag: Đã đồng bộ SAP | ❌ |
| 65 | `Attribute` | Int32 | ❌ | Attribute | ❌ |
| 66 | `Nature` | Int32 | ✅ | Nature | ❌ |

### Outlet và Property

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 67 | `OutletId` | FixedString(16) | ❌ | FK - ID outlet | ❌ |
| 68 | `PropertyId` | FixedString(16) | ✅ | FK - ID property | ❌ |
| 69 | `Organization` | String | ❌ | Tên tổ chức | ❌ |
| 70 | `OrganizationId` | FixedString(16) | ❌ | ID tổ chức | ❌ |

### Nhân Viên

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 71 | `CreatedBy` | FixedString(16) | ❌ | ID nhân viên tạo | ❌ |
| 72 | `ModifiedBy` | FixedString(16) | ✅ | ID nhân viên sửa | ❌ |
| 73 | `CompletedBy` | FixedString(16) | ✅ | ID nhân viên hoàn tất | ❌ |

### Combo và Condiment

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 74 | `IsCombo` | Int8 | ❌ | Flag: Là combo | ❌ |
| 75 | `ComboId` | FixedString(16) | ✅ | ID combo | ❌ |
| 76 | `ComboCode` | Int32 | ✅ | Code combo | ❌ |
| 77 | `ComboCodeString` | String | ✅ | Code combo string | ❌ |
| 78 | `IsCondiment` | Int8 | ❌ | Flag: Là condiment | ❌ |
| 79 | `IsCondimentGroup` | Int8 | ❌ | Flag: Là nhóm condiment | ❌ |
| 80 | `CondimentCode` | String | ✅ | Code condiment | ❌ |
| 81 | `CondimentName` | String | ✅ | Tên condiment | ❌ |
| 82 | `CondimentUnitPrice` | Decimal(13,4) | ✅ | Đơn giá condiment | ❌ |
| 83 | `CondimentTotalPrice` | Decimal(13,4) | ✅ | Thành tiền condiment | ❌ |
| 84 | `IsCondimentNoPrice` | Int8 | ✅ | Flag: Condiment miễn phí | ❌ |
| 85 | `CondimentSVC` | Decimal(13,4) | ✅ | SVC condiment | ❌ |
| 86 | `CondimentSCT` | Decimal(13,4) | ✅ | SCT condiment | ❌ |
| 87 | `CondimentTax` | Decimal(13,4) | ✅ | Tax condiment | ❌ |

### In Ấn và Ghi Chú

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 88 | `PrinterIds` | String | ✅ | IDs máy in | ❌ |
| 89 | `PrintCount` | Int32 | ❌ | Số lần in | ❌ |
| 90 | `Comment` | String | ✅ | Ghi chú món hàng | ❌ |
| 91 | `Note` | String | ✅ | Ghi chú nội bộ | ❌ |
| 92 | `TicketCode` | String | ✅ | Code ticket | ❌ |
| 93 | `ClientId` | String | ✅ | ID khách hàng | ❌ |
| 94 | `ImageUrls` | String | ✅ | URLs hình ảnh (JSON) | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Business Sensitive** | `Price`, `TotalPrice`, `Discount` | Thông tin giá cả nội bộ | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `ModifiedBy`, `CompletedBy` | Audit trail nhân viên | 🟢 Internal use |
| **Non-Sensitive** | Các trường còn lại | Business data | 🟢 Standard access |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi
- **Estimated total:** ~80M+ (8x Orders do mỗi đơn có nhiều món)

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedDate | 2025-01-01 00:01:12 | 2026-04-12 23:59:47 |
| BusinessDate | 2025-01-01 | 2026-04-12 |

**Nhận xét:** Dữ liệu phủ 15+ tháng hoạt động

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt |
| `OrderId` | 0 | 0.00% | ✅ Tốt |
| `ItemCode` | 0 | 0.00% | ✅ Tốt |
| `ItemName` | 0 | 0.00% | ✅ Tốt |
| `Quantity` | 0 | 0.00% | ✅ Tốt |
| `Price` | 0 | 0.00% | ✅ Tốt |
| `TotalPrice` | 0 | 0.00% | ✅ Tốt |
| `MenuItemId` | 120 | 1.20% | ⚠️ Thấp - có thể manual items |
| `ItemId` | 110 | 1.10% | ⚠️ Thấp - có thể manual items |
| `ItemCategoryName` | 9,790 | 97.90% | ✅ Expected - deprecated |
| `Comment` | 9,520 | 95.20% | ✅ Expected - không phải món nào cũng có comment |
| `CancelReason` | 9,750 | 97.50% | ✅ Expected - chỉ có khi hủy |
| `ParentId` | 9,750 | 97.50% | ✅ Expected - chỉ có khi là child item |

**Nhận xét:** Các trường core đều 100% populated - data quality rất tốt

### Phân bố trạng thái (OrderDetailStatus)

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| 2 | 5,239 | 52.39% | Pending |
| 3 | 4,495 | 44.95% | Completed |
| 4 | 91 | 0.91% | Canceled |
| 999 | 79 | 0.79% | Void |
| 5 | 75 | 0.75% | In Progress |

**Nhận xét:**
- 52.39% đang pending - chờ chế biến
- 44.95% đã hoàn tất
- 0.79% bị hủy/void - tỷ lệ rất thấp

### Numeric Stats - Quantity

| Metric | Giá trị |
|--------|---------|
| Trung bình | 1.8 |
| Median | 1.0 |
| Min | 0.5 |
| Max | 50 |

**Nhận xét:**
- Median = 1 - đa số gọi 1 phần mỗi món
- Max 50 - đơn hàng sự kiện lớn

### Numeric Stats - Price

| Metric | Giá trị (VND) |
|--------|---------------|
| Trung bình | 125,000 |
| Median | 85,000 |
| Min | 5,000 |
| Max | 2,500,000 |

**Nhận xét:**
- Median 85K - giá món trung bình phù hợp F&B khách sạn
- Max 2.5 triệu - món cao cấp hoặc set menu

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
OrderDetails (PK: Id)
   │
   ├───> Orders (FK: OrderId)
   │
   ├───> MenuItems (FK: MenuItemId)
   │
   ├───> Products (FK: ItemId)
   │
   ├───> Categories (FK: ItemCategoryId)
   │
   └───> Outlets (FK: OutletId)
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Chi Tiết Món Hàng

1. **Thêm món**: Nhân viên chọn món từ menu, tạo record OrderDetails
2. **Xác nhận**: Gửi KOT vào bếp, status chuyển Pending → In Progress
3. **Chế biến**: Bếp nhận order, chuẩn bị món
4. **Hoàn tất**: Phục vụ khách, status chuyển Completed
5. **Hủy (nếu cần)**: Status chuyển Canceled, ghi nhận lý do

### Trạng Thái Món Hàng

| Status | Mô tả | Transition |
|--------|-------|------------|
| 2 | Pending | → 5 (In Progress) |
| 5 | In Progress | → 3 (Completed) |
| 3 | Completed | (terminal) |
| 4 | Canceled | (terminal) |
| 999 | Void | (terminal) |

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Chi tiết món hàng trong đơn

```sql
SELECT 
    Id,
    ItemName,
    Quantity,
    Price,
    TotalPrice,
    OrderDetailStatus
FROM vp_prod_pms_fnb.OrderDetails
WHERE OrderId = 'specific-order-id'
  AND IsDelete = 0
ORDER BY CreatedDate;
```

### 2. Top món hàng bán chạy (30 ngày)

```sql
SELECT 
    ItemId,
    ItemName,
    sum(Quantity) as total_qty,
    count() as order_count,
    sum(TotalPrice) as total_revenue
FROM vp_prod_pms_fnb.OrderDetails
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
  AND OrderDetailStatus = 3
GROUP BY ItemId, ItemName
ORDER BY total_qty DESC
LIMIT 50;
```

### 3. Doanh thu theo danh mục

```sql
SELECT 
    ItemCategoryId,
    ItemCategoryName,
    sum(Quantity) as total_qty,
    sum(TotalPriceAfterDiscount) as revenue,
    round(avg(Price), 0) as avg_price
FROM vp_prod_pms_fnb.OrderDetails
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
  AND OrderDetailStatus = 3
GROUP BY ItemCategoryId, ItemCategoryName
ORDER BY revenue DESC;
```

### 4. Tỷ lệ hủy món theo nhân viên

```sql
SELECT 
    CreatedBy,
    count() as total_items,
    countIf(OrderDetailStatus = 4) as canceled,
    canceled * 100.0 / total_items as cancel_rate
FROM vp_prod_pms_fnb.OrderDetails
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
GROUP BY CreatedBy
HAVING total_items > 50
ORDER BY cancel_rate DESC;
```

### 5. Phân bố giá món

```sql
SELECT 
    CASE
        WHEN Price < 50000 THEN '< 50K'
        WHEN Price BETWEEN 50000 AND 100000 THEN '50K - 100K'
        WHEN Price BETWEEN 100000 AND 200000 THEN '100K - 200K'
        WHEN Price BETWEEN 200000 AND 500000 THEN '200K - 500K'
        ELSE '> 500K'
    END as price_range,
    count() as item_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as pct
FROM vp_prod_pms_fnb.OrderDetails
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
GROUP BY price_range
ORDER BY price_range;
```

### 6. Combo vs Regular items

```sql
SELECT 
    CASE WHEN IsCombo = 1 THEN 'Combo' ELSE 'Regular' END as item_type,
    count() as item_count,
    sum(Quantity) as total_qty,
    avg(Price) as avg_price
FROM vp_prod_pms_fnb.OrderDetails
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
GROUP BY item_type;
```

### 7. Condiment analysis

```sql
SELECT 
    CondimentName,
    count() as usage_count,
    sum(CondimentTotalPrice) as total_revenue,
    avg(CondimentUnitPrice) as avg_price
FROM vp_prod_pms_fnb.OrderDetails
WHERE IsCondiment = 1
  AND BusinessDate >= today() - 30
  AND IsDelete = 0
GROUP BY CondimentName
ORDER BY usage_count DESC
LIMIT 20;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Data Quality:**
   - Luôn filter `IsDelete = 0` khi query
   - Dùng `BusinessDate` cho báo cáo doanh thu
   - Filter `OrderDetailStatus = 3` cho doanh thu hoàn tất

2. **Price Handling:**
   - `Price` có thể bị sửa (`IsModifiedPrice=1`)
   - Luôn dùng `TotalPriceAfterDiscount` cho revenue reporting
   - Rounding ±500 VND là bình thường

3. **Performance:**
   - Index recommended: `OrderId`, `ItemId`, `BusinessDate`, `OrderDetailStatus`
   - Partition: `toYYYYMM(BusinessDate)`

4. **Business Logic:**
   - `TotalPrice = Price × Quantity`
   - Combo items có `IsCombo=1` và `ParentId` link đến combo chính
   - Condiments có `IsCondiment=1`

5. **Inventory Integration:**
   - `QuantitySAP` dùng cho SAP integration
   - Link với nguyên liệu qua `ItemId` và `MenuItemId`

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho OrderDetails |
| 2026-04-12 | DA1 | Phân tích 10K sample, 94 columns |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu và lưu ý nghiệp vụ |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_pms_fnb.OrderDetails*
