# Tài Liệu Kỹ Thuật: vp_prod_ops_inventory.Transactions

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_inventory` |
| **Table** | `Transactions` |
| **Mục đích** | Lưu trữ header thông tin giao dịch nhập/xuất kho |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 36  
**Tổng số bản ghi:** 10,000 (sample)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - Định danh duy nhất giao dịch | ❌ |
| 2 | `Code` | String | ❌ | Mã giao dịch (unique) | ❌ |
| 3 | `OrganizationId` | FixedString(16) | ❌ | FK - Tổ chức sở hữu | ❌ |
| 4 | `PropertyId` | FixedString(16) | ❌ | FK - Property liên kết | ❌ |

### Nhóm 2: Thông Tin Giao Dịch

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `TransactionDate` | DateTime64(6) | ❌ | Ngày giao dịch | ❌ |
| 6 | `TransactionType` | Int8 | ❌ | Loại giao dịch (106, 5, 104) | ❌ |
| 7 | `TransactionStatus` | Int8 | ❌ | Trạng thái (8, 7, 5, 6) | ❌ |
| 8 | `ReceivedDate` | Nullable(DateTime64(6)) | ✅ | Ngày nhận hàng | ❌ |

### Nhóm 3: Liên Kết Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `FromWarehouseId` | Nullable(FixedString(16)) | ✅ | FK - Kho nguồn (xuất) | ❌ |
| 10 | `ToWarehouseId` | Nullable(FixedString(16)) | ✅ | FK - Kho đích (nhập) | ❌ |
| 11 | `SupplierId` | Nullable(FixedString(16)) | ✅ | FK - Nhà cung cấp | ❌ |
| 12 | `ToOrganizationId` | FixedString(16) | ❌ | FK - Tổ chức đích | ❌ |
| 13 | `ToPropertyId` | FixedString(16) | ❌ | FK - Property đích | ❌ |

### Nhóm 4: Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `TotalAmount` | Decimal(18, 2) | ❌ | Tổng tiền trước discount/VAT | ❌ |
| 15 | `Discount` | String | ✅ | Discount % | ❌ |
| 16 | `DiscountAmount` | Decimal(18, 2) | ❌ | Số tiền discount | ❌ |
| 17 | `VAT` | String | ✅ | VAT % | ❌ |
| 18 | `VATAmount` | Decimal(18, 2) | ❌ | Số tiền VAT | ❌ |
| 19 | `TransactionAmount` | Decimal(18, 2) | ❌ | Tổng tiền sau cùng | ❌ |
| 20 | `FullPaid` | Bool | ❌ | Đã thanh toán đầy đủ | ❌ |

### Nhóm 5: Hủy Giao Dịch

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 21 | `CancelledDate` | Nullable(DateTime64(6)) | ✅ | Ngày hủy | ❌ |
| 22 | `CancelledBy` | Nullable(FixedString(16)) | ✅ | User hủy | ❌ |
| 23 | `CancelledReason` | Nullable(String) | ✅ | Lý do hủy | ❌ |

### Nhóm 6: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `CreatedDate` | DateTime64(6) | ❌ | Thời gian tạo | ❌ |
| 25 | `CreatedBy` | FixedString(16) | ❌ | User tạo | ❌ |
| 26 | `ModifiedDate` | Nullable(DateTime64(6)) | ✅ | Thời gian sửa cuối | ❌ |
| 27 | `ModifiedBy` | Nullable(FixedString(16)) | ✅ | User sửa cuối | ❌ |
| 28 | `LatestTimestamp` | Float64 | ❌ | Unix timestamp | ❌ |

### Nhóm 7: Fields Khác

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 29 | `Name` | Nullable(String) | ✅ | Tên giao dịch | ❌ |
| 30 | `OfflineCode` | Nullable(String) | ✅ | Mã offline | ❌ |
| 31 | `Notes` | Nullable(String) | ✅ | Ghi chú | ❌ |
| 32 | `RefTransactionId` | Nullable(FixedString(16)) | ✅ | FK - Transaction tham chiếu | ❌ |
| 33 | `RefReservationId` | Nullable(FixedString(16)) | ✅ | FK - Reservation tham chiếu | ❌ |
| 34 | `OrderUserId` | Nullable(FixedString(16)) | ✅ | FK - User đặt hàng | ❌ |
| 35 | `WarningType` | Nullable(Int8) | ❌ | Loại cảnh báo | ❌ |
| 36 | `EnrichData` | Nullable(String) | ✅ | Dữ liệu bổ sung (JSON) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| Code | 0 | 0.00% | ✅ Tốt |
| TransactionDate | 0 | 0.00% | ✅ Tốt |
| TransactionType | 0 | 0.00% | ✅ Tốt |
| TransactionStatus | 0 | 0.00% | ✅ Tốt |
| FromWarehouseId | 20 | 0.20% | ✅ Tốt |
| ToWarehouseId | 9930 | 99.30% | ⚠️ Hầu hết NULL |
| SupplierId | 10000 | 100.00% | ⚠️ Tất cả NULL |
| Name | 10000 | 100.00% | ⚠️ Tất cả NULL |
| OfflineCode | 10000 | 100.00% | ⚠️ Tất cả NULL |

**Nhận xét:**
- ToWarehouseId 99.3% NULL - có thể do giao dịch không cần kho đích
- SupplierId 100% NULL - không sử dụng field này trong data hiện tại
- Name, OfflineCode 100% NULL - có thể deprecated

### Phân bố TransactionType

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| 106 | 9,868 | 98.68% | Loại chính |
| 5 | 73 | 0.73% | Loại phụ 1 |
| 104 | 59 | 0.59% | Loại phụ 2 |

**Nhận xét:**
- 98.7% transactions thuộc type 106
- Types 5 và 104 rất hiếm

### Phân bố TransactionStatus

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| 8 | 6,655 | 66.55% | Status chính |
| 7 | 2,999 | 29.99% | Status phụ |
| 5 | 319 | 3.19% | Status khác |
| 6 | 27 | 0.27% | Hiếm |

**Nhận xét:**
- Status 8 chiếm 2/3 - có thể là "Completed"
- Status 7 chiếm 30% - có thể là "Pending" hoặc "Cancelled"

### CancelledDate distribution

| Metric | Giá trị |
|--------|---------|
| Total NULL | 7,000 (70%) |
| Non-NULL | 3,000 (30%) |

**Nhận xét:**
- 30% transactions đã bị hủy
- Tỷ lệ hủy khá cao - cần investigate

### Financial fields

| Field | Non-Zero Count | Tỷ lệ |
|-------|----------------|-------|
| TotalAmount | 0 | 0% (all zero) |
| TransactionAmount | 0 | 0% (all zero) |
| DiscountAmount | 0 | 0% (all zero) |
| VATAmount | 0 | 0% (all zero) |

**Nhận xét:**
- 100% financial amounts = 0
- Có thể do giao dịch nội bộ hoặc chưa cập nhật giá

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy transactions theo property và type

```sql
SELECT Id, Code, TransactionDate, TransactionType, TransactionStatus
FROM vp_prod_ops_inventory.Transactions
WHERE PropertyId = {property_id}
  AND TransactionType = 106
ORDER BY TransactionDate DESC
LIMIT 100;
```

### 2. Đếm transactions theo status

```sql
SELECT TransactionStatus, count() as cnt
FROM vp_prod_ops_inventory.Transactions
GROUP BY TransactionStatus
ORDER BY cnt DESC;
```

### 3. Tìm transactions bị hủy

```sql
SELECT Id, Code, CancelledDate, CancelledBy, CancelledReason
FROM vp_prod_ops_inventory.Transactions
WHERE CancelledDate IS NOT NULL
ORDER BY CancelledDate DESC;
```

### 4. Transactions trong 7 ngày qua

```sql
SELECT Id, Code, TransactionDate, FromWarehouseId, ToWarehouseId
FROM vp_prod_ops_inventory.Transactions
WHERE TransactionDate >= now() - INTERVAL 7 DAY
ORDER BY TransactionDate DESC;
```

### 5. Top users tạo transactions

```sql
SELECT CreatedBy, count() as txn_count
FROM vp_prod_ops_inventory.Transactions
GROUP BY CreatedBy
ORDER BY txn_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 14:40:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_ops_inventory.Transactions*
