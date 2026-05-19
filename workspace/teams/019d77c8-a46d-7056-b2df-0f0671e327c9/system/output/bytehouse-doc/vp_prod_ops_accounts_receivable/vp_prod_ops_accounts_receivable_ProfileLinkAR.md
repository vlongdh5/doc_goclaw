# vp_prod_ops_accounts_receivable.ProfileLinkAR

## 1. Tổng quan + Mục đích

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | vp_prod_ops_accounts_receivable |
| **Table** | ProfileLinkAR |
| **Mục đích** | Link giữa Profile (front_office) và AR accounts |
| **Phân loại** | Junction/Mapping Table |
| **Số records** | ~3,256 |
| **Số cột** | 13 |
| **Ngày tạo** | Không rõ |

### Mô tả mục đích

Bảng **ProfileLinkAR** là bảng trung gian, tạo liên kết giữa các Profile trong hệ thống front_office (PmsProfile) và các tài khoản Accounts Receivable. Điều này cho phép một profile có thể liên kết với nhiều AR accounts và ngược lại.

**Chức năng chính:**
- Mapping 1:N giữa Profile và AR
- Lưu thông tin tên cơ bản (FirstName, LastName, Name)
- Phân loại link type (PROFILE, PAYMENT_METHOD)
- Theo dõi trạng thái liên kết

---

## 2. Cấu trúc bảng chi tiết

| STT | Cột | Kiểu dữ liệu | Nullable | Mô tả |
|-----|-----|--------------|----------|-------|
| 1 | Id | String | No | Primary Key - UUID |
| 2 | ProfileId | String | No | FK → PmsProfile.Id |
| 3 | ARId | String | No | FK → AccountsReceivable.Id |
| 4 | FirstName | String | Yes | Tên |
| 5 | LastName | String | Yes | Họ (100% NULL) |
| 6 | Name | String | Yes | Tên đầy đủ |
| 7 | Type | String | Yes | Loại link (PROFILE, PAYMENT_METHOD) |
| 8 | DateCreated | DateTime64(3) | Yes | Ngày tạo |
| 9 | DateModified | DateTime64(3) | Yes | Ngày sửa |
| 10 | Status | String | Yes | Trạng thái |
| 11 | PropertyId | String | Yes | ID property |
| 12 | OrganizationId | String | Yes | ID tổ chức |
| 13 | code | String | Yes | Mã (69.7% NULL) |

---

## 3. Constraints & Indexes

### Primary Key
```sql
Id -- UUID unique
```

### Foreign Keys
```sql
ProfileId → PmsProfile.Id (front_office schema)
ARId → AccountsReceivable.Id
```

### Index Recommendations
```sql
CREATE INDEX idx_pla_profile ON ProfileLinkAR (ProfileId)
CREATE INDEX idx_pla_ar ON ProfileLinkAR (ARId)
CREATE INDEX idx_pla_type ON ProfileLinkAR (Type)
CREATE INDEX idx_pla_status ON ProfileLinkAR (Status)
```

---

## 4. Phân tích dữ liệu thực tế

### Thống kê (sample 3,256 records)

| Metric | Giá trị |
|--------|---------|
| Tổng records | 3,256 |
| NULL trung bình | 16.37% |
| Số cột | 13 |

### Type Distribution

| Type | Count | % |
|------|-------|---|
| PROFILE | 1,856 | 57.0% |
| PAYMENT_METHOD | 1,400 | 43.0% |

### Status Distribution

| Status | Count | % |
|--------|-------|---|
| ACTIVE | 3,256 | 100% |

→ 100% links đang active

### Organization Distribution

| OrganizationId | Count | % |
|----------------|-------|---|
| 00000001-0000-0000-0000-000000000000 | 1,967 | 60.4% |
| 206e6567-5056-452e-b791-b0da17a28441 | 561 | 17.2% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 542 | 16.7% |
| f1f9aef7-9e37-47fc-b0dd-e11266777d58 | 106 | 3.3% |
| 62e47208-d46d-4e89-af2c-8fe0e8311349 | 59 | 1.8% |
| Khác | 21 | 0.6% |

### ⚠️ NULL Columns

| Column | NULL % | Nhận xét |
|--------|--------|----------|
| LastName | 100.0% | Không dùng |
| code | 69.7% | Không bắt buộc |
| FirstName | 43.0% | Có thể NULL |

### Data Quality

✅ **Tốt**:
- Status 100% ACTIVE
- ProfileId, ARId không NULL
- DateCreated, DateModified đầy đủ

⚠️ **Issues**:
- LastName 100% NULL - có thể remove column
- FirstName 43% NULL nhưng Name 0% NULL → Name là source of truth

---

## 5. Mối quan hệ với bảng khác

```
┌─────────────────────┐       ┌─────────────────────┐
│    PmsProfile       │       │ AccountsReceivable  │
│  (front_office)     │       │─────────────────────│
│─────────────────────│       │ Id (PK)             │
│ Id (PK)             │       │ AccountNumber       │
│ Name                │       │ AccountName         │
└──────────┬──────────┘       └──────────┬──────────┘
           │ 1:N                         │ 1:N
           │                             │
           └──────────┬──────────────────┘
                      │
                      ▼
           ┌─────────────────────┐
           │   ProfileLinkAR     │
           │─────────────────────│
           │ Id (PK)             │
           │ ProfileId (FK)      │
           │ ARId (FK)           │
           │ Type                │
           │ Status              │
           └─────────────────────┘
```

### Link tables
- [AccountsReceivable](./vp_prod_ops_accounts_receivable_AccountsReceivable.md)
- PmsProfile (front_office schema)

---

## 6. PII & Bảo mật

| Mức độ | Column | Xử lý |
|--------|--------|-------|
| 🟡 MEDIUM | FirstName, Name | PII - mask trong logs |
| 🟢 LOW | ProfileId, ARId | Internal references |

**Mức độ rủi ro: TRUNG BÌNH** - Chứa tên khách hàng

---

## 7. Query mẫu

### Query 1: Tìm AR links của một Profile
```sql
SELECT 
    pla.Id,
    pla.ARId,
    ar.AccountNumber,
    ar.AccountName,
    pla.Type,
    pla.Status
FROM ProfileLinkAR pla
LEFT JOIN AccountsReceivable ar ON pla.ARId = ar.Id
WHERE pla.ProfileId = 'your-profile-id'
ORDER BY pla.DateCreated DESC;
```

### Query 2: Tìm Profile links của một AR
```sql
SELECT 
    pla.Id,
    pla.ProfileId,
    pla.Name,
    pla.Type,
    pla.PropertyId
FROM ProfileLinkAR pla
WHERE pla.ARId = 'your-ar-id'
ORDER BY pla.DateCreated DESC;
```

### Query 3: Thống kê links theo Type
```sql
SELECT 
    Type,
    COUNT(*) AS LinkCount,
    COUNT(DISTINCT ProfileId) AS UniqueProfiles,
    COUNT(DISTINCT ARId) AS UniqueARs
FROM ProfileLinkAR
GROUP BY Type
ORDER BY LinkCount DESC;
```

### Query 4: Links theo Property
```sql
SELECT 
    PropertyId,
    COUNT(*) AS LinkCount,
    COUNT(DISTINCT ProfileId) AS Profiles,
    COUNT(DISTINCT ARId) AS ARs
FROM ProfileLinkAR
GROUP BY PropertyId
ORDER BY LinkCount DESC
LIMIT 20;
```

### Query 5: Tìm orphan links (Profile hoặc AR không tồn tại)
```sql
-- Check Profile existence
SELECT pla.Id, pla.ProfileId
FROM ProfileLinkAR pla
LEFT JOIN AccountsReceivable ar ON pla.ARId = ar.Id
WHERE ar.Id IS NULL;

-- Check AR existence
SELECT pla.Id, pla.ARId
FROM ProfileLinkAR pla
LEFT JOIN AccountsReceivable ar ON pla.ARId = ar.Id
WHERE ar.Id IS NULL;
```

---

## 8. Business Rules & Lưu ý

### Business Rules

1. **Type Classification**:
   - PROFILE: Link chính giữa profile và AR
   - PAYMENT_METHOD: Link cho phương thức thanh toán

2. **Status**:
   - 100% ACTIVE trong sample
   - Có thể có INACTIVE cho links đã hủy

3. **Naming**:
   - Name column là source of truth (0% NULL)
   - FirstName, LastName có thể deprecated

### Data Quality Issues

1. **LastName 100% NULL**:
   - **Issue**: Column không được sử dụng
   - **Recommendation**: Remove hoặc document rõ

2. **FirstName 43% NULL nhưng Name 0% NULL**:
   - **Issue**: Redundant columns
   - **Recommendation**: Use Name only, remove FirstName/LastName

3. **code 69.7% NULL**:
   - **Issue**: Không rõ mục đích
   - **Recommendation**: Document hoặc remove

### Recommendations

1. **Schema cleanup**:
   - Remove LastName (100% NULL)
   - Consider removing FirstName (use Name only)
   - Document code column usage

2. **Integrity checks**:
   - Regular check for orphan records
   - Ensure ProfileId và ARId tồn tại

3. **Index optimization**:
   - Ensure indexes on ProfileId và ARId
   - Consider composite index (ProfileId, ARId)

---

**Tài liệu được tạo tự động** | **2026-04-11**
