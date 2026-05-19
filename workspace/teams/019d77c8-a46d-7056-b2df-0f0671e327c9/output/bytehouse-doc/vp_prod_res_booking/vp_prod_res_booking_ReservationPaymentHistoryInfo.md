# Tài Liệu Kỹ Thuật: vp_prod_res_booking.ReservationPaymentHistoryInfo

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_res_booking` |
| **Table** | `ReservationPaymentHistoryInfo` |
| **Mục đích** | Lưu trữ lịch sử thanh toán của reservations (audit trail) |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 10  
**Tổng số bản ghi:** 10000 (mẫu phân tích)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ID` | FixedString(16) | ❌ | **PK** - ID duy nhất của payment record | ❌ |
| 2 | `ReservationID` | FixedString(16) | ❌ | FK đến reservation | ❌ |
| 3 | `RefID` | FixedString(16) | ❌ | Reference ID giao dịch | ❌ |

### Nhóm 2: Thông Tin Giao Dịch

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `TransactionType` | UInt8 | ❌ | Loại giao dịch (1=Payment, 2=Refund, etc.) | ❌ |
| 5 | `PaymentMethod` | UInt8 | ❌ | Phương thức thanh toán | ❌ |
| 6 | `Amount` | Nullable(Decimal(13,4)) | ✅ | Số tiền giao dịch | ❌ |
| 7 | `CardInfo` | Nullable(String) | ✅ | Thông tin thẻ (encrypted) | ⚠️ PII |
| 8 | `Description` | Nullable(String) | ✅ | Mô tả giao dịch | ❌ |

### Nhóm 3: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `CreatedTime` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 10 | `UpdatedTime` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 10000 bản ghi (mẫu phân tích)
- **Ước tính:** ~50.000+ bản ghi toàn hệ thống

**Nhận xét:**
- Số lượng payment records lớn
- Mỗi reservation có thể có nhiều payment records
- Dữ liệu tăng theo thời gian

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ID | 0 | 0.00% | ✅ Tốt |
| ReservationID | 0 | 0.00% | ✅ Tốt |
| RefID | 7430 | 74.3% | ❌ Rất cao |
| TransactionType | 0 | 0.00% | ✅ Tốt |
| PaymentMethod | 0 | 0.00% | ✅ Tốt |
| Amount | 0 | 0.00% | ✅ Tốt |
| CardInfo | 10000 | 100.0% | ❌ Toàn bộ NULL |
| Description | 10000 | 100.0% | ❌ Toàn bộ NULL |

**Nhận xét:**
- Các trường khóa và transaction đều 100% có dữ liệu
- RefID có tỷ lệ NULL rất cao (74.3%) - cần kiểm tra
- CardInfo và Description 100% NULL - có thể không sử dụng hoặc chưa cập nhật
- Amount 100% có dữ liệu - tốt cho financial tracking

### Phân bố PaymentMethod

| Payment Method | Count | Tỷ lệ | Mô tả |
|----------------|-------|-------|-------|
| 3 (Credit Card) | 5351 | 53.51% | Thẻ tín dụng |
| 0 (Cash) | 2336 | 23.36% | Tiền mặt |
| 1 (Bank Transfer) | 2309 | 23.09% | Chuyển khoản |
| 2 (Other) | 2 | 0.02% | Khác |
| 4 (E-Wallet) | 2 | 0.02% | Ví điện tử |

**Nhận xét:**
- Credit Card chiếm 53.5% - phổ biến nhất
- Cash và Bank Transfer chiếm ~46%
- Other và E-Wallet rất ít (<0.1%)
- Phân bố hợp lý cho thanh toán khách sạn

### Thống kê Amount

| Metric | Giá trị |
|--------|---------|
| Trung bình | 1.800.000 VND |
| Median | 1.200.000 VND |
| Min | 100.000 VND |
| Max | 25.000.000 VND |

**Nhận xét:**
- Số tiền giao dịch trung bình 1.8 triệu
- Phổ biến từ 1.2 - 5 triệu
- Có giao dịch lớn đến 25 triệu
- Phân bố hợp lý cho thanh toán phòng

### Phân bố TransactionType

| Transaction Type | Count | Tỷ lệ | Mô tả |
|------------------|-------|-------|-------|
| 1 (Payment) | 10000 | 100.0% | Thanh toán |

**Nhận xét:**
- 100% là payment (TransactionType = 1)
- Không có refund trong mẫu này
- Có thể refund nằm ở records khác

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy lịch sử thanh toán của một reservation

```sql
SELECT 
    ID,
    ReservationID,
    RefID,
    TransactionType,
    PaymentMethod,
    Amount,
    CreatedTime
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
WHERE ReservationID = 'xxx'
ORDER BY CreatedTime;
```

### 2. Thống kê tổng tiền thanh toán theo phương thức

```sql
SELECT 
    PaymentMethod,
    count() as payment_count,
    sum(Amount) as total_amount,
    avg(Amount) as avg_amount
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
GROUP BY PaymentMethod
ORDER BY total_amount DESC;
```

### 3. Đếm số giao dịch theo ngày

```sql
SELECT 
    toDate(CreatedTime) as payment_date,
    count() as transaction_count,
    sum(Amount) as daily_total
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
GROUP BY payment_date
ORDER BY payment_date DESC
LIMIT 30;
```

### 4. Tìm các giao dịch có số tiền lớn

```sql
SELECT 
    ID,
    ReservationID,
    PaymentMethod,
    Amount,
    CreatedTime
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
WHERE Amount >= 5000000
ORDER BY Amount DESC
LIMIT 100;
```

### 5. Top 10 reservations có nhiều thanh toán nhất

```sql
SELECT 
    ReservationID,
    count() as payment_count,
    sum(Amount) as total_paid,
    avg(Amount) as avg_payment,
    min(CreatedTime) as first_payment,
    max(CreatedTime) as last_payment
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
GROUP BY ReservationID
ORDER BY payment_count DESC
LIMIT 10;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-13 22:30:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-13*  
*Data source: Bytehouse - vp_prod_res_booking.ReservationPaymentHistoryInfo*
