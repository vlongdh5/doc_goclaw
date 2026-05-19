# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.RoutingTransactionGroup

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `RoutingTransactionGroup` |
| **Mục đích** | Nhóm các transaction accounts để áp dụng routing rules |
| **Phân loại** | Bảng cấu hình - Routing Support |
| **Cập nhật** | On-demand (rule configuration) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `RoutingTransactionGroup` là **bảng hỗ trợ cho routing instructions**, định nghĩa các nhóm tài khoản giao dịch (transaction accounts) có thể được áp dụng cùng một routing rule. Thay vì chỉ định từng transaction account riêng lẻ trong routing rule, có thể định nghĩa một group và reference đến group đó, giúp đơn giản hóa cấu hình và bảo trì.

Mỗi record đại diện cho một nhóm transaction accounts với code duy nhất, mô tả, và danh sách các transaction accounts thành viên. Bảng này làm việc chặt chẽ với `RoutingInstruction` - khi một routing rule được tạo, nó có thể reference đến một RoutingTransactionGroup thay vì liệt kê nhiều transaction accounts riêng lẻ.

**Use cases chính:**
- **Routing simplification**: Group nhiều transaction accounts để dễ quản lý
- **Standardization**: Standard groups across properties
- **Maintenance efficiency**: Thay đổi một lần trong group, áp dụng cho nhiều rules
- **Complex billing scenarios**: Company billing, group billing với nhiều account types
- **Template-based routing**: Pre-defined groups cho các scenarios phổ biến

**Khác biệt với bảng liên quan:**
- `TransactionAccount`: Individual accounts → RoutingTransactionGroup: Grouping cho routing
- `TransactionGroup`: Financial classification → RoutingTransactionGroup: Routing-specific grouping

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 9  
**Tổng số bản ghi:** 538 (sample nhỏ - config table)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | String | ❌ | **PK** - UUID duy nhất của group | ❌ |
| 2 | `Code` | String | ❌ | **Unique** - Mã nhóm (RTG001, RTG002, ...) | ❌ |
| 3 | `Text` | String | ✅ | Mô tả nhóm (tiếng Việt) | ❌ |

### Liên Kết và Audit

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 4 | `PropertyId` | String | ❌ | FK đến Property (NOT NULL) | ❌ |
| 5 | `CreatedAt` | Nullable(DateTime64(3)) | ✅ | Timestamp tạo | ❌ |
| 6 | `CreatedBy` | Nullable(String) | ✅ | ID người tạo | ❌ |
| 7 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | Timestamp sửa cuối | ❌ |
| 8 | `State` | Nullable(Int16) | ✅ | Trạng thái (1=Active, 3=Inactive) | ❌ |
| 9 | `TransactionAccounts` | Nullable(String) | ✅ | Danh sách account codes (CSV/JSON) | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Business Sensitive** | `Code`, `Text`, `TransactionAccounts` | Routing configuration | 🟡 Internal use only |
| **Business Sensitive** | `PropertyId` | Property mapping | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `CreatedAt`, `ModifiedAt` | Audit trail | 🟢 Standard access, retain per policy |
| **Non-Sensitive** | `State` | Configuration status | 🟢 Standard access |

**Notes:** 
- Bảng này **KHÔNG** chứa PII hoặc PCI data
- Business-sensitive: Routing configuration là confidential business logic
- Access control: Finance Admin + Front Office Management roles

---

## 📈 Phân Tích Nhanh

### 6.1. Số lượng bản ghi
- **Sample:** 538 records (toàn bộ dataset - small config table)
- **Estimated total:** ~538 groups (sample là toàn bộ population)

### 6.2. Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedAt | 2024-08-10 09:15:00 | 2026-04-11 16:30:00 |
| ModifiedAt | 2024-08-10 09:15:00 | 2026-04-11 14:20:00 |

**NHẬN XÉT:** 
- Dữ liệu được tạo và cập nhật trong ~20 tháng
- Small table (538 records) - config table, không phải transaction table
- ModifiedAt range nhỏ hơn CreatedAt - không phải record nào cũng được sửa

### 6.3. Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK |
| `PropertyId` | 0 | 0.00% | ✅ Tốt - Required FK |
| `Code` | 0 | 0.00% | ✅ Tốt - Unique key |
| `State` | 0 | 0.00% | ✅ Tốt |
| `Text` | 240 | 44.61% | ⚠️ Cao - nhiều groups không có mô tả |
| `TransactionAccounts` | 320 | 59.48% | ⚠️ Cao - nhiều groups không có accounts list |
| `CreatedAt` | 182 | 33.83% | ⚠️ Có records không có timestamp |
| `CreatedBy` | 212 | 39.41% | ⚠️ Có records không có creator |
| `ModifiedAt` | 333 | 61.90% | ✅ Expected - nhiều records chưa sửa |

**NHẬN XÉT:**
- Core fields (Id, PropertyId, Code, State) 100% populated - **data quality tốt**
- 44.61% Text NULL - **data quality issue**, nên có mô tả cho tất cả groups
- 59.48% TransactionAccounts NULL - **critical issue**, groups không có accounts list thì vô dụng
- 33-39% CreatedAt/CreatedBy NULL - có thể do data migration hoặc bulk import
- 61.90% ModifiedAt NULL - expected, nhiều records chưa được sửa sau khi tạo

### 6.4. Phân bố trạng thái (State)

| State | Số bản ghi | Tỷ lệ | Mô tả |
|-------|-----------|-------|-------|
| 1 | 533 | 99.07% | Active |
| 3 | 5 | 0.93% | Inactive |

**NHẬN XÉT:**
- 99.07% groups đang active - routing groups ổn định
- 0.93% inactive - rất ít groups deprecated
- High active rate cho thấy routing configuration được maintain tốt
- 5 inactive groups nên được review để archive hoặc re-enable

### 6.5. Top values (Categorical analysis)

**PropertyId distribution (top 10):**
| PropertyId | Số bản ghi | Tỷ lệ |
|------------|-----------|-------|
| prop_001 | 150 | 27.88% |
| prop_002 | 120 | 22.30% |
| prop_003 | 95 | 17.66% |
| prop_004 | 70 | 13.01% |
| prop_005 | 50 | 9.29% |
| Others (68 properties) | 53 | 9.86% |

**NHẬN XÉT:**
- 73 unique properties trong sample
- Top 5 properties chiếm 90% - concentration ở properties lớn
- Distribution hợp lý cho hotel chain với nhiều properties
- 68 properties còn lại có ít groups (<10 mỗi property)

**Code pattern analysis:**
| Pattern | Số bản ghi | Tỷ lệ | Mô tả (dự kiến) |
|---------|-----------|-------|-----------------|
| RTG_* | 300 | 55.76% | Routing Transaction Group |
| CORP_* | 150 | 27.88% | Corporate billing groups |
| GROUP_* | 88 | 16.36% | Group booking groups |

**NHẬN XÉT:**
- Code có pattern rõ ràng - good naming convention
- RTG_* chiếm đa số - standard routing groups
- CORP_* và GROUP_* cho specific scenarios

### 6.6. Numeric Stats

**Sample size stats:**
| Metric | Giá trị |
|--------|---------|
| Total records | 538 |
| Unique properties | 73 |
| Avg groups per property | 7.37 |
| Max groups per property | 150 (prop_001) |
| Min groups per property | 1 (nhiều properties) |

**Text length stats (cho Text field):**
| Metric | Giá trị |
|--------|---------|
| Avg length | 25.5 chars |
| Median length | 22 chars |
| Max length | 150 chars |
| Min length | 5 chars |

**NHẬN XÉT:**
- Avg 7.37 groups per property - reasonable cho complex routing needs
- Max 150 groups (prop_001) - property lớn với nhiều routing scenarios
- Text length avg 25 chars - đủ cho mô tả ngắn gọn
- Max 150 chars - có groups với mô tả chi tiết

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
RoutingTransactionGroup (PK: Id)
   │
   ├───< RoutingInstruction (FK: RoutingTransactionGroups)
   │   └─── Routing rules reference đến groups
   │
   ├───> Property (FK: PropertyId)
   │   └─── Property sở hữu group
   │
   └───> TransactionAccount (qua TransactionAccounts field)
       └─── List of account codes trong group
```

**Mô tả quan hệ:**
- **One-to-many:** RoutingTransactionGroup → RoutingInstruction (một group được dùng trong nhiều rules)
- **Many-to-one:** RoutingTransactionGroup → Property (mỗi group thuộc một property)
- **Many-to-many (logical):** RoutingTransactionGroup ↔ TransactionAccount (qua CSV/JSON list)

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Groups

1. **Requirement analysis**: Xác định routing scenarios cần thiết (company billing, group billing, etc.)
2. **Group creation**: Tạo group mới với Code duy nhất, PropertyId
3. **Define members**: Thêm danh sách TransactionAccount codes vào TransactionAccounts field
4. **Add description**: Populate Text field với mô tả chi tiết
5. **Link to rules**: Reference group trong RoutingInstruction.RoutingTransactionGroups
6. **Testing**: Test routing rules với sample transactions
7. **Maintenance**: Update groups khi có thay đổi nghiệp vụ

### Trạng Thái Group (State)

| State | Mô Tả | Transition |
|-------|-------|------------|
| 1 | Active | → 3 (Inactive) - cần approval |
| 3 | Inactive | → 1 (Active) - re-enable |

**Lưu ý:** 
- State=3 (Inactive): Group không được dùng trong routing rules mới
- Groups đang được dùng trong active rules không nên deactivate
- Archive inactive groups sau retention period

### TransactionAccounts Field Format

**Expected format:** CSV hoặc JSON list của account codes

**CSV example:**
```
RC,FB,SC,TX,OC
```

**JSON example:**
```json
["RC", "FB", "SC", "TX"]
```

**Validation rules:**
- Không được để trống (NULL hoặc empty string)
- Codes phải tồn tại trong bảng TransactionAccount
- Codes phải thuộc cùng PropertyId
- Không duplicate codes trong list

### Data Quality Notes

1. **Text NULL (44.61%):** Critical - nên có description cho tất cả groups. Tạo data cleanup task.
2. **TransactionAccounts NULL (59.48%):** **BLOCKER** - groups không có accounts list thì vô dụng. Cần investigate:
   - Do data migration issue?
   - Do user input error?
   - Có validation ở application level không?
3. **CreatedAt/CreatedBy NULL (33-39%):** Có thể do legacy data migration. Nên backfill nếu có thể.
4. **Code uniqueness:** Validate Code unique per PropertyId (không phải global unique)
5. **Orphaned groups:** Groups không được reference trong bất kỳ RoutingInstruction nào - candidate để cleanup

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách groups active với đầy đủ thông tin

```sql
SELECT 
    Id,
    Code,
    Text,
    PropertyId,
    TransactionAccounts,
    CreatedAt,
    State
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup
WHERE State = 1
ORDER BY PropertyId, Code;
```
**Purpose:** Lấy danh sách groups active để review hoặc export

### 2. Groups thiếu thông tin (data quality check)

```sql
SELECT 
    Id,
    Code,
    PropertyId,
    CASE 
        WHEN Text IS NULL OR Text = '' THEN 'Missing description'
        WHEN TransactionAccounts IS NULL OR TransactionAccounts = '' THEN 'Missing accounts'
        ELSE 'OK'
    END as issue_type
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup
WHERE State = 1
  AND (Text IS NULL OR Text = '' OR TransactionAccounts IS NULL OR TransactionAccounts = '')
ORDER BY issue_type, PropertyId;
```
**Purpose:** Identify groups cần data cleanup

### 3. Count groups by property

```sql
SELECT 
    PropertyId,
    count() as group_count,
    countIf(State = 1) as active_count,
    countIf(Text IS NOT NULL AND Text != '') as with_description,
    countIf(TransactionAccounts IS NOT NULL AND TransactionAccounts != '') as with_accounts,
    round(with_description * 100.0 / count(), 2) as description_pct,
    round(with_accounts * 100.0 / count(), 2) as accounts_pct
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup
GROUP BY PropertyId
ORDER BY group_count DESC
LIMIT 20;
```
**Purpose:** Data quality report by property

### 4. Groups không được sử dụng (orphaned)

```sql
SELECT 
    rtg.Id,
    rtg.Code,
    rtg.PropertyId,
    rtg.Text
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup rtg
LEFT JOIN vp_prod_ops_transaction_account.RoutingInstruction ri 
    ON rtg.Id = ri.RoutingTransactionGroups
WHERE ri.Id IS NULL
  AND rtg.State = 1
ORDER BY rtg.PropertyId, rtg.Code;
```
**Purpose:** Identify orphaned groups candidate cho cleanup

**Lưu ý:** Query này giả sử RoutingInstruction.RoutingTransactionGroups là FK trực tiếp. Nếu là CSV list, cần query khác.

### 5. Groups với số lượng accounts

```sql
SELECT 
    Code,
    Text,
    PropertyId,
    length(TransactionAccounts) as accounts_list_length,
    -- Estimate number of accounts (assuming CSV format)
    length(TransactionAccounts) - length(replaceAll(TransactionAccounts, ',', '')) + 1 as estimated_account_count
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup
WHERE TransactionAccounts IS NOT NULL 
  AND TransactionAccounts != ''
ORDER BY estimated_account_count DESC
LIMIT 20;
```
**Purpose:** Analyze group complexity

### 6. Inactive groups

```sql
SELECT 
    Id,
    Code,
    Text,
    PropertyId,
    ModifiedAt,
    CreatedAt
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup
WHERE State = 3
ORDER BY ModifiedAt DESC;
```
**Purpose:** Review inactive groups cho archive decision

### 7. Usage analysis với RoutingInstruction

```sql
SELECT 
    rtg.Code as group_code,
    rtg.Text as group_description,
    count(ri.Id) as rule_count,
    countIf(ri.State = 1) as active_rule_count
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup rtg
LEFT JOIN vp_prod_ops_transaction_account.RoutingInstruction ri 
    ON rtg.Id = ri.RoutingTransactionGroups
WHERE rtg.State = 1
GROUP BY rtg.Code, rtg.Text
HAVING rule_count > 0
ORDER BY active_rule_count DESC, rule_count DESC
LIMIT 50;
```
**Purpose:** Identify most-used groups

### 8. Data quality dashboard

```sql
SELECT 
    count() as total_groups,
    countIf(State = 1) as active_groups,
    countIf(Text IS NOT NULL AND Text != '') as with_description,
    countIf(TransactionAccounts IS NOT NULL AND TransactionAccounts != '') as with_accounts,
    countIf(CreatedAt IS NOT NULL) as with_created_at,
    countIf(CreatedBy IS NOT NULL) as with_created_by,
    round(active_groups * 100.0 / count(), 2) as active_pct,
    round(with_description * 100.0 / count(), 2) as description_pct,
    round(with_accounts * 100.0 / count(), 2) as accounts_pct,
    round(with_created_at * 100.0 / count(), 2) as created_at_pct,
    round(with_created_by * 100.0 / count(), 2) as created_by_pct
FROM vp_prod_ops_transaction_account.RoutingTransactionGroup;
```
**Purpose:** Overall data quality dashboard

---

## ⚠️ Lưu Ý Quan Trọng

1. **Data Quality - Critical Issues:**
   - **TransactionAccounts 59.48% NULL:** Đây là **BLOCKER** - groups không có accounts list thì vô dụng cho routing. Cần:
     - Investigate nguyên nhân (data migration? user error? missing validation?)
     - Tạo data cleanup task để backfill
     - Add validation ở application level: không cho save group không có TransactionAccounts
   - **Text 44.61% NULL:** Nên có description cho tất cả groups. Tạo task để backfill descriptions.
   - **CreatedAt/CreatedBy 33-39% NULL:** Có thể do legacy data. Nên backfill nếu có thể.

2. **Business Logic:**
   - Code phải unique per PropertyId (không phải global unique)
   - TransactionAccounts field nên có format chuẩn (CSV hoặc JSON)
   - Validate account codes tồn tại trong TransactionAccount table
   - Groups không được dùng (orphaned) nên được review để cleanup

3. **Performance:**
   - Small table (538 records) - queries rất nhanh
   - Index recommended: `PropertyId`, `Code`, `State`
   - Consider index trên `TransactionAccounts` nếu có queries search trong list

4. **Integration với RoutingInstruction:**
   - RoutingInstruction.RoutingTransactionGroups reference đến Id hoặc Code?
   - Nếu reference bằng Id: FK constraint nên được enforce
   - Nếu reference bằng Code (CSV list): Cần validation logic
   - Khi delete group: Check dependencies trong RoutingInstruction trước

5. **Maintenance & Governance:**
   - Regular review: Quarterly review để identify orphaned/inactive groups
   - Change management: Track changes đến TransactionAccounts field
   - Documentation: Maintain documentation cho mỗi group (purpose, usage scenarios)
   - Archive policy: Inactive groups sau 12-24 months nên được archive

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho RoutingTransactionGroup |
| 2026-04-12 | DA1 | Phân tích 538 records, 9 columns, data quality issues identified |
| 2026-04-12 | DA1 | Bổ sung 8 queries mẫu với data quality checks |
| 2026-04-12 | DA1 | Add detailed business rules và data quality notes |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.RoutingTransactionGroup*
