# Tài Liệu Kỹ Thuật: vp_prod_ops_pms_vinid.VinIDInvoice

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_pms_vinid` |
| **Table** | `VinIDInvoice` |
| **Mục đích** | Lưu trữ hóa đơn tích điểm/đổi điểm VinID từ giao dịch khách hàng |
| **Phân loại** | Config |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 27  
**Tổng số bản ghi:** 10,000 (sample)

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - Định danh duy nhất hóa đơn | ❌ |
| 2 | `invoiceNo` | Nullable(String) | ❌ | Số hóa đơn | ❌ |
| 3 | `referenceId` | Nullable(String) | ✅ | ID tham chiếu | ❌ |

### Nhóm 2: Thông Tin Thẻ Thành Viên

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `cardNumber` | Nullable(String) | ✅ | Số thẻ thành viên | ⚠️ PII |
| 5 | `cardName` | Nullable(String) | ✅ | Tên chủ thẻ | ⚠️ PII |
| 6 | `userId` | Nullable(String) | ✅ | ID người dùng | ❌ |

### Nhóm 3: Thông Tin Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `grossAmount` | Nullable(String) | ❌ | Tổng tiền hóa đơn | ❌ |
| 8 | `redeemPoint` | Nullable(String) | ✅ | Điểm đổi/trích | ❌ |
| 9 | `award` | Nullable(String) | ✅ | Điểm thưởng | ❌ |

### Nhóm 4: Thời Gian Giao Dịch

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `dateTransaction` | Nullable(String) | ❌ | Ngày giao dịch (YYYYMMDD) | ❌ |
| 11 | `timeTransaction` | Nullable(String) | ❌ | Thời gian giao dịch | ❌ |
| 12 | `createdAt` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 13 | `updatedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian cập nhật | ❌ |

### Nhóm 5: Liên Kết Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `propertyId` | Nullable(String) | ❌ | FK - Property ID | ❌ |
| 15 | `propertyCode` | Nullable(String) | ✅ | Mã property | ❌ |
| 16 | `organizationId` | Nullable(String) | ✅ | FK - Organization ID | ❌ |
| 17 | `terminalId` | Nullable(String) | ❌ | ID terminal | ❌ |
| 18 | `merchantId` | Nullable(String) | ❌ | ID merchant | ❌ |
| 19 | `reservationId` | Nullable(String) | ✅ | FK - Reservation ID | ❌ |
| 20 | `confirmationNumber` | Nullable(String) | ✅ | Mã đặt phòng | ❌ |
| 21 | `eventId` | Nullable(String) | ✅ | FK - Event ID | ❌ |
| 22 | `sessionId` | Nullable(String) | ✅ | FK - Session ID | ❌ |

### Nhóm 6: Trạng Thái & Phân Loại

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `status` | Nullable(String) | ❌ | Trạng thái (PUBLISH, REFUND, VOID) | ❌ |
| 24 | `loyaltySystem` | Nullable(String) | ❌ | Hệ thống loyalty (VINID, VINCLUB) | ❌ |
| 25 | `invoiceNoOriginal` | Nullable(String) | ✅ | Số hóa đơn gốc (cho refund/void) | ❌ |
| 26 | `remark` | Nullable(String) | ✅ | Ghi chú | ❌ |
| 27 | `hashstring` | Nullable(String) | ✅ | Hash checksum | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| invoiceNo | 0 | 0.00% | ✅ Tốt |
| grossAmount | 0 | 0.00% | ✅ Tốt |
| cardNumber | 20 | 0.20% | ✅ Tốt |
| userId | 20 | 0.20% | ✅ Tốt |
| status | 0 | 0.00% | ✅ Tốt |
| loyaltySystem | 0 | 0.00% | ✅ Tốt |
| remark | 9,920 | 99.20% | ⚠️ Hầu hết NULL |
| invoiceNoOriginal | 9,990 | 99.90% | ⚠️ Hầu hết NULL |
| updatedAt | 9,990 | 99.90% | ⚠️ Hầu hết NULL |
| reservationId | 9,250 | 92.50% | ⚠️ Hầu hết NULL |
| sessionId | 9,710 | 97.10% | ⚠️ Hầu hết NULL |
| eventId | 8,420 | 84.20% | ⚠️ Hầu hết NULL |

**Nhận xét:**
- Các trường chính (id, invoiceNo, grossAmount, status) 100% đầy đủ
- remark, invoiceNoOriginal, updatedAt >99% NULL - chỉ dùng cho special cases
- reservationId 92.5% NULL - ít records link với reservation

### Status distribution

| Status | Count | Tỷ lệ | Mô tả |
|--------|-------|-------|-------|
| PUBLISH | 9,990 | 99.90% | Hóa đơn đã phát hành |
| REFUND | 7 | 0.07% | Hoàn tiền |
| VOID | 3 | 0.03% | Hủy hóa đơn |

**Nhận xét:**
- 99.9% hóa đơn ở trạng thái PUBLISH
- Chỉ 10 records REFUND/VOID - tỷ lệ rất thấp

### LoyaltySystem distribution

| System | Count | Tỷ lệ |
|--------|-------|-------|
| VINID | 8,052 | 80.52% |
| VINCLUB | 1,948 | 19.48% |

**Nhận xét:**
- 80.5% thuộc hệ thống VINID
- 19.5% thuộc VINCLUB

### Numeric field stats (grossAmount)

| Metric | Giá trị |
|--------|---------|
| Unique values | 1,987 |
| Range | Various |

**Nhận xét:**
- 1,987 mức giá trị khác nhau cho 10,000 records
- Phân bố đa dạng

### redeemPoint stats

| Metric | Giá trị |
|--------|---------|
| Non-NULL count | 8,420 |
| NULL count | 1,580 (15.8%) |
| Unique values | 488 |

**Nhận xét:**
- 84.2% records có redeemPoint
- 15.8% không có điểm đổi/trích

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy hóa đơn VinID theo property

```sql
SELECT id, invoiceNo, cardNumber, grossAmount, status, createdAt
FROM vp_prod_ops_pms_vinid.VinIDInvoice
WHERE propertyId = {property_id}
  AND status = 'PUBLISH'
ORDER BY createdAt DESC
LIMIT 100;
```

### 2. Tổng hợp theo loyalty system

```sql
SELECT loyaltySystem, count() as invoice_count, sum(grossAmount) as total_amount
FROM vp_prod_ops_pms_vinid.VinIDInvoice
WHERE status = 'PUBLISH'
GROUP BY loyaltySystem;
```

### 3. Tìm hóa đơn refund/void

```sql
SELECT id, invoiceNo, invoiceNoOriginal, status, updatedAt
FROM vp_prod_ops_pms_vinid.VinIDInvoice
WHERE status IN ('REFUND', 'VOID');
```

### 4. Hóa đơn theo ngày giao dịch

```sql
SELECT dateTransaction, count() as invoice_count, sum(grossAmount) as total_amount
FROM vp_prod_ops_pms_vinid.VinIDInvoice
WHERE status = 'PUBLISH'
  AND dateTransaction >= '20260101'
GROUP BY dateTransaction
ORDER BY dateTransaction DESC;
```

### 5. Top properties theo số hóa đơn

```sql
SELECT propertyId, propertyCode, count() as invoice_count
FROM vp_prod_ops_pms_vinid.VinIDInvoice
WHERE status = 'PUBLISH'
GROUP BY propertyId, propertyCode
ORDER BY invoice_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 15:10:00 | DA2 | Tạo tài liệu |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_ops_pms_vinid.VinIDInvoice*
