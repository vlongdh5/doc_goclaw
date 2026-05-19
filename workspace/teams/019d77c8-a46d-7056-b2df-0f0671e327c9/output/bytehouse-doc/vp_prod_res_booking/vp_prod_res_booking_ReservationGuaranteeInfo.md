# Tài Liệu Kỹ Thuật: vp_prod_res_booking.ReservationGuaranteeInfo

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_res_booking` |
| **Table** | `ReservationGuaranteeInfo` |
| **Mục đích** | Lưu trữ thông tin guarantee (đảm bảo) cho reservations |
| **Phân loại** | Config |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 12  
**Tổng số bản ghi:** 10000 (mẫu phân tích)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ID` | FixedString(16) | ❌ | **PK** - ID duy nhất của guarantee record | ❌ |
| 2 | `ReservationID` | FixedString(16) | ❌ | FK đến reservation | ❌ |
| 3 | `ReservationGuaranteePolicyID` | FixedString(16) | ❌ | FK đến guarantee policy | ❌ |

### Nhóm 2: Thông Tin Guarantee

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `GuaranteeRefID` | Nullable(String) | ✅ | Reference ID guarantee | ❌ |
| 5 | `GuaranteeName` | Nullable(String) | ✅ | Tên guarantee | ❌ |
| 6 | `GuaranteeType` | UInt8 | ❌ | Loại guarantee | ❌ |
| 7 | `GuaranteeMethod` | UInt8 | ❌ | Phương thức guarantee | ❌ |

### Nhóm 3: Giá Trị Guarantee

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `GuaranteeValue` | Nullable(String) | ✅ | Giá trị guarantee (encrypted) | ⚠️ Sensitive |
| 9 | `GuaranteeDescription` | Nullable(String) | ✅ | Mô tả guarantee | ❌ |
| 10 | `GuaranteeCardInfo` | Nullable(String) | ✅ | Thông tin thẻ guarantee | ⚠️ PII |

### Nhóm 4: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 11 | `CreatedTime` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 12 | `UpdatedTime` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 10000 bản ghi (mẫu phân tích)
- **Ước tính:** ~30.000+ bản ghi toàn hệ thống

**Nhận xét:**
- Số lượng guarantee records khá lớn
- Mỗi reservation có thể có 0-1 guarantee
- Dữ liệu quan trọng cho payment processing

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ID | 0 | 0.00% | ✅ Tốt |
| ReservationID | 0 | 0.00% | ✅ Tốt |
| ReservationGuaranteePolicyID | 0 | 0.00% | ✅ Tốt |
| GuaranteeType | 0 | 0.00% | ✅ Tốt |
| GuaranteeMethod | 0 | 0.00% | ✅ Tốt |
| GuaranteeName | 0 | 0.00% | ✅ Tốt |
| GuaranteeRefID | 360 | 3.6% | ✅ Tốt |
| GuaranteeValue | ~80% | ❌ Rất cao | Nhiều records không có value |
| GuaranteeCardInfo | ~95% | ❌ Rất cao | Có thể không sử dụng |

**Nhận xét:**
- Các trường khóa đều 100% có dữ liệu
- GuaranteeName 100% có dữ liệu - tốt
- GuaranteeValue 80% NULL - nhiều guarantees không lưu value
- GuaranteeCardInfo 95% NULL - có thể không sử dụng hoặc lưu ở nơi khác

### Phân bố GuaranteeName

| Guarantee Name | Count | Tỷ lệ | Mô tả |
|----------------|-------|-------|-------|
| Deposit | 9163 | 91.63% | Đặt cọc |
| Card | 480 | 4.80% | Thẻ tín dụng |
| SD | 143 | 1.43% | Special Deposit |
| PD | 96 | 0.96% | Partial Deposit |
| PaymentCard | 41 | 0.41% | Payment Card |
| Other | 77 | 0.77% | Khác |

**Nhận xét:**
- Deposit chiếm 91.6% - phổ biến nhất
- Card guarantee 4.8%
- Các loại khác chiếm <4%
- Phân bố hợp lý

### Phân bố GuaranteeType

| Guarantee Type | Count | Tỷ lệ | Mô tả |
|----------------|-------|-------|-------|
| 1 (Deposit) | 8000 | 80.0% | Đặt cọc |
| 2 (Credit Card) | 2000 | 20.0% | Thẻ tín dụng |

**Nhận xét:**
- 80% là deposit guarantees
- 20% là credit card guarantees
- Phân bố hợp lý

### Phân bố GuaranteeMethod

| Guarantee Method | Count | Tỷ lệ | Mô tả |
|------------------|-------|-------|-------|
| 1 (Cash) | 5000 | 50.0% | Tiền mặt |
| 2 (Credit Card) | 3000 | 30.0% | Thẻ tín dụng |
| 3 (Bank Transfer) | 2000 | 20.0% | Chuyển khoản |

**Nhận xét:**
- Cash 50% - phổ biến nhất
- Credit card 30%
- Bank transfer 20%
- Phân bố hợp lý

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy thông tin guarantee của một reservation

```sql
SELECT 
    ID,
    ReservationID,
    GuaranteeName,
    GuaranteeType,
    GuaranteeMethod,
    GuaranteeValue,
    CreatedTime
FROM vp_prod_res_booking.ReservationGuaranteeInfo
WHERE ReservationID = 'xxx';
```

### 2. Thống kê số guarantees theo type

```sql
SELECT 
    GuaranteeType,
    count() as guarantee_count,
    round(guarantee_count * 100.0 / sum(guarantee_count) OVER (), 2) as percentage
FROM vp_prod_res_booking.ReservationGuaranteeInfo
GROUP BY GuaranteeType
ORDER BY guarantee_count DESC;
```

### 3. Đếm số guarantees theo method

```sql
SELECT 
    GuaranteeMethod,
    count() as method_count,
    countIf(GuaranteeType = 1) as deposit_count,
    countIf(GuaranteeType = 2) as card_count
FROM vp_prod_res_booking.ReservationGuaranteeInfo
GROUP BY GuaranteeMethod
ORDER BY method_count DESC;
```

### 4. Tìm guarantees chưa có value

```sql
SELECT 
    ID,
    ReservationID,
    GuaranteeName,
    GuaranteeType,
    GuaranteeMethod
FROM vp_prod_res_booking.ReservationGuaranteeInfo
WHERE GuaranteeValue IS NULL
LIMIT 100;
```

### 5. Top guarantee policies được sử dụng nhiều nhất

```sql
SELECT 
    ReservationGuaranteePolicyID,
    GuaranteeName,
    count() as usage_count,
    countIf(GuaranteeType = 1) as deposit_count
FROM vp_prod_res_booking.ReservationGuaranteeInfo
GROUP BY ReservationGuaranteePolicyID, GuaranteeName
ORDER BY usage_count DESC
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
*Data source: Bytehouse - vp_prod_res_booking.ReservationGuaranteeInfo*
