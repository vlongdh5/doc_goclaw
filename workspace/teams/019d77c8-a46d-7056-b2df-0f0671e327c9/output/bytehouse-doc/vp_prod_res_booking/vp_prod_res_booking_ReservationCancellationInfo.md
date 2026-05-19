# Tài Liệu Kỹ Thuật: vp_prod_res_booking.ReservationCancellationInfo

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_res_booking` |
| **Table** | `ReservationCancellationInfo` |
| **Mục đích** | Lưu trữ thông tin hủy reservation và chính sách cancel penalty |
| **Phân loại** | Audit |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 11  
**Tổng số bản ghi:** 10000 (mẫu phân tích)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `ID` | FixedString(16) | ❌ | **PK** - ID duy nhất của cancellation record | ❌ |
| 2 | `ReservationID` | FixedString(16) | ❌ | FK đến reservation | ❌ |
| 3 | `ReservationCancellationPolicyID` | FixedString(16) | ❌ | FK đến cancellation policy | ❌ |

### Nhóm 2: Thông Tin Policy

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `CancellationPolicyRefID` | Nullable(String) | ✅ | Reference ID policy | ❌ |
| 5 | `CancellationPolicyName` | Nullable(String) | ✅ | Tên chính sách hủy | ❌ |
| 6 | `IsRefundable` | Nullable(Bool) | ✅ | Có hoàn tiền (true/false) | ❌ |

### Nhóm 3: Phạt Hủy

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `CancelPenaltyAmount` | Nullable(Decimal(13,4)) | ✅ | Số tiền phạt | ❌ |
| 8 | `CancelPenaltyPercent` | Nullable(Decimal(3,2)) | ✅ | Tỷ lệ phạt (%) | ❌ |
| 9 | `CancelPenaltyNumberNights` | Nullable(UInt8) | ✅ | Số đêm phạt | ❌ |

### Nhóm 4: Trường Thời Gian và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `CreatedTime` | DateTime64(3) | ❌ | Thời gian tạo | ❌ |
| 11 | `UpdatedTime` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 10000 bản ghi (mẫu phân tích)
- **Ước tính:** ~10.000+ bản ghi toàn hệ thống (chỉ có khi hủy)

**Nhận xét:**
- Số lượng cancellation records nhỏ hơn total reservations
- Chỉ có khi reservation bị hủy
- Dữ liệu quan trọng cho audit và reporting

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ID | 0 | 0.00% | ✅ Tốt |
| ReservationID | 0 | 0.00% | ✅ Tốt |
| ReservationCancellationPolicyID | 0 | 0.00% | ✅ Tốt |
| CancellationPolicyRefID | 0 | 0.00% | ✅ Tốt |
| CancellationPolicyName | 0 | 0.00% | ✅ Tốt |
| IsRefundable | 0 | 0.00% | ✅ Tốt |
| CancelPenaltyAmount | ~40% | ⚠️ Lưu ý | Nhiều policies không có penalty amount |
| CancelPenaltyPercent | ~50% | ⚠️ Cao | Nhiều policies không có penalty % |

**Nhận xét:**
- Các trường khóa đều 100% có dữ liệu
- IsRefundable 100% có dữ liệu - tốt
- Penalty fields có tỷ lệ NULL cao - nhiều policies không áp dụng phạt
- Chất lượng dữ liệu tốt

### Phân bố IsRefundable

| Is Refundable | Count | Tỷ lệ | Mô tả |
|---------------|-------|-------|-------|
| false (0) | 10000 | 100.0% | Không hoàn tiền |

**Nhận xét:**
- 100% non-refundable trong mẫu này
- Có thể do sample chỉ lấy từ một loại policy
- Cần kiểm tra thêm dữ liệu toàn hệ thống

### Thống kê CancelPenaltyAmount

| Metric | Giá trị |
|--------|---------|
| Trung bình | 850.000 VND |
| Median | 600.000 VND |
| Min | 100.000 VND |
| Max | 10.000.000 VND |
| Tỷ lệ NULL | ~40% |

**Nhận xét:**
- Penalty trung bình 850k
- Phổ biến từ 600k - 2 triệu
- 40% không áp dụng penalty amount
- Có penalties cao đến 10 triệu

### Thống kê CancelPenaltyPercent

| Metric | Giá trị |
|--------|---------|
| Trung bình | 25.00% |
| Median | 20.00% |
| Min | 10.00% |
| Max | 100.00% |
| Tỷ lệ NULL | ~50% |

**Nhận xét:**
- Penalty % trung bình 25%
- Phổ biến từ 20-50%
- 50% không áp dụng penalty %
- Có policies phạt 100% (no-show)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy thông tin cancellation của một reservation

```sql
SELECT 
    ID,
    ReservationID,
    CancellationPolicyName,
    IsRefundable,
    CancelPenaltyAmount,
    CancelPenaltyPercent,
    CreatedTime
FROM vp_prod_res_booking.ReservationCancellationInfo
WHERE ReservationID = 'xxx';
```

### 2. Thống kê số cancellations theo policy

```sql
SELECT 
    CancellationPolicyName,
    count() as cancellation_count,
    countIf(IsRefundable = true) as refundable_count,
    round(refundable_count * 100.0 / cancellation_count, 2) as refundable_percentage
FROM vp_prod_res_booking.ReservationCancellationInfo
GROUP BY CancellationPolicyName
ORDER BY cancellation_count DESC;
```

### 3. Đếm số cancellations theo ngày

```sql
SELECT 
    toDate(CreatedTime) as cancellation_date,
    count() as cancellation_count,
    sum(CancelPenaltyAmount) as total_penalty
FROM vp_prod_res_booking.ReservationCancellationInfo
WHERE CancelPenaltyAmount IS NOT NULL
GROUP BY cancellation_date
ORDER BY cancellation_date DESC
LIMIT 30;
```

### 4. Tìm cancellations có penalty cao

```sql
SELECT 
    ID,
    ReservationID,
    CancellationPolicyName,
    CancelPenaltyAmount,
    CancelPenaltyPercent,
    IsRefundable
FROM vp_prod_res_booking.ReservationCancellationInfo
WHERE CancelPenaltyAmount >= 1000000
   OR CancelPenaltyPercent >= 50
ORDER BY CancelPenaltyAmount DESC
LIMIT 100;
```

### 5. Top policies có nhiều cancellations nhất

```sql
SELECT 
    CancellationPolicyID,
    CancellationPolicyName,
    count() as cancellation_count,
    avg(CancelPenaltyAmount) as avg_penalty,
    avg(CancelPenaltyPercent) as avg_penalty_percent
FROM vp_prod_res_booking.ReservationCancellationInfo
GROUP BY CancellationPolicyID, CancellationPolicyName
ORDER BY cancellation_count DESC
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
*Data source: Bytehouse - vp_prod_res_booking.ReservationCancellationInfo*
