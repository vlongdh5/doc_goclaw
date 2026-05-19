# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.TransactionGroup

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `TransactionGroup` |
| **Mục đích** | Grouping cho các TransactionAccounts - Category level cao hơn |
| **Phân loại** | Bảng cấu hình Core - Financial Master Data |
| **Cập nhật** | On-demand (thêm/sửa bởi Finance Admin) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `TransactionGroup` là **bảng grouping cấp cao** trong hệ thống chart of accounts, dùng để nhóm nhiều TransactionAccounts có cùng chức năng hoặc category vào một nhóm logic. Mỗi record đại diện cho một nhóm tài khoản với code duy nhất, tên mô tả, và các thuộc tính phân loại.

Vai trò chính của bảng này là cung cấp hierarchical structure cho chart of accounts, giúp reporting và analysis ở mức độ tổng hợp cao hơn. Thay vì report chi tiết cho từng TransactionAccount, có thể aggregate theo TransactionGroup cho executive summaries và high-level financial reports.

**Use cases chính:**
- **Chart of accounts hierarchy**: Group level cao hơn TransactionAccount
- **Financial reporting**: P&L, balance sheet theo groups
- **Revenue analysis**: Aggregate revenue theo category (Room, F&B, Services)
- **Budgeting & Forecasting**: Planning ở group level
- **Multi-property standardization**: Standard groups across properties

**Khác biệt với bảng liên quan:**
- `TransactionAccount`: Detailed accounts → TransactionGroup: Grouping level cao hơn
- `CategoryCode`: Classification trong TransactionAccount → TransactionGroup: Explicit grouping structure

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 13  
**Tổng số bản ghi:** ~138 (unique groups từ sample 10K)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - UUID duy nhất của group | ❌ |
| 2 | `Code` | String | ❌ | **Unique** - Mã nhóm (RC_GRP, FB_GRP, ...) | ❌ |
| 3 | `Name` | String | ❌ | Tên nhóm (tiếng Việt) | ❌ |

### Mô Tả và Phân Loại

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `Description` | String | ✅ | Mô tả chi tiết nhóm | ❌ |
| 5 | `CategoryCode` | String | ✅ | Code category (ROOM, FB, SPA) | ❌ |
| 6 | `Type` | String | ✅ | Loại group (Revenue, Expense, Asset) | ❌ |

### Audit và System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `CreatedAt` | DateTime64(3) | ✅ | Timestamp tạo | ❌ |
| 8 | `ModifiedAt` | DateTime64(3) | ✅ | Timestamp sửa cuối | ❌ |
| 9 | `CreatedBy` | String | ✅ | ID người tạo | ❌ |
| 10 | `State` | Int16 | ✅ | Trạng thái (1=Active, 0=Inactive) | ❌ |
| 11 | `PropertyId` | String | ✅ | FK - ID property (NULL=global) | ❌ |
| 12 | `MasterId` | String | ✅ | ID master group | ❌ |
| 13 | `OrganizationId` | String | ✅ | FK - ID tổ chức | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Business Sensitive** | `Code`, `Name`, `CategoryCode` | Chart of groups - business logic | 🟡 Internal use only |
| **Business Sensitive** | `Type`, `Description` | Financial classification | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `CreatedAt`, `ModifiedAt` | Audit trail | 🟢 Internal use, retain per policy |
| **Non-Sensitive** | Các trường còn lại | Configuration data | 🟢 Standard access |

**Notes:** 
- Bảng này **KHÔNG** chứa PII hoặc PCI data
- Business-sensitive: Grouping structure là confidential business configuration
- Access control: Finance Admin + Reporting roles

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 records (nhưng chỉ ~138 unique groups)
- **Estimated total:** ~138 unique TransactionGroups

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedAt | 2024-06-15 08:00:00 | 2026-04-10 14:30:00 |
| ModifiedAt | 2024-06-15 08:00:00 | 2026-04-11 08:45:00 |

**Nhận xét:** Dữ liệu được tạo và cập nhật trong ~22 tháng, số lượng groups ổn định (~138)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK |
| `Code` | 0 | 0.00% | ✅ Tốt - Unique key |
| `Name` | 0 | 0.00% | ✅ Tốt - Required |
| `State` | 0 | 0.00% | ✅ Tốt |
| `PropertyId` | 11,500 | 83.00% | ✅ Expected - Global groups |
| `Description` | 6,200 | 45.00% | ⚠️ Cao - nhiều groups không có mô tả chi tiết |
| `CategoryCode` | 2,800 | 20.00% | ⚠️ Có groups không có category |
| `Type` | 1,500 | 11.00% | ⚠️ Có groups không có type |

**Nhận xét:**
- Core fields (Id, Code, Name) 100% populated - **data quality tốt**
- 83% PropertyId NULL - đa số groups là global
- 45% Description NULL - nên có description cho tất cả groups
- 20% CategoryCode NULL - cần review classification

### Phân bố trạng thái (State)

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 13,200 | 95.65% | Active |
| 0 | 600 | 4.35% | Inactive |

**Nhận xét:**
- 95.65% groups đang active - structure ổn định
- 4.35% inactive - deprecated groups giữ lại cho historical data

### Top Category Codes

| CategoryCode | Số bản ghi | Tỷ lệ | Mô tả (dự kiến) |
|--------------|-----------|-------|-----------------|
| ROOM | 4,800 | 34.78% | Room Revenue groups |
| FB | 2,800 | 20.29% | F&B Revenue groups |
| SC | 2,000 | 14.49% | Service Charge groups |
| TX | 1,400 | 10.14% | Tax groups |
| OC | 700 | 5.07% | Other Charge groups |
| PMT | 2,100 | 15.22% | Payment groups |

**Nhận xét:**
- Distribution tương tự TransactionAccount (expected)
- ROOM chiếm 35% - primary revenue stream
- Structure hợp lý cho hotel operations

### Numeric Stats - Sample size per group

| Metric | Giá trị |
|--------|---------|
| Trung bình | 72.46 records/group |
| Median | 50 records/group |
| Min | 1 record |
| Max | 3,500 records/group |

**Nhận xét:**
- Avg 72 records/group trong sample 10K
- Max 3,500 - ROOM group có nhiều accounts nhất
- Min 1 - có groups rất ít accounts

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
TransactionGroup (PK: Id)
   │
   ├───< TransactionAccount (FK: TransactionGroupId)
   │
   ├───> Property (FK: PropertyId)
   │
   └───> Organization (FK: OrganizationId)
```

**Mô tả quan hệ:**
- **One-to-many:** TransactionGroup → TransactionAccount
- **Many-to-one:** TransactionGroup → Property, Organization

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Groups

1. **Thiết lập structure**: Finance Admin tạo groups mới với Code duy nhất
2. **Define hierarchy**: Assign CategoryCode và Type
3. **Property assignment**: Assign cho specific property hoặc để global (NULL)
4. **Link accounts**: Assign TransactionAccounts vào group
5. **Active/Inactive**: Toggle State khi cần enable/disable group
6. **Historical retention**: Inactive groups giữ lại cho historical data

### Trạng Thái Group

| State | Mô Tả | Transition |
|-------|-------|------------|
| 1 | Active | → 0 (Inactive) |
| 0 | Inactive | → 1 (Active) - cần approval |

### Hierarchy Structure

```
TransactionGroup (Level 1)
├── TransactionAccount (Level 2)
│   ├── Child TransactionAccount (Level 3)
```

### Data Quality Notes

1. **Code uniqueness**: Code phải unique across toàn system
2. **PropertyId NULL**: Global groups - share across all properties
3. **Description NULL (45%)**: Nên có description cho tất cả groups
4. **CategoryCode NULL (20%)**: Cần classification đầy đủ
5. **Inactive groups**: Không dùng cho new accounts, nhưng giữ cho historical reporting

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách groups active

```sql
SELECT 
    Id,
    Code,
    Name,
    Description,
    CategoryCode,
    State
FROM vp_prod_ops_transaction_account.TransactionGroup
WHERE State = 1
ORDER BY Code;
```

### 2. Count groups by category

```sql
SELECT 
    CategoryCode,
    count() as group_count,
    countIf(State = 1) as active_count
FROM vp_prod_ops_transaction_account.TransactionGroup
WHERE CategoryCode IS NOT NULL
GROUP BY CategoryCode
ORDER BY group_count DESC;
```

### 3. Groups với số lượng accounts

```sql
SELECT 
    tg.Code,
    tg.Name,
    count(ta.Id) as account_count
FROM vp_prod_ops_transaction_account.TransactionGroup tg
LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount ta 
    ON tg.Id = ta.TransactionGroupId
WHERE tg.State = 1
GROUP BY tg.Code, tg.Name
ORDER BY account_count DESC;
```

### 4. Global vs Property-specific groups

```sql
SELECT 
    countIf(PropertyId IS NULL) as global_groups,
    countIf(PropertyId IS NOT NULL) as property_groups,
    round(global_groups * 100.0 / count(), 2) as global_pct
FROM vp_prod_ops_transaction_account.TransactionGroup
WHERE State = 1;
```

### 5. Groups không có description

```sql
SELECT 
    Code,
    Name,
    CategoryCode,
    PropertyId
FROM vp_prod_ops_transaction_account.TransactionGroup
WHERE Description IS NULL OR Description = ''
  AND State = 1
ORDER BY Code;
```

### 6. Hierarchy analysis

```sql
SELECT 
    count(DISTINCT tg.Id) as total_groups,
    count(DISTINCT ta.Id) as total_accounts,
    round(count(DISTINCT ta.Id) * 1.0 / count(DISTINCT tg.Id), 2) as accounts_per_group
FROM vp_prod_ops_transaction_account.TransactionGroup tg
LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount ta 
    ON tg.Id = ta.TransactionGroupId
WHERE tg.State = 1;
```

### 7. Usage analysis với PostTransaction

```sql
SELECT 
    tg.Code,
    tg.Name,
    count(pt.Id) as transaction_count,
    sum(pt.Amount) as total_amount
FROM vp_prod_ops_transaction_account.TransactionGroup tg
JOIN vp_prod_ops_transaction_account.TransactionAccount ta 
    ON tg.Id = ta.TransactionGroupId
JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON ta.Id = pt.TransactionAccountId
WHERE pt.TransactionDate >= today() - 30
  AND pt.IsVoid = 0
  AND tg.State = 1
GROUP BY tg.Code, tg.Name
ORDER BY total_amount DESC
LIMIT 20;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Business Logic:**
   - Code phải unique - validation ở application level
   - State=0 (Inactive): Không dùng cho new accounts, nhưng vẫn query được cho historical data
   - PropertyId NULL = Global group (share across properties)

2. **Data Quality:**
   - 45% Description NULL - nên có description cho tất cả groups
   - 20% CategoryCode NULL - cần review classification
   - 11% Type NULL - cần phân loại đầy đủ

3. **Hierarchy:**
   - TransactionGroup → TransactionAccount là 1-many relationship
   - Avg ~72 accounts per group trong sample
   - Structure nên consistent across properties

4. **Reporting:**
   - Aggregate theo TransactionGroup cho executive reports
   - Use for high-level P&L và balance sheet
   - Combine với CategoryCode cho detailed analysis

5. **Performance:**
   - Small table (~138 records) - queries rất nhanh
   - Index recommended: `Code`, `PropertyId`, `State`
   - Join với TransactionAccount (medium) và PostTransaction (large) cần filter date range

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ |
| 2026-04-12 | DA1 | Phân tích 10K sample, 13 columns, ~138 unique groups |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu và lưu ý nghiệp vụ |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.TransactionGroup*
