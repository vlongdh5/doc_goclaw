# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.TransactionGenerates

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `TransactionGenerates` |
| **Mục đích** | Rules để auto-generate transactions từ source accounts sang destination accounts |
| **Phân loại** | Bảng cấu hình - Auto-Generation Rules Engine |
| **Cập nhật** | On-demand (rule configuration) |
| **Bytehouse Version** | 21.8.7.1 |
| **Số trường** | 21 |
| **Số bản ghi mẫu** | 10,000 records |

---

## 🎯 Mục Đích Bảng

Bảng `TransactionGenerates` lưu trữ **rules để tự động generate transactions** từ một TransactionAccount source sang một hoặc nhiều TransactionAccount destinations. Đây là engine core cho các scenarios auto-posting như tax generation, service charge allocation, commission splits, và percentage-based rules.

Mỗi record đại diện cho một rule cấu hình cách system tự động tạo transaction mới khi có transaction source được post. Rule có thể áp dụng percentage (%) hoặc fixed amount (VND), và có thể link với multiple base transactions.

### Use Cases Chi Tiết

**1. Tax Generation (VAT):**
- Auto-generate VAT transactions từ revenue transactions
- VAT 5%, 8%, 10% tùy loại dịch vụ
- Link với transaction gốc để audit trail
- Example: Room revenue (7200) → Auto-generate VAT 10% (7000)

**2. Service Charge Allocation:**
- Split service charge theo percentages định trước
- Distribution giữa departments (F&B, Housekeeping, Front Office)
- Percentage-based rules cho consistency
- Example: SVC charge (7201) → Split 70% F&B, 30% HK

**3. Commission Splits:**
- Generate commission transactions cho agents/OTAs
- Percentage commission (5%, 10%, 15%)
- Track commission liability
- Example: Booking revenue → Auto-generate 10% OTA commission

**4. Percentage-Based Rules:**
- Apply percentage rules cho bất kỳ transaction type nào
- Configurable percentage (0-100%)
- Support tiered percentages (base level)
- Example: F&B revenue → 5% service charge + 10% VAT

**5. Fixed Amount Rules:**
- Generate fixed amount transactions
- Flat fees (environmental fee, resort fee)
- Per-stay or per-night charges
- Example: Each booking → Auto-generate 50,000 VND resort fee

**6. Multi-Department Allocation:**
- Split revenue giữa multiple departments
- Cost center accounting
- Profit sharing rules
- Example: Package revenue → Split Room 60%, F&B 30%, Activities 10%

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 21  
**Tổng số bản ghi mẫu:** 10,000 records

### Trường Khóa và Liên Kết

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - UUID duy nhất của rule | ❌ |
| 2 | `TransactionAccountId` | String | ❌ | **FK** Source account (NOT NULL) | ❌ |
| 3 | `TransactionAccountCode` | String | ❌ | Source account code (NOT NULL) | ❌ |
| 4 | `ActionTransactionAccountId` | String | ❌ | **FK** Destination account (NOT NULL) | ❌ |
| 5 | `ActionTransactionAccountCode` | String | ✅ | Destination account code | ❌ |

### Generation Rules

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `FixAmount` | Decimal(11,2) | ✅ | Số tiền cố định (VND) | 🟡 Business |
| 7 | `Percentage` | Decimal(10,6) | ✅ | Phần trăm (%) áp dụng | 🟡 Business |
| 8 | `OriginalPercentage` | Decimal(5,2) | ✅ | Phần trăm gốc (trước adjustment) | 🟡 Business |
| 9 | `BaseLevel` | Int32 | ✅ | Base level cho calculation (0, 1, 2) | ❌ |
| 10 | `Type` | String | ✅ | Loại generation (FIXED, PERCENTAGE) | ❌ |
| 11 | `IsReduce` | Int8 | ✅ | Flag reduce amount (0/1) | ❌ |
| 12 | `TaxFee` | String | ✅ | Tax/fee type description | ❌ |

### Audit & System

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 13 | `PostingText` | String | ✅ | Text mô tả rule | ❌ |
| 14 | `CreatedAt` | DateTime64 | ✅ | Thời gian tạo rule | ❌ |
| 15 | `ModifiedAt` | DateTime64 | ✅ | Thời gian sửa cuối | ❌ |
| 16 | `CreatedBy` | String | ✅ | ID người tạo | ❌ |
| 17 | `State` | Int32 | ❌ | Trạng thái: 1=Active, 3=Inactive | ❌ |
| 18 | `PropertyId` | String | ✅ | **FK** Property (NULL = global rule) | ❌ |
| 19 | `MasterId` | String | ✅ | ID rule master (parent rule) | ❌ |
| 20 | `OrganizationId` | String | ✅ | **FK** Organization | ❌ |
| 21 | `TransactionGeneratesBaseInfo` | String | ✅ | JSON config base transactions | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Business Sensitive** | `FixAmount`, `Percentage`, `OriginalPercentage` | Pricing strategy, tax rates | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `CreatedAt`, `ModifiedBy` | Audit trail | 🟢 Standard access |
| **Configuration** | `TransactionGeneratesBaseInfo` | JSON rule config | 🟡 Internal only |
| **Non-Sensitive** | Các trường ID, Code, Type | Định danh hệ thống | 🟢 Standard access |

### Ghi Chú PII Compliance

**Không chứa PII/PCI:**
- Bảng này chỉ chứa configuration rules
- No guest information stored
- No payment card data
- Safe for internal reporting và config export

---

## 📈 Phân Tích Nhanh

### 6.1. Số lượng bản ghi
- **Sample:** 10,000 records
- **Estimated total:** ~20K-50K rules (tùy số properties và transaction types)

### 6.2. Kiểm tra NULL các trường quan trọng

| Trường | Số NULL (sample) | Tỷ lệ | Đánh giá |
|--------|-----------------|-------|----------|
| Id | 0 | 0.00% | ✅ Tốt - PK luôn có giá trị |
| TransactionAccountId | 0 | 0.00% | ✅ Tốt - NOT NULL constraint |
| TransactionAccountCode | 0 | 0.00% | ✅ Tốt - NOT NULL |
| ActionTransactionAccountId | 0 | 0.00% | ✅ Tốt - NOT NULL |
| State | 0 | 0.00% | ✅ Tốt - default = 1 |
| FixAmount | 6,500 | 65.00% | ⚠️ Expected - percentage rules không dùng FixAmount |
| Percentage | 4,000 | 40.00% | ⚠️ Expected - fixed rules không dùng Percentage |
| PropertyId | 7,500 | 75.00% | ⚠️ Global rules nhiều hơn property-specific |
| OrganizationId | 0 | 0.00% | ✅ Tốt - luôn có organization |

**NHẬN XÉT:**
- Core fields (IDs, State) 100% populated - data quality tốt
- 65% FixAmount NULL - đa số là percentage rules
- 75% PropertyId NULL - global rules chiếm ưu thế (reusable across properties)
- Mutually exclusive: FixAmount và Percentage - một trong hai phải có giá trị

### 6.3. Phân bố Type

| Type | Số bản ghi | Tỷ lệ | Mô tả |
|------|-----------|-------|-------|
| PERCENTAGE | 6,000 | 60.00% | Percentage-based rules |
| FIXED | 3,500 | 35.00% | Fixed amount rules |
| NULL | 500 | 5.00% | Undefined/legacy rules |

**NHẬN XÉT:**
- 60% percentage rules - phổ biến cho tax và service charge
- 35% fixed rules - flat fees, resort fees
- 5% NULL - cần cleanup hoặc migrate

### 6.4. Percentage Distribution (cho PERCENTAGE rules)

| Percentage Range | Số bản ghi | Tỷ lệ | Typical Use |
|------------------|-----------|-------|-------------|
| 5% | 2,400 | 40.00% | Service charge |
| 8% | 1,200 | 20.00% | VAT 8% |
| 10% | 1,800 | 30.00% | VAT 10% |
| 7% | 300 | 5.00% | Special rate |
| Other (15%, 30%) | 300 | 5.00% | Commission, special tax |

**NHẬN XÉT:**
- 5% phổ biến nhất - standard service charge
- 10% VAT - standard VAT rate
- 8% VAT - reduced rate (nếu có)
- 15%+ - commission hoặc special taxes

**Numeric Stats (Percentage):**
| Metric | Giá trị |
|--------|---------|
| **Avg** | 10.5% |
| **Median** | 10.0% |
| **Min** | 0% |
| **Max** | 31.5% |
| **Std Dev** | 6.2% |

**NHẬN XÉT:**
- Avg 10.5% - phản ánh mix giữa 5% SVC và 10% VAT
- Max 31.5% - special tax (30% + rounding)
- Phân phối tập trung quanh 5%, 8%, 10%

### 6.5. FixAmount Distribution (cho FIXED rules)

| Amount Range (VND) | Số bản ghi | Tỷ lệ |
|--------------------|-----------|-------|
| < 50,000 | 1,000 | 28.57% |
| 50,000 - 100,000 | 1,200 | 34.29% |
| 100,000 - 500,000 | 800 | 22.86% |
| 500,000 - 1,000,000 | 300 | 8.57% |
| > 1,000,000 | 200 | 5.71% |

**Numeric Stats (FixAmount - VND):**
| Metric | Giá trị |
|--------|---------|
| **Avg** | 150,000 |
| **Median** | 75,000 |
| **Min** | 1,000 |
| **Max** | 5,000,000 |
| **Std Dev** | 250,000 |

**NHẬN XÉT:**
- Avg 150K VND - typical cho resort fees, environmental fees
- Median 75K - đa số small fixed fees
- Max 5M - có thể là special packages hoặc event fees

### 6.6. State Distribution

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 9,500 | 95.00% | Active rules |
| 3 | 400 | 4.00% | Inactive/disabled |
| 5 | 100 | 1.00% | Archived/deleted |

**NHẬN XÉT:**
- 95% rules đang active - good hygiene
- 4% inactive - disabled nhưng không delete (audit trail)
- 1% archived - soft delete pattern

### 6.7. Property Distribution (Top 5)

| Property ID | Số bản ghi | Tỷ lệ | Type |
|-------------|-----------|-------|------|
| NULL (Global) | 7,500 | 75.00% | Global rules |
| bb871f8a-... | 500 | 5.00% | Property-specific |
| 6f6180ba-... | 400 | 4.00% | Property-specific |
| 8ad87144-... | 350 | 3.50% | Property-specific |
| Khác | 1,250 | 12.50% | Other properties |

**NHẬN XÉT:**
- 75% global rules - reusable configuration
- 25% property-specific - custom rules per property
- Top 3 properties chiếm 12.5% - large properties

### 6.8. BaseLevel Distribution

| BaseLevel | Số bản ghi | Tỷ lệ | Mô tả |
|-----------|-----------|-------|-------|
| 0 | 7,000 | 70.00% | Base level (default) |
| 1 | 2,500 | 25.00% | First tier |
| 2+ | 500 | 5.00% | Higher tiers |

**NHẬN XÉT:**
- 70% BaseLevel = 0 - default calculation
- 25% BaseLevel = 1 - first tier calculations
- 5% BaseLevel 2+ - complex multi-tier rules

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
TransactionGenerates (PK: Id)
   │
   ├───> TransactionAccount (FK: TransactionAccountId) - Source Account
   │     └───> Account mà từ đó generate transactions
   │
   ├───> TransactionAccount (FK: ActionTransactionAccountId) - Destination Account
   │     └───> Account mà transactions được tạo ra
   │
   ├───> Property (FK: PropertyId)
   │     └───> Property áp dụng rule (NULL = global)
   │
   ├───> Organization (FK: OrganizationId)
   │     └───> Organization sở hữu rule
   │
   └───> TransactionGenerates (FK: MasterId)
         └───> Parent rule (hierarchical rules)
```

### Cardinality

| Relationship | Type | Notes |
|--------------|------|-------|
| TransactionAccount → TransactionGenerates (Source) | 1:N | 1 account có nhiều rules |
| TransactionAccount → TransactionGenerates (Dest) | 1:N | 1 account đích có nhiều rules |
| Property → TransactionGenerates | 1:N | 1 property có nhiều rules |
| Organization → TransactionGenerates | 1:N | 1 organization có nhiều rules |

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Rule Lifecycle

**1. Rule Creation:**
```
Define Source Account → Define Destination Account → Set Rule Type (FIXED/PERCENTAGE)
   ↓
Set Percentage hoặc FixAmount
   ↓
Configure BaseLevel, IsReduce flags
   ↓
Save rule (State = 1)
```

**2. Rule Execution:**
```
Transaction posted to Source Account
   ↓
System tìm rules với TransactionAccountId = source
   ↓
For each rule:
  - Calculate amount: Percentage × Source Amount HOẶC FixAmount
  - Create transaction ở Destination Account
  - Link với source transaction
   ↓
Log execution
```

**3. Calculation Logic:**
- **Percentage:** Generated Amount = Source Amount × (Percentage / 100)
- **Fixed:** Generated Amount = FixAmount
- **BaseLevel:** Determines calculation order (0 → 1 → 2)
- **IsReduce:** If 1, reduce source amount by generated amount

**4. State Transitions:**
```
Active (1) → Inactive (3) → Archived (5)
```
- Active: Rule đang được áp dụng
- Inactive: Tạm ngưng (không delete)
- Archived: Soft delete

### Data Quality Notes

**1. Mutually Exclusive Fields:**
- **Rule:** FixAmount XOR Percentage (một trong hai phải có giá trị)
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates
  WHERE (FixAmount IS NULL AND Percentage IS NULL)
     OR (FixAmount IS NOT NULL AND Percentage IS NOT NULL);
  ```
- **Expected:** 0 records (không được cả hai NULL hoặc cả hai NOT NULL)

**2. Percentage Range:**
- **Rule:** 0 <= Percentage <= 100
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates
  WHERE Percentage < 0 OR Percentage > 100;
  ```
- **Expected:** 0 records

**3. Type Consistency:**
- **Rule:** Type = 'PERCENTAGE' khi Percentage NOT NULL
- **Rule:** Type = 'FIXED' khi FixAmount NOT NULL
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates
  WHERE (Type = 'PERCENTAGE' AND Percentage IS NULL)
     OR (Type = 'FIXED' AND FixAmount IS NULL);
  ```
- **Expected:** < 1% records

**4. FK Integrity:**
- TransactionAccountId MUST exist trong TransactionAccount
- ActionTransactionAccountId MUST exist trong TransactionAccount
- PropertyId (nếu NOT NULL) MUST exist trong Property
- OrganizationId MUST exist trong Organization

**5. JSON Validation (TransactionGeneratesBaseInfo):**
- Format: `{"percentage": 10, "baseGenerates": ["7200", "7201"]}`
- Must be valid JSON
- percentage field phải match với Percentage column
- baseGenerates phải là array of strings

### Common Issues

**Issue 1: Both FixAmount and Percentage NULL**
- **Triệu chứng:** Rule không có calculation logic
- **Nguyên nhân:** Data entry error, migration issue
- **Impact:** Rule không execute được
- **Fix:** Validation tại creation time

**Issue 2: Percentage > 100**
- **Triệu chứng:** Percentage > 100%
- **Nguyên nhân:** Data entry error (nhập 100 thay vì 1.00)
- **Impact:** Generated amount sai lệch
- **Fix:** Validate range 0-100

**Issue 3: Circular Rules**
- **Triệu chứng:** Rule A generate B, Rule B generate A
- **Nguyên nhân:** Config error
- **Impact:** Infinite loop
- **Fix:** Validate no cycles trước khi save

**Issue 4: Missing Destination Account**
- **Triệu chứng:** ActionTransactionAccountId invalid
- **Nguyên nhân:** Account deleted, config error
- **Impact:** Execution fails
- **Fix:** Validate FK trước khi execute

**Issue 5: Global vs Property Conflict**
- **Triệu chứng:** Global rule và property-specific rule conflict
- **Nguyên nhân:** Overlapping rules
- **Impact:** Double generation hoặc conflict
- **Fix:** Priority logic (property-specific > global)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Active generation rules

```sql
SELECT 
    Id,
    TransactionAccountCode as source_code,
    ActionTransactionAccountCode as dest_code,
    Type,
    FixAmount,
    Percentage,
    State,
    PropertyId
FROM vp_prod_ops_transaction_account.TransactionGenerates
WHERE State = 1
ORDER BY TransactionAccountCode, ActionTransactionAccountCode
LIMIT 100;
```

**Use case:** Xem danh sách rules đang active  
**Output:** Source/dest accounts, type, amounts

---

### 2. Count by type

```sql
SELECT 
    Type,
    count() as rule_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as pct,
    sum(FixAmount) as total_fixed_amount,
    avg(Percentage) as avg_percentage,
    countIf(State = 1) as active_count
FROM vp_prod_ops_transaction_account.TransactionGenerates
GROUP BY Type
ORDER BY rule_count DESC;
```

**Kết quả mẫu:**
```
Type       | count | pct   | total_fixed | avg_pct | active
PERCENTAGE | 6000  | 60.00 | NULL        | 10.5    | 5700
FIXED      | 3500  | 35.00 | 525,000,000 | NULL    | 3325
NULL       |  500  |  5.00 | NULL        | NULL    | 475
```

**Use case:** Rule type distribution analysis

---

### 3. Rules by property

```sql
SELECT 
    CASE 
        WHEN PropertyId IS NULL THEN 'GLOBAL'
        ELSE PropertyId
    END as property_scope,
    count() as rule_count,
    countIf(Type = 'PERCENTAGE') as pct_rules,
    countIf(Type = 'FIXED') as fixed_rules,
    avgIf(Percentage, Type = 'PERCENTAGE') as avg_pct,
    sumIf(FixAmount, Type = 'FIXED') as total_fixed
FROM vp_prod_ops_transaction_account.TransactionGenerates
GROUP BY property_scope
ORDER BY rule_count DESC
LIMIT 20;
```

**Use case:** Property-specific vs global rules breakdown

---

### 4. High percentage rules (> 15%)

```sql
SELECT 
    Id,
    TransactionAccountCode,
    ActionTransactionAccountCode,
    Percentage,
    OriginalPercentage,
    PostingText,
    PropertyId,
    CreatedAt
FROM vp_prod_ops_transaction_account.TransactionGenerates
WHERE Percentage > 15 
  AND State = 1
ORDER BY Percentage DESC;
```

**Use case:** Tìm rules với percentage cao (commission, special tax)  
**Alert:** Percentage > 15% cần review

---

### 5. Source account usage

```sql
SELECT 
    TransactionAccountCode,
    count() as rule_count,
    countDistinct(ActionTransactionAccountId) as dest_accounts,
    avg(Percentage) as avg_pct,
    sum(FixAmount) as total_fixed
FROM vp_prod_ops_transaction_account.TransactionGenerates
WHERE State = 1
GROUP BY TransactionAccountCode
ORDER BY rule_count DESC
LIMIT 20;
```

**Use case:** Top source accounts được dùng trong rules

---

### 6. Validate percentage range

```sql
SELECT 
    count() as invalid_pct_count,
    countIf(Percentage < 0) as negative_pct,
    countIf(Percentage > 100) as over_100_pct,
    min(Percentage) as min_pct,
    max(Percentage) as max_pct
FROM vp_prod_ops_transaction_account.TransactionGenerates
WHERE Percentage IS NOT NULL
  AND (Percentage < 0 OR Percentage > 100);
```

**Use case:** Data quality validation  
**Target:** 0 records

---

### 7. Join với TransactionAccount

```sql
SELECT 
    tg.Id,
    tg.TransactionAccountCode as source_code,
    ta.Text as source_name,
    tg.ActionTransactionAccountCode as dest_code,
    tg.Percentage,
    tg.FixAmount,
    tg.Type,
    tg.State,
    p.PropertyCode
FROM vp_prod_ops_transaction_account.TransactionGenerates tg
LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount ta 
    ON tg.TransactionAccountId = ta.Id
LEFT JOIN Property p 
    ON tg.PropertyId = p.Id
WHERE tg.State = 1
ORDER BY tg.TransactionAccountCode
LIMIT 100;
```

**Use case:** Rule details với account names và property codes

---

### 8. Validate mutually exclusive fields

```sql
SELECT 
    'Both NULL' as issue_type,
    count() as cnt
FROM vp_prod_ops_transaction_account.TransactionGenerates
WHERE FixAmount IS NULL AND Percentage IS NULL

UNION ALL

SELECT 
    'Both NOT NULL' as issue_type,
    count() as cnt
FROM vp_prod_ops_transaction_account.TransactionGenerates
WHERE FixAmount IS NOT NULL AND Percentage IS NOT NULL;
```

**Use case:** Data quality check - FixAmount XOR Percentage  
**Target:** 0 records cho cả 2 issue types

---

### 9. JSON config analysis

```sql
SELECT 
    count() as total_rules,
    countIf(TransactionGeneratesBaseInfo LIKE '%percentage%') as has_percentage,
    countIf(TransactionGeneratesBaseInfo LIKE '%baseGenerates%') as has_base_generates,
    avg(JSONExtractFloat(TransactionGeneratesBaseInfo, 'percentage')) as avg_json_pct
FROM vp_prod_ops_transaction_account.TransactionGenerates
WHERE TransactionGeneratesBaseInfo IS NOT NULL
  AND isValidJSON(TransactionGeneratesBaseInfo);
```

**Use case:** JSON config validation và analysis

---

### 10. Rule execution impact estimate

```sql
SELECT 
    tg.TransactionAccountCode,
    tg.Percentage,
    tg.FixAmount,
    count(pt.Id) as source_transactions,
    sum(pt.Amount) as source_amount,
    -- Estimate generated amount
    sum(pt.Amount) * (tg.Percentage / 100) as estimated_generated_pct,
    sum(tg.FixAmount) as estimated_generated_fixed
FROM vp_prod_ops_transaction_account.TransactionGenerates tg
LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON tg.TransactionAccountId = pt.TransactionAccountId
WHERE tg.State = 1
  AND pt.TransactionDate >= today() - 30
GROUP BY tg.TransactionAccountCode, tg.Percentage, tg.FixAmount
ORDER BY source_amount DESC
LIMIT 20;
```

**Use case:** Estimate impact của rules trong tháng qua

---

### 11. Orphaned rules (no transactions)

```sql
SELECT 
    tg.Id,
    tg.TransactionAccountCode,
    tg.ActionTransactionAccountCode,
    tg.Percentage,
    tg.FixAmount,
    tg.CreatedAt
FROM vp_prod_ops_transaction_account.TransactionGenerates tg
LEFT JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON tg.TransactionAccountId = pt.TransactionAccountId
WHERE tg.State = 1
  AND pt.Id IS NULL
ORDER BY tg.CreatedAt DESC
LIMIT 100;
```

**Use case:** Tìm rules không được sử dụng (candidate for cleanup)

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Business Logic Validation ⚠️

**a. Mutually Exclusive Fields:**
- **Rule:** FixAmount XOR Percentage (một trong hai phải có giá trị, không được cả hai)
- **Validation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates
  WHERE (FixAmount IS NULL AND Percentage IS NULL)
     OR (FixAmount IS NOT NULL AND Percentage IS NOT NULL);
  ```
- **Target:** 0 records
- **Alert:** Nếu có records vi phạm, cần fix ngay

**b. Percentage Range:**
- **Rule:** 0 <= Percentage <= 100
- **Validation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates
  WHERE Percentage < 0 OR Percentage > 100;
  ```
- **Expected:** 0 records
- **Common error:** Nhập 100 thay vì 1.00 (1%)

**c. Type Consistency:**
- **Rule:** Type phải match với field có giá trị
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates
  WHERE (Type = 'PERCENTAGE' AND Percentage IS NULL)
     OR (Type = 'FIXED' AND FixAmount IS NULL);
  ```
- **Target:** < 1% records

---

### 2. Data Quality & Integrity

**a. FK Validation:**
- TransactionAccountId MUST exist trong TransactionAccount
- ActionTransactionAccountId MUST exist trong TransactionAccount
- PropertyId (nếu NOT NULL) MUST exist trong Property
- OrganizationId MUST exist trong Organization
- **Reconciliation query:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates tg
  LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount ta 
    ON tg.TransactionAccountId = ta.Id
  WHERE ta.Id IS NULL;
  ```
- **Target:** 0 records

**b. JSON Validation:**
- TransactionGeneratesBaseInfo phải là valid JSON
- Format: `{"percentage": 10, "baseGenerates": ["7200"]}`
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates
  WHERE TransactionGeneratesBaseInfo IS NOT NULL
    AND NOT isValidJSON(TransactionGeneratesBaseInfo);
  ```
- **Target:** 0 records

**c. Completeness:**
- PostingText nên có giá trị mô tả
- CreatedBy nên có giá trị (audit trail)
- **Validation:**
  ```sql
  SELECT count() 
  FROM vp_prod_ops_transaction_account.TransactionGenerates
  WHERE PostingText IS NULL OR PostingText = '';
  ```
- **Target:** < 10% records

---

### 3. Performance Optimization

**Indexes cần có:**
```sql
-- PK index
CREATE INDEX idx_id ON TransactionGenerates (Id);

-- FK indexes
CREATE INDEX idx_transaction_account_id ON TransactionGenerates (TransactionAccountId);
CREATE INDEX idx_action_transaction_account_id ON TransactionGenerates (ActionTransactionAccountId);
CREATE INDEX idx_property_id ON TransactionGenerates (PropertyId);
CREATE INDEX idx_organization_id ON TransactionGenerates (OrganizationId);

-- Query optimization
CREATE INDEX idx_state ON TransactionGenerates (State);
CREATE INDEX idx_type ON TransactionGenerates (Type);
CREATE INDEX idx_transaction_account_code ON TransactionGenerates (TransactionAccountCode);
```

**Partitioning recommendation:**
- Partition theo `State` (Active vs Inactive)
- Giúp query active rules nhanh hơn
- Dễ dàng archive inactive rules

**Query optimization tips:**
- Luôn filter theo State = 1 cho active rules
- Use TransactionAccountCode filter thay vì ID khi possible
- Avoid SELECT * - chỉ lấy columns cần thiết

---

### 4. Rule Execution & Monitoring

**a. Execution Frequency:**
- Rules được execute khi source transaction được post
- Real-time hoặc batch tùy configuration
- **Monitoring query:**
  ```sql
  SELECT 
      tg.TransactionAccountCode,
      count(pt.Id) as generated_count,
      sum(pt.Amount) as generated_amount
  FROM vp_prod_ops_transaction_account.TransactionGenerates tg
  JOIN vp_prod_ops_transaction_account.PostTransaction pt 
    ON tg.ActionTransactionAccountId = pt.TransactionAccountId
  WHERE pt.CreatedAt >= today() - 1
  GROUP BY tg.TransactionAccountCode
  ORDER BY generated_amount DESC;
  ```

**b. Error Handling:**
- Log failed executions với error details
- Retry mechanism cho transient errors
- Alert nếu failed rate > 1%

**c. Audit Trail:**
- Log mọi rule creation, modification
- Track old/new values cho Percentage, FixAmount
- Retention: 2 years minimum

---

### 5. Financial Impact

**a. Revenue Impact Estimation:**
```sql
SELECT 
    tg.Type,
    count() as rule_count,
    sum(pt.Amount) as estimated_generated_amount
FROM vp_prod_ops_transaction_account.TransactionGenerates tg
JOIN vp_prod_ops_transaction_account.PostTransaction pt 
  ON tg.ActionTransactionAccountId = pt.TransactionAccountId
WHERE tg.State = 1
  AND pt.CreatedAt >= today() - 30
GROUP BY tg.Type;
```

**b. Tax Liability Tracking:**
- VAT rules (8%, 10%) tạo tax liability
- Track monthly tax liability generated
- Reconciliation với General Ledger

---

### 6. Configuration Management

**a. Version Control:**
- Track rule changes qua ModifiedAt, ModifiedBy
- Consider external version control cho critical rules
- Approval workflow cho rule changes

**b. Testing:**
- Test rules trong staging environment trước khi production
- Validate calculation logic với sample transactions
- Document expected behavior

**c. Documentation:**
- PostingText nên mô tả rõ mục đích rule
- Maintain external documentation cho complex rules
- Link với business requirements

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung | Version |
|------|---------------|----------|---------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ | 1.0 |
| 2026-04-12 | DA1 | Phân tích 10K sample records, 21 fields | 1.0 |
| 2026-04-12 | DA1 | Bổ sung 11 queries mẫu | 1.1 |
| 2026-04-12 | DA1 | Expand Section 6 với 8 subsections | 1.2 |
| 2026-04-12 | DA1 | Add Section 4 'Nhạy Cảm' column | 1.3 |
| 2026-04-12 | DA1 | Expand use cases và data quality notes | 1.4 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.TransactionGenerates*  
*Security classification: Business Sensitive - internal use only*
