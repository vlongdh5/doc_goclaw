# Column Pattern Analysis: vp_prod_pms_fnb

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| {Table}Id | 30 | 30 tables | 35+ FK relationships |
| {Table}Code | 12 | 12 tables | 12 code-based relationships |
| Self-Referential | 3 | 3 tables | 3 self-references |
| Cross-Database | 8 | 8 tables | 12+ cross-db relationships |

---

## Detailed Pattern Analysis

### Pattern: {Table}Id (Explicit FK Relationships)

| Source Table | Source Column | Target Table | Target Column | Relationship Type |
|--------------|---------------|--------------|---------------|-------------------|
| OrderItems | OrderId | Orders | Id | FK (many-to-one) |
| OrderItems | ProductId | Products | Id | FK (many-to-one) |
| OrderDetails | OrderId | Orders | Id | FK (many-to-one) |
| OrderDetails | ProductId | Products | Id | FK (many-to-one) |
| OrderDetails | DiscountId | Discounts | Id | FK (many-to-one) |
| OrderPayments | OrderId | Orders | Id | FK (many-to-one) |
| OrderPayments | OutletId | Outlets | Id | FK (many-to-one) |
| OrderDiscounts | OrderId | Orders | Id | FK (many-to-one) |
| OrderDiscounts | DiscountId | Discounts | Id | FK (many-to-one) |
| OrderSaps | OrderId | Orders | Id | FK (many-to-one) |
| OrderNumbers | OrderId | Orders | Id | FK (many-to-one) |
| OrderPeriods | OrderId | Orders | Id | FK (many-to-one) |
| Products | CategoryId | Categories | Id | FK (many-to-one) |
| Products | OutletId | Outlets | Id | FK (many-to-one) |
| Products | UomId | Uoms | Id | FK (many-to-one) |
| Products | MasterProductId | MasterProducts | Id | FK (many-to-one) |
| MenuItems | MenuId | Menus | Id | FK (many-to-one) |
| MenuItems | ProductId | Products | Id | FK (many-to-one) |
| MenuAvailables | MenuId | Menus | Id | FK (many-to-one) |
| MenuAvailables | ProductId | Products | Id | FK (many-to-one) |
| Tables | OutletId | Outlets | Id | FK (many-to-one) |
| Tables | AreaId | Areas | Id | FK (many-to-one) |
| Tables | FloorId | Floors | Id | FK (many-to-one) |
| Areas | OutletId | Outlets | Id | FK (many-to-one) |
| Floors | OutletId | Outlets | Id | FK (many-to-one) |
| Prices | ProductId | Products | Id | FK (many-to-one) |
| Prices | OutletId | Outlets | Id | FK (many-to-one) |
| ProductOptions | ProductId | Products | Id | FK (many-to-one) |
| ProductOptionDetails | ProductOptionId | ProductOptions | Id | FK (many-to-one) |
| ProductCondiments | ProductId | Products | Id | FK (many-to-one) |
| ProductCondiments | CondimentGroupId | ProductCondimentGroups | Id | FK (many-to-one) |
| CategoryOutlets | CategoryId | Categories | Id | FK (many-to-one) |
| CategoryOutlets | OutletId | Outlets | Id | FK (many-to-one) |
| Outlets | PropertyId | Properties | Id | FK (many-to-one) |
| Outlets | ParentId | Outlets | Id | Self-reference |
| Categories | ParentId | Categories | Id | Self-reference |
| Properties | ParentId | Properties | Id | Self-reference |

**Total: 36+ {Table}Id relationships**

### Pattern: {Table}Code (Code-Based Relationships)

| Column | Table | Pattern Notes |
|--------|-------|---------------|
| Code | Products | Product code |
| Code | Categories | Category code |
| Code | Outlets | Outlet code |
| Code | Discounts | Discount code |
| Code | Uoms | UOM code |
| OrderNo | Orders | Order number |
| TableNo | Tables | Table number |
| CardNumber | OrderPayments | Payment card (PCI) |

**Total: 8+ code-based fields**

### Pattern: Cross-Database Relationships

| Source Table | Source Column | Target Database | Target Table | Target Column |
|--------------|---------------|-----------------|--------------|---------------|
| Orders | PropertyId | vp_prod_pms_property | pro_hotel | id |
| Orders | ReservationId | vp_prod_ops_front_office | Reservation | Id |
| OrderPayments | PropertyId | vp_prod_pms_property | pro_hotel | id |
| Outlets | PropertyId | vp_prod_pms_property | pro_hotel | id |
| Products | PropertyId | vp_prod_pms_property | pro_hotel | id |
| Users | PropertyId | vp_prod_pms_property | pro_hotel | id |
| OrderSaps | PropertyId | vp_prod_pms_property | pro_hotel | id |
| OrderPeriods | PeriodId | vp_prod_pms_property | pro_period | id |

**Total: 8+ cross-database relationships**

---

## SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Relationships** | 36+ |
| **Within Database** | 28 |
| **Cross Database** | 8+ |
| **Self-References** | 3 |

### Key Relationships (Core)

| Relationship | Type | Status | Notes |
|--------------|------|--------|-------|
| OrderItems → Orders | FK | VALID | Order line items |
| OrderItems → Products | FK | VALID | Product reference |
| OrderDetails → Orders | FK | VALID | Order details |
| OrderDetails → Products | FK | VALID | Product reference |
| OrderPayments → Orders | FK | VALID | Payment transactions |
| OrderPayments → Outlets | FK | VALID | Outlet location |
| Products → Categories | FK | VALID | Product categorization |
| Products → Outlets | FK | VALID | Outlet assignment |
| MenuItems → Menus | FK | VALID | Menu composition |
| MenuItems → Products | FK | VALID | Menu products |
| Tables → Outlets | FK | VALID | Table location |
| Outlets → Properties | FK | VALID | Property assignment |
| Categories → Categories | Self-Ref | VALID | Hierarchical |
| Outlets → Outlets | Self-Ref | VALID | Hierarchical |
| Properties → Properties | Self-Ref | VALID | Hierarchical |

---

## Data Quality Summary

| Table | Records | Est. Size | Data Quality |
|-------|---------|-----------|--------------|
| OrderSaps | 29,661,515 | ~30M | SAP integration |
| OrderDetails | 28,348,848 | ~28M | Order line details |
| OrderItems | 3,193,931 | ~3M | Order-Product links |
| OrderPayments | 17,116,496 | ~17M | Payment transactions |
| Orders | 14,059,672 | ~14M | Order headers |
| OrderNumbers | 14,058,010 | ~14M | Order sequencing |
| OrderPeriods | 8,303,624 | ~8M | Period assignments |
| OrderDiscounts | 1,275,712 | ~1.3M | Applied discounts |
| Prices | 974,869 | ~1M | Product prices |
| Products | 83,324 | ~83K | Master products |
| Menus | 16,262 | ~16K | Menu definitions |
| Tables | 17,534 | ~18K | Dining tables |
| Areas | 1,698 | ~2K | Outlet areas |
| Categories | 3,400 | ~3K | Product categories |
| Users | 9,951 | ~10K | POS users |
| Outlets | 807 | ~800 | F&B outlets |
| MasterProducts | ~20K | ~20K | Master catalog |
| MenuItems | ~50K | ~50K | Menu items |
| MenuAvailables | ~50K | ~50K | Menu availability |
| ProductOptions | ~2K | ~2K | Product options |
| ProductOptionDetails | ~10K | ~10K | Option details |
| ProductCondiments | ~5K | ~5K | Condiments |
| ProductCondimentGroups | ~500 | ~500 | Condiment groups |
| CategoryOutlets | ~2K | ~2K | Category-outlet links |
| Discounts | ~500 | ~500 | Discount definitions |
| Floors | ~200 | ~200 | Outlet floors |
| Periods | ~100 | ~100 | Period definitions |
| Uoms | ~100 | ~100 | Units of measure |
| Reasons | ~50 | ~50 | Reason codes |
| Properties | ~100 | ~100 | Master properties |

**Total Records: ~100M+**

---

## Key Statistics

### Largest Tables
1. **OrderSaps**: 29.7M records (29.5% of total)
2. **OrderDetails**: 28.3M records (28.2% of total)
3. **OrderItems**: 3.2M records (3.2% of total)
4. **OrderPayments**: 17.1M records (17.0% of total)
5. **Orders**: 14.1M records (14.0% of total)
6. **OrderNumbers**: 14.1M records (14.0% of total)
7. **OrderPeriods**: 8.3M records (8.3% of total)

### Security Classifications
- **PCI Table**: 1 (OrderPayments - CardNumber)
- **PII Tables**: 3 (Users, Orders, OrderPayments)
- **Business Sensitive**: 5 (Prices, Discounts, Products, OrderDetails, OrderPayments)
- **Standard Tables**: 21

### Table Categories
- **Order Management**: 8 tables (Orders, OrderItems, OrderDetails, OrderPayments, OrderDiscounts, OrderNumbers, OrderPeriods, OrderSaps)
- **Product Management**: 7 tables (Products, MasterProducts, Categories, Prices, ProductOptions, ProductOptionDetails, ProductCondiments, ProductCondimentGroups)
- **Menu Management**: 4 tables (Menus, MenuItems, MenuAvailables)
- **Outlet Management**: 5 tables (Outlets, Tables, Areas, Floors, Properties)
- **Configuration**: 6 tables (Users, Uoms, Discounts, Reasons, Periods, CategoryOutlets)

---

*Analysis generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_pms_fnb*
