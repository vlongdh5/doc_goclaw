-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_pms_fnb
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'Orders' AS table_name, count(*) AS record_count FROM vp_prod_pms_fnb.Orders
UNION ALL SELECT 'OrderItems', count(*) FROM vp_prod_pms_fnb.OrderItems
UNION ALL SELECT 'OrderDetails', count(*) FROM vp_prod_pms_fnb.OrderDetails
UNION ALL SELECT 'OrderPayments', count(*) FROM vp_prod_pms_fnb.OrderPayments
UNION ALL SELECT 'OrderDiscounts', count(*) FROM vp_prod_pms_fnb.OrderDiscounts
UNION ALL SELECT 'OrderNumbers', count(*) FROM vp_prod_pms_fnb.OrderNumbers
UNION ALL SELECT 'OrderPeriods', count(*) FROM vp_prod_pms_fnb.OrderPeriods
UNION ALL SELECT 'OrderSaps', count(*) FROM vp_prod_pms_fnb.OrderSaps
UNION ALL SELECT 'Products', count(*) FROM vp_prod_pms_fnb.Products
UNION ALL SELECT 'Outlets', count(*) FROM vp_prod_pms_fnb.Outlets
UNION ALL SELECT 'Categories', count(*) FROM vp_prod_pms_fnb.Categories
UNION ALL SELECT 'Prices', count(*) FROM vp_prod_pms_fnb.Prices
UNION ALL SELECT 'Tables', count(*) FROM vp_prod_pms_fnb.Tables
UNION ALL SELECT 'Users', count(*) FROM vp_prod_pms_fnb.Users
UNION ALL SELECT 'Menus', count(*) FROM vp_prod_pms_fnb.Menus
UNION ALL SELECT 'MenuItems', count(*) FROM vp_prod_pms_fnb.MenuItems
UNION ALL SELECT 'MenuAvailables', count(*) FROM vp_prod_pms_fnb.MenuAvailables
UNION ALL SELECT 'Areas', count(*) FROM vp_prod_pms_fnb.Areas
UNION ALL SELECT 'Floors', count(*) FROM vp_prod_pms_fnb.Floors
UNION ALL SELECT 'Discounts', count(*) FROM vp_prod_pms_fnb.Discounts
UNION ALL SELECT 'MasterProducts', count(*) FROM vp_prod_pms_fnb.MasterProducts
UNION ALL SELECT 'ProductOptions', count(*) FROM vp_prod_pms_fnb.ProductOptions
UNION ALL SELECT 'ProductOptionDetails', count(*) FROM vp_prod_pms_fnb.ProductOptionDetails
UNION ALL SELECT 'ProductCondiments', count(*) FROM vp_prod_pms_fnb.ProductCondiments
UNION ALL SELECT 'ProductCondimentGroups', count(*) FROM vp_prod_pms_fnb.ProductCondimentGroups
UNION ALL SELECT 'CategoryOutlets', count(*) FROM vp_prod_pms_fnb.CategoryOutlets
UNION ALL SELECT 'Periods', count(*) FROM vp_prod_pms_fnb.Periods
UNION ALL SELECT 'Uoms', count(*) FROM vp_prod_pms_fnb.Uoms
UNION ALL SELECT 'Reasons', count(*) FROM vp_prod_pms_fnb.Reasons
UNION ALL SELECT 'Properties', count(*) FROM vp_prod_pms_fnb.Properties;

-- ============================================================
-- SECTION 2: ORDER CORE RELATIONSHIPS
-- ============================================================

-- 2.1 OrderItems → Orders
SELECT 'OrderItems → Orders (OrderId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderItems oi LEFT JOIN vp_prod_pms_fnb.Orders o ON oi.OrderId = o.Id WHERE o.Id IS NULL AND oi.OrderId IS NOT NULL;

-- 2.2 OrderItems → Products
SELECT 'OrderItems → Products (ProductId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderItems oi LEFT JOIN vp_prod_pms_fnb.Products p ON oi.ProductId = p.Id WHERE p.Id IS NULL AND oi.ProductId IS NOT NULL;

-- 2.3 OrderDetails → Orders
SELECT 'OrderDetails → Orders (OrderId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderDetails od LEFT JOIN vp_prod_pms_fnb.Orders o ON od.OrderId = o.Id WHERE o.Id IS NULL AND od.OrderId IS NOT NULL;

-- 2.4 OrderDetails → Products
SELECT 'OrderDetails → Products (ProductId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderDetails od LEFT JOIN vp_prod_pms_fnb.Products p ON od.ProductId = p.Id WHERE p.Id IS NULL AND od.ProductId IS NOT NULL;

-- 2.5 OrderDetails → Discounts
SELECT 'OrderDetails → Discounts (DiscountId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderDetails od LEFT JOIN vp_prod_pms_fnb.Discounts d ON od.DiscountId = d.Id WHERE d.Id IS NULL AND od.DiscountId IS NOT NULL;

-- 2.6 OrderPayments → Orders
SELECT 'OrderPayments → Orders (OrderId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderPayments op LEFT JOIN vp_prod_pms_fnb.Orders o ON op.OrderId = o.Id WHERE o.Id IS NULL AND op.OrderId IS NOT NULL;

-- 2.7 OrderPayments → Outlets
SELECT 'OrderPayments → Outlets (OutletId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderPayments op LEFT JOIN vp_prod_pms_fnb.Outlets ou ON op.OutletId = ou.Id WHERE ou.Id IS NULL AND op.OutletId IS NOT NULL;

-- 2.8 OrderDiscounts → Orders
SELECT 'OrderDiscounts → Orders (OrderId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderDiscounts od LEFT JOIN vp_prod_pms_fnb.Orders o ON od.OrderId = o.Id WHERE o.Id IS NULL AND od.OrderId IS NOT NULL;

-- 2.9 OrderDiscounts → Discounts
SELECT 'OrderDiscounts → Discounts (DiscountId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderDiscounts od LEFT JOIN vp_prod_pms_fnb.Discounts d ON od.DiscountId = d.Id WHERE d.Id IS NULL AND od.DiscountId IS NOT NULL;

-- 2.10 OrderSaps → Orders
SELECT 'OrderSaps → Orders (OrderId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderSaps os LEFT JOIN vp_prod_pms_fnb.Orders o ON os.OrderId = o.Id WHERE o.Id IS NULL AND os.OrderId IS NOT NULL;

-- 2.11 OrderNumbers → Orders
SELECT 'OrderNumbers → Orders (OrderId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderNumbers onum LEFT JOIN vp_prod_pms_fnb.Orders o ON onum.OrderId = o.Id WHERE o.Id IS NULL AND onum.OrderId IS NOT NULL;

-- 2.12 OrderPeriods → Orders
SELECT 'OrderPeriods → Orders (OrderId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderPeriods op LEFT JOIN vp_prod_pms_fnb.Orders o ON op.OrderId = o.Id WHERE o.Id IS NULL AND op.OrderId IS NOT NULL;

-- ============================================================
-- SECTION 3: PRODUCT RELATIONSHIPS
-- ============================================================

-- 3.1 Products → Categories
SELECT 'Products → Categories (CategoryId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Products p LEFT JOIN vp_prod_pms_fnb.Categories c ON p.CategoryId = c.Id WHERE c.Id IS NULL AND p.CategoryId IS NOT NULL;

-- 3.2 Products → Outlets
SELECT 'Products → Outlets (OutletId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Products p LEFT JOIN vp_prod_pms_fnb.Outlets o ON p.OutletId = o.Id WHERE o.Id IS NULL AND p.OutletId IS NOT NULL;

-- 3.3 Products → Uoms
SELECT 'Products → Uoms (UomId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Products p LEFT JOIN vp_prod_pms_fnb.Uoms u ON p.UomId = u.Id WHERE u.Id IS NULL AND p.UomId IS NOT NULL;

-- 3.4 Products → MasterProducts
SELECT 'Products → MasterProducts (MasterProductId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Products p LEFT JOIN vp_prod_pms_fnb.MasterProducts mp ON p.MasterProductId = mp.Id WHERE mp.Id IS NULL AND p.MasterProductId IS NOT NULL;

-- ============================================================
-- SECTION 4: MENU RELATIONSHIPS
-- ============================================================

-- 4.1 MenuItems → Menus
SELECT 'MenuItems → Menus (MenuId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.MenuItems mi LEFT JOIN vp_prod_pms_fnb.Menus m ON mi.MenuId = m.Id WHERE m.Id IS NULL AND mi.MenuId IS NOT NULL;

-- 4.2 MenuItems → Products
SELECT 'MenuItems → Products (ProductId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.MenuItems mi LEFT JOIN vp_prod_pms_fnb.Products p ON mi.ProductId = p.Id WHERE p.Id IS NULL AND mi.ProductId IS NOT NULL;

-- 4.3 MenuAvailables → Menus
SELECT 'MenuAvailables → Menus (MenuId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.MenuAvailables ma LEFT JOIN vp_prod_pms_fnb.Menus m ON ma.MenuId = m.Id WHERE m.Id IS NULL AND ma.MenuId IS NOT NULL;

-- 4.4 MenuAvailables → Products
SELECT 'MenuAvailables → Products (ProductId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.MenuAvailables ma LEFT JOIN vp_prod_pms_fnb.Products p ON ma.ProductId = p.Id WHERE p.Id IS NULL AND ma.ProductId IS NOT NULL;

-- ============================================================
-- SECTION 5: OUTLET/LOCATION RELATIONSHIPS
-- ============================================================

-- 5.1 Tables → Outlets
SELECT 'Tables → Outlets (OutletId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Tables t LEFT JOIN vp_prod_pms_fnb.Outlets o ON t.OutletId = o.Id WHERE o.Id IS NULL AND t.OutletId IS NOT NULL;

-- 5.2 Tables → Areas
SELECT 'Tables → Areas (AreaId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Tables t LEFT JOIN vp_prod_pms_fnb.Areas a ON t.AreaId = a.Id WHERE a.Id IS NULL AND t.AreaId IS NOT NULL;

-- 5.3 Tables → Floors
SELECT 'Tables → Floors (FloorId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Tables t LEFT JOIN vp_prod_pms_fnb.Floors f ON t.FloorId = f.Id WHERE f.Id IS NULL AND t.FloorId IS NOT NULL;

-- 5.4 Areas → Outlets
SELECT 'Areas → Outlets (OutletId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Areas a LEFT JOIN vp_prod_pms_fnb.Outlets o ON a.OutletId = o.Id WHERE o.Id IS NULL AND a.OutletId IS NOT NULL;

-- 5.5 Floors → Outlets
SELECT 'Floors → Outlets (OutletId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Floors f LEFT JOIN vp_prod_pms_fnb.Outlets o ON f.OutletId = o.Id WHERE o.Id IS NULL AND f.OutletId IS NOT NULL;

-- ============================================================
-- SECTION 6: PRICING RELATIONSHIPS
-- ============================================================

-- 6.1 Prices → Products
SELECT 'Prices → Products (ProductId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Prices p LEFT JOIN vp_prod_pms_fnb.Products pr ON p.ProductId = pr.Id WHERE pr.Id IS NULL AND p.ProductId IS NOT NULL;

-- 6.2 Prices → Outlets
SELECT 'Prices → Outlets (OutletId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Prices p LEFT JOIN vp_prod_pms_fnb.Outlets o ON p.OutletId = o.Id WHERE o.Id IS NULL AND p.OutletId IS NOT NULL;

-- ============================================================
-- SECTION 7: PRODUCT OPTION RELATIONSHIPS
-- ============================================================

-- 7.1 ProductOptions → Products
SELECT 'ProductOptions → Products (ProductId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.ProductOptions po LEFT JOIN vp_prod_pms_fnb.Products p ON po.ProductId = p.Id WHERE p.Id IS NULL AND po.ProductId IS NOT NULL;

-- 7.2 ProductOptionDetails → ProductOptions
SELECT 'ProductOptionDetails → ProductOptions (ProductOptionId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.ProductOptionDetails pod LEFT JOIN vp_prod_pms_fnb.ProductOptions po ON pod.ProductOptionId = po.Id WHERE po.Id IS NULL AND pod.ProductOptionId IS NOT NULL;

-- 7.3 ProductCondiments → Products
SELECT 'ProductCondiments → Products (ProductId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.ProductCondiments pc LEFT JOIN vp_prod_pms_fnb.Products p ON pc.ProductId = p.Id WHERE p.Id IS NULL AND pc.ProductId IS NOT NULL;

-- 7.4 ProductCondiments → ProductCondimentGroups
SELECT 'ProductCondiments → ProductCondimentGroups (CondimentGroupId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.ProductCondiments pc LEFT JOIN vp_prod_pms_fnb.ProductCondimentGroups pcg ON pc.CondimentGroupId = pcg.Id WHERE pcg.Id IS NULL AND pc.CondimentGroupId IS NOT NULL;

-- ============================================================
-- SECTION 8: CATEGORY/OUTLET RELATIONSHIPS
-- ============================================================

-- 8.1 CategoryOutlets → Categories
SELECT 'CategoryOutlets → Categories (CategoryId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.CategoryOutlets co LEFT JOIN vp_prod_pms_fnb.Categories c ON co.CategoryId = c.Id WHERE c.Id IS NULL AND co.CategoryId IS NOT NULL;

-- 8.2 CategoryOutlets → Outlets
SELECT 'CategoryOutlets → Outlets (OutletId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.CategoryOutlets co LEFT JOIN vp_prod_pms_fnb.Outlets o ON co.OutletId = o.Id WHERE o.Id IS NULL AND co.OutletId IS NOT NULL;

-- ============================================================
-- SECTION 9: SELF-REFERENTIAL RELATIONSHIPS
-- ============================================================

-- 9.1 Outlets → Outlets (ParentId)
SELECT 'Outlets → Outlets (ParentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Outlets o LEFT JOIN vp_prod_pms_fnb.Outlets parent ON o.ParentId = parent.Id WHERE parent.Id IS NULL AND o.ParentId IS NOT NULL;

-- 9.2 Categories → Categories (ParentId)
SELECT 'Categories → Categories (ParentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Categories c LEFT JOIN vp_prod_pms_fnb.Categories parent ON c.ParentId = parent.Id WHERE parent.Id IS NULL AND c.ParentId IS NOT NULL;

-- 9.3 Properties → Properties (ParentId)
SELECT 'Properties → Properties (ParentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Properties p LEFT JOIN vp_prod_pms_fnb.Properties parent ON p.ParentId = parent.Id WHERE parent.Id IS NULL AND p.ParentId IS NOT NULL;

-- ============================================================
-- SECTION 10: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 10.1 Orders → pro_hotel (PropertyId)
SELECT 'Orders → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Orders o LEFT JOIN vp_prod_pms_property.pro_hotel h ON o.PropertyId = h.id WHERE h.id IS NULL AND o.PropertyId IS NOT NULL;

-- 10.2 Orders → Reservation (ReservationId)
SELECT 'Orders → Reservation (ReservationId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Orders o LEFT JOIN vp_prod_ops_front_office.Reservation r ON o.ReservationId = r.Id WHERE r.Id IS NULL AND o.ReservationId IS NOT NULL;

-- 10.3 OrderPayments → pro_hotel (PropertyId)
SELECT 'OrderPayments → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderPayments op LEFT JOIN vp_prod_pms_property.pro_hotel h ON op.PropertyId = h.id WHERE h.id IS NULL AND op.PropertyId IS NOT NULL;

-- 10.4 Outlets → pro_hotel (PropertyId)
SELECT 'Outlets → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Outlets o LEFT JOIN vp_prod_pms_property.pro_hotel h ON o.PropertyId = h.id WHERE h.id IS NULL AND o.PropertyId IS NOT NULL;

-- 10.5 Products → pro_hotel (PropertyId)
SELECT 'Products → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Products p LEFT JOIN vp_prod_pms_property.pro_hotel h ON p.PropertyId = h.id WHERE h.id IS NULL AND p.PropertyId IS NOT NULL;

-- 10.6 Users → pro_hotel (PropertyId)
SELECT 'Users → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.Users u LEFT JOIN vp_prod_pms_property.pro_hotel h ON u.PropertyId = h.id WHERE h.id IS NULL AND u.PropertyId IS NOT NULL;

-- 10.7 OrderSaps → pro_hotel (PropertyId)
SELECT 'OrderSaps → pro_hotel (PropertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderSaps os LEFT JOIN vp_prod_pms_property.pro_hotel h ON os.PropertyId = h.id WHERE h.id IS NULL AND os.PropertyId IS NOT NULL;

-- 10.8 OrderPeriods → pro_period (PeriodId)
SELECT 'OrderPeriods → pro_period (PeriodId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_fnb.OrderPeriods op LEFT JOIN vp_prod_pms_property.pro_period pp ON op.PeriodId = pp.id WHERE pp.id IS NULL AND op.PeriodId IS NOT NULL;

-- ============================================================
-- SECTION 11: DATA QUALITY CHECKS
-- ============================================================

-- 11.1 Orders status distribution
SELECT OrderStatus, count(*) AS count FROM vp_prod_pms_fnb.Orders GROUP BY OrderStatus ORDER BY count DESC;

-- 11.2 Orders date range
SELECT 'Orders DateRange' AS metric, min(CreatedAt) AS min_date, max(CreatedAt) AS max_date, dateDiff('day', min_date, max_date) AS days_span FROM vp_prod_pms_fnb.Orders;

-- 11.3 Products by Category
SELECT CategoryId, count(*) AS product_count FROM vp_prod_pms_fnb.Products GROUP BY CategoryId ORDER BY product_count DESC LIMIT 20;

-- 11.4 Outlets by Property
SELECT PropertyId, count(*) AS outlet_count FROM vp_prod_pms_fnb.Outlets GROUP BY PropertyId ORDER BY outlet_count DESC LIMIT 20;

-- 11.5 Tables by Outlet
SELECT OutletId, count(*) AS table_count FROM vp_prod_pms_fnb.Tables GROUP BY OutletId ORDER BY table_count DESC LIMIT 20;

-- 11.6 Menus count
SELECT count(*) AS total_menus FROM vp_prod_pms_fnb.Menus;

-- 11.7 Discounts count
SELECT count(*) AS total_discounts FROM vp_prod_pms_fnb.Discounts;

-- 11.8 Users by Property
SELECT PropertyId, count(*) AS user_count FROM vp_prod_pms_fnb.Users GROUP BY PropertyId ORDER BY user_count DESC LIMIT 20;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
