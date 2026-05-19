# Tài Liệu Kỹ Thuật: vp_prod_ops_accounts_receivable.AccountsReceivable

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_accounts_receivable` |
| **Table** | `AccountsReceivable` |
| **Mục đích** | Lưu trữ thông tin tài khoản phải thu (AR) của khách hàng, đối tác |
| **Phân loại** | Core |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 32  
**Tổng số bản ghi:** 2,745

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - Định danh AR account | ❌ |
| 2 | `AccountNumber` | String | ❌ | Số tài khoản | ❌ |
| 3 | `ARType` | String | ❌ | Loại AR (CO, TA, IN, GO, CC) | ❌ |

### Nhóm 2: Thông Tin Tài Khoản

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `AccountType` | Nullable(String) | ❌ | Loại tài khoản (DEBTOR, CC) | ❌ |
| 5 | `AccountName` | Nullable(String) | ❌ | Tên tài khoản | ❌ |
| 6 | `CreditLimit` | Nullable(Decimal(15, 2)) | ✅ | Hạn mức tín dụng | ❌ |
| 7 | `Flagged` | Nullable(Int8) | ❌ | Flag đặc biệt (0: No, 1: Yes) | ❌ |
| 8 | `FlaggedNote` | Nullable(String) | ✅ | Ghi chú flag | ❌ |
| 9 | `PrimaryAccount` | Nullable(Int8) | ❌ | Tài khoản chính (0: No, 1: Yes) | ❌ |

### Nhóm 3: Thông Tin Liên Hệ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `Email` | Nullable(String) | ✅ | Email | ⚠️ PII |
| 11 | `PhoneNumber` | Nullable(String) | ✅ | Số điện thoại | ⚠️ PII |
| 12 | `ARAddress` | Nullable(String) | ✅ | Địa chỉ | ❌ |
| 13 | `City` | Nullable(String) | ✅ | Thành phố | ❌ |
| 14 | `PostalCode` | Nullable(String) | ✅ | Mã bưu điện | ❌ |
| 15 | `Country` | Nullable(String) | ✅ | Quốc gia | ❌ |
| 16 | `TaxIdNumber` | Nullable(String) | ✅ | Mã số thuế | ❌ |

### Nhóm 4: Aging Information

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `AmountAgingLevel1` | Nullable(Decimal(15, 1)) | ✅ | Số tiền aging level 1 | ❌ |
| 18 | `AmountAgingLevel2` | Nullable(Decimal(15, 1)) | ✅ | Số tiền aging level 2 | ❌ |
| 19 | `AmountAgingLevel3` | Nullable(Decimal(15, 1)) | ✅ | Số tiền aging level 3 | ❌ |
| 20 | `AmountAgingLevel4` | Nullable(Decimal(15, 1)) | ✅ | Số tiền aging level 4 | ❌ |
| 21 | `AmountAgingLevel5` | Nullable(Decimal(15, 1)) | ✅ | Số tiền aging level 5 | ❌ |
| 22 | `AgingTotal` | Nullable(Decimal(15, 1)) | ✅ | Tổng aging | ❌ |
| 23 | `AgingDateUpdated` | Nullable(DateTime64(3)) | ✅ | Ngày cập nhật aging | ❌ |

### Nhóm 5: Reminder Information

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `LastReminderSend` | Nullable(DateTime64(3)) | ✅ | Lần nhắc nợ cuối | ❌ |
| 25 | `LastReminderText` | Nullable(String) | ✅ | Nội dung nhắc nợ | ❌ |

### Nhóm 6: Liên Kết Nghiệp Vụ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 26 | `PropertyId` | Nullable(String) | ✅ | FK - Property ID | ❌ |
| 27 | `ProfileId` | Nullable(String) | ✅ | FK - Profile ID | ❌ |
| 28 | `OrganizationId` | Nullable(String) | ❌ | FK - Organization ID | ❌ |

### Nhóm 7: Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 29 | `Status` | Nullable(Int8) | ❌ | Status code (0: Inactive, 1: Active) | ❌ |
| 30 | `DueDate` | Nullable(Int32) | ❌ | Số ngày đến hạn | ❌ |

### Nhóm 8: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `DateCreated` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 32 | `DateModified` | Nullable(DateTime64(3)) | ❌ | Thời gian sửa | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 2,745 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt |
| AccountNumber | 0 | 0.00% | ✅ Tốt |
| ARType | 0 | 0.00% | ✅ Tốt |
| AccountType | 0 | 0.00% | ✅ Tốt |
| AccountName | 0 | 0.00% | ✅ Tốt |
| Status | 0 | 0.00% | ✅ Tốt |
| CreditLimit | 2,540 | 92.53% | ⚠️ 93% không có limit |
| Email | 2,451 | 89.33% | ⚠️ 89% không có email |
| PhoneNumber | 2,510 | 91.44% | ⚠️ 91% không có phone |
| City | 2,552 | 92.97% | ⚠️ 93% không có city |
| FlaggedNote | 2,745 | 100.00% | ⚠️ Tất cả NULL |
| LastReminderText | 2,745 | 100.00% | ⚠️ Tất cả NULL |
| ProfileId | 2,745 | 100.00% | ⚠️ Tất cả NULL |

**Nhận xét:**
- Các trường chính 100% đầy đủ
- CreditLimit, Email, PhoneNumber >89% NULL - thông tin liên hệ không đầy đủ
- FlaggedNote, LastReminderText, ProfileId 100% NULL - không sử dụng

### AccountType distribution

| Type | Count | Tỷ lệ |
|------|-------|-------|
| DEBTOR | 2,641 | 96.21% |
| CC | 104 | 3.79% |

**Nhận xét:**
- 96.2% là DEBTOR accounts
- 3.8% là CC (Credit Card) accounts

### ARType distribution

| Type | Count | Tỷ lệ | Mô tả |
|------|-------|-------|-------|
| CO | 1,141 | 41.57% | Company |
| TA | 1,087 | 39.60% | Travel Agent |
| IN | 258 | 9.40% | Individual |
| GO | 135 | 4.92% | Government |
| CC | 104 | 3.79% | Credit Card |

**Nhận xét:**
- CO và TA chiếm 81% - chủ yếu là công ty và đại lý du lịch
- 5 loại ARType khác nhau

### Flagged distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 1,404 | 51.15% |
| 1 | 1,341 | 48.85% |

**Nhận xét:**
- 51% không flag, 49% có flag
- Tỷ lệ flag cao - cần lưu ý khi xử lý

### Status distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 1 | 2,497 | 90.97% |
| 0 | 248 | 9.03% |

**Nhận xét:**
- 91% accounts đang active
- 9% inactive

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 1,429 | 52.06% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 575 | 20.95% |
| 206e6567-5056-452e-b791-b0da17a28441 | 571 | 20.80% |

**Nhận xét:**
- 3 organizations chiếm 93.8% accounts
- Organization chính (0x01) chiếm 52%

### Aging stats

| Metric | Value |
|--------|-------|
| Records with aging > 0 | 158/2,745 (5.7%) |
| Max AgingTotal | 62,930,000 |
| Most have 0 aging | 2,587/2,745 (94.3%) |

**Nhận xét:**
- 94.3% accounts có aging = 0
- Chỉ 5.7% có số dư aging

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách AR accounts active

```sql
SELECT Id, AccountNumber, AccountName, ARType, Status
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
WHERE PropertyId = {property_id}
  AND Status = 1
ORDER BY AccountName ASC;
```

### 2. Đếm accounts theo ARType

```sql
SELECT ARType, count() as account_count, sumIf(1, Status = 1) as active_count
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
GROUP BY ARType
ORDER BY account_count DESC;
```

### 3. Flagged accounts cần lưu ý

```sql
SELECT Id, AccountNumber, AccountName, Flagged, FlaggedNote
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
WHERE Flagged = 1
  AND Status = 1;
```

### 4. Accounts có aging > 0

```sql
SELECT Id, AccountNumber, AccountName, AgingTotal, AgingDateUpdated
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
WHERE AgingTotal > 0
ORDER BY AgingTotal DESC;
```

### 5. Top organizations theo số accounts

```sql
SELECT OrganizationId, count() as account_count, 
       sumIf(1, Status = 1) as active_count
FROM vp_prod_ops_accounts_receivable.AccountsReceivable
GROUP BY OrganizationId
ORDER BY account_count DESC
LIMIT 20;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 13:05:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_ops_accounts_receivable.AccountsReceivable*
