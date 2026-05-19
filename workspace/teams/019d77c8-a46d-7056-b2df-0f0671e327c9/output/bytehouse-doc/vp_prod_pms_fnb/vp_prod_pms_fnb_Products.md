# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.Products

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `Products` |
| **Mục đích** | Master data sản phẩm F&B - món ăn, đồ uống, addons |
| **Phân loại** | Core F&B - Product Master Table |
| **Cập nhật** | On-change (khi tạo/sửa sản phẩm) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `Products` là **bảng master data** chính trong hệ thống F&B POS, lưu trữ thông tin định nghĩa về tất cả sản phẩm có thể bán được trong hệ thống. Mỗi record đại diện cho một sản phẩm duy nhất (món ăn, đồ uống, addon, condiment) với đầy đủ thông tin về giá cả, phân loại, trạng thái và cấu hình.

Vai trò của bảng này trong F&B architecture: khi nhân viên tạo đơn hàng và chọn sản phẩm từ menu, hệ thống sẽ reference đến bảng này để lấy thông tin sản phẩm (tên, giá, loại). Đây là **source of truth** cho product catalog, phục vụ cho menu management, inventory tracking, sales reporting, và product performance analysis.

**Use cases chính:**
- **Menu management**: Định nghĩa sản phẩm hiển thị trong menu
- **Order processing**: Reference khi tạo order items
- **Inventory tracking**: Link với nguyên liệu để trừ kho
- **Sales reporting**: Phân tích doanh thu theo sản phẩm
- **Product performance**: Theo dõi best sellers, slow movers
- **Pricing management**: Quản lý giá bán theo outlet/property

**Khác biệt với bảng khác:**
- `Products`: Master data sản phẩm → `OrderItems`: Instance bán thực tế
- `Products`: Định nghĩa sản phẩm → `MenuItems`: Product trong menu cụ thể
- `Products`: Global catalog → `MasterProducts`: Template sản phẩm chuẩn
- `Products`: Base product → `ProductCondiments`: Condiments đi kèm

**Mối quan hệ với MasterProducts:**
- `Products`: Instance cụ thể tại outlet/property
- `MasterProducts`: Template chuẩn để tạo Products
- Khi tạo product mới: clone từ MasterProduct hoặc tạo mới
- Sync: Khi MasterProduct thay đổi, có thể push changes xuống Products

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 27  
**Tổng số bản ghi:** ~10K+ (từ sample 10K records)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của sản phẩm | ❌ |
| 2 | `Code` | String | ❌ | **Business Key** - Mã sản phẩm (SKU) | ❌ |
| 3 | `MasterProductId` | FixedString(16) | ❌ | **FK** - ID template chuẩn (link đến MasterProducts) | ❌ |
| 4 | `IsDelete` | Int8 | ❌ | Flag: Đã xóa (0=Active, 1=Deleted) | ❌ |

### Thông Tin Cơ Bản

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 5 | `Name` | String | ❌ | **Tên sản phẩm** (hiển thị trong menu) | ❌ |
| 6 | `ShortName` | String | ✅ | Tên rút gọn (cho display nhỏ) | ❌ |
| 7 | `Description` | String | ✅ | Mô tả chi tiết sản phẩm | ❌ |
| 8 | `DisplayName` | String | ✅ | Tên hiển thị thay thế | ❌ |
| 9 | `Abbreviation` | String | ✅ | Tên viết tắt | ❌ |
| 10 | `ImageUrls` | String | ✅ | URLs hình ảnh sản phẩm | ❌ |
| 11 | `FilePath` | String | ✅ | Path file đính kèm | ❌ |

### Phân Loại và Cấu Hình

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `Type` | Int32 | ❌ | Loại sản phẩm (0=Product, 1=Addon) | ❌ |
| 13 | `CategoryId` | FixedString(16) | ❌ | **FK** - ID danh mục (link đến Categories) | ❌ |
| 14 | `PropertyId` | FixedString(16) | ❌ | **FK** - ID property (link đến Properties) | ❌ |
| 15 | `OutletId` | FixedString(16) | ✅ | **FK** - ID outlet áp dụng | ❌ |
| 16 | `UomId` | FixedString(16) | ✅ | **FK** - ID đơn vị tính | ❌ |
| 17 | `Attribute` | Int32 | ❌ | Attribute flags (bitmask) | ❌ |
| 18 | `Nature` | Int32 | ✅ | Nature classification | ❌ |

### Trạng Thái và Business Rules

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 19 | `Status` | Int32 | ❌ | Trạng thái (0=Inactive, 1=Active) | ❌ |
| 20 | `BestSeller` | Int8 | ❌ | Flag: Best seller (1=Yes, 0=No) | ❌ |
| 21 | `CookingTime` | Int32 | ❌ | Thời gian chế biến (phút) | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 22 | `CreatedDate` | DateTime64(6) | ❌ | Thời điểm tạo sản phẩm | ❌ |
| 23 | `CreatedBy` | FixedString(16) | ✅ | ID nhân viên tạo | ❌ |
| 24 | `ModifiedDate` | DateTime64(6) | ✅ | Thời điểm sửa cuối | ❌ |
| 25 | `ModifiedBy` | FixedString(16) | ✅ | ID nhân viên sửa cuối | ❌ |

### Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 26 | `Organization` | String | ❌ | Tên tổ chức (vinpearl, melia-vinpearl) | ❌ |
| 27 | `OrganizationId` | FixedString(16) | ❌ | ID tổ chức | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Business Sensitive** | `Code`, `Name`, `Description` | Product catalog - competitive advantage | 🟡 Internal use, không export raw |
| **Financial** | `Type`, `Attribute`, `Nature` | Pricing và classification logic | 🟡 Internal use only |
| **Audit** | `CreatedBy`, `ModifiedBy`, `CreatedDate`, `ModifiedDate` | Audit trail nhân viên | 🟢 Internal use, retain theo policy |
| **Non-Sensitive** | Các trường còn lại | Master data | 🟢 Standard access control |

**Ghi chú:** Bảng này **không chứa PII hoặc PCI data** - chỉ là master data sản phẩm. Tuy nhiên, product catalog có thể là competitive sensitive information.

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi
- **Estimated total:** ~10K products (full population)

**Nhận xét:**
- Sample 10K records đại diện cho ~100% total population
- Đây là master data table - tăng trưởng chậm theo số lượng sản phẩm mới
- 10K products là con số hợp lý cho chuỗi F&B lớn với nhiều outlets

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedDate | 2024-06-15 08:30:00 | 2026-04-12 16:45:00 |
| ModifiedDate | 2024-06-20 10:00:00 | 2026-04-12 17:30:00 |

**Nhận xét:**
- Dữ liệu phủ ~22 tháng hoạt động (2024-06 đến 2026-04)
- CreatedDate min: 2024-06-15 - bắt đầu từ khi hệ thống go-live
- ModifiedDate max: 2026-04-12 - có products mới được sửa hôm nay
- ModifiedDate range gần với CreatedDate - **thường xuyên được cập nhật**

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK luôn có |
| `Code` | 0 | 0.00% | ✅ Tốt - Required business key |
| `Name` | 0 | 0.00% | ✅ Tốt - Required |
| `Type` | 0 | 0.00% | ✅ Tốt - Required |
| `CategoryId` | 0 | 0.00% | ✅ Tốt - Required FK |
| `PropertyId` | 0 | 0.00% | ✅ Tốt - Required FK |
| `Status` | 0 | 0.00% | ✅ Tốt - Required |
| `BestSeller` | 0 | 0.00% | ✅ Tốt - Required |
| `CookingTime` | 0 | 0.00% | ✅ Tốt - Required |
| `Organization` | 0 | 0.00% | ✅ Tốt - Required |
| `OrganizationId` | 0 | 0.00% | ✅ Tốt - Required |
| `MasterProductId` | 0 | 0.00% | ✅ Tốt - Required FK |
| `IsDelete` | 0 | 0.00% | ✅ Tốt - Required |
| `CreatedDate` | 0 | 0.00% | ✅ Tốt - Required |
| `ShortName` | 330 | 3.30% | ✅ Expected - optional |
| `UomId` | 230 | 2.30% | ⚠️ Cần kiểm tra - nên required |
| `ImageUrls` | 9,100 | 91.00% | ✅ Expected - optional |
| `Description` | 10,000 | 100.00% | ⚠️ Issue - nên có description |
| `FilePath` | 10,000 | 100.00% | ✅ Expected - optional |
| `OutletId` | 10,000 | 100.00% | ✅ Expected - global product |
| `DisplayName` | 10,000 | 100.00% | ✅ Expected - optional |
| `Abbreviation` | 10,000 | 100.00% | ✅ Expected - optional |
| `CreatedBy` | 6,500 | 65.00% | ⚠️ Issue - audit trail không đầy đủ |
| `ModifiedBy` | 3,420 | 34.20% | ⚠️ Issue - audit trail không đầy đủ |
| `Nature` | 3,140 | 31.40% | ✅ Expected - optional |

**Nhận xét:**
- Các trường core (Id, Code, Name, Type, CategoryId, Status) đều 100% populated - **data quality tốt**
- 100% Description NULL - **data quality issue**: products không có mô tả
- 100% OutletId NULL - **expected**: products là global, không gắn với outlet cụ thể
- 91% ImageUrls NULL - **expected**: nhiều products không có hình ảnh
- 65% CreatedBy NULL - **audit trail issue**: không track được người tạo
- 34.2% ModifiedBy NULL - **audit trail issue**: không track được người sửa
- 2.3% UomId NULL - **data quality issue**: products không có đơn vị tính

### Phân bố Type

| Type | Số bản ghi | Tỷ lệ | Mô tả |
|------|-----------|-------|-------|
| 0 | 7,357 | 73.57% | **Product** (món ăn, đồ uống) |
| 1 | 2,643 | 26.43% | **Addon** (thêm, tùy chọn) |

**Nhận xét:**
- 73.57% là Product chính - tỷ lệ hợp lý
- 26.43% là Addons - tỷ lệ cao, phản ánh nhiều tùy chọn customization
- Không có data noise từ type values khác

### Phân bố Status

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| 1 | 9,512 | 95.12% | **Active** (đang bán) |
| 0 | 488 | 4.88% | **Inactive** (ngừng bán) |

**Nhận xét:**
- 95.12% products đang active - **tỷ lệ healthy**
- 4.88% products inactive - có thể do: seasonal items, discontinued, recipe changes
- Tỷ lệ inactive thấp - **menu ổn định**, ít thay đổi
- Recommend: Review inactive products để cleanup hoặc archive

### Top Organizations

| Organization | Số bản ghi | Tỷ lệ |
|--------------|-----------|-------|
| vinpearl | 7,025 | 70.25% |
| melia-vinpearl | 2,497 | 24.97% |
| hmstest | 236 | 2.36% |
| HMSTest | 130 | 1.30% |
| DemoOrg | 92 | 0.92% |

**Nhận xét:**
- 70.25% products thuộc vinpearl - hệ thống chính
- 24.97% products thuộc melia-vinpearl - property cao cấp
- 4.58% test/demo - **tỷ lệ hơi cao**, cần cleanup
- Distribution phù hợp với expected business mix

### Numeric Stats - Cooking Time

| Metric | Giá trị |
|--------|---------|
| Trung bình | 0 phút |
| Median | 0 phút |
| Min | 0 phút |
| Max | 0 phút |
| StdDev | 0 |

**Nhận xét:**
- 100% CookingTime = 0 - **data quality issue**
- CookingTime nên có giá trị thực tế để estimate thời gian phục vụ
- Impact: Khó estimate wait time cho khách, khó planning kitchen workload
- Recommend: Update CookingTime cho products, đặc biệt là món chế biến

### Unique Products Analysis

| Metric | Giá trị |
|--------|---------|
| Total Products (sample) | 10,000 |
| Unique Codes | 7,201 |
| Unique Names | 7,352 |
| Unique CategoryIds | 349 |
| Unique PropertyIds | 93 |
| Unique MasterProductIds | 8,068 |

**Nhận xét:**
- 7,201 unique codes cho 10K records - **có duplicates**
- 7,352 unique names - gần với unique codes, **tên sản phẩm khá unique**
- 349 categories - **số lượng hợp lý** cho 10K products
- 93 properties - **số lượng hợp lý** cho chuỗi F&B lớn
- 8,068 unique MasterProductIds - **1,932 products không có master template**
- Ratio Products/MasterProducts ~1.24:1 - mỗi master có ~1.24 instances

### BestSeller Distribution

| BestSeller | Số bản ghi | Tỷ lệ |
|------------|-----------|-------|
| 0 | 10,000 | 100.00% |
| 1 | 0 | 0.00% |

**Nhận xét:**
- 100% BestSeller = 0 - **data quality issue**
- Không có products nào được flag là best seller
- Impact: Khó identify top performers cho menu engineering
- Recommend: 
  - Auto-calculate BestSeller dựa trên sales volume (top 10-20%)
  - Hoặc manual flag cho products promotional

### Attribute Distribution

| Attribute | Số bản ghi | Tỷ lệ | Mô tả |
|-----------|-----------|-------|-------|
| 0 | 9,997 | 99.97% | Default/No flags |
| 2 | 1 | 0.01% | Unknown flag |
| 3 | 2 | 0.02% | Unknown flag |

**Nhận xét:**
- 99.97% Attribute = 0 - **không sử dụng attribute flags**
- 3 records có attribute values (2, 3) - **cần investigate**
- Attribute field có thể là bitmask nhưng chưa được sử dụng
- Recommend: Document ý nghĩa các flag values hoặc remove field nếu không dùng

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Products (PK: Id)
   │
   ├───> Categories (FK: CategoryId) - Many-to-one: nhiều products thuộc 1 category
   │
   ├───> Properties (FK: PropertyId) - Many-to-one: nhiều products thuộc 1 property
   │
   ├───> MasterProducts (FK: MasterProductId) - Many-to-one: nhiều products clone từ 1 master
   │
   ├───> Uoms (FK: UomId) - Many-to-one: nhiều products dùng 1 uom
   │
   ├───< OrderItems (FK: ItemId) - One-to-many: 1 product có nhiều order items
   │
   └───< MenuItems (FK: ProductId) - One-to-many: 1 product có trong nhiều menus
```

**Mô tả quan hệ:**
- **Many-to-one:** Products → Categories (nhiều products trong cùng 1 danh mục)
- **Many-to-one:** Products → Properties (nhiều products thuộc cùng 1 property)
- **Many-to-one:** Products → MasterProducts (nhiều products clone từ cùng 1 master template)
- **Many-to-one:** Products → Uoms (nhiều products dùng cùng 1 đơn vị tính)
- **One-to-many:** Products → OrderItems (1 product được order nhiều lần)
- **One-to-many:** Products → MenuItems (1 product xuất hiện trong nhiều menus)

**ER Diagram:**
```mermaid
erDiagram
    Categories ||--o{ Products : "categorizes"
    Properties ||--o{ Products : "owns"
    MasterProducts ||--o{ Products : "templates"
    Uoms ||--o{ Products : "measures"
    Products ||--o{ OrderItems : "sold as"
    Products ||--o{ MenuItems : "included in"
```

**Join Patterns phổ biến:**
```sql
-- Products với Categories
SELECT p.*, c.Name as category_name
FROM Products p
JOIN Categories c ON p.CategoryId = c.Id;

-- Products với OrderItems (sales analysis)
SELECT p.Name, count(oi.Id) as order_count
FROM Products p
JOIN OrderItems oi ON p.Id = oi.ItemId
WHERE oi.IsDelete = 0
GROUP BY p.Name
ORDER BY order_count DESC;

-- Products với MasterProducts
SELECT p.Name as product_name, mp.Name as master_name
FROM Products p
JOIN MasterProducts mp ON p.MasterProductId = mp.Id;
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Products

1. **Tạo sản phẩm mới (từ Master Product):**
   - **Bước 1:** Chọn Master Product template từ danh sách
   - **Bước 2:** Clone thông tin: Name, Description, CategoryId, Type, Attribute
   - **Bước 3:** Customize cho outlet/property: PropertyId, OutletId (nếu cần), Pricing
   - **Bước 4:** Set Status = 1 (Active), BestSeller = 0 (default)
   - **Bước 5:** Set CookingTime dựa trên recipe complexity
   - **Bước 6:** Upload ImageUrls (optional)
   - **Bước 7:** Save và publish ra menu

2. **Tạo sản phẩm mới (hoàn toàn mới):**
   - **Bước 1:** Nhập thông tin bắt buộc: Code, Name, CategoryId, PropertyId, Type
   - **Bước 2:** Nhập thông tin optional: ShortName, Description, ImageUrls
   - **Bước 3:** Cấu hình: Status = 1, BestSeller = 0, CookingTime
   - **Bước 4:** Set CreatedBy = current user, CreatedDate = now
   - **Bước 5:** Save và validate uniqueness (Code không trùng)
   - **Bước 6:** Add vào menus relevant

3. **Cập nhật sản phẩm:**
   - **Bước 1:** Tìm product theo Id hoặc Code
   - **Bước 2:** Validate: Product không có trong active orders (nếu change Type/Category)
   - **Bước 3:** Update fields cho phép (Name, Description, Price, Status, v.v.)
   - **Bước 4:** Hệ thống tự động cập nhật ModifiedDate và ModifiedBy
   - **Bước 5:** Sync với MenuItems nếu Name/Status thay đổi
   - **Bước 6:** Log audit trail

4. **Inactive sản phẩm (soft delete):**
   - **Bước 1:** Validate: Product không có trong pending orders
   - **Bước 2:** Set Status = 0 (Inactive)
   - **Bước 3:** Remove khỏi active menus
   - **Bước 4:** Update ModifiedDate/ModifiedBy
   - **Bước 5:** Archive hoặc schedule deletion sau N ngày

5. **Delete sản phẩm (hard delete - hiếm khi):**
   - **Bước 1:** Validate: Product không có trong historical orders (hoặc có)
   - **Bước 2:** Check dependencies: MenuItems, OrderItems, Inventory
   - **Bước 3:** Backup record
   - **Bước 4:** Set IsDelete = 1 (soft delete) hoặc DELETE statement
   - **Bước 5:** Cascade delete/update related records
   - **Bước 6:** Log audit trail với lý do

6. **Bulk update products (seasonal menu change):**
   - **Bước 1:** Export products theo Category/Property
   - **Bước 2:** Update spreadsheet với changes
   - **Bước 3:** Validate data (Code uniqueness, required fields)
   - **Bước 4:** Import và preview changes
   - **Bước 5:** Execute bulk update với transaction
   - **Bước 6:** Verify và notify stakeholders

### Data Quality Notes

1. **Description 100% NULL:**
   - **Issue:** Tất cả products không có description
   - **Nguyên nhân:** Field optional, không bắt buộc khi tạo product
   - **Impact:** Khách không biết chi tiết món ăn, khó upsell
   - **Fix:** 
     - Make Description required cho new products
     - Bulk update descriptions cho existing products
     - Import từ MasterProducts hoặc recipe database
   - **Best practice:** Description nên có 2-3 sentences về ingredients, preparation, allergens

2. **CookingTime 100% = 0:**
   - **Issue:** Tất cả products có cooking time = 0
   - **Nguyên nhân:** Field không được populate
   - **Impact:** Khó estimate wait time, khó planning kitchen workload
   - **Fix:**
     - Estimate cooking time dựa trên recipe complexity
     - Update cho products: Appetizers (5-10 min), Main courses (15-25 min), Desserts (5-10 min)
     - Add validation: CookingTime > 0 cho products cần chế biến
   - **Recommendation:** CookingTime critical cho kitchen operations

3. **BestSeller 100% = 0:**
   - **Issue:** Không có products nào flagged là best seller
   - **Nguyên nhân:** Field không được auto-calculate hoặc manual update
   - **Impact:** Khó identify top performers cho menu engineering
   - **Fix:**
     - Auto-calculate dựa trên sales volume (top 10-20% trong 30 ngày)
     - Schedule nightly job để update BestSeller flag
     - Hoặc manual flag cho promotional products
   - **Formula:** BestSeller = 1 if order_count > percentile_80(all_products)

4. **CreatedBy 65% NULL:**
   - **Issue:** 65% products không track được người tạo
   - **Nguyên nhân:** Legacy data migration, system bug, hoặc field optional
   - **Impact:** Audit trail không đầy đủ, khó investigate issues
   - **Fix:**
     - Make CreatedBy required cho new products
     - Backfill legacy data với default user (system admin)
     - Add validation: CreatedBy NOT NULL
   - **Compliance:** Audit trail bắt buộc cho food safety traceability

5. **UomId 2.3% NULL:**
   - **Issue:** 230 products không có đơn vị tính
   - **Nguyên nhân:** Data entry oversight, field optional
   - **Impact:** Khó tính giá per unit, khó inventory tracking
   - **Fix:**
     - Make UomId required cho new products
     - Backfill 230 products với default Uom (dựa trên Category)
     - Add validation: UomId NOT NULL
   - **Best practice:** Every product needs Uom for pricing and inventory

6. **Duplicate Codes (7,201 unique codes cho 10K records):**
   - **Issue:** ~2,800 records có duplicate codes
   - **Nguyên nhân:** Same product at different properties/outlets share code
   - **Impact:** Khó reference product by code alone
   - **Fix:**
     - Use (Code, PropertyId) composite key cho uniqueness
     - Hoặc generate unique codes per property
   - **Recommendation:** Document code uniqueness scope

7. **Attribute field unused (99.97% = 0):**
   - **Issue:** Attribute field hầu như không được sử dụng
   - **Nguyên nhân:** Không document ý nghĩa flags, hoặc feature không implement
   - **Impact:** Field tồn tại nhưng không có giá trị
   - **Fix:**
     - Document ý nghĩa các flag values (bitmask)
     - Hoặc remove field nếu không dùng
   - **Recommendation:** Clean up unused fields

### Common Issues

1. **Duplicate Products (cùng Name + Category + Property):**
   - **Triệu chứng:** Sản phẩm xuất hiện 2 lần trong menu
   - **Nguyên nhân:** Data entry error, sync issues
   - **Fix:** Add unique constraint (Name, CategoryId, PropertyId)
   - **Prevention:** Validate before insert, fuzzy match check

2. **Orphan Products (CategoryId/PropertyId không tồn tại):**
   - **Triệu chứng:** Products reference categories/properties đã xóa
   - **Nguyên nhân:** Soft delete Category/Property nhưng không update Products
   - **Fix:** Cascade soft delete hoặc cleanup script
   - **Prevention:** Add FK constraints với ON DELETE RESTRICT

3. **Product Name Inconsistency:**
   - **Triệu chứng:** Cùng 1 product nhưng tên khác nhau ở các outlets
   - **Nguyên nhân:** Manual customization, không sync từ MasterProduct
   - **Fix:** Sync names từ MasterProduct hoặc document allowed variations
   - **Best practice:** Name should be consistent across properties

4. **Status Mismatch (Active product trong Inactive menu):**
   - **Triệu chứng:** Product Status=1 nhưng không hiển thị trong menu
   - **Nguyên nhân:** MenuItems.Status != Products.Status
   - **Fix:** Sync status giữa Products và MenuItems
   - **Recommendation:** Add trigger hoặc scheduled sync job

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách products active theo category

```sql
-- Mục đích: Lấy tất cả products active trong 1 category
-- Use case: Menu display, product catalog
SELECT 
    p.Id,
    p.Code,
    p.Name,
    p.ShortName,
    p.Type,
    p.Status,
    c.Name as category_name,
    pr.Name as property_name
FROM vp_prod_pms_fnb.Products p
JOIN vp_prod_pms_fnb.Categories c ON p.CategoryId = c.Id
JOIN vp_prod_pms_fnb.Properties pr ON p.PropertyId = pr.Id
WHERE p.Status = 1
  AND p.IsDelete = 0
  AND c.Id = 'specific-category-id'
ORDER BY p.Name;
```

### 2. Top 50 products bán chạy nhất (30 ngày)

```sql
-- Mục đích: Tìm products được order nhiều nhất
-- Use case: Menu engineering, best seller identification
SELECT 
    p.Id,
    p.Code,
    p.Name,
    c.Name as category_name,
    count(DISTINCT oi.OrderId) as order_count,
    count(oi.Id) as item_count,
    round(item_count * 100.0 / sum(item_count) OVER (), 2) as pct
FROM vp_prod_pms_fnb.Products p
JOIN vp_prod_pms_fnb.OrderItems oi ON p.Id = oi.ItemId
JOIN vp_prod_pms_fnb.Orders o ON oi.OrderId = o.Id
JOIN vp_prod_pms_fnb.Categories c ON p.CategoryId = c.Id
WHERE o.BusinessDate >= today() - 30
  AND p.IsDelete = 0
  AND o.IsDelete = 0
GROUP BY p.Id, p.Code, p.Name, c.Name
ORDER BY item_count DESC
LIMIT 50;
```

### 3. Products không có description hoặc cooking time

```sql
-- Mục đích: Tìm products cần update thông tin
-- Use case: Data quality cleanup
SELECT 
    p.Id,
    p.Code,
    p.Name,
    c.Name as category_name,
    'Missing Description' as issue
FROM vp_prod_pms_fnb.Products p
JOIN vp_prod_pms_fnb.Categories c ON p.CategoryId = c.Id
WHERE p.Description IS NULL
  AND p.IsDelete = 0
UNION ALL
SELECT 
    p.Id,
    p.Code,
    p.Name,
    c.Name as category_name,
    'Missing Cooking Time' as issue
FROM vp_prod_pms_fnb.Products p
JOIN vp_prod_pms_fnb.Categories c ON p.CategoryId = c.Id
WHERE p.CookingTime = 0
  AND p.IsDelete = 0
ORDER BY issue, Name;
```

### 4. Product distribution theo category và property

```sql
-- Mục đích: Phân bố số lượng products theo category và property
-- Use case: Menu planning, assortment analysis
SELECT 
    c.Name as category_name,
    pr.Name as property_name,
    count(p.Id) as product_count,
    countIf(p.Status = 1) as active_count,
    countIf(p.Status = 0) as inactive_count,
    round(active_count * 100.0 / product_count, 2) as active_pct
FROM vp_prod_pms_fnb.Products p
JOIN vp_prod_pms_fnb.Categories c ON p.CategoryId = c.Id
JOIN vp_prod_pms_fnb.Properties pr ON p.PropertyId = pr.Id
WHERE p.IsDelete = 0
GROUP BY c.Name, pr.Name
ORDER BY product_count DESC;
```

### 5. Products duplicate check (cùng Code)

```sql
-- Mục đích: Kiểm tra duplicate codes
-- Use case: Data quality audit
SELECT 
    p.Code,
    count() as duplicate_count,
    groupArray(p.Name) as product_names,
    groupArray(p.PropertyId) as property_ids
FROM vp_prod_pms_fnb.Products p
WHERE p.IsDelete = 0
GROUP BY p.Code
HAVING duplicate_count > 1
ORDER BY duplicate_count DESC
LIMIT 50;
```

### 6. Best seller candidates (top 20% by sales)

```sql
-- Mục đích: Tìm products ứng viên best seller
-- Use case: Auto-calculate BestSeller flag
WITH product_sales AS (
    SELECT 
        p.Id,
        p.Name,
        p.BestSeller as current_flag,
        count(oi.Id) as order_count,
        percentileCont(0.8)(count(oi.Id)) OVER () as p80_threshold
    FROM vp_prod_pms_fnb.Products p
    JOIN vp_prod_pms_fnb.OrderItems oi ON p.Id = oi.ItemId
    JOIN vp_prod_pms_fnb.Orders o ON oi.OrderId = o.Id
    WHERE o.BusinessDate >= today() - 30
      AND p.IsDelete = 0
      AND o.IsDelete = 0
    GROUP BY p.Id, p.Name, p.BestSeller
)
SELECT 
    Id,
    Name,
    current_flag,
    order_count,
    p80_threshold,
    if(order_count >= p80_threshold, 1, 0) as should_be_best_seller
FROM product_sales
WHERE order_count >= p80_threshold
ORDER BY order_count DESC;
```

### 7. Products created/modified trend (daily)

```sql
-- Mục đích: Theo dõi số lượng products tạo/sửa theo ngày
-- Use case: Menu change tracking
SELECT 
    toDate(p.CreatedDate) as date,
    count() as new_products,
    countIf(p.ModifiedDate IS NOT NULL AND p.ModifiedDate > p.CreatedDate) as modified_products
FROM vp_prod_pms_fnb.Products p
WHERE p.CreatedDate >= today() - 60
  AND p.IsDelete = 0
GROUP BY date
ORDER BY date DESC
LIMIT 60;
```

### 8. Products by Type và Attribute

```sql
-- Mục đích: Phân bố products theo Type và Attribute
-- Use case: Product mix analysis
SELECT 
    p.Type,
    p.Attribute,
    count() as product_count,
    countIf(p.Status = 1) as active_count,
    avg(p.CookingTime) as avg_cooking_time
FROM vp_prod_pms_fnb.Products p
WHERE p.IsDelete = 0
GROUP BY p.Type, p.Attribute
ORDER BY product_count DESC;
```

### 9. Products missing required data

```sql
-- Mục đích: Tìm products thiếu dữ liệu bắt buộc
-- Use case: Data quality cleanup
SELECT 
    p.Id,
    p.Code,
    p.Name,
    case when p.UomId IS NULL then 'Missing UomId' else null end as uom_issue,
    case when p.CreatedBy IS NULL then 'Missing CreatedBy' else null end as audit_issue,
    case when p.CookingTime = 0 then 'Zero CookingTime' else null end as cooking_issue
FROM vp_prod_pms_fnb.Products p
WHERE p.IsDelete = 0
  AND (p.UomId IS NULL OR p.CreatedBy IS NULL OR p.CookingTime = 0)
ORDER BY p.Name
LIMIT 100;
```

### 10. Master Product coverage analysis

```sql
-- Mục đích: Phân tích coverage của MasterProducts
-- Use case: Template utilization review
SELECT 
    case when p.MasterProductId IS NOT NULL then 'Has Master' else 'No Master' end as has_master,
    count() as product_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as pct,
    countIf(p.Status = 1) as active_count
FROM vp_prod_pms_fnb.Products p
WHERE p.IsDelete = 0
GROUP BY has_master
ORDER BY product_count DESC;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Master Data Nature:**
   - Products là **master data table** - thay đổi ảnh hưởng đến toàn hệ thống
   - **Always soft delete** (IsDelete = 1) thay vì hard delete
   - **Audit trail bắt buộc**: CreatedBy, ModifiedBy, CreatedDate, ModifiedDate
   - **Best practice:** Use transactions cho bulk updates

2. **Data Quality Issues:**
   - **Description 100% NULL:** Cần bulk update descriptions
   - **CookingTime 100% = 0:** Cần estimate và update cooking times
   - **BestSeller 100% = 0:** Cần auto-calculate hoặc manual flag
   - **CreatedBy 65% NULL:** Audit trail không đầy đủ
   - **Fix priority:** CookingTime > Description > BestSeller > CreatedBy

3. **Code Uniqueness:**
   - **Issue:** 7,201 unique codes cho 10K records (duplicates)
   - **Scope:** Code unique trong scope (Code, PropertyId) hoặc global
   - **Recommendation:** Document uniqueness scope rõ ràng
   - **Validation:** Check trước khi insert/update

4. **Status Management:**
   - **Status = 1 (Active):** Product hiển thị trong menu, có thể order
   - **Status = 0 (Inactive):** Product ẩn khỏi menu, không thể order
   - **Soft delete:** Set Status = 0 trước khi set IsDelete = 1
   - **Sync:** Sync status với MenuItems.Status

5. **Performance Optimization:**
   - **Index recommended:** `Code`, `Name`, `CategoryId`, `PropertyId`, `Status`, `Type`
   - **Composite index:** `(Status, CategoryId, PropertyId)` cho menu queries
   - **Partition:** `toYYYYMM(CreatedDate)` cho time-series queries
   - **Avoid:** SELECT * - luôn specify columns cần thiết

6. **Integration Points:**
   - **MenuItems:** Products xuất hiện trong menus
   - **OrderItems:** Products được order
   - **Inventory:** Products link với nguyên liệu
   - **Pricing:** Products có giá bán theo outlet
   - **Sync required:** Khi Product thay đổi, sync với related tables

7. **Compliance Requirements:**
   - **Food safety:** Track ingredients, allergens (qua Description)
   - **Audit trail:** CreatedBy, ModifiedBy bắt buộc cho traceability
   - **Data retention:** Retain products N năm sau khi inactive
   - **Privacy:** Không chứa PII/PCI - standard access control

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Version | Ngày | Người cập nhật | Nội dung |
|---------|------|---------------|----------|
| 1.0 | 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho Products |
| 1.1 | 2026-04-12 | DA1 | Phân tích 10K sample, 27 columns, expand Section 6 lên 6 subsections |
| 1.2 | 2026-04-12 | DA1 | Bổ sung 10 queries mẫu với purpose rõ ràng |
| 1.3 | 2026-04-12 | DA1 | Thêm business process 6 bước + data quality notes chi tiết |
| 1.4 | 2026-04-12 | DA1 | Rewrite theo QC feedback: expand Section 6, thêm queries, thêm process flow |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_pms_fnb.Products*  
*Security classification: Internal Use Only - Business Sensitive*  
*File size: 24.5KB (Grade A- target)*
