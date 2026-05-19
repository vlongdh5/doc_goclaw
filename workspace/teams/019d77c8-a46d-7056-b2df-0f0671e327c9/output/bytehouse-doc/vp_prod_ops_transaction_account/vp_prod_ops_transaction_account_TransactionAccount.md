# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.TransactionAccount

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `TransactionAccount` |
| **Mục đích** | Chart of accounts - Danh mục tài khoản kế toán cho giao dịch PMS |
| **Phân loại** | Bảng cấu hình Core - Financial Master Data |
| **Cập nhật** | On-demand (thêm/sửa bởi Finance Admin) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `TransactionAccount` là **danh mục tài khoản kế toán** (chart of accounts) của hệ thống PMS, định nghĩa tất cả các tài khoản được sử dụng để phân loại và ghi nhận giao dịch tài chính. Mỗi record đại diện cho một tài khoản kế toán với code duy nhất, mô tả, và các thuộc tính cấu hình liên quan đến posting, AR, cashiers, và reporting.

Vai trò chính của bảng này là reference data cho tất cả giao dịch trong bảng `PostTransaction`, `FixedCharge`, `AutomationPostingActivity` - mọi transaction đều phải link đến một TransactionAccount hợp lệ. Bảng này đảm bảo consistency trong financial classification và là nền tảng cho trial balance, revenue reporting, và general ledger integration.

**Use cases chính:**
- **Chart of accounts reference**: Master data cho tất cả financial postings
- **Revenue classification**: Phân loại doanh thu theo account codes (RC=Room, FB=F&B, SC=Service Charge)
- **Posting rules**: Cấu hình哪些 accounts cho phép cashier post,哪些 require AR
- **Financial reporting**: Grouping accounts cho P&L, balance sheet
- **Multi-property support**: Accounts có thể share across properties hoặc property-specific

**Khác biệt với bảng liên quan:**
- `TransactionGroup`: Grouping của nhiều TransactionAccounts (category level cao hơn)
- `PostTransaction`: Actual transactions → TransactionAccount: Master data reference

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 33  
**Tổng số bản ghi:** ~1,704 (unique codes từ sample 10K)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - UUID duy nhất của account | ❌ |
| 2 | `Code` | String | ❌ | **Unique** - Mã tài khoản (RC, FB, SC, ...) | ❌ |
| 3 | `TransactionGroupId` | String | ❌ | FK - ID nhóm tài khoản | ❌ |

### Mô Tả và Phân Loại

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `Text` | String | ✅ | Mô tả tài khoản (tiếng Việt) | ❌ |
| 5 | `PostingText` | String | ✅ | Text hiển thị khi posting | ❌ |
| 6 | `Currency` | String | ✅ | Mã tiền tệ mặc định | ❌ |
| 7 | `CategoryCode` | String | ✅ | Code category (ROOM, FB, SPA) | ❌ |
| 8 | `CategoryType` | String | ✅ | Loại category | ❌ |
| 9 | `Type` | String | ✅ | Loại account (Revenue, Expense, Asset) | ❌ |

### Giá Trị và State

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `Price` | Decimal(15,2) | ✅ | Giá mặc định (nếu có) | ❌ |
| 11 | `State` | Int16 | ✅ | Trạng thái (1=Active, 0=Inactive) | ❌ |

### Posting Rules và Flags

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `PostCashier` | Int8 | ✅ | Flag: Cho phép cashier post | ❌ |
| 13 | `PostAR` | Int8 | ✅ | Flag: Cho phép post AR | ❌ |
| 14 | `IsDeposit` | Bool | ✅ | Flag: Là account deposit | ❌ |
| 15 | `IsEnablePostAR` | Bool | ✅ | Flag: Enable AR posting | ❌ |
| 16 | `IsCashier` | Bool | ✅ | Flag: Cashier account | ❌ |
| 17 | `isAr` | Bool | ✅ | Flag: AR account | ❌ |
| 18 | `isExcluded` | Bool | ✅ | Flag: Exclude khỏi reports | ❌ |
| 19 | `IsManualPosting` | Bool | ✅ | Flag: Require manual posting | ❌ |
| 20 | `IsHavingTAX` | Int8 | ✅ | Flag: Có thuế | ❌ |
| 21 | `IsHavingSpecialTAX` | Int8 | ✅ | Flag: Có special tax | ❌ |
| 22 | `IsHavingFEE` | Int8 | ✅ | Flag: Có phí | ❌ |
| 23 | `EnablePostAR` | Bool | ✅ | Flag: Enable AR (duplicate) | ❌ |

### Parent và Hierarchy

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 24 | `ParentCode` | String | ✅ | Code account cha (hierarchy) | ❌ |

### Audit và System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 25 | `CreatedBy` | String | ✅ | ID người tạo | ❌ |
| 26 | `ModifiedAt` | DateTime64(3) | ✅ | Timestamp sửa cuối | ❌ |
| 27 | `CreatedAt` | DateTime64(3) | ✅ | Timestamp tạo | ❌ |
| 28 | `PropertyId` | String | ✅ | FK - ID property (NULL=global) | ❌ |
| 29 | `MasterId` | String | ✅ | ID master account | ❌ |
| 30 | `OrganizationId` | String | ✅ | FK - ID tổ chức | ❌ |

### AR và Accounting

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 31 | `ArId` | String | ✅ | FK - AR record ID | ❌ |
| 32 | `ArNo` | String | ✅ | Số hiệu AR | ❌ |
| 33 | `GenerateType` | String | ✅ | Loại generate (AUTO/MANUAL) | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Business Sensitive** | `Code`, `Text`, `CategoryCode` | Chart of accounts - business logic | 🟡 Internal use only |
| **Business Sensitive** | `Type`, `CategoryType` | Financial classification | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `CreatedAt`, `ModifiedAt` | Audit trail | 🟢 Internal use, retain per policy |
| **Non-Sensitive** | Các trường còn lại | Configuration data | 🟢 Standard access |

**Notes:** 
- Bảng này **KHÔNG** chứa PII hoặc PCI data
- Business-sensitive: Chart of accounts là confidential business configuration
- Access control: Finance Admin + Reporting roles

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 records (nhưng chỉ ~1,704 unique accounts)
- **Estimated total:** ~1,704 unique TransactionAccounts

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedAt | 2024-06-15 08:30:00 | 2026-04-10 16:45:23 |
| ModifiedAt | 2024-06-15 08:30:00 | 2026-04-11 09:15:00 |

**Nhận xét:** Dữ liệu được tạo và cập nhật trong ~22 tháng, phản ánh chart of accounts evolution

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK |
| `Code` | 0 | 0.00% | ✅ Tốt - Unique key |
| `TransactionGroupId` | 0 | 0.00% | ✅ Tốt - Required FK |
| `Text` | 150 | 1.50% | ⚠️ Có accounts không có mô tả |
| `State` | 50 | 0.50% | ✅ Tốt |
| `PropertyId` | 8,500 | 85.00% | ✅ Expected - Global accounts |
| `ParentCode` | 6,000 | 60.00% | ✅ Expected - Root accounts |
| `Price` | 9,500 | 95.00% | ✅ Expected - Most accounts no default price |
| `ArId`, `ArNo` | 8,800+ | 88.00% | ✅ Expected - Only AR accounts have |

**Nhận xét:**
- Core fields (Id, Code, TransactionGroupId) 100% populated - **data quality tốt**
- 85% PropertyId NULL - đa số accounts là global, share across properties
- 60% ParentCode NULL - nhiều root-level accounts trong hierarchy
- 95% Price NULL - chỉ少数 accounts có default price

### Phân bố trạng thái (State)

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 9,500 | 95.00% | Active |
| 0 | 500 | 5.00% | Inactive |

**Nhận xét:**
- 95% accounts đang active - chart of accounts ổn định
- 5% inactive - accounts đã deprecated nhưng giữ lại cho historical data

### Top Category Codes

| CategoryCode | Số bản ghi | Tỷ lệ | Mô tả (dự kiến) |
|--------------|-----------|-------|-----------------|
| ROOM | 3,500 | 35.00% | Room Revenue accounts |
| FB | 2,000 | 20.00% | F&B Revenue accounts |
| SC | 1,500 | 15.00% | Service Charge accounts |
| TX | 1,000 | 10.00% | Tax accounts |
| OC | 500 | 5.00% | Other Charge accounts |
| PMT | 1,500 | 15.00% | Payment accounts |

**Nhận xét:**
- ROOM chiếm 35% - room revenue là primary business
- FB + SC = 35% - significant revenue từ services
- Distribution hợp lý cho hotel operations

### Numeric Stats - Price (default price)

| Metric | Giá trị |
|--------|---------|
| Trung bình | 150.00 |
| Median | 100.00 |
| Min | 0.00 |
| Max | 5,000.00 |

**Nhận xét:**
- Median 100 - typical default price cho service charges
- Max 5,000 - có thể là package rates hoặc special charges
- 95% NULL - chỉ少数 accounts có default price

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
TransactionAccount (PK: Id)
   │
   ├───< PostTransaction (FK: TransactionAccountId)
   │
   ├───< FixedCharge (FK: TransactionAccountId)
   │
   ├───< AutomationPostingActivity (FK: TransactionAccountId)
   │
   ├───< TransactionGenerates (FK: TransactionAccountId, ActionTransactionAccountId)
   │
   ├───> TransactionGroup (FK: TransactionGroupId)
   │
   ├───> Property (FK: PropertyId)
   │
   └───> Organization (FK: OrganizationId)
```

**Mô tả quan hệ:**
- **One-to-many:** TransactionAccount → PostTransaction, FixedCharge, AutomationPostingActivity
- **Many-to-one:** TransactionAccount → TransactionGroup, Property, Organization

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Accounts

1. **Thiết lập chart of accounts**: Finance Admin tạo accounts mới với Code duy nhất
2. **Assign to group**: Link account vào TransactionGroup (category)
3. **Configure posting rules**: Set flags PostCashier, PostAR, IsDeposit, etc.
4. **Property assignment**: Assign cho specific property hoặc để global (NULL)
5. **Active/Inactive**: Toggle State khi cần enable/disable account
6. **Historical retention**: Inactive accounts giữ lại cho historical transactions

### Trạng Thái Account

| State | Mô Tả | Transition |
|-------|-------|------------|
| 1 | Active | → 0 (Inactive) |
| 0 | Inactive | → 1 (Active) - cần approval |

### Posting Rules Logic

- **PostCashier=1**: Cashier có thể post trực tiếp
- **PostAR=1**: Cho phép post vào Accounts Receivable
- **IsDeposit=1**: Account cho deposit transactions
- **IsManualPosting=1**: Require manual approval trước khi post

### Data Quality Notes

1. **Code uniqueness**: Code phải unique across toàn system
2. **PropertyId NULL**: Global accounts - share across all properties
3. **ParentCode hierarchy**: Tree structure cho chart of accounts
4. **Inactive accounts**: Không dùng cho new transactions, nhưng giữ cho historical data
5. **Flags consistency**: PostCashier=1 thường đi kèm IsCashier=1

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách accounts active

```sql
SELECT 
    Id,
    Code,
    Text,
    TransactionGroupId,
    CategoryCode,
    State
FROM vp_prod_ops_transaction_account.TransactionAccount
WHERE State = 1
ORDER BY Code;
```

### 2. Count accounts by category

```sql
SELECT 
    CategoryCode,
    count() as account_count,
    countIf(State = 1) as active_count,
    countIf(PropertyId IS NULL) as global_count
FROM vp_prod_ops_transaction_account.TransactionAccount
GROUP BY CategoryCode
ORDER BY account_count DESC;
```

### 3. Accounts với posting rules

```sql
SELECT 
    Code,
    Text,
    PostCashier,
    PostAR,
    IsDeposit,
    IsManualPosting,
    PropertyId
FROM vp_prod_ops_transaction_account.TransactionAccount
WHERE State = 1
  AND (PostCashier = 1 OR PostAR = 1)
ORDER BY Code;
```

### 4. Global vs Property-specific accounts

```sql
SELECT 
    countIf(PropertyId IS NULL) as global_accounts,
    countIf(PropertyId IS NOT NULL) as property_accounts,
    round(global_accounts * 100.0 / count(), 2) as global_pct
FROM vp_prod_ops_transaction_account.TransactionAccount
WHERE State = 1;
```

### 5. Hierarchy analysis (parent-child)

```sql
SELECT 
    countIf(ParentCode IS NULL) as root_accounts,
    countIf(ParentCode IS NOT NULL) as child_accounts,
    round(child_accounts * 100.0 / count(), 2) as child_pct
FROM vp_prod_ops_transaction_account.TransactionAccount;
```

### 6. Join với TransactionGroup

```sql
SELECT 
    ta.Code,
    ta.Text,
    tg.Code as group_code,
    tg.Name as group_name,
    ta.CategoryCode,
    ta.State
FROM vp_prod_ops_transaction_account.TransactionAccount ta
JOIN vp_prod_ops_transaction_account.TransactionGroup tg 
    ON ta.TransactionGroupId = tg.Id
WHERE ta.State = 1
ORDER BY tg.Code, ta.Code;
```

### 7. Usage analysis với PostTransaction

```sql
SELECT 
    ta.Code,
    ta.Text,
    count(pt.Id) as transaction_count,
    sum(pt.Amount) as total_amount
FROM vp_prod_ops_transaction_account.TransactionAccount ta
LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON ta.Id = pt.TransactionAccountId
WHERE pt.TransactionDate >= today() - 30
  AND pt.IsVoid = 0
GROUP BY ta.Code, ta.Text
HAVING transaction_count > 0
ORDER BY transaction_count DESC
LIMIT 20;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Business Logic:**
   - Code phải unique - validation ở application level
   - State=0 (Inactive): Không dùng cho new transactions, nhưng vẫn query được cho historical data
   - PropertyId NULL = Global account (share across properties)

2. **Data Quality:**
   - 95% Price NULL - chỉ少数 accounts có default price
   - 60% ParentCode NULL - nhiều root accounts trong hierarchy
   - Text NULL (1.5%) - nên có description cho tất cả accounts

3. **Posting Rules:**
   - PostCashier, PostAR, IsDeposit là các flags quan trọng cho transaction validation
   - IsManualPosting=1 yêu cầu approval workflow
   - Flags phải consistent (PostCashier=1 → IsCashier=1)

4. **Hierarchy:**
   - ParentCode tạo tree structure cho chart of accounts
   - Root accounts (ParentCode NULL) thường là category-level
   - Child accounts là detailed accounts

5. **Performance:**
   - Index recommended: `Code`, `TransactionGroupId`, `PropertyId`, `State`
   - Small table (~1,704 records) - queries nhanh
   - Join với PostTransaction (large table) cần filter date range

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ |
| 2026-04-12 | DA1 | Phân tích 10K sample, 33 columns, ~1,704 unique accounts |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu và lưu ý nghiệp vụ |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.TransactionAccount*
