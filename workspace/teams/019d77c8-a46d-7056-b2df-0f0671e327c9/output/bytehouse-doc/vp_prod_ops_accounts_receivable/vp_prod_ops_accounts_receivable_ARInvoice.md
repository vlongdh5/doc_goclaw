# Tài Liệu Kỹ Thuật: vp_prod_ops_accounts_receivable.ARInvoice

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_accounts_receivable` |
| **Table** | `ARInvoice` |
| **Mục đích** | Lưu trữ chi tiết hóa đơn phải thu (AR invoices) với thông tin thanh toán |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 55  
**Tổng số bản ghi:** 10,000 (sample)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - Định danh AR invoice | ❌ |
| 2 | `InvoiceId` | Nullable(String) | ✅ | FK - Invoice ID | ❌ |
| 3 | `ARId` | Nullable(String) | ❌ | FK - AR account ID | ❌ |
| 4 | `InvoiceNo` | Nullable(String) | ✅ | Số hóa đơn | ❌ |
| 5 | `ARInvoiceNo` | Nullable(Int64) | ❌ | Số AR invoice (numeric) | ❌ |

### Nhóm 2: Thông Tin Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `Amount` | Nullable(Decimal(24, 4)) | ❌ | Số tiền hóa đơn | ❌ |
| 7 | `AmountBalance` | Nullable(Decimal(24, 4)) | ❌ | Số dư còn lại | ❌ |
| 8 | `Commission` | Nullable(Decimal(20, 2)) | ✅ | Hoa hồng | ❌ |
| 9 | `Currency` | Nullable(String) | ✅ | Loại tiền (VND) | ❌ |

### Nhóm 3: Thông Tin Thanh Toán

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `PaidOffDate` | Nullable(DateTime64(3)) | ✅ | Ngày thanh toán | ❌ |
| 11 | `PaymentNote` | Nullable(String) | ✅ | Ghi chú thanh toán | ❌ |
| 12 | `PaymentMethodId` | Nullable(String) | ✅ | FK - Payment method | ❌ |
| 13 | `RefPaidOffId` | Nullable(String) | ✅ | FK - Ref payment | ❌ |
| 14 | `RefPaidOffForInvoiceId` | Nullable(String) | ✅ | FK - Ref invoice | ❌ |
| 15 | `DateBalance` | Nullable(DateTime64(3)) | ✅ | Ngày cân đối | ❌ |

### Nhóm 4: Thông Tin Hóa Đơn

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 16 | `InvoiceDate` | Nullable(DateTime64(3)) | ❌ | Ngày hóa đơn | ❌ |
| 17 | `FolioId` | Nullable(String) | ✅ | FK - Folio ID | ❌ |
| 18 | `FolioNo` | Nullable(String) | ✅ | Số folio | ❌ |
| 19 | `BatchId` | Nullable(String) | ✅ | FK - Batch ID | ❌ |
| 20 | `BatchNo` | Nullable(Int32) | ✅ | Số batch | ❌ |
| 21 | `BatchReferenceNote` | Nullable(String) | ✅ | Ghi chú batch | ❌ |
| 22 | `InvoiceNote` | Nullable(String) | ✅ | Ghi chú hóa đơn | ❌ |
| 23 | `Type` | Nullable(Int8) | ❌ | Loại hóa đơn | ❌ |
| 24 | `Status` | Nullable(Int8) | ❌ | Trạng thái (0: Void, 1: Active) | ❌ |

### Nhóm 5: Thông Tin Khách Hàng (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 25 | `ProfileId` | Nullable(String) | ✅ | FK - Profile ID | ❌ |
| 26 | `GuestName` | Nullable(String) | ✅ | Tên khách | ⚠️ PII |
| 27 | `MainGuest` | Nullable(String) | ✅ | Khách chính | ⚠️ PII |
| 28 | `CardNumber` | Nullable(String) | ✅ | Số thẻ | ⚠️ PII |
| 29 | `ReservationId` | Nullable(String) | ✅ | FK - Reservation ID | ❌ |
| 30 | `ConfirmationNo` | Nullable(String) | ✅ | Mã đặt phòng | ❌ |

### Nhóm 6: Thông Tin Nhân Sự

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `PostBy` | Nullable(String) | ❌ | User post | ❌ |
| 32 | `CashierId` | Nullable(String) | ✅ | FK - Cashier ID | ❌ |
| 33 | `CashierCode` | Nullable(String) | ✅ | Mã cashier | ❌ |
| 34 | `CashierName` | Nullable(String) | ✅ | Tên cashier | ❌ |
| 35 | `CashierClosurerId` | Nullable(String) | ✅ | FK - Closurer ID | ❌ |
| 36 | `EmployeeName` | Nullable(String) | ✅ | Tên nhân viên | ❌ |
| 37 | `TransferredBy` | Nullable(String) | ✅ | User chuyển | ❌ |

### Nhóm 7: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 38 | `PropertyId` | Nullable(String) | ❌ | FK - Property ID | ❌ |
| 39 | `OrganizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |
| 40 | `TransactionCode` | Nullable(String) | ✅ | Mã giao dịch | ❌ |

### Nhóm 8: Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 41 | `DateCreated` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 42 | `DateUpdate` | Nullable(DateTime64(3)) | ❌ | Thời gian cập nhật | ❌ |
| 43 | `TransferredDate` | Nullable(DateTime64(3)) | ✅ | Ngày chuyển | ❌ |

### Nhóm 9: Reminder

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 44 | `ReminderCount` | Nullable(Int32) | ✅ | Số lần nhắc | ❌ |
| 45 | `ReminderLevel` | Nullable(Int32) | ✅ | Cấp độ nhắc | ❌ |
| 46 | `ReminderLastSend` | Nullable(DateTime64(3)) | ✅ | Lần nhắc cuối | ❌ |

### Nhóm 10: Fields Khác

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 47-55 | `ExChangeId`, `LinkARId`, `OriginalId`, `TARecLoc`, `ta_invoice_type`, `membership_code`, `membership_name`, `description`, `last_update_opensearch` | Various | ✅ | Các fields phụ/trống | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt |
| ARId | 0 | 0.00% | ✅ Tốt |
| Amount | 0 | 0.00% | ✅ Tốt |
| AmountBalance | 0 | 0.00% | ✅ Tốt |
| InvoiceDate | 0 | 0.00% | ✅ Tốt |
| Status | 0 | 0.00% | ✅ Tốt |
| Type | 0 | 0.00% | ✅ Tốt |
| InvoiceNo | 110 | 1.10% | ✅ Tốt |
| ExChangeId | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| RefPaidOffId | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| ReminderCount | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| ReminderLevel | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| ReminderLastSend | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| BatchReferenceNote | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| BatchNo | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| membership_code | 10,000 | 100.00% | ⚠️ Tất cả NULL |
| membership_name | 10,000 | 100.00% | ⚠️ Tất cả NULL |

**Nhận xét:**
- 8 fields 100% NULL - deprecated hoặc không sử dụng
- Các trường chính (Id, ARId, Amount, AmountBalance) 100% đầy đủ

### Status distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 1 | 9,826 | 98.26% |
| 0 | 174 | 1.74% |

**Nhận xét:**
- 98.3% invoices đang active
- 1.7% void/cancelled

### Type distribution

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| 0 | 5,200 | 52.00% | Loại chính |
| 1 | 2,418 | 24.18% | Loại phụ 1 |
| 2 | 2,330 | 23.30% | Loại phụ 2 |
| 5 | 38 | 0.38% | Hiếm |
| 6 | 10 | 0.10% | Hiếm |

**Nhận xét:**
- 3 loại chính chiếm 99.5%
- Types 5, 6 rất hiếm

### Currency distribution

| Currency | Count | Tỷ lệ |
|----------|-------|-------|
| VND | 9,402 | 94.02% |
| NULL | 598 | 5.98% |

**Nhận xét:**
- 94% invoices dùng VND
- 6% không có currency (có thể là ngoại tệ khác)

### PaidOffDate stats

| Metric | Value |
|--------|-------|
| Paid invoices | 4,160/10,000 (41.6%) |
| Unpaid | 5,840/10,000 (58.4%) |

**Nhận xét:**
- 41.6% invoices đã thanh toán
- 58.4% còn outstanding

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 6,560 | 65.60% |
| 206e6567-5056-452e-b791-b0da17a28441 | 3,407 | 34.07% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 22 | 0.22% |

**Nhận xét:**
- 2 organizations chiếm 99.7% invoices
- Organization chính (0x01) chiếm 65.6%

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy invoices chưa thanh toán

```sql
SELECT Id, InvoiceNo, ARId, Amount, AmountBalance, InvoiceDate
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE PropertyId = {property_id}
  AND PaidOffDate IS NULL
  AND Status = 1
ORDER BY InvoiceDate DESC
LIMIT 100;
```

### 2. Đếm invoices theo type

```sql
SELECT Type, Status, count() as invoice_count, 
       sum(Amount) as total_amount, sum(AmountBalance) as outstanding
FROM vp_prod_ops_accounts_receivable.ARInvoice
GROUP BY Type, Status
ORDER BY Type, Status;
```

### 3. Invoices đã thanh toán trong 30 ngày qua

```sql
SELECT Id, InvoiceNo, GuestName, Amount, PaidOffDate, PaymentNote
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE PaidOffDate >= now() - INTERVAL 30 DAY
ORDER BY PaidOffDate DESC;
```

### 4. Top AR accounts theo số invoices

```sql
SELECT ARId, count() as invoice_count, 
       sum(Amount) as total_amount, 
       sum(AmountBalance) as outstanding_balance
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE Status = 1
GROUP BY ARId
ORDER BY invoice_count DESC
LIMIT 20;
```

### 5. Invoices theo reservation

```sql
SELECT ReservationId, ConfirmationNo, count() as invoice_count,
       sum(Amount) as total_amount, sum(AmountBalance) as balance
FROM vp_prod_ops_accounts_receivable.ARInvoice
WHERE ReservationId IS NOT NULL
GROUP BY ReservationId, ConfirmationNo
ORDER BY total_amount DESC;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 13:06:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_ops_accounts_receivable.ARInvoice*
