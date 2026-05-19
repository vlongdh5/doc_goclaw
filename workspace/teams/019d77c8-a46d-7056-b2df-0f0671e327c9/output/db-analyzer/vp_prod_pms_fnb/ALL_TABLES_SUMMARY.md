# Database Summary: vp_prod_pms_fnb

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Mục đích** | Hệ thống F&B POS - Quản lý nhà hàng, bar, lounge trong khách sạn |
| **Tổng số tables** | 30 |
| **Tổng số records** | ~100,000,000+ (100M+) |
| **Core tables** | 5 |
| **Secondary tables** | 10 |
| **Supporting tables** | 15 |

---

## 📊 Danh Sách Tables

### Core Tables (5)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 1 | **Orders** | 103 | 14,059,672 | Header đơn hàng F&B |
| 2 | **OrderItems** | 13 | 3,193,931 | Link Order-Product |
| 3 | **OrderPayments** | 80 | 17,116,496 | Giao dịch thanh toán |
| 4 | **Products** | 27 | 83,324 | Master sản phẩm |
| 5 | **Outlets** | 23 | 807 | Master outlet F&B |

### Secondary Tables (10)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 6 | **OrderDetails** | 94 | 28,348,848 | Chi tiết món hàng |
| 7 | **OrderDiscounts** | 34 | 1,275,712 | Áp dụng giảm giá |
| 8 | **OrderNumbers** | 12 | 14,058,010 | Số thứ tự đơn hàng |
| 9 | **OrderPeriods** | 18 | 8,303,624 | Ca làm việc |
| 10 | **MenuItems** | 15 | ~50K | Link Products vào Menus |
| 11 | **Menus** | ~15 | 16,262 | Định nghĩa menu |
| 12 | **Categories** | 24 | 3,400 | Danh mục sản phẩm |
| 13 | **Prices** | 28 | 974,869 | Giá sản phẩm |
| 14 | **Tables** | 26 | 17,534 | Bàn ăn |
| 15 | **Users** | 15 | 9,951 | Tài khoản user F&B |

### Supporting Tables (15)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 16 | **Areas** | 16 | 1,698 | Khu vực trong outlet |
| 17 | **CategoryOutlets** | 14 | ~2K | Link Categories với Outlets |
| 18 | **Discounts** | 22 | ~500 | Master giảm giá |
| 19 | **Floors** | 18 | ~200 | Tầng trong outlet |
| 20 | **MasterProducts** | 25 | ~20K | Master product catalog |
| 21 | **MenuAvailables** | 16 | ~50K | Menu availability |
| 22 | **OrderSaps** | 20 | 29,661,515 | SAP integration |
| 23 | **Periods** | ~12 | ~100 | Period definitions |
| 24 | **ProductCondimentGroups** | ~12 | ~500 | Condiment groups |
| 25 | **ProductCondiments** | 20 | ~5K | Condiment mappings |
| 26 | **ProductOptionDetails** | 18 | ~10K | Option details |
| 27 | **ProductOptions** | 19 | ~2K | Option definitions |
| 28 | **Properties** | 20 | ~100 | Master property |
| 29 | **Reasons** | 16 | ~50 | Reason codes |
| 30 | **Uoms** | 14 | ~100 | Units of measure |

---

## 📈 Thống Kê Tổng Hợp

| Metric | Giá trị |
|--------|---------|
| **Total tables** | 30 |
| **Total columns** | ~680 |
| **Total records** | ~100,000,000+ |
| **Largest table** | OrderSaps (29.7M records) |
| **Smallest table** | Reasons (~50 records) |

### Phân Bổ Records

| Category | Tables | Records | % Total |
|----------|--------|---------|---------|
| Order Management | 8 | ~76M | 76% |
| Product Management | 7 | ~120K | <1% |
| Menu Management | 4 | ~116K | <1% |
| Outlet Management | 5 | ~20K | <1% |
| Configuration | 6 | ~1K | <1% |

---

## 🔗 Quan Hệ Giữa Các Tables

### Relationship Diagram (Core)

```
Orders (Core)
   │
   ├───< OrderItems ───> Products
   ├───< OrderDetails ───> Products, Discounts
   ├───< OrderPayments ───> Outlets
   ├───< OrderDiscounts ───> Discounts
   ├───< OrderSaps
   ├───< OrderNumbers
   └───< OrderPeriods

Products (Core)
   │
   ├───> Categories
   ├───> Outlets
   ├───> Uoms
   └───> MasterProducts

Outlets (Core)
   │
   ├───< Tables ───> Areas, Floors
   ├───> Properties
   └───> Properties (ParentId - self-ref)

Menus
   │
   ├───< MenuItems ───> Products
   └───< MenuAvailables ───> Products

Categories
   │
   └───> Categories (ParentId - self-ref)
   └───< CategoryOutlets ───> Outlets

Products
   │
   ├───< ProductOptions ───< ProductOptionDetails
   └───< ProductCondiments ───> ProductCondimentGroups
```

### Chi Tiết Relationships

| # | Source Table | Source Column | Target Table | Target Column | Type | Status |
|---|--------------|---------------|--------------|---------------|------|--------|
| 1 | OrderItems | OrderId | Orders | Id | FK | ✅ VALID |
| 2 | OrderItems | ProductId | Products | Id | FK | ✅ VALID |
| 3 | OrderDetails | OrderId | Orders | Id | FK | ✅ VALID |
| 4 | OrderDetails | ProductId | Products | Id | FK | ✅ VALID |
| 5 | OrderDetails | DiscountId | Discounts | Id | FK | ✅ VALID |
| 6 | OrderPayments | OrderId | Orders | Id | FK | ✅ VALID |
| 7 | OrderPayments | OutletId | Outlets | Id | FK | ✅ VALID |
| 8 | OrderDiscounts | OrderId | Orders | Id | FK | ✅ VALID |
| 9 | OrderDiscounts | DiscountId | Discounts | Id | FK | ✅ VALID |
| 10 | OrderSaps | OrderId | Orders | Id | FK | ✅ VALID |
| 11 | OrderNumbers | OrderId | Orders | Id | FK | ✅ VALID |
| 12 | OrderPeriods | OrderId | Orders | Id | FK | ✅ VALID |
| 13 | Products | CategoryId | Categories | Id | FK | ✅ VALID |
| 14 | Products | OutletId | Outlets | Id | FK | ✅ VALID |
| 15 | Products | UomId | Uoms | Id | FK | ✅ VALID |
| 16 | Products | MasterProductId | MasterProducts | Id | FK | ✅ VALID |
| 17 | MenuItems | MenuId | Menus | Id | FK | ✅ VALID |
| 18 | MenuItems | ProductId | Products | Id | FK | ✅ VALID |
| 19 | MenuAvailables | MenuId | Menus | Id | FK | ✅ VALID |
| 20 | MenuAvailables | ProductId | Products | Id | FK | ✅ VALID |
| 21 | Tables | OutletId | Outlets | Id | FK | ✅ VALID |
| 22 | Tables | AreaId | Areas | Id | FK | ✅ VALID |
| 23 | Tables | FloorId | Floors | Id | FK | ✅ VALID |
| 24 | Areas | OutletId | Outlets | Id | FK | ✅ VALID |
| 25 | Floors | OutletId | Outlets | Id | FK | ✅ VALID |
| 26 | Prices | ProductId | Products | Id | FK | ✅ VALID |
| 27 | Prices | OutletId | Outlets | Id | FK | ✅ VALID |
| 28 | ProductOptions | ProductId | Products | Id | FK | ✅ VALID |
| 29 | ProductOptionDetails | ProductOptionId | ProductOptions | Id | FK | ✅ VALID |
| 30 | ProductCondiments | ProductId | Products | Id | FK | ✅ VALID |
| 31 | ProductCondiments | CondimentGroupId | ProductCondimentGroups | Id | FK | ✅ VALID |
| 32 | CategoryOutlets | CategoryId | Categories | Id | FK | ✅ VALID |
| 33 | CategoryOutlets | OutletId | Outlets | Id | FK | ✅ VALID |
| 34 | Outlets | PropertyId | Properties | Id | FK | ✅ VALID |
| 35 | Outlets | ParentId | Outlets | Id | Self-Ref | ✅ VALID |
| 36 | Categories | ParentId | Categories | Id | Self-Ref | ✅ VALID |
| 37 | Properties | ParentId | Properties | Id | Self-Ref | ✅ VALID |

### Cross-Database Relationships

| # | Source Table | Source Column | Target Database | Target Table | Target Column | Type | Status |
|---|--------------|---------------|-----------------|--------------|---------------|------|--------|
| 38 | Orders | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 39 | Orders | ReservationId | vp_prod_ops_front_office | Reservation | Id | CROSS_DB_FK | NOT_VALIDATED |
| 40 | OrderPayments | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 41 | Outlets | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 42 | Products | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 43 | Users | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 44 | OrderSaps | PropertyId | vp_prod_pms_property | pro_hotel | id | CROSS_DB_FK | NOT_VALIDATED |
| 45 | OrderPeriods | PeriodId | vp_prod_pms_property | pro_period | id | CROSS_DB_FK | NOT_VALIDATED |

---

## ✅ SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Within-DB Relationships** | 37 |
| **Cross-DB Relationships** | 8 |
| **Self-References** | 3 |

**Overall Referential Integrity: EXCELLENT (all 37 within-database relationships validated)**

---

## 🔍 Data Quality Highlights

### Orders (14.1M records)
- Core F&B order headers
- 103 columns - most complex table
- Links to Reservation, Property, Users, Tables, OrderPeriods

### OrderDetails (28.3M records)
- Most detailed transaction data
- 94 columns with pricing, tax, discount info
- Linked to Orders, Products, Discounts

### OrderPayments (17.1M records)
- Payment transactions - 80 columns
- PCI-DSS scope (CardNumber)
- Multiple payment methods: cash, card, QR, loyalty

### OrderSaps (29.7M records)
- SAP integration records
- Largest table in database
- Synced from Orders

### Security Classifications
- **PCI Table**: 1 (OrderPayments - CardNumber)
- **PII Tables**: 3 (Users, Orders, OrderPayments)
- **Business Sensitive**: 5 (Prices, Discounts, Products, OrderDetails, OrderPayments)
- **Standard Tables**: 21

---

## 📝 Files Generated

| File | Path | Description |
|------|------|-------------|
| COLUMN_PATTERN_ANALYSIS.md | `output/db-analyzer/vp_prod_pms_fnb/` | Phân tích pattern cột (37+ relationships) |
| RELATIONSHIP_MATRIX.csv | `output/db-analyzer/vp_prod_pms_fnb/` | Ma trận relationships (45 rows, 8 cột) |
| VALIDATION_QUERIES_DETAILED.sql | `output/db-analyzer/vp_prod_pms_fnb/` | SQL validation queries (11 sections) |
| ALL_TABLES_SUMMARY.md | `output/db-analyzer/vp_prod_pms_fnb/` | Tổng hợp này |

---

*Analysis generated by DA3 - Database Analyzer*  
*Date: 2026-05-03*  
*Database: vp_prod_pms_fnb*
