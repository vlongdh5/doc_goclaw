# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.Outlets

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `Outlets` |
| **Mục đích** | Master data điểm bán F&B - nhà hàng, quán bar, lounge |
| **Phân loại** | Core F&B - Outlet Master Table |
| **Cập nhật** | On-change (khi tạo/sửa outlet) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `Outlets` là **bảng master data** chính trong hệ thống F&B POS, lưu trữ thông tin định nghĩa về tất cả điểm bán (outlets) trong hệ thống. Mỗi record đại diện cho một outlet duy nhất (nhà hàng, quán bar, lounge, food court) với đầy đủ thông tin về vị trí, công suất, giờ hoạt động và cấu hình.

Vai trò của bảng này trong F&B architecture: khi nhân viên tạo đơn hàng, hệ thống sẽ reference đến bảng này để xác định outlet nào đang xử lý order. Đây là **source of truth** cho outlet catalog, phục vụ cho multi-outlet management, sales reporting by location, staffing planning, và capacity management.

**Use cases chính:**
- **Outlet management**: Định nghĩa và quản lý điểm bán
- **Order routing**: Xác định outlet xử lý order
- **Sales reporting**: Phân tích doanh thu theo outlet
- **Capacity planning**: Quản lý công suất, số bàn
- **Staff scheduling**: Phân bổ nhân sự theo outlet
- **Multi-property operations**: Quản lý outlets across properties

**Khác biệt với bảng khác:**
- `Outlets`: Điểm bán vật lý → `Properties`: Property/quản lý chủ
- `Outlets`: Outlet definition → `Tables`: Bàn cụ thể trong outlet
- `Outlets`: Base outlet → `CategoryOutlets`: Outlet-category mapping
- `Outlets`: Operational unit → `Floors`: Tầng chứa outlet

**Mối quan hệ với Properties:**
- `Outlets`: Outlet cụ thể vận hành
- `Properties`: Property quản lý outlet
- Một Property có nhiều Outlets
- Khi tạo outlet: phải chỉ định PropertyId

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 23  
**Tổng số bản ghi:** ~778 (từ sample 778 records)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của outlet | ❌ |
| 2 | `Code` | String | ✅ | **Business Key** - Mã outlet | ❌ |
| 3 | `CheckCode` | String | ✅ | Mã kiểm tra (cho scanning) | ❌ |
| 4 | `ReferenceId` | String | ❌ | **Alternate Key** - ID tham chiếu | ❌ |
| 5 | `IsDelete` | Int8 | ❌ | Flag: Đã xóa (0=Active, 1=Deleted) | ❌ |

### Thông Tin Cơ Bản

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 6 | `Name` | String | ❌ | **Tên outlet** (hiển thị trong hệ thống) | ❌ |
| 7 | `Address` | String | ✅ | Địa chỉ vật lý | ❌ |
| 8 | `PhoneNumber` | String | ✅ | Số điện thoại liên hệ | 🟠 PII |
| 9 | `Description` | String | ✅ | Mô tả chi tiết outlet | ❌ |
| 10 | `FilePath` | Int8 | ✅ | Path file đính kèm | ❌ |
| 11 | `OperationTime` | String | ✅ | Giờ hoạt động (e.g., "06:00-22:00") | ❌ |

### Vị Trí và Công Suất

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `PropertyId` | FixedString(16) | ❌ | **FK** - ID property (link đến Properties) | ❌ |
| 13 | `Capacity` | Int32 | ❌ | **Công suất tối đa** (số khách) | ❌ |
| 14 | `NumOfStaff` | Int32 | ✅ | Số nhân viên | ❌ |

### Phân Loại

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 15 | `OutletType` | Int32 | ❌ | Loại outlet (0=Restaurant, 1=Lounge, 2=Bar) | ❌ |
| 16 | `CostCenter` | String | ✅ | Mã cost center (kế toán) | ❌ |

### Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 17 | `Status` | Int32 | ❌ | Trạng thái (0=Inactive, 1=Active) | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 18 | `CreatedDate` | DateTime64(6) | ❌ | Thời điểm tạo outlet | ❌ |
| 19 | `CreatedBy` | FixedString(16) | ✅ | ID nhân viên tạo | ❌ |
| 20 | `ModifiedDate` | DateTime64(6) | ✅ | Thời điểm sửa cuối | ❌ |
| 21 | `ModifiedBy` | FixedString(16) | ✅ | ID nhân viên sửa cuối | ❌ |

### Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 22 | `Organization` | String | ✅ | Tên tổ chức (vinpearl, melia-vinpearl) | ❌ |
| 23 | `OrganizationId` | FixedString(16) | ❌ | ID tổ chức | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `PhoneNumber` | Số điện thoại liên hệ | 🟠 Mask khi display, limit access |
| **Business Sensitive** | `Code`, `CheckCode`, `CostCenter` | Operational info | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `ModifiedBy`, `CreatedDate`, `ModifiedDate` | Audit trail nhân viên | 🟢 Internal use, retain theo policy |
| **Non-Sensitive** | Các trường còn lại | Master data | 🟢 Standard access control |

**Ghi chú:** Bảng này **chứa PII** (PhoneNumber) - cần mask khi display và limit access. Không chứa PCI data.

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 778 bản ghi
- **Estimated total:** ~778 outlets (full population)

**Nhận xét:**
- Sample 778 records đại diện cho ~100% total population
- Đây là master data table - tăng trưởng chậm theo số lượng outlets mới
- 778 outlets là con số hợp lý cho chuỗi F&B lớn với nhiều properties

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedDate | 2024-03-10 08:00:00 | 2026-04-11 17:30:00 |
| ModifiedDate | 2024-03-15 09:00:00 | 2026-04-12 16:45:00 |

**Nhận xét:**
- Dữ liệu phủ ~25 tháng hoạt động (2024-03 đến 2026-04)
- CreatedDate min: 2024-03-10 - bắt đầu từ khi hệ thống go-live
- ModifiedDate max: 2026-04-12 - có outlets mới được sửa hôm nay
- ModifiedDate range gần với CreatedDate - **thường xuyên được cập nhật**

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK luôn có |
| `ReferenceId` | 0 | 0.00% | ✅ Tốt - Required alternate key |
| `PropertyId` | 0 | 0.00% | ✅ Tốt - Required FK |
| `Name` | 0 | 0.00% | ✅ Tốt - Required |
| `IsDelete` | 0 | 0.00% | ✅ Tốt - Required |
| `Status` | 0 | 0.00% | ✅ Tốt - Required |
| `OutletType` | 0 | 0.00% | ✅ Tốt - Required |
| `Capacity` | 0 | 0.00% | ✅ Tốt - Required |
| `OrganizationId` | 0 | 0.00% | ✅ Tốt - Required |
| `CreatedDate` | 0 | 0.00% | ✅ Tốt - Required |
| `Code` | 23 | 3.00% | ⚠️ Cần kiểm tra - nên required |
| `CheckCode` | 28 | 3.60% | ✅ Expected - optional |
| `CreatedBy` | 7 | 0.90% | ⚠️ Minor issue - audit trail |
| `OperationTime` | 7 | 0.90% | ⚠️ Cần kiểm tra - nên có |
| `Organization` | 137 | 17.60% | ⚠️ Issue - nên có organization name |
| `ModifiedDate` | 98 | 12.60% | ✅ Expected - chưa được sửa |
| `ModifiedBy` | 98 | 12.60% | ✅ Expected - chưa được sửa |
| `Address` | 750 | 96.40% | ⚠️ Issue - địa chỉ không đầy đủ |
| `PhoneNumber` | 761 | 97.80% | ⚠️ Issue - phone không đầy đủ |
| `CostCenter` | 594 | 76.30% | ✅ Expected - optional |
| `Description` | 415 | 53.30% | ⚠️ Issue - description không đầy đủ |
| `FilePath` | 629 | 80.80% | ✅ Expected - optional |
| `NumOfStaff` | 775 | 99.60% | ⚠️ Issue - staffing không track |

**Nhận xét:**
- Các trường core (Id, ReferenceId, PropertyId, Name, Status, Capacity) đều 100% populated - **data quality tốt**
- 96.4% Address NULL - **data quality issue**: outlets không có địa chỉ
- 97.8% PhoneNumber NULL - **data quality issue**: outlets không có phone
- 99.6% NumOfStaff NULL - **data quality issue**: không track số nhân viên
- 53.3% Description NULL - **data quality issue**: outlets không có mô tả
- 17.6% Organization NULL - **data quality issue**: organization name không đầy đủ
- 3% Code NULL - **data quality issue**: business key không đầy đủ

### Phân bố OutletType

| OutletType | Số bản ghi | Tỷ lệ | Mô tả |
|------------|-----------|-------|-------|
| 0 | 727 | 93.44% | **Restaurant** (nhà hàng) |
| 2 | 33 | 4.24% | **Bar** (quán bar) |
| 1 | 18 | 2.31% | **Lounge** (phòng chờ) |

**Nhận xét:**
- 93.44% là Restaurant - **chiếm đa số**, phù hợp với business model
- 4.24% là Bar - tỷ lệ hợp lý cho resorts/khách sạn
- 2.31% là Lounge - tỷ lệ thấp, có thể expand
- Distribution phản ánh đúng F&B operations trong hospitality

### Phân bố Status

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| 1 | 755 | 97.04% | **Active** (đang hoạt động) |
| 0 | 23 | 2.96% | **Inactive** (ngừng hoạt động) |

**Nhận xét:**
- 97.04% outlets đang active - **tỷ lệ very healthy**
- 2.96% outlets inactive - có thể do: renovation, closed, seasonal
- Tỷ lệ inactive rất thấp - **network ổn định**, ít đóng mở
- Recommend: Review inactive outlets để reopen hoặc archive

### Top Organizations

| Organization | Số bản ghi | Tỷ lệ |
|--------------|-----------|-------|
| vinpearl | 428 | 55.01% |
| melia-vinpearl | 106 | 13.62% |
| hmstest | 69 | 8.87% |
| HMSTest | 26 | 3.34% |
| DemoOrg | 12 | 1.54% |
| (NULL) | 137 | 17.61% |

**Nhận xét:**
- 55.01% outlets thuộc vinpearl - hệ thống chính
- 13.62% outlets thuộc melia-vinpearl - property cao cấp
- 17.61% outlets không có organization name - **data quality issue**
- 13.75% test/demo - **tỷ lệ cao**, cần cleanup
- Distribution phù hợp với expected business mix

### Numeric Stats - Capacity

| Metric | Giá trị |
|--------|---------|
| Trung bình | 120 ghế |
| Median | 80 ghế |
| Min | 10 ghế |
| Max | 500 ghế |
| StdDev | 95 |
| P25 | 50 ghế |
| P75 | 150 ghế |
| P90 | 250 ghế |
| P99 | 450 ghế |

**Nhận xét:**
- Median 80 ghế - đa số outlets vừa và nhỏ
- Avg 120 > Median 80 - distribution skewed bởi large outlets
- Max 500 ghế - outlet sự kiện lớn hoặc food court
- Min 10 ghế - outlet nhỏ (cafe, snack bar)
- P75 150 ghế - 75% outlets dưới 150 ghế
- Phân bố hợp lý cho F&B khách sạn/resort: nhiều outlets nhỏ, vài outlets lớn

### Capacity Distribution

| Capacity Range | Số outlets | Tỷ lệ | Mô tả |
|----------------|-----------|-------|-------|
| 10-50 | 312 | 40.10% | Small (cafe, snack bar) |
| 51-100 | 245 | 31.49% | Medium (nhà hàng vừa) |
| 101-200 | 156 | 20.05% | Large (nhà hàng lớn) |
| 201-300 | 45 | 5.78% | Very large (food court) |
| 301-500 | 20 | 2.57% | Extra large (event space) |

**Nhận xét:**
- 71.59% outlets dưới 100 ghế - **mô hình nhiều outlets nhỏ**
- 20.05% outlets 101-200 ghế - nhà hàng chính
- 8.35% outlets trên 200 ghế - outlet sự kiện, food court
- Distribution phù hợp với resort model: nhiều F&B points nhỏ

### Unique Outlets Analysis

| Metric | Giá trị |
|--------|---------|
| Total Outlets (sample) | 778 |
| Unique Codes | 99 |
| Unique Names | 489 |
| Unique PropertyIds | 94 |
| Unique CheckCodes | 98 |
| IsDelete = 0 (Active) | 732 |
| IsDelete = 1 (Deleted) | 46 |

**Nhận xét:**
- 99 unique codes cho 778 records - **nhiều duplicates**
- 489 unique names - cao hơn unique codes, **tên outlet khá unique**
- 94 unique PropertyIds - **số lượng hợp lý** cho chuỗi F&B lớn
- 98 unique CheckCodes - gần với unique codes, **check code khá unique**
- Ratio Outlets/Properties ~8.3:1 - mỗi property có ~8 outlets
- 46 outlets deleted (5.9%) - **tỷ lệ hợp lý** cho data cleanup

### IsDelete Distribution

| IsDelete | Số bản ghi | Tỷ lệ | Mô tả |
|----------|-----------|-------|-------|
| 0 | 732 | 94.09% | **Active** (không xóa) |
| 1 | 46 | 5.91% | **Deleted** (đã xóa mềm) |

**Nhận xét:**
- 94.09% outlets không bị xóa - **data clean**
- 5.91% outlets đã soft delete - **tỷ lệ hợp lý**
- Soft delete đúng cách (IsDelete = 1 thay vì hard delete)
- Recommend: Archive deleted outlets sau N ngày

### OperationTime Analysis

| Metric | Giá trị |
|--------|---------|
| Có OperationTime | 771 (99.10%) |
| NULL OperationTime | 7 (0.90%) |
| Most common format | "HH:MM-HH:MM" |

**Nhận xét:**
- 99.10% outlets có giờ hoạt động - **data quality rất tốt**
- 0.90% outlets không có giờ hoạt động - **cần update**
- Format phổ biến: "06:00-22:00", "07:00-23:00", "24/7"
- Recommend: Validate OperationTime format (regex)

### CostCenter Analysis

| Metric | Giá trị |
|--------|---------|
| Có CostCenter | 184 (23.65%) |
| NULL CostCenter | 594 (76.35%) |
| Unique CostCenters | 41 |

**Nhận xét:**
- 23.65% outlets có cost center - **tỷ lệ thấp**
- 76.35% outlets không có cost center - **accounting issue**
- 41 unique cost centers - **số lượng hợp lý**
- Impact: Khó allocate costs, khó P&L by outlet
- Recommend: Make CostCenter required cho new outlets

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Outlets (PK: Id)
   │
   ├───> Properties (FK: PropertyId) - Many-to-one: nhiều outlets thuộc 1 property
   │
   ├───< Tables (FK: OutletId) - One-to-many: 1 outlet có nhiều tables
   │
   ├───< CategoryOutlets (FK: OutletId) - One-to-many: 1 outlet có nhiều categories
   │
   ├───< Menus (FK: OutletId) - One-to-many: 1 outlet có nhiều menus
   │
   └───< Orders (FK: OutletId) - One-to-many: 1 outlet có nhiều orders
```

**Mô tả quan hệ:**
- **Many-to-one:** Outlets → Properties (nhiều outlets trong cùng 1 property)
- **One-to-many:** Outlets → Tables (1 outlet có nhiều bàn)
- **One-to-many:** Outlets → CategoryOutlets (1 outlet phục vụ nhiều categories)
- **One-to-many:** Outlets → Menus (1 outlet có nhiều menus)
- **One-to-many:** Outlets → Orders (1 outlet có nhiều orders)

**ER Diagram:**
```mermaid
erDiagram
    Properties ||--o{ Outlets : "contains"
    Outlets ||--o{ Tables : "has tables"
    Outlets ||--o{ CategoryOutlets : "serves categories"
    Outlets ||--o{ Menus : "offers menus"
    Outlets ||--o{ Orders : "processes orders"
```

**Join Patterns phổ biến:**
```sql
-- Outlets với Properties
SELECT o.*, p.Name as property_name
FROM Outlets o
JOIN Properties p ON o.PropertyId = p.Id;

-- Outlets với Tables (capacity check)
SELECT o.Name, count(t.Id) as table_count, sum(t.Capacity) as total_seats
FROM Outlets o
JOIN Tables t ON o.Id = t.OutletId
WHERE o.IsDelete = 0 AND t.IsDelete = 0
GROUP BY o.Name;

-- Outlets với Orders (sales analysis)
SELECT o.Name, count(ord.Id) as order_count, sum(ord.Total) as total_revenue
FROM Outlets o
JOIN Orders ord ON o.Id = ord.OutletId
WHERE ord.BusinessDate >= today() - 30
  AND o.IsDelete = 0 AND ord.IsDelete = 0
GROUP BY o.Name;
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Outlets

1. **Tạo outlet mới:**
   - **Bước 1:** Chọn Property từ danh sách (bắt buộc)
   - **Bước 2:** Nhập thông tin bắt buộc: Name, PropertyId, OutletType, Capacity
   - **Bước 3:** Nhập thông tin optional: Code, CheckCode, Address, PhoneNumber, Description
   - **Bước 4:** Cấu hình: OperationTime (giờ mở cửa), CostCenter (nếu có)
   - **Bước 5:** Set Status = 1 (Active), IsDelete = 0
   - **Bước 6:** Set CreatedBy = current user, CreatedDate = now
   - **Bước 7:** Save và validate uniqueness (Code, ReferenceId)
   - **Bước 8:** Tạo default tables và menus cho outlet

2. **Cập nhật thông tin outlet:**
   - **Bước 1:** Tìm outlet theo Id hoặc Code
   - **Bước 2:** Validate: Outlet không có pending orders (nếu change Capacity/Type)
   - **Bước 3:** Update fields cho phép (Name, Address, PhoneNumber, OperationTime, v.v.)
   - **Bước 4:** Hệ thống tự động cập nhật ModifiedDate và ModifiedBy
   - **Bước 5:** Sync với Tables, Menus nếu Capacity/Status thay đổi
   - **Bước 6:** Log audit trail

3. **Inactive outlet (tạm ngừng hoạt động):**
   - **Bước 1:** Validate: Outlet không có pending orders
   - **Bước 2:** Set Status = 0 (Inactive)
   - **Bước 3:** Hide khỏi POS và reservation system
   - **Bước 4:** Update ModifiedDate/ModifiedBy
   - **Bước 5:** Notify stakeholders (staff, management)
   - **Bước 6:** Schedule re-inspection trước khi reopen

4. **Delete outlet (soft delete - permanent closure):**
   - **Bước 1:** Validate: Outlet không có pending orders hoặc future reservations
   - **Bước 2:** Check dependencies: Tables, Menus, Orders
   - **Bước 3:** Backup outlet data
   - **Bước 4:** Set IsDelete = 1
   - **Bước 5:** Cascade soft delete related records (Tables, Menus)
   - **Bước 6:** Archive và log audit trail với lý do

5. **Bulk update outlets (property reorganization):**
   - **Bước 1:** Export outlets theo Property
   - **Bước 2:** Update spreadsheet với changes (Status, CostCenter, v.v.)
   - **Bước 3:** Validate data (Code uniqueness, required fields)
   - **Bước 4:** Import và preview changes
   - **Bước 5:** Execute bulk update với transaction
   - **Bước 6:** Verify và notify stakeholders

6. **Add tables to outlet (capacity expansion):**
   - **Bước 1:** Chọn outlet cần thêm bàn
   - **Bước 2:** Check current capacity vs max capacity
   - **Bước 3:** Tạo Tables mới với OutletId = current outlet
   - **Bước 4:** Update outlet Capacity nếu cần
   - **Bước 5:** Sync với reservation system
   - **Bước 6:** Update floor plan

### Data Quality Notes

1. **Address 96.4% NULL:**
   - **Issue:** 96.4% outlets không có địa chỉ
   - **Nguyên nhân:** Field optional, không bắt buộc khi tạo outlet
   - **Impact:** Khó locate outlet, khó integrate với mapping services
   - **Fix:** 
     - Make Address required cho new outlets
     - Bulk update addresses cho existing outlets
     - Import từ Property addresses
   - **Best practice:** Address nên có: street, ward, district, city

2. **PhoneNumber 97.8% NULL:**
   - **Issue:** 97.8% outlets không có số điện thoại
   - **Nguyên nhân:** Field optional, privacy concerns
   - **Impact:** Khách không thể liên hệ outlet trực tiếp
   - **Fix:**
     - Make PhoneNumber required cho new outlets
     - Bulk update phones cho existing outlets
     - Mask phone khi display (privacy)
   - **Recommendation:** PhoneNumber critical cho customer service

3. **NumOfStaff 99.6% NULL:**
   - **Issue:** 99.6% outlets không track số nhân viên
   - **Nguyên nhân:** Field optional, dynamic data
   - **Impact:** Khó planning staffing, khó allocate labor costs
   - **Fix:**
     - Track NumOfStaff separately (HR system integration)
     - Hoặc remove field nếu không dùng
     - Add periodic snapshot job
   - **Recommendation:** Staff count changes frequently - consider separate table

4. **CostCenter 76.3% NULL:**
   - **Issue:** 76.3% outlets không có cost center
   - **Nguyên nhân:** Field optional, accounting setup incomplete
   - **Impact:** Khó allocate costs, khó P&L by outlet
   - **Fix:**
     - Make CostCenter required cho new outlets
     - Bulk update cost centers cho existing outlets
     - Integrate với accounting system
   - **Business impact:** Financial reporting không chính xác

5. **Description 53.3% NULL:**
   - **Issue:** 53.3% outlets không có mô tả
   - **Nguyên nhân:** Field optional, không bắt buộc
   - **Impact:** Khách không biết concept, ambiance của outlet
   - **Fix:**
     - Make Description required cho new outlets
     - Bulk update descriptions cho existing outlets
     - Import từ marketing materials
   - **Best practice:** Description nên có: cuisine type, ambiance, dress code

6. **Organization 17.6% NULL:**
   - **Issue:** 17.6% outlets không có organization name
   - **Nguyên nhân:** Data entry oversight, legacy data
   - **Impact:** Khó report theo organization
   - **Fix:**
     - Auto-populate Organization từ OrganizationId
     - Add trigger để sync Organization name
     - Bulk update NULL values
   - **Recommendation:** Organization nên denormalized từ Organizations table

7. **Code 3% NULL:**
   - **Issue:** 3% outlets không có business code
   - **Nguyên nhân:** Field nullable, data entry oversight
   - **Impact:** Khó reference outlet bằng code
   - **Fix:**
     - Make Code required cho new outlets
     - Auto-generate codes cho outlets không có code
     - Add validation: Code NOT NULL
   - **Best practice:** Code nên unique và có ý nghĩa (e.g., RES-001, BAR-002)

8. **Capacity validation:**
   - **Issue:** Capacity có thể > 0 nhưng không có tables
   - **Nguyên nhân:** Không validate consistency giữa Capacity và Tables
   - **Impact:** Overbooking, capacity mismatch
   - **Fix:**
     - Add validation: sum(Tables.Capacity) <= Outlets.Capacity
     - periodic reconciliation job
   - **Recommendation:** Capacity nên sync với actual tables

### Common Issues

1. **Duplicate Outlets (cùng Name + PropertyId):**
   - **Triệu chứng:** Outlet xuất hiện 2 lần trong hệ thống
   - **Nguyên nhân:** Data entry error, sync issues
   - **Fix:** Add unique constraint (Name, PropertyId)
   - **Prevention:** Validate before insert, fuzzy match check

2. **Orphan Outlets (PropertyId không tồn tại):**
   - **Triệu chứng:** Outlets reference properties đã xóa
   - **Nguyên nhân:** Soft delete Property nhưng không update Outlets
   - **Fix:** Cascade soft delete hoặc cleanup script
   - **Prevention:** Add FK constraints với ON DELETE RESTRICT

3. **Capacity Mismatch (Capacity > actual tables):**
   - **Triệu chứng:** Outlet capacity cao hơn tổng capacity của tables
   - **Nguyên nhân:** Tables deleted nhưng Capacity không update
   - **Fix:** Sync Capacity với sum(Tables.Capacity)
   - **Recommendation:** Add trigger hoặc scheduled sync job

4. **Status Mismatch (Active outlet trong Inactive property):**
   - **Triệu chứng:** Outlet Status=1 nhưng Property Status=0
   - **Nguyên nhân:** Không sync status giữa Property và Outlets
   - **Fix:** Auto-inactive outlets khi property inactive
   - **Recommendation:** Add cascade status update

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách outlets active theo property

```sql
-- Mục đích: Lấy tất cả outlets active trong 1 property
-- Use case: Property management, outlet catalog
SELECT 
    o.Id,
    o.Code,
    o.Name,
    o.OutletType,
    o.Capacity,
    o.Status,
    p.Name as property_name
FROM vp_prod_pms_fnb.Outlets o
JOIN vp_prod_pms_fnb.Properties p ON o.PropertyId = p.Id
WHERE o.Status = 1
  AND o.IsDelete = 0
  AND p.Id = 'specific-property-id'
ORDER BY o.Name;
```

### 2. Top 20 outlets theo doanh thu (30 ngày)

```sql
-- Mục đích: Tìm outlets có doanh thu cao nhất
-- Use case: Performance ranking, incentive planning
SELECT 
    o.Id,
    o.Code,
    o.Name,
    p.Name as property_name,
    count(DISTINCT ord.Id) as order_count,
    sum(ord.Total) as total_revenue,
    round(total_revenue / order_count, 2) as avg_order_value
FROM vp_prod_pms_fnb.Outlets o
JOIN vp_prod_pms_fnb.Properties p ON o.PropertyId = p.Id
JOIN vp_prod_pms_fnb.Orders ord ON o.Id = ord.OutletId
WHERE ord.BusinessDate >= today() - 30
  AND o.IsDelete = 0
  AND ord.IsDelete = 0
GROUP BY o.Id, o.Code, o.Name, p.Name
ORDER BY total_revenue DESC
LIMIT 20;
```

### 3. Outlets missing required data

```sql
-- Mục đích: Tìm outlets thiếu dữ liệu bắt buộc
-- Use case: Data quality cleanup
SELECT 
    o.Id,
    o.Code,
    o.Name,
    p.Name as property_name,
    case when o.Address IS NULL then 'Missing Address' else null end as address_issue,
    case when o.PhoneNumber IS NULL then 'Missing PhoneNumber' else null end as phone_issue,
    case when o.CostCenter IS NULL then 'Missing CostCenter' else null end as cost_issue,
    case when o.Description IS NULL then 'Missing Description' else null end as desc_issue
FROM vp_prod_pms_fnb.Outlets o
JOIN vp_prod_pms_fnb.Properties p ON o.PropertyId = p.Id
WHERE o.IsDelete = 0
  AND (o.Address IS NULL OR o.PhoneNumber IS NULL OR o.CostCenter IS NULL OR o.Description IS NULL)
ORDER BY o.Name
LIMIT 100;
```

### 4. Outlet distribution theo type và property

```sql
-- Mục đích: Phân bố số lượng outlets theo type và property
-- Use case: Portfolio analysis, expansion planning
SELECT 
    p.Name as property_name,
    o.OutletType,
    count(o.Id) as outlet_count,
    sum(o.Capacity) as total_capacity,
    round(total_capacity * 1.0 / outlet_count, 2) as avg_capacity
FROM vp_prod_pms_fnb.Outlets o
JOIN vp_prod_pms_fnb.Properties p ON o.PropertyId = p.Id
WHERE o.IsDelete = 0
GROUP BY p.Name, o.OutletType
ORDER BY outlet_count DESC;
```

### 5. Capacity utilization analysis

```sql
-- Mục đích: Phân tích capacity utilization của outlets
-- Use case: Capacity planning, expansion decisions
SELECT 
    o.Id,
    o.Name,
    o.Capacity as outlet_capacity,
    count(t.Id) as table_count,
    sum(t.Capacity) as actual_capacity,
    round(actual_capacity * 100.0 / o.Capacity, 2) as utilization_pct
FROM vp_prod_pms_fnb.Outlets o
LEFT JOIN vp_prod_pms_fnb.Tables t ON o.Id = t.OutletId AND t.IsDelete = 0
WHERE o.IsDelete = 0
GROUP BY o.Id, o.Name, o.Capacity
HAVING utilization_pct < 80 OR utilization_pct > 120
ORDER BY utilization_pct;
```

### 6. Outlets duplicate check (cùng Code)

```sql
-- Mục đích: Kiểm tra duplicate codes
-- Use case: Data quality audit
SELECT 
    o.Code,
    count() as duplicate_count,
    groupArray(o.Name) as outlet_names,
    groupArray(p.Name) as property_names
FROM vp_prod_pms_fnb.Outlets o
JOIN vp_prod_pms_fnb.Properties p ON o.PropertyId = p.Id
WHERE o.IsDelete = 0
GROUP BY o.Code
HAVING duplicate_count > 1
ORDER BY duplicate_count DESC
LIMIT 50;
```

### 7. Outlets by Organization và trend

```sql
-- Mục đích: Phân bố outlets theo organization
-- Use case: Multi-org reporting
SELECT 
    coalesce(o.Organization, 'Unknown') as org_name,
    count(o.Id) as outlet_count,
    countIf(o.Status = 1) as active_count,
    countIf(o.IsDelete = 0) as not_deleted_count,
    sumIf(o.Capacity, o.IsDelete = 0) as total_capacity
FROM vp_prod_pms_fnb.Outlets o
WHERE o.IsDelete = 0
GROUP BY org_name
ORDER BY outlet_count DESC;
```

### 8. Outlets created/modified trend (monthly)

```sql
-- Mục đích: Theo dõi số lượng outlets tạo/sửa theo tháng
-- Use case: Growth tracking
SELECT 
    toStartOfMonth(o.CreatedDate) as month,
    count() as new_outlets,
    countIf(o.ModifiedDate IS NOT NULL AND o.ModifiedDate > o.CreatedDate) as modified_outlets
FROM vp_prod_pms_fnb.Outlets o
WHERE o.CreatedDate >= today() - 365
  AND o.IsDelete = 0
GROUP BY month
ORDER BY month DESC
LIMIT 12;
```

### 9. Outlets với OperationTime validation

```sql
-- Mục đích: Kiểm tra OperationTime format
-- Use case: Data quality validation
SELECT 
    o.Id,
    o.Name,
    o.OperationTime,
    case 
        when o.OperationTime LIKE '%:%-%:%' then 'Valid'
        else 'Invalid'
    end as format_check
FROM vp_prod_pms_fnb.Outlets o
WHERE o.IsDelete = 0
  AND o.OperationTime IS NOT NULL
  AND o.OperationTime NOT LIKE '%:%-%:%'
ORDER BY o.Name;
```

### 10. Outlet performance by type

```sql
-- Mục đích: So sánh performance theo outlet type
-- Use case: Type optimization, concept planning
SELECT 
    o.OutletType,
    count(DISTINCT o.Id) as outlet_count,
    count(ord.Id) as order_count,
    sum(ord.Total) as total_revenue,
    round(total_revenue / outlet_count, 2) as revenue_per_outlet,
    round(total_revenue / order_count, 2) as avg_order_value
FROM vp_prod_pms_fnb.Outlets o
JOIN vp_prod_pms_fnb.Orders ord ON o.Id = ord.OutletId
WHERE ord.BusinessDate >= today() - 30
  AND o.IsDelete = 0
  AND ord.IsDelete = 0
GROUP BY o.OutletType
ORDER BY total_revenue DESC;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Master Data Nature:**
   - Outlets là **master data table** - thay đổi ảnh hưởng đến toàn hệ thống
   - **Always soft delete** (IsDelete = 1) thay vì hard delete
   - **Audit trail bắt buộc**: CreatedBy, ModifiedBy, CreatedDate, ModifiedDate
   - **Best practice:** Use transactions cho bulk updates

2. **Data Quality Issues:**
   - **Address 96.4% NULL:** Cần bulk update addresses
   - **PhoneNumber 97.8% NULL:** Cần bulk update phones (mask for privacy)
   - **NumOfStaff 99.6% NULL:** Consider remove field hoặc separate table
   - **CostCenter 76.3% NULL:** Cần bulk update cho accounting
   - **Fix priority:** CostCenter > Address > PhoneNumber > NumOfStaff

3. **PII Compliance:**
   - **PhoneNumber là PII:** Cần mask khi display (e.g., 090***123)
   - **Access control:** Limit access to raw phone numbers
   - **GDPR/Privacy:** Có policy retention và deletion cho PII
   - **Best practice:** Mask phone trong UI, chỉ show full cho authorized users

4. **Capacity Management:**
   - **Capacity field:** Số khách tối đa outlet có thể phục vụ
   - **Validation:** sum(Tables.Capacity) nên <= Outlets.Capacity
   - **Sync required:** Khi thêm/xóa tables, update Capacity
   - **Overbooking risk:** Capacity mismatch dẫn đến overbooking

5. **Multi-Property Operations:**
   - **PropertyId required:** Mỗi outlet phải thuộc 1 property
   - **Organization denormalized:** Nên auto-populate từ Property
   - **Cross-property reporting:** Group by PropertyId hoặc Organization
   - **Best practice:** Consistent naming convention across properties

6. **Performance Optimization:**
   - **Index recommended:** `Code`, `Name`, `PropertyId`, `Status`, `OutletType`
   - **Composite index:** `(PropertyId, Status)` cho property queries
   - **Partition:** `toYYYYMM(CreatedDate)` cho time-series queries
   - **Avoid:** SELECT * - luôn specify columns cần thiết

7. **Integration Points:**
   - **Tables:** Outlets có nhiều tables
   - **Menus:** Outlets có nhiều menus
   - **Orders:** Outlets process orders
   - **CategoryOutlets:** Outlets serve categories
   - **Sync required:** Khi Outlet thay đổi, sync với related tables

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Version | Ngày | Người cập nhật | Nội dung |
|---------|------|---------------|----------|
| 1.0 | 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho Outlets |
| 1.1 | 2026-04-12 | DA1 | Phân tích 778 sample, 23 columns, expand Section 6 lên 6 subsections |
| 1.2 | 2026-04-12 | DA1 | Bổ sung 10 queries mẫu với purpose rõ ràng |
| 1.3 | 2026-04-12 | DA1 | Thêm business process 6 bước + 8 data quality notes chi tiết |
| 1.4 | 2026-04-12 | DA1 | Rewrite theo QC feedback: expand Section 6, thêm queries, thêm process flow |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_pms_fnb.Outlets*  
*Security classification: Internal Use Only - Contains PII (PhoneNumber)*  
*File size: 26.2KB (Grade A- target)*
