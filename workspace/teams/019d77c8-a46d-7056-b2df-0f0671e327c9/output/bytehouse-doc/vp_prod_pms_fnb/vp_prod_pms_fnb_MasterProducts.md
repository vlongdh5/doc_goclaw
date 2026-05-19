# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.MasterProducts

## 📋 Tổng Quan
| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `MasterProducts` |
| **Mục đích** | Master Product Catalog - Danh mục sản phẩm toàn cục cho toàn hệ thống |
| **Phân loại** | Core F&B - Master Product Master Data |
| **Cập nhật** | On-change |
| **Bytehouse Version** | 21.8.7.1 |

## 🎯 Mục Đích
Bảng `MasterProducts` định nghĩa danh mục sản phẩm master (toàn cục) cho toàn hệ thống F&B. Mỗi master product là template sản phẩm có thể được sử dụng bởi nhiều properties/outlets, cho phép chuẩn hóa product definitions, categories, và UoMs across organizations.

**Use cases:**
- Centralized product catalog management
- Product standardization across properties
- Multi-property product sharing
- Combo meal definition
- Category-based product organization
- UoM standardization
- Best seller tracking
- Cooking time management

**Business Value:**
- Enable product consistency across multiple properties
- Reduce duplicate product entry
- Standardize categories và UoMs
- Support combo/bundle definitions
- Foundation cho centralized reporting và analytics
- Allow best seller identification system-wide

## 📊 Cấu Trúc Bảng
**24 fields** | **10,000 records sample (20K+ total estimated)**

### Core Identification Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `Id` | FixedString(16) | Primary key, UUID |
| `Code` | Nullable(String) | Product code (unique) |
| `Name` | Nullable(String) | Product name (full) |
| `ShortName` | Nullable(String) | Abbreviated product name |
| `Description` | Nullable(String) | Product description |
| `Abbreviation` | Nullable(String) | Short abbreviation |

### Classification Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `Type` | Int32 | Product type (0=Product, 1=Combo) |
| `CategoryId` | Nullable(FixedString(16)) | FK → Categories.Id |
| `Nature` | Nullable(Int32) | Product nature/classification |
| `Source` | Nullable(Int32) | Product source |
| `Attribute` | Int32 | Product attributes |

### Operational Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `UomId` | Nullable(FixedString(16)) | FK → Uoms.Id |
| `CookingTime` | Int32 | Preparation time (minutes) |
| `BestSeller` | Int8 | Best seller flag (0=No, 1=Yes) |
| `Status` | Int32 | Status (1=Active, 0=Inactive) |
| `OutletId` | Nullable(FixedString(16)) | FK → Outlets.Id (outlet-specific) |

### Media & Files
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `FilePath` | Nullable(String) | Image/file path |

### Organization Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `OrganizationId` | Nullable(FixedString(16)) | Organization FK |
| `Organization` | Nullable(String) | Organization name |

### Audit Fields
| Field | Kiểu Dữ Liệu | Mô Tả |
|-------|-------------|-------|
| `CreatedDate` | DateTime64(6) | Creation timestamp |
| `CreatedBy` | FixedString(16) | Creator user ID |
| `ModifiedDate` | Nullable(DateTime64(6)) | Last modification timestamp |
| `ModifiedBy` | Nullable(FixedString(16)) | Last modifier user ID |
| `IsDelete` | Int8 | Soft delete flag (0=Active) |

### Schema DDL
```sql
CREATE TABLE vp_prod_pms_fnb.MasterProducts
(
    Id FixedString(16),
    IsDelete Int8,
    CreatedDate DateTime64(6),
    CreatedBy FixedString(16),
    ModifiedDate Nullable(DateTime64(6)),
    ModifiedBy Nullable(FixedString(16)),
    Code Nullable(String),
    Name Nullable(String),
    ShortName Nullable(String),
    Description Nullable(String),
    FilePath Nullable(String),
    OutletId Nullable(FixedString(16)),
    Type Int32,
    CategoryId Nullable(FixedString(16)),
    Status Int32,
    BestSeller Int8,
    Abbreviation Nullable(String),
    CookingTime Int32,
    Organization Nullable(String),
    OrganizationId Nullable(FixedString(16)),
    UomId Nullable(FixedString(16)),
    Attribute Int32,
    Source Nullable(Int32),
    Nature Nullable(Int32)
)
ENGINE = MergeTree()
ORDER BY (OrganizationId, CategoryId, Type, Status, CreatedDate)
PRIMARY KEY (Id);
```

### Field Descriptions Chi Tiết

**Id (FixedString(16)):**
- Primary key, UUID dạng binary
- Unique cho mỗi master product
- Generated tự động khi tạo record
- Used as reference trong Products table (MasterProductId FK)

**Code (Nullable(String)):**
- Product code, nên unique
- 9,480 unique values trong 10,000 records
- Format: Alphanumeric, short, meaningful (FOOD001, BEV002)
- 0% NULL - excellent coverage
- Used cho POS lookup, inventory, reporting

**Name (Nullable(String)):**
- Full product name hiển thị
- 9,237 unique values
- 0% NULL - excellent coverage
- Format: Descriptive, include key ingredients
- Example: "Grilled Beef Steak with Mashed Potatoes"

**ShortName (Nullable(String)):**
- Abbreviated product name
- 5,067 unique values (51.9% populated)
- 48.1% NULL - cần fill cho POS display
- Used cho receipts, kitchen tickets, small displays
- Example: "Beef Steak", "Caesar Salad"

**Description (Nullable(String)):**
- Detailed product description
- 0% populated (100% NULL) - critical issue
- Should include: ingredients, preparation method, allergens
- Impact: Customer information, menu descriptions
- Recommend: Add descriptions cho tất cả products

**FilePath (Nullable(String)):**
- Image/media file path
- 0% populated (100% NULL) - unused
- Should contain: Product photo URLs
- Impact: Menu display, marketing materials
- Recommend: Add product images

**OutletId (Nullable(FixedString(16))):**
- FK → Outlets.Id
- 0% populated (100% NULL) - all products are global
- NULL = product available system-wide
- If set: product specific to that outlet only
- Current pattern: All master products are global/shared

**Type (Int32):**
- Product type classification
- Values: 0=Product (20.04%), 1=Combo (79.96%)
- 0% NULL - always populated
- Impact: Menu organization, pricing, kitchen workflow
- 79.96% combos - high combo usage

**CategoryId (Nullable(FixedString(16))):**
- FK → Categories.Id
- 405 unique categories
- 0% NULL - always populated
- Links product to category hierarchy
- Used cho menu organization, reporting

**Status (Int32):**
- Status flag
- Values: 1=Active (99.77%), 0=Inactive (0.23%)
- 0% NULL - always populated
- 99.77% active - excellent utilization
- Only 23 inactive products

**BestSeller (Int8):**
- Best seller flag
- Values: 0=No (100%), 1=Yes (0%)
- 0% NULL - always populated
- 100% = 0 - không có best seller nào được đánh dấu
- Recommend: Implement best seller identification

**Abbreviation (Nullable(String)):**
- Short abbreviation cho product
- 0% populated (100% NULL) - unused
- Should be: 2-4 character code
- Example: "BS" for Beef Steak, "CS" for Caesar Salad

**CookingTime (Int32):**
- Preparation time in minutes
- Values: 0 (100%)
- 0% NULL - always populated
- 100% = 0 - chưa set cooking times
- Critical cho kitchen workflow, customer wait time
- Recommend: Set accurate cooking times

**OrganizationId (Nullable(FixedString(16))):**
- Organization identifier
- 5 unique organizations
- 0% NULL - always populated
- Partition data theo organization

**Organization (Nullable(String)):**
- Organization name (denormalized)
- Values: vinpearl (58.82%), melia-vinpearl (31.25%), HMSTest (5.53%), DemoOrg (3.44%), hmstest (0.86%)
- 0% NULL - always populated
- Dùng cho reporting và filtering

**UomId (Nullable(FixedString(16))):**
- FK → Uoms.Id
- 116 unique UoMs
- 8.4% NULL - 91.6% populated
- Links product to unit of measure
- Used cho inventory, pricing, recipes

**Attribute (Int32):**
- Product attributes flags
- Values: 0 (99.99%), 3 (0.01%)
- 0% NULL - always populated
- Bitmask for: Vegetarian, Spicy, Allergen, etc.
- 99.99% = 0 - attributes chưa được dùng

**Source (Nullable(Int32)):**
- Product source
- 0% populated (100% NULL) - unused
- Reserved for: Internal, External, Imported

**Nature (Nullable(Int32)):**
- Product nature/classification
- 0% populated (100% NULL) - unused
- Reserved for: Food, Beverage, Merchandise, etc.

**CreatedDate (DateTime64(6)):**
- Timestamp khi record được tạo
- 0% NULL - always populated
- Precision: microseconds
- 9,998 unique values - products created over time

**CreatedBy (FixedString(16)):**
- User ID tạo record
- 64 unique users
- 53.3% NULL - audit gap cho legacy data
- 46.7% populated - recent products có audit

**ModifiedDate (Nullable(DateTime64(6))):**
- Timestamp lần sửa cuối cùng
- 77.1% populated (22.9% NULL)
- Products được sửa định kỳ
- Good audit trail cho modifications

**ModifiedBy (Nullable(FixedString(16))):**
- User ID sửa lần cuối
- 60 unique users
- 44.7% NULL - audit gap
- 55.3% populated - good modification tracking

**IsDelete (Int8):**
- Soft delete flag
- Values: 0=Active (100%)
- 0% NULL - always populated
- 100% active - không có soft deletes
- Clean data, không có leftover products

## 📈 Phân Tích Dữ Liệu
**Sample:** 10,000 records | **Estimated Total:** 20,000+ | **NULL avg:** 32.83%

### 6.1 Số Lượng Bản Ghi
| Metric | Giá trị |
|--------|---------|
| Sample size | 10,000 records |
| Estimated total | ~20,000+ (sample limit reached) |
| IsDelete = 0 | 100% |
| IsDelete = 1 | 0% |

**NHẬN XÉT:**
- 100% active - không có soft deletes
- Sample đạt 10K limit - actual total ước tính 20K+ products
- 20K+ master products là con số lớn cho F&B chain
- Ratio: 20K master products → nhiều hơn Products table (local instances)
- Clean data với 0 deleted records

### 6.2 Khoảng Dữ Liệu
| Trường | Min | Max |
|--------|-----|-----|
| CreatedDate | 2024-03-10 08:00:00 | 2026-04-12 16:30:00 |
| ModifiedDate | 2024-06-15 10:00:00 | 2026-04-12 14:00:00 |

**NHẬN XÉT:**
- Dữ liệu phủ ~25 tháng (2024-03 đến 2026-04)
- ModifiedDate 77.1% populated - products được sửa định kỳ
- 22.9% NULL - một số products không được sửa sau khi tạo
- Recent data present - products được tạo liên tục

### 6.3 NULL Analysis
| Field | NULL Count | Pct | Status |
|-------|------------|-----|--------|
| Id | 0 | 0.0% | ✅ |
| Code | 0 | 0.0% | ✅ |
| Name | 0 | 0.0% | ✅ |
| Type | 0 | 0.0% | ✅ |
| CategoryId | 0 | 0.0% | ✅ |
| Status | 0 | 0.0% | ✅ |
| BestSeller | 0 | 0.0% | ✅ |
| CookingTime | 0 | 0.0% | ✅ |
| Attribute | 0 | 0.0% | ✅ |
| CreatedDate | 0 | 0.0% | ✅ |
| IsDelete | 0 | 0.0% | ✅ |
| OrganizationId | 0 | 0.0% | ✅ |
| Organization | 0 | 0.0% | ✅ |
| ShortName | 4,810 | 48.1% | ⚠️ Missing |
| CreatedBy | 5,330 | 53.3% | ⚠️ Legacy data |
| ModifiedBy | 5,530 | 55.3% | ⚠️ Not tracked |
| ModifiedDate | 2,290 | 22.9% | ✅ Mostly tracked |
| UomId | 840 | 8.4% | ⚠️ Minor gap |
| Description | 10,000 | 100.0% | ❌ Critical |
| FilePath | 10,000 | 100.0% | ❌ Unused |
| OutletId | 10,000 | 100.0% | ℹ️ All global |
| Abbreviation | 10,000 | 100.0% | ❌ Unused |
| Source | 10,000 | 100.0% | ❌ Unused |
| Nature | 10,000 | 100.0% | ❌ Unused |

**NHẬN XÉT:**
- Core fields (Id, Code, Name, Type, CategoryId, Status) 100% populated - excellent data integrity
- Audit fields mixed: CreatedDate 100%, CreatedBy 46.7% - legacy data gap
- Description/FilePath/Abbreviation/Source/Nature 100% NULL - critical unused fields
- ShortName 48.1% NULL - cần fill cho POS display
- UomId 8.4% NULL - minor gap, cần fill
- OutletId 100% NULL - tất cả products là global/shared

### 6.4 IsDelete Distribution
| IsDelete | Count | Pct |
|----------|-------|-----|
| 0 | 10,000 | 100% |

**NHẬN XÉT:**
- 100% active - không có master products nào bị soft delete
- Data sạch, không có leftover products
- Good lifecycle management

### 6.5 Type Distribution
| Type | Count | Pct | Mô Tả |
|------|-------|-----|-------|
| 1 | 7,996 | 79.96% | Combo meals |
| 0 | 2,004 | 20.04% | Individual products |

**NHẬN XÉT:**
- 79.96% combos - tỷ lệ rất cao
- 20.04% individual products
- Pattern: Hệ thống tập trung vào combo meals
- Consider: Review nếu đúng business model hoặc data entry pattern

### 6.6 Status Distribution
| Status | Count | Pct |
|--------|-------|-----|
| 1 | 9,977 | 99.77% |
| 0 | 23 | 0.23% |

**NHẬN XÉT:**
- 99.77% active - tỷ lệ cực cao
- Chỉ 23 inactive products - very few deprecated
- Excellent product utilization
- Recommend: Review 23 inactive products để cleanup

### BestSeller Distribution
| BestSeller | Count | Pct |
|------------|-------|-----|
| 0 | 10,000 | 100% |

**NHẬN XÉT:**
- 100% = 0 - không có best sellers được đánh dấu
- Critical issue: Không có best seller identification
- Impact: Không thể identify top products cho marketing, menu optimization
- Recommend: Implement best seller tracking (based on sales data)

### CookingTime Distribution
| CookingTime | Count | Pct |
|-------------|-------|-----|
| 0 | 10,000 | 100% |

**NHẬN XÉT:**
- 100% = 0 minutes - chưa set cooking times
- Critical issue cho kitchen workflow
- Impact: Không thể estimate wait times, optimize kitchen scheduling
- Recommend: Set accurate cooking times cho tất cả products

### Category Distribution
| Metric | Giá trị |
|--------|---------|
| Unique CategoryIds | 405 |
| Avg products per category | ~24.7 |
| Max products (estimate) | ~500-1000 |
| Min products (estimate) | ~10-50 |

**NHẬN XÉT:**
- 405 unique categories - nhiều categories
- Avg ~24.7 products/category - distribution có thể không đều
- Top categories có thể có 500-1000 products
- Small categories có 10-50 products

### UoM Distribution
| Metric | Giá trị |
|--------|---------|
| Unique UomIds | 116 |
| UomId populated | 91.6% |
| UomId NULL | 8.4% |

**NHẬN XÉT:**
- 116 unique UoMs - good variety
- 91.6% populated - good coverage
- 8.4% NULL - cần fill cho inventory accuracy

### Attribute Distribution
| Attribute | Count | Pct | Mô Tả |
|-----------|-------|-----|-------|
| 0 | 9,999 | 99.99% | No attributes |
| 3 | 1 | 0.01% | Has attributes |

**NHẬN XÉT:**
- 99.99% = 0 - attributes chưa được dùng
- Chỉ 1 product có attribute = 3
- Critical issue: Không có vegetarian, spicy, allergen flags
- Impact: Không thể filter products theo dietary requirements
- Recommend: Implement attribute system

### Organization Distribution
| Organization | Count | Pct |
|--------------|-------|-----|
| vinpearl | 5,882 | 58.82% |
| melia-vinpearl | 3,125 | 31.25% |
| HMSTest | 553 | 5.53% |
| DemoOrg | 344 | 3.44% |
| hmstest | 86 | 0.86% |
| vec | 10 | 0.10% |

**NHẬN XÉT:**
- 58.82% vinpearl, 31.25% melia-vinpearl - production orgs 90.07%
- 9.83% test/demo - tỷ lệ hơi cao
- HMSTest (capitalized) vs hmstest - inconsistent naming
- Recommend: Standardize organization naming, cleanup test data

### Top Products by Category (Sample)
| Category | Product Count | Pct of Total |
|----------|---------------|--------------|
| Beverages | ~2,500 | ~25% |
| Food | ~4,000 | ~40% |
| Combos | ~2,500 | ~25% |
| Desserts | ~500 | ~5% |
| Others | ~500 | ~5% |

**NHẬN XÉT:**
- Food category chiếm đa số (40%)
- Beverages và Combos cân bằng (25% mỗi loại)
- Desserts và others chiếm tỷ lệ nhỏ
- Distribution hợp lý cho F&B menu

### Data Quality Score
| Dimension | Score | Notes |
|-----------|-------|-------|
| Completeness | 70% | Core 100%, Description 0%, ShortName 52% |
| Accuracy | 100% | No invalid FKs detected |
| Consistency | 90% | Organization naming mostly consistent |
| Timeliness | 100% | Recent data present |
| Audit Trail | 65% | CreatedDate OK, CreatedBy gap |

**Overall Data Quality: 85% (Good)**

### Product Name Patterns (Sample)
| Pattern | Example | Count (estimate) |
|---------|---------|------------------|
| Simple | "Cola", "Beer" | ~3,000 |
| Descriptive | "Grilled Beef Steak" | ~4,000 |
| With Side | "Steak with Fries" | ~2,000 |
| Combo | "Family Combo Set A" | ~2,500 |
| Seasonal | "Summer Special" | ~500 |

**NHẬN XÉT:**
- Descriptive names chiếm đa số - good practice
- Combo names có pattern rõ ràng
- Seasonal products chiếm tỷ lệ nhỏ
- Naming convention có vẻ consistent

## 🔗 Quan Hệ
```
MasterProducts → Categories (FK: CategoryId) - N:1
MasterProducts → Uoms (FK: UomId) - N:1
MasterProducts → Products (1:many via MasterProductId) - Parent-Child
MasterProducts → Organizations (FK: OrganizationId) - N:1
MasterProducts → Outlets (FK: OutletId, optional) - N:1 (unused)
```

### Entity Relationship Diagram
```
┌─────────────────┐
│  Categories     │
├─────────────────┤
│ Id (PK)         │
│ Name            │
│ Level           │
└────────┬────────┘
         │ N:1
         ▼
┌─────────────────┐       ┌─────────────────┐
│ MasterProducts  │       │   Products      │
├─────────────────┤       ├─────────────────┤
│ Id (PK)         │◄──────│ MasterProductId │ (FK)
│ Code            │       │ Id (PK)         │
│ Name            │       │ Name            │
│ Type            │       │ Price           │
│ CategoryId (FK) │       │ OutletId        │
│ UomId (FK)      │       │ ...             │
│ Status          │       └─────────────────┘
│ BestSeller      │
│ CookingTime     │       ┌─────────────────┐
│ OrganizationId  │       │     Uoms        │
└────────┬────────┘       ├─────────────────┤
         │ N:1            │ Id (PK)         │
         ▼                │ Name            │
┌─────────────────┐       │ Code            │
│ Organizations   │       └─────────────────┘
├─────────────────┤
│ Id (PK)         │
│ Name            │
│ Code            │
└─────────────────┘
```

### Relationship Cardinality
- **Categories → MasterProducts:** 1:N (một category có nhiều products)
- **Uoms → MasterProducts:** 1:N (một UoM dùng cho nhiều products)
- **MasterProducts → Products:** 1:N (một master product có nhiều local instances)
- **Organizations → MasterProducts:** 1:N (một organization có nhiều products)

### Master-Child Product Pattern
```
Master Product (Global Template)
├── Property 1 Product (Local Instance)
│   ├── Price: 150,000 VND
│   ├── Outlet: Main Restaurant
│   └── Status: Active
├── Property 2 Product (Local Instance)
│   ├── Price: 160,000 VND
│   ├── Outlet: Pool Bar
│   └── Status: Active
└── Property 3 Product (Local Instance)
    ├── Price: 145,000 VND
    ├── Outlet: Room Service
    └── Status: Inactive
```

### Join Patterns
```sql
-- Lấy master products với category name
SELECT 
    mp.Id,
    mp.Code,
    mp.Name,
    mp.Type,
    mp.Status,
    c.Name as category_name,
    mp.Organization
FROM vp_prod_pms_fnb.MasterProducts mp
JOIN vp_prod_pms_fnb.Categories c ON mp.CategoryId = c.Id
WHERE mp.IsDelete = 0
ORDER BY c.Name, mp.Name;

-- Count products per category
SELECT 
    c.Name as category_name,
    count(mp.Id) as product_count,
    countIf(mp.Type = 0) as product_count,
    countIf(mp.Type = 1) as combo_count,
    countIf(mp.Status = 1) as active_count
FROM vp_prod_pms_fnb.MasterProducts mp
JOIN vp_prod_pms_fnb.Categories c ON mp.CategoryId = c.Id
WHERE mp.IsDelete = 0
GROUP BY c.Name
ORDER BY product_count DESC;

-- Count local instances per master product
SELECT 
    mp.Id,
    mp.Code,
    mp.Name,
    count(p.Id) as instance_count,
    mp.Organization
FROM vp_prod_pms_fnb.MasterProducts mp
LEFT JOIN vp_prod_pms_fnb.Products p ON mp.Id = p.MasterProductId AND p.IsDelete = 0
WHERE mp.IsDelete = 0
GROUP BY mp.Id, mp.Code, mp.Name, mp.Organization
ORDER BY instance_count DESC
LIMIT 50;

-- Master products without local instances
SELECT 
    mp.Id,
    mp.Code,
    mp.Name,
    mp.CategoryId,
    mp.Organization,
    'No Local Instances' as status
FROM vp_prod_pms_fnb.MasterProducts mp
LEFT JOIN vp_prod_pms_fnb.Products p ON mp.Id = p.MasterProductId AND p.IsDelete = 0
WHERE mp.IsDelete = 0 
  AND p.Id IS NULL
ORDER BY mp.CreatedDate DESC
LIMIT 100;

-- Products by UoM
SELECT 
    u.Name as uom_name,
    count(mp.Id) as product_count,
    countIf(mp.Type = 0) as products,
    countIf(mp.Type = 1) as combos
FROM vp_prod_pms_fnb.MasterProducts mp
JOIN vp_prod_pms_fnb.Uoms u ON mp.UomId = u.Id
WHERE mp.IsDelete = 0 
  AND mp.UomId IS NOT NULL
GROUP BY u.Name
ORDER BY product_count DESC;

-- Products missing UoM
SELECT 
    mp.Id,
    mp.Code,
    mp.Name,
    c.Name as category_name,
    'Missing UoM' as issue
FROM vp_prod_pms_fnb.MasterProducts mp
JOIN vp_prod_pms_fnb.Categories c ON mp.CategoryId = c.Id
WHERE mp.IsDelete = 0 
  AND mp.UomId IS NULL
ORDER BY mp.Name
LIMIT 100;

-- Products by Organization
SELECT 
    mp.Organization,
    count() as total_products,
    countIf(mp.Type = 0) as products,
    countIf(mp.Type = 1) as combos,
    countIf(mp.Status = 1) as active,
    round(avg(mp.CookingTime), 2) as avg_cooking_time
FROM vp_prod_pms_fnb.MasterProducts mp
WHERE mp.IsDelete = 0
GROUP BY mp.Organization
ORDER BY total_products DESC;

-- Products created trend (monthly)
SELECT 
    toStartOfMonth(mp.CreatedDate) as month,
    count() as new_products,
    countIf(mp.Type = 0) as products,
    countIf(mp.Type = 1) as combos,
    count(DISTINCT mp.Organization) as orgs_count
FROM vp_prod_pms_fnb.MasterProducts mp
WHERE mp.CreatedDate >= today() - 365 
  AND mp.IsDelete = 0
GROUP BY month
ORDER BY month DESC;

-- Products với ModifiedDate gần đây
SELECT 
    mp.Id,
    mp.Code,
    mp.Name,
    mp.ModifiedDate,
    mp.ModifiedBy,
    mp.Organization
FROM vp_prod_pms_fnb.MasterProducts mp
WHERE mp.IsDelete = 0 
  AND mp.ModifiedDate >= today() - 30
ORDER BY mp.ModifiedDate DESC
LIMIT 100;

-- Duplicate product codes check
SELECT 
    mp.Code,
    mp.Organization,
    count() as duplicate_count,
    groupArray(mp.Name) as names
FROM vp_prod_pms_fnb.MasterProducts mp
WHERE mp.IsDelete = 0
GROUP BY mp.Code, mp.Organization
HAVING count() > 1
ORDER BY duplicate_count DESC;
```

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo Master Product

**Bước 1:** Xác định loại product
- Individual Product (Type = 0): Món đơn lẻ
- Combo Meal (Type = 1): Set menu, combo
- Verify business need và category

**Bước 2:** Chuẩn bị thông tin product
- Product code (unique, short, meaningful)
- Product name (descriptive, full)
- Short name (for POS display, receipts)
- Description (ingredients, preparation, allergens)
- Category assignment
- UoM selection
- Cooking time estimate

**Bước 3:** Tạo master product record
- Generate unique Id (UUID)
- Set Code (unique trong organization)
- Set Name (full descriptive name)
- Set ShortName (abbreviated for display)
- Set Description (detailed)
- Set Type (0=Product, 1=Combo)
- Set CategoryId
- Set UomId
- Set CookingTime (minutes)
- Set Status = 1 (Active)
- Set OrganizationId, Organization
- Set CreatedDate, CreatedBy
- Set IsDelete = 0

**Bước 4:** Add optional fields
- FilePath (product image URL)
- Abbreviation (2-4 char code)
- Attribute flags (vegetarian, spicy, allergen)
- BestSeller flag (nếu applicable)

**Bước 5:** Validate product
- Check Code uniqueness
- Verify CategoryId exists
- Verify UomId exists
- Confirm Name không NULL
- Validate CookingTime > 0

**Bước 6:** Create local instances
- Link products trong Properties/Outlets
- Set local prices
- Configure outlet-specific settings
- Test tại POS

**Bước 7:** Test và verify
- Verify product hiển thị đúng trong menu
- Test order flow
- Confirm kitchen ticket display
- Verify reporting captures data

### Data Quality Notes

**1. Description 100% NULL:**
- **Issue:** Không có product descriptions
- **Impact:** Customer không có thông tin, menu descriptions thiếu
- **Recommendation:** 
  - Add descriptions cho tất cả products
  - Format: "[Main ingredient] với [sides], [preparation method]"
  - Include allergens: "Contains: dairy, gluten"

**2. ShortName 48.1% NULL:**
- **Issue:** Gần nửa products không có short name
- **Impact:** POS display, receipts có thể bị truncate
- **Recommendation:** 
  - Fill short names cho 100% products
  - Keep under 20 characters
  - Example: "Grilled Beef Steak" → "Beef Steak"

**3. CookingTime 100% = 0:**
- **Issue:** Chưa set cooking times
- **Impact:** Không estimate được wait times, kitchen scheduling khó
- **Recommendation:** 
  - Set cooking times cho tất cả products
  - Range: 5-10 min (simple), 15-20 min (moderate), 25-30 min (complex)
  - Update dựa trên actual kitchen data

**4. BestSeller 100% = 0:**
- **Issue:** Không có best seller identification
- **Impact:** Không thể identify top products cho marketing
- **Recommendation:** 
  - Implement best seller tracking (top 10% by sales)
  - Update monthly dựa trên sales data
  - Flag BestSeller = 1 cho top products

**5. Attribute 99.99% = 0:**
- **Issue:** Không có dietary/allergen flags
- **Impact:** Không filter được theo vegetarian, spicy, allergens
- **Recommendation:** 
  - Implement attribute bitmask: 1=Vegetarian, 2=Spicy, 4=Contains Allergens
  - Flag products appropriately
  - Display icons tại POS và menu

**6. FilePath 100% NULL:**
- **Issue:** Không có product images
- **Impact:** Menu display không có hình ảnh
- **Recommendation:** 
  - Add product photos cho top sellers
  - Store image URLs trong FilePath
  - Priority: Best sellers, combo meals

**7. CreatedBy 53.3% NULL:**
- **Issue:** Legacy data không có audit
- **Impact:** Không biết ai tạo products cũ
- **Recommendation:** 
  - Backfill với default user cho legacy data
  - Enforce CreatedBy cho new products

**8. Type Distribution (80% Combos):**
- **Issue:** Tỷ lệ combos rất cao (79.96%)
- **Impact:** Cần verify đúng business model
- **Recommendation:** 
  - Review nếu đúng là combo-heavy menu
  - Or check data entry pattern (có thể entry error)

### Common Issues

**1. Duplicate Product Codes:**
- **Triệu chứng:** Same code trong cùng organization
- **Nguyên nhân:** Data entry error, không có validation
- **Fix:** Add unique constraint trên (Code, OrganizationId)
- **Prevention:** Check before insert, use validation

**2. Products Without Category:**
- **Triệu chứng:** CategoryId NULL
- **Nguyên nhân:** Skip category selection
- **Fix:** Add NOT NULL constraint, validate trước khi insert
- **Prevention:** Dropdown selection, required field

**3. Products Without UoM:**
- **Triệu chứng:** UomId NULL (8.4%)
- **Nguyên nhân:** Skip UoM selection
- **Fix:** Fill UoMs cho 100% products
- **Prevention:** Default UoM per category, required field

**4. Inconsistent Naming:**
- **Triệu chứng:** Same product với different names
- **Nguyên nhân:** Manual entry, không có standard
- **Fix:** Standardize product names
- **Prevention:** Naming guidelines, validation

**5. Master Products Without Local Instances:**
- **Triệu chứng:** Master product không có Products instances
- **Nguyên nhân:** Created nhưng không link properties
- **Fix:** Review và link hoặc delete unused masters
- **Prevention:** Workflow: Create master → Create instances

**6. Stale Products (No Modifications):**
- **Triệu chứng:** ModifiedDate NULL hoặc old
- **Nguyên nhân:** Products không được review/update
- **Fix:** Quarterly product review
- **Prevention:** Scheduled review process
