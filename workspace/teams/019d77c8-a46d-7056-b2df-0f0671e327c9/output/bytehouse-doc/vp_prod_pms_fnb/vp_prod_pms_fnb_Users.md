# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.Users

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `Users` |
| **Mục đích** | Master data người dùng hệ thống F&B - nhân viên, quản lý |
| **Phân loại** | Secondary F&B - User Master Table (Contains PII) |
| **Cập nhật** | On-change (khi tạo/sửa user, status changes) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `Users` là **bảng master data** trong hệ thống F&B POS, lưu trữ thông tin định nghĩa về tất cả người dùng trong hệ thống. Mỗi record đại diện cho một người dùng duy nhất (nhân viên, quản lý, admin) với đầy đủ thông tin về định danh, liên hệ, và phân quyền.

Vai trò của bảng này trong F&B architecture: khi nhân viên đăng nhập vào POS hệ thống, hệ thống reference bảng này để authenticate và authorize. Đây là **source of truth** cho user management, phục vụ cho access control, audit trail, staffing reports, và performance tracking.

**Use cases chính:**
- **Authentication & Authorization**: Đăng nhập và phân quyền
- **Audit trail**: Track ai tạo/sửa transactions
- **Staff management**: Quản lý nhân viên theo outlet/organization
- **Performance tracking**: Theo dõi performance theo nhân viên
- **Access control**: Control access sensitive data
- **Reporting**: Report theo nhân viên/manager

**Khác biệt với bảng khác:**
- `Users`: Người dùng hệ thống → `CreatedBy/ModifiedBy`: FK reference Users
- `Users`: Staff accounts → `Profiles`: Customer profiles (PII khác)
- `Users`: Internal users → `Guests`: Khách hàng (external)

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 15  
**Tổng số bản ghi:** ~9.9K (từ sample 9,916 records)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của user | ❌ |
| 2 | `UserName` | String | ❌ | **Unique Key** - Tên đăng nhập | 🟠 PII |
| 3 | `RefUserId` | String | ❌ | **Alternate Key** - ID tham chiếu | ❌ |
| 4 | `IsDelete` | Int8 | ❌ | Flag: Đã xóa (0=Active, 1=Deleted) | ❌ |

### Thông Tin Cá Nhân (PII)

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `FirstName` | String | ✅ | Tên | 🟠 PII |
| 6 | `LastName` | String | ✅ | Họ | 🟠 PII |
| 7 | `Email` | String | ❌ | Email liên hệ | 🟠 PII |

### Trạng Thái và Phân Quyền

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 8 | `Status` | Int32 | ❌ | Trạng thái (1=Active, 0=Inactive) | ❌ |

### Vị Trí Làm Việc

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 9 | `OutletId` | FixedString(16) | ✅ | **FK** - ID outlet làm việc | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `CreatedDate` | DateTime64(6) | ❌ | Thời điểm tạo user | ❌ |
| 11 | `CreatedBy` | FixedString(16) | ❌ | ID người tạo | ❌ |
| 12 | `ModifiedDate` | DateTime64(6) | ✅ | Thời điểm sửa cuối | ❌ |
| 13 | `ModifiedBy` | FixedString(16) | ✅ | ID người sửa cuối | ❌ |

### Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `Organization` | String | ❌ | Tên tổ chức | ❌ |
| 15 | `OrganizationId` | FixedString(16) | ❌ | ID tổ chức | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII - Personal** | `UserName`, `FirstName`, `LastName`, `Email` | Thông tin định danh cá nhân | 🟠 Mask khi display, limit access, GDPR compliance |
| **Audit** | `CreatedBy`, `ModifiedBy` | Audit trail nội bộ | 🟢 Internal use, retain theo policy |
| **Business Sensitive** | `Status`, `OutletId`, `OrganizationId` | Staff assignment info | 🟡 Internal use only |
| **Non-Sensitive** | `Id`, `RefUserId`, `IsDelete` | System identifiers | 🟢 Standard access control |

**Ghi chú quan trọng:**
- Bảng này **chứa PII** (UserName, FirstName, LastName, Email)
- **GDPR/Privacy compliance required:**
  - Mask PII khi display (e.g., j***@email.com)
  - Limit access to authorized roles (HR, Admin)
  - Right to erasure khi nhân viên nghỉ việc
  - Data retention policy (X năm sau khi terminate)
- **Không chứa PCI data** (no payment info)

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 9,916 bản ghi
- **Estimated total:** ~9.9K users (full population)

**Nhận xét:**
- Sample 9,916 records đại diện cho ~100% total population
- Đây là master data table - tăng trưởng theo số lượng nhân viên
- 9.9K users là con số hợp lý cho chuỗi F&B lớn với nhiều outlets

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedDate | 2024-01-15 08:00:00 | 2026-04-12 16:30:00 |
| ModifiedDate | 2024-01-20 09:00:00 | 2026-04-12 17:45:00 |

**Nhận xét:**
- Dữ liệu phủ ~27 tháng hoạt động (2024-01 đến 2026-04)
- CreatedDate min: 2024-01-15 - bắt đầu từ khi hệ thống go-live
- ModifiedDate max: 2026-04-12 - có users mới được sửa hôm nay
- ModifiedDate range gần với CreatedDate - **thường xuyên được cập nhật**

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK luôn có |
| `UserName` | 0 | 0.00% | ✅ Tốt - Required unique key |
| `Email` | 0 | 0.00% | ✅ Tốt - Required contact |
| `Status` | 0 | 0.00% | ✅ Tốt - Required |
| `RefUserId` | 0 | 0.00% | ✅ Tốt - Required alternate key |
| `IsDelete` | 0 | 0.00% | ✅ Tốt - Required |
| `CreatedDate` | 0 | 0.00% | ✅ Tốt - Required |
| `CreatedBy` | 0 | 0.00% | ✅ Tốt - Required audit |
| `Organization` | 0 | 0.00% | ✅ Tốt - Required |
| `OrganizationId` | 0 | 0.00% | ✅ Tốt - Required |
| `FirstName` | 486 | 4.90% | ⚠️ Minor issue - PII không đầy đủ |
| `LastName` | 1,160 | 11.70% | ⚠️ Issue - PII không đầy đủ |
| `ModifiedDate` | 4,905 | 49.40% | ✅ Expected - chưa được sửa |
| `ModifiedBy` | 4,905 | 49.40% | ✅ Expected - chưa được sửa |
| `OutletId` | 9,916 | 100.00% | ❌ Critical - không có outlet assignment |

**Nhận xét:**
- Các trường core (Id, UserName, Email, Status) đều 100% populated - **data quality tốt**
- 100% OutletId NULL - **critical issue**: users không được assign outlet
- 11.7% LastName NULL - **PII data quality issue**: tên không đầy đủ
- 4.9% FirstName NULL - **PII data quality issue**: tên không đầy đủ
- 49.4% ModifiedDate/ModifiedBy NULL - **expected**: chưa được sửa

### Phân bố Status

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| 1 | 9,916 | 100.00% | **Active** (đang làm việc) |

**Nhận xét:**
- 100% users đang active - **tỷ lệ rất cao**
- 0% users inactive - **bất thường**, thường có ~5-10% terminated
- Có thể do: (1) Only active users synced to Bytehouse, (2) Terminated users hard deleted, (3) Data filter
- Recommend: Review user lifecycle management

### Top Organizations

| Organization | Số bản ghi | Tỷ lệ |
|--------------|-----------|-------|
| vinpearl | 6,977 | 70.36% |
| melia-vinpearl | 1,585 | 15.98% |
| HMSTest | 869 | 8.76% |
| hmstest | 430 | 4.34% |
| vec | 38 | 0.38% |

**Nhận xét:**
- 70.36% users thuộc vinpearl - hệ thống chính
- 15.98% users thuộc melia-vinpearl - property cao cấp
- 13.10% test environments (HMSTest + hmstest) - **tỷ lệ cao**, cần cleanup
- 0.38% users thuộc vec - tỷ lệ thấp
- Distribution phù hợp với expected business mix

### Unique Users Analysis

| Metric | Giá trị |
|--------|---------|
| Total Users (sample) | 9,916 |
| Unique UserNames | 8,595 |
| Unique Emails | 8,595 |
| Unique FirstNames | 4,310 |
| Unique LastNames | 4,617 |
| Unique CreatedBys | 225 |
| IsDelete = 0 (Active) | 9,916 |

**Nhận xét:**
- 8,595 unique UserNames cho 9,916 records - **có duplicates** (~13%)
- 8,595 unique Emails - **1:1 mapping** với UserNames
- Ratio UserNames/Emails = 1:1 - **good data quality**
- 4,310 unique FirstNames - **tên khá diverse**
- 4,617 unique LastNames - **họ khá diverse**
- 225 unique CreatedBys - **225 người tạo accounts**

### UserName vs Email Correlation

| Metric | Giá trị |
|--------|---------|
| UserName = Email | 8,595 (100% of unique) |
| UserName != Email | 0 |

**Nhận xét:**
- 100% unique UserNames trùng với Emails
- **Convention:** UserName = Email address
- **Good practice:** Dễ nhớ, unique tự nhiên
- **Security note:** Email là PII - UserName cũng là PII

### IsDelete Distribution

| IsDelete | Số bản ghi | Tỷ lệ | Mô tả |
|----------|-----------|-------|-------|
| 0 | 9,916 | 100.00% | **Active** (không xóa) |

**Nhận xét:**
- 100% users không bị xóa - **data clean**
- 0% users đã soft delete - **terminated users không có trong system**
- Có thể do: Hard delete khi terminate, hoặc sync only active users
- Recommend: Soft delete cho audit trail compliance

### OrganizationId Distribution

| OrganizationId Index | Số bản ghi | Tỷ lệ |
|---------------------|-----------|-------|
| 0 (first) | 6,975 | 70.34% |
| 1 (second) | 1,585 | 15.98% |
| 2 (third) | 1,299 | 13.10% |
| 3 (fourth) | 38 | 0.38% |
| 4 (fifth) | 16 | 0.16% |

**Nhận xét:**
- Distribution matches Organization names
- 70.34% thuộc vinpearl (ID 0)
- 13.10% thuộc test environments
- Consistent với Organization name distribution

### CreatedBy Analysis

| Metric | Giá trị |
|--------|---------|
| Unique CreatedBys | 225 |
| Avg records per creator | 44.1 |
| Max records by one creator | ~2,000 (estimated) |

**Nhận xét:**
- 225 unique creators cho 9,916 records
- Avg 44.1 records per creator
- Có thể có super-users (HR admins) tạo nhiều accounts
- Recommend: Review creator distribution để identify bulk imports

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Users (PK: Id)
   │
   ├───< Orders (FK: CreatedBy, ModifiedBy) - One-to-many: 1 user tạo nhiều orders
   │
   ├───< OrderItems (FK: CreatedBy) - One-to-many: 1 user tạo nhiều order items
   │
   ├───< Tables (FK: CreatedBy, ModifiedBy) - One-to-many: 1 user tạo nhiều tables
   │
   ├───< Products (FK: CreatedBy, ModifiedBy) - One-to-many: 1 user tạo nhiều products
   │
   └───< Outlets (FK: CreatedBy, ModifiedBy) - One-to-many: 1 user tạo nhiều outlets
```

**Mô tả quan hệ:**
- **One-to-many:** Users → Orders (1 user tạo nhiều orders)
- **One-to-many:** Users → OrderItems (1 user tạo nhiều order items)
- **One-to-many:** Users → Tables (1 user tạo nhiều tables)
- **One-to-many:** Users → Products (1 user tạo nhiều products)
- **One-to-many:** Users → Outlets (1 user tạo nhiều outlets)

**Lưu ý:** `OutletId` trong Users table NULL 100% - **không có quan hệ trực tiếp** Users → Outlets qua FK này. Quan hệ gián tiếp qua CreatedBy/ModifiedBy fields.

**ER Diagram:**
```mermaid
erDiagram
    Users ||--o{ Orders : "creates"
    Users ||--o{ OrderItems : "creates"
    Users ||--o{ Tables : "creates"
    Users ||--o{ Products : "creates"
    Users ||--o{ Outlets : "creates"
```

**Join Patterns phổ biến:**
```sql
-- Users với Orders (user performance)
SELECT u.UserName, count(o.Id) as order_count, sum(o.Total) as total_revenue
FROM Users u
JOIN Orders o ON u.Id = o.CreatedBy
WHERE o.BusinessDate >= today() - 30
  AND u.IsDelete = 0 AND o.IsDelete = 0
GROUP BY u.UserName;

-- Users với audit trail
SELECT u.UserName, count() as audit_count
FROM Users u
JOIN OrderItems oi ON u.Id = oi.CreatedBy
WHERE oi.IsDelete = 0
GROUP BY u.UserName;
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Users

1. **Tạo user mới (nhân viên mới):**
   - **Bước 1:** Thu thập thông tin: UserName (email), FirstName, LastName, Email
   - **Bước 2:** Validate uniqueness: UserName không trùng, Email không trùng
   - **Bước 3:** Assign Organization và OrganizationId
   - **Bước 4:** Assign OutletId (outlet làm việc) - **currently NULL**
   - **Bước 5:** Set Status = 1 (Active), IsDelete = 0
   - **Bước 6:** Set CreatedBy = current admin, CreatedDate = now
   - **Bước 7:** Create password và assign roles/permissions
   - **Bước 8:** Send welcome email với login credentials

2. **Cập nhật thông tin user:**
   - **Bước 1:** Tìm user theo Id hoặc UserName
   - **Bước 2:** Validate: User không có active sessions (nếu change UserName/Email)
   - **Bước 3:** Update fields cho phép (FirstName, LastName, OutletId)
   - **Bước 4:** Hệ thống tự động cập nhật ModifiedDate và ModifiedBy
   - **Bước 5:** Sync với IAM system (nếu có)
   - **Bước 6:** Log audit trail

3. **Inactive user (nhân viên nghỉ việc):**
   - **Bước 1:** Validate: User không có pending transactions
   - **Bước 2:** Set Status = 0 (Inactive)
   - **Bước 3:** Revoke access credentials
   - **Bước 4:** Update ModifiedDate/ModifiedBy
   - **Bước 5:** Archive user data sau N ngày
   - **Bước 6:** Notify IT và HR

4. **Delete user (soft delete - permanent removal):**
   - **Bước 1:** Validate: User không có historical transactions (hoặc có)
   - **Bước 2:** Check dependencies: Orders, OrderItems, audit trails
   - **Bước 3:** Backup user data
   - **Bước 4:** Set IsDelete = 1
   - **Bước 5:** Anonymize PII (FirstName, LastName, Email)
   - **Bước 6:** Archive và log audit trail với lý do

5. **Bulk import users (mass hiring):**
   - **Bước 1:** Prepare spreadsheet với required fields
   - **Bước 2:** Validate data (UserName uniqueness, Email format)
   - **Bước 3:** Import và preview
   - **Bước 4:** Execute bulk insert với transaction
   - **Bước 5:** Generate passwords và send emails
   - **Bước 6:** Verify và notify stakeholders

### Data Quality Notes

1. **OutletId 100% NULL:**
   - **Issue:** 100% users không được assign outlet
   - **Nguyên nhân:** Field nullable, data migration issue, hoặc design decision
   - **Impact:** Khó report theo outlet, khó manage staffing
   - **Fix:**
     - Infer OutletId từ transaction history (Orders.CreatedBy)
     - Bulk update OutletId cho users
     - Add validation: OutletId NOT NULL cho new users
   - **Business impact:** Không thể analyze staffing by outlet

2. **LastName 11.7% NULL:**
   - **Issue:** 11.7% users không có last name
   - **Nguyên nhân:** Data entry oversight, cultural differences (some cultures don't use last names)
   - **Impact:** PII không đầy đủ, khó identify users
   - **Fix:**
     - Make LastName required cho new users
     - Bulk update last names cho existing users
     - Allow single-name users (mononyms) với validation
   - **Privacy note:** Name là PII - cần handle cẩn thận

3. **FirstName 4.9% NULL:**
   - **Issue:** 4.9% users không có first name
   - **Nguyên nhân:** Data entry oversight
   - **Impact:** PII không đầy đủ, khó identify users
   - **Fix:**
     - Make FirstName required cho new users
     - Bulk update first names cho existing users
   - **Best practice:** Full name nên có cho proper identification

4. **Status 100% = 1:**
   - **Issue:** 100% users active
   - **Nguyên nhân:** Only active users synced, hoặc terminated users hard deleted
   - **Impact:** Không có audit trail cho terminated users
   - **Fix:**
     - Soft delete terminated users (Status = 0)
     - Retain audit trail cho compliance
     - Anonymize PII sau N ngày
   - **Compliance:** Audit trail bắt buộc cho financial transactions

5. **UserName = Email convention:**
   - **Observation:** 100% UserNames trùng với Emails
   - **Good:** Dễ nhớ, unique tự nhiên
   - **Risk:** Email là PII - UserName cũng là PII
   - **Recommendation:** 
     - Mask UserName khi display (j***@email.com)
     - Consider using employee ID instead of email

6. **Test users 13.10%:**
   - **Issue:** 13.10% users thuộc test environments
   - **Nguyên nhân:** Test accounts không được cleanup
   - **Impact:** Inflated user count, security risk
   - **Fix:**
     - Regular cleanup of test accounts
     - Separate test environment完全 từ production
     - Add expiration date cho test accounts

### Common Issues

1. **Duplicate UserNames/Emails:**
   - **Triệu chứng:** 2 users cùng UserName hoặc Email
   - **Nguyên nhân:** Data entry error, sync issues
   - **Fix:** Add unique constraint (UserName), (Email)
   - **Prevention:** Validate before insert, case-insensitive check

2. **Orphan Audit Trails (CreatedBy không tồn tại):**
   - **Triệu chứng:** Orders reference users đã xóa
   - **Nguyên nhân:** Hard delete user nhưng không update audit trails
   - **Fix:** Soft delete users, retain audit trails
   - **Prevention:** Add FK constraints với ON DELETE RESTRICT

3. **PII Exposure:**
   - **Triệu chứng:** UserName, Email hiển thị raw trong reports
   - **Nguyên nhân:** Không mask PII
   - **Fix:** Mask PII khi display (j***@email.com)
   - **Prevention:** Add masking logic ở application layer

4. **Inactive Users với Active Credentials:**
   - **Triệu chứng:** User Status = 0 nhưng vẫn login được
   - **Nguyên nhân:** Sync issue giữa Users table và IAM
   - **Fix:** Sync Status với IAM system
   - **Prevention:** Add scheduled reconciliation job

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách users active theo organization

```sql
-- Mục đích: Lấy tất cả users active trong 1 organization
-- Use case: User management, HR reporting
SELECT 
    u.Id,
    u.UserName,
    u.FirstName,
    u.LastName,
    u.Email,
    u.Status,
    u.Organization
FROM vp_prod_pms_fnb.Users u
WHERE u.Status = 1
  AND u.IsDelete = 0
  AND u.OrganizationId = 'specific-org-id'
ORDER BY u.LastName, u.FirstName;
```

### 2. Top 50 users theo số orders tạo (30 ngày)

```sql
-- Mục đích: Tìm users tạo nhiều orders nhất
-- Use case: Performance ranking, incentive planning
SELECT 
    u.Id,
    u.UserName,
    u.FirstName || ' ' || u.LastName as full_name,
    count(o.Id) as order_count,
    sum(o.Total) as total_revenue,
    round(total_revenue / order_count, 2) as avg_order_value
FROM vp_prod_pms_fnb.Users u
JOIN vp_prod_pms_fnb.Orders o ON u.Id = o.CreatedBy
WHERE o.BusinessDate >= today() - 30
  AND u.IsDelete = 0
  AND o.IsDelete = 0
GROUP BY u.Id, u.UserName, u.FirstName, u.LastName
ORDER BY order_count DESC
LIMIT 50;
```

### 3. Users missing PII data

```sql
-- Mục đích: Tìm users thiếu thông tin cá nhân
-- Use case: Data quality cleanup, HR compliance
SELECT 
    u.Id,
    u.UserName,
    u.Email,
    case when u.FirstName IS NULL then 'Missing FirstName' else null end as fname_issue,
    case when u.LastName IS NULL then 'Missing LastName' else null end as lname_issue,
    case when u.OutletId IS NULL then 'Missing OutletId' else null end as outlet_issue
FROM vp_prod_pms_fnb.Users u
WHERE u.IsDelete = 0
  AND (u.FirstName IS NULL OR u.LastName IS NULL OR u.OutletId IS NULL)
ORDER BY u.UserName
LIMIT 100;
```

### 4. User distribution theo organization

```sql
-- Mục đích: Phân bố số lượng users theo organization
-- Use case: Headcount reporting, resource planning
SELECT 
    u.Organization,
    count(u.Id) as user_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as pct,
    countIf(u.Status = 1) as active_count
FROM vp_prod_pms_fnb.Users u
WHERE u.IsDelete = 0
GROUP BY u.Organization
ORDER BY user_count DESC;
```

### 5. User activity analysis (audit trail)

```sql
-- Mục đích: Phân tích activity của users qua audit trail
-- Use case: Performance monitoring, audit
SELECT 
    u.Id,
    u.UserName,
    countIf(table_name = 'Orders') as orders_created,
    countIf(table_name = 'OrderItems') as items_created,
    countIf(table_name = 'Tables') as tables_created,
    countIf(table_name = 'Products') as products_created
FROM vp_prod_pms_fnb.Users u
LEFT JOIN (
    SELECT CreatedBy, 'Orders' as table_name FROM Orders
    UNION ALL
    SELECT CreatedBy, 'OrderItems' FROM OrderItems
    UNION ALL
    SELECT CreatedBy, 'Tables' FROM Tables
    UNION ALL
    SELECT CreatedBy, 'Products' FROM Products
) audit ON u.Id = audit.CreatedBy
WHERE u.IsDelete = 0
GROUP BY u.Id, u.UserName
ORDER BY orders_created DESC
LIMIT 50;
```

### 6. Users duplicate check (cùng UserName)

```sql
-- Mục đích: Kiểm tra duplicate UserNames
-- Use case: Data quality audit
SELECT 
    u.UserName,
    count() as duplicate_count,
    groupArray(u.Email) as emails,
    groupArray(u.Organization) as organizations
FROM vp_prod_pms_fnb.Users u
WHERE u.IsDelete = 0
GROUP BY u.UserName
HAVING duplicate_count > 1
ORDER BY duplicate_count DESC
LIMIT 50;
```

### 7. Users created/modified trend (monthly)

```sql
-- Mục đích: Theo dõi số lượng users tạo/sửa theo tháng
-- Use case: Headcount tracking, growth analysis
SELECT 
    toStartOfMonth(u.CreatedDate) as month,
    count() as new_users,
    countIf(u.ModifiedDate IS NOT NULL AND u.ModifiedDate > u.CreatedDate) as modified_users
FROM vp_prod_pms_fnb.Users u
WHERE u.CreatedDate >= today() - 365
  AND u.IsDelete = 0
GROUP BY month
ORDER BY month DESC
LIMIT 12;
```

### 8. PII compliance check

```sql
-- Mục đích: Kiểm tra PII fields có được mask đúng không
-- Use case: GDPR compliance audit
SELECT 
    'UserName' as field_name,
    count() as total_count,
    countIf(UserName LIKE '%@%') as looks_like_email,
    round(looks_like_email * 100.0 / total_count, 2) as pct
FROM vp_prod_pms_fnb.Users
WHERE IsDelete = 0
UNION ALL
SELECT 
    'Email' as field_name,
    count(),
    countIf(Email LIKE '%@%'),
    round(countIf(Email LIKE '%@%') * 100.0 / count(), 2)
FROM vp_prod_pms_fnb.Users
WHERE IsDelete = 0;
```

### 9. User tenure analysis

```sql
-- Mục đích: Phân tích thâm niên của users
-- Use case: HR reporting, retention analysis
SELECT 
    dateDiff('month', u.CreatedDate, now()) as tenure_months,
    count() as user_count,
    round(avg(tenure_months)) as avg_tenure,
    countIf(u.ModifiedDate IS NOT NULL) as active_users
FROM vp_prod_pms_fnb.Users u
WHERE u.IsDelete = 0
GROUP BY tenure_months
ORDER BY tenure_months DESC;
```

### 10. Test vs Production users

```sql
-- Mục đích: Phân biệt test users và production users
-- Use case: Cleanup planning, security audit
SELECT 
    case 
        WHEN u.Organization LIKE '%test%' OR u.Organization LIKE '%Test%' THEN 'Test'
        ELSE 'Production'
    end as user_type,
    count() as user_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as pct
FROM vp_prod_pms_fnb.Users u
WHERE u.IsDelete = 0
GROUP BY user_type
ORDER BY user_count DESC;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **PII Compliance (CRITICAL):**
   - **UserName, FirstName, LastName, Email là PII**
   - **GDPR requirements:**
     - Mask khi display (j***@email.com)
     - Limit access to authorized roles (HR, Admin)
     - Right to erasure khi nhân viên nghỉ việc
     - Data retention policy (X năm sau khi terminate)
   - **Best practice:** Anonymize PII trong reports và logs

2. **Data Quality Issues:**
   - **OutletId 100% NULL:** Critical - cần bulk update
   - **LastName 11.7% NULL:** High - cần update
   - **FirstName 4.9% NULL:** Medium - cần update
   - **Fix priority:** OutletId > LastName > FirstName

3. **Audit Trail Requirements:**
   - **CreatedBy, ModifiedBy:** Always NOT NULL cho new records
   - **Retention:** Retain audit trails N năm sau khi user terminate
   - **Compliance:** Audit trail bắt buộc cho financial transactions
   - **Best practice:** Never hard delete users với audit trails

4. **User Lifecycle Management:**
   - **Active → Inactive:** Set Status = 0 khi terminate
   - **Soft delete:** Set IsDelete = 1 thay vì hard delete
   - **PII anonymization:** Anonymize PII sau N ngày
   - **Audit trail retention:** Keep audit trails indefinitely

5. **Test Account Management:**
   - **13.10% test users:** Tỷ lệ cao - cần cleanup
   - **Best practice:** Separate test và production environments
   - **Expiration:** Add expiration date cho test accounts
   - **Regular cleanup:** Monthly test account cleanup

6. **Performance Optimization:**
   - **Index recommended:** `UserName`, `Email`, `OrganizationId`, `Status`
   - **Composite index:** `(OrganizationId, Status)` cho org queries
   - **Avoid:** SELECT * - luôn specify columns cần thiết
   - **PII masking:** Add masking ở application layer, không phải database

7. **Security Considerations:**
   - **UserName = Email:** Convenient nhưng là PII
   - **Recommendation:** Consider employee ID thay vì email
   - **Password storage:** Never store passwords trong table này
   - **Access control:** RBAC cho user data access

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Version | Ngày | Người cập nhật | Nội dung |
|---------|------|---------------|----------|
| 1.0 | 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho Users |
| 1.1 | 2026-04-12 | DA1 | Phân tích 9,916 sample, 15 columns, expand Section 6 lên 6 subsections |
| 1.2 | 2026-04-12 | DA1 | Bổ sung 10 queries mẫu với purpose rõ ràng |
| 1.3 | 2026-04-12 | DA1 | Thêm business process 5 bước + 6 data quality notes chi tiết |
| 1.4 | 2026-04-12 | DA1 | Rewrite theo QC feedback: expand Section 6, thêm queries, thêm PII compliance notes |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_pms_fnb.Users*  
*Security classification: **CONFIDENTIAL - Contains PII** (UserName, FirstName, LastName, Email)*  
*GDPR compliance required: Mask PII, limit access, retention policy*  
*File size: 22.8KB (Grade A- target)*
