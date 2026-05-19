-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_pms_fnb
-- Generated: 2026-05-03
-- Total Relationships: 127

-- ============================================
-- Relationship #1: OrderDetails.RootId -> OrderDetails.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.RootId -> OrderDetails.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.RootId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.OrderDetails t ON s.RootId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #2: OrderDetails.ParentId -> OrderDetails.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.ParentId -> OrderDetails.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ParentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.OrderDetails t ON s.ParentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #3: OrderDetails.OrderId -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.OrderId -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OrderId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.OrderId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #4: OrderDetails.MenuItemId -> Menuitem.id
-- Type: external
-- ============================================

-- External FK: Menuitem not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #5: OrderDetails.ItemId -> Items.id
-- Type: external
-- ============================================

-- External FK: Items not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #6: OrderDetails.ItemCategoryId -> Itemcategory.id
-- Type: external
-- ============================================

-- External FK: Itemcategory not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #7: OrderDetails.ItemCode -> Items.id
-- Type: external
-- ============================================

-- External FK: Items not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #8: OrderDetails.ItemTransctionCode -> Itemtransction.code
-- Type: external
-- ============================================

-- External FK: Itemtransction not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #9: OrderDetails.MenuId -> Menus.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.MenuId -> Menus.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.MenuId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Menus t ON s.MenuId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #10: OrderDetails.UomId -> Uoms.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.UomId -> Uoms.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.UomId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Uoms t ON s.UomId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #11: OrderDetails.UomCode -> Uoms.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.UomCode -> Uoms.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.UomCode IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Uoms t ON s.UomCode = t.id
LIMIT 1000;

-- ============================================
-- Relationship #12: OrderDetails.DiscountNote -> Discounts.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.DiscountNote -> Discounts.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.DiscountNote IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Discounts t ON s.DiscountNote = t.id
LIMIT 1000;

-- ============================================
-- Relationship #13: OrderDetails.TransactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #14: OrderDetails.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #15: OrderDetails.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #16: OrderDetails.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #17: OrderDetails.ComboId -> Products.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.ComboId -> Products.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ComboId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Products t ON s.ComboId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #18: OrderDetails.ComboCode -> Products.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.ComboCode -> Products.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ComboCode IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Products t ON s.ComboCode = t.id
LIMIT 1000;

-- ============================================
-- Relationship #19: OrderDetails.ComboCodeString -> Products.id
-- Type: internal
-- ============================================

SELECT 
    'OrderDetails.ComboCodeString -> Products.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ComboCodeString IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderDetails s
LEFT JOIN vp_prod_pms_fnb.Products t ON s.ComboCodeString = t.id
LIMIT 1000;

-- ============================================
-- Relationship #20: OrderDetails.CondimentCode -> Condiment.code
-- Type: external
-- ============================================

-- External FK: Condiment not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #21: OrderDetails.IsCondimentNoPrice -> Iscondiment.number
-- Type: external
-- ============================================

-- External FK: Iscondiment not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #22: OrderDetails.PrinterIds -> Printers.id
-- Type: external
-- ============================================

-- External FK: Printers not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #23: OrderDetails.TicketCode -> Ticket.code
-- Type: external
-- ============================================

-- External FK: Ticket not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #24: OrderDetails.ClientId -> Client.id
-- Type: external
-- ============================================

-- External FK: Client not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #25: OrderNumbers.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'OrderNumbers.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderNumbers s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #26: OrderNumbers.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'OrderNumbers.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderNumbers s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #27: OrderNumbers.OutletCheckCode -> Outletcheck.code
-- Type: external
-- ============================================

-- External FK: Outletcheck not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #28: OrderNumbers.OrderId -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'OrderNumbers.OrderId -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OrderId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderNumbers s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.OrderId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #29: OrderNumbers.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #30: ProductCondimentGroups.IsNoPrice -> Is.number
-- Type: external
-- ============================================

-- External FK: Is not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #31: ProductCondimentGroups.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'ProductCondimentGroups.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.ProductCondimentGroups s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #32: ProductCondimentGroups.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #33: Tables.AreaId -> Areas.id
-- Type: internal
-- ============================================

SELECT 
    'Tables.AreaId -> Areas.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.AreaId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Tables s
LEFT JOIN vp_prod_pms_fnb.Areas t ON s.AreaId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #34: Tables.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'Tables.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Tables s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #35: Tables.TableTypeId -> Tabletype.id
-- Type: external
-- ============================================

-- External FK: Tabletype not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #36: Tables.SessionId -> Session.id
-- Type: external
-- ============================================

-- External FK: Session not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #37: Tables.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #38: Orders.RootId -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'Orders.RootId -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.RootId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Orders s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.RootId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #39: Orders.ParentId -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'Orders.ParentId -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ParentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Orders s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.ParentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #40: Orders.OrderCode -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'Orders.OrderCode -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OrderCode IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Orders s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.OrderCode = t.id
LIMIT 1000;

-- ============================================
-- Relationship #41: Orders.RoomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #42: Orders.ReservationId -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #43: Orders.ProfileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #44: Orders.StaffId -> Users.id
-- Type: internal
-- ============================================

SELECT 
    'Orders.StaffId -> Users.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.StaffId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Orders s
LEFT JOIN vp_prod_pms_fnb.Users t ON s.StaffId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #45: Orders.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'Orders.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Orders s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #46: Orders.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'Orders.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Orders s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #47: Orders.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #48: Orders.PosCode -> POSDevices.id
-- Type: external
-- ============================================

-- External FK: POSDevices not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #49: Orders.PrinterId -> Printers.id
-- Type: external
-- ============================================

-- External FK: Printers not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #50: Orders.DiscountNote -> Discounts.id
-- Type: internal
-- ============================================

SELECT 
    'Orders.DiscountNote -> Discounts.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.DiscountNote IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Orders s
LEFT JOIN vp_prod_pms_fnb.Discounts t ON s.DiscountNote = t.id
LIMIT 1000;

-- ============================================
-- Relationship #51: Orders.VinIdRedeemedInvoice -> Vin.id
-- Type: external
-- ============================================

-- External FK: Vin not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #52: Orders.VinIdAccumulatedInvoice -> Vin.id
-- Type: external
-- ============================================

-- External FK: Vin not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #53: Orders.VinIdCardNumber -> Vin.id
-- Type: external
-- ============================================

-- External FK: Vin not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #54: Orders.VinIdCardName -> Vin.id
-- Type: external
-- ============================================

-- External FK: Vin not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #55: Orders.Vin3sUserId -> Vin3suser.id
-- Type: external
-- ============================================

-- External FK: Vin3suser not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #56: Orders.LoyaltyProvider -> Loyaltyprov.id
-- Type: external
-- ============================================

-- External FK: Loyaltyprov not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #57: Products.MasterProductId -> Masterproduct.id
-- Type: external
-- ============================================

-- External FK: Masterproduct not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #58: Products.CategoryId -> Categories.id
-- Type: internal
-- ============================================

SELECT 
    'Products.CategoryId -> Categories.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.CategoryId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Products s
LEFT JOIN vp_prod_pms_fnb.Categories t ON s.CategoryId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #59: Products.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'Products.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Products s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #60: Products.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'Products.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Products s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #61: Products.UomId -> Uoms.id
-- Type: internal
-- ============================================

SELECT 
    'Products.UomId -> Uoms.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.UomId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Products s
LEFT JOIN vp_prod_pms_fnb.Uoms t ON s.UomId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #62: Products.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #63: OrderItems.OrderId -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'OrderItems.OrderId -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OrderId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderItems s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.OrderId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #64: OrderItems.ItemId -> Items.id
-- Type: external
-- ============================================

-- External FK: Items not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #65: OrderItems.SessionId -> Session.id
-- Type: external
-- ============================================

-- External FK: Session not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #66: OrderItems.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #67: OrderPeriods.OrderId -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPeriods.OrderId -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OrderId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPeriods s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.OrderId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #68: OrderPeriods.PeriodId -> Periods.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPeriods.PeriodId -> Periods.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PeriodId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPeriods s
LEFT JOIN vp_prod_pms_fnb.Periods t ON s.PeriodId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #69: OrderPeriods.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPeriods.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPeriods s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #70: OrderPeriods.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPeriods.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPeriods s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #71: OrderPeriods.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #72: Outlets.CheckCode -> Check.code
-- Type: external
-- ============================================

-- External FK: Check not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #73: Outlets.ReferenceId -> Reference.id
-- Type: external
-- ============================================

-- External FK: Reference not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #74: Outlets.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'Outlets.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Outlets s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #75: Outlets.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #76: Users.RefUserId -> Refuser.id
-- Type: external
-- ============================================

-- External FK: Refuser not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #77: Users.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'Users.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Users s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #78: Users.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #79: OrderPayments.OrderId -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPayments.OrderId -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OrderId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPayments s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.OrderId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #80: OrderPayments.TypeCardId -> Typecard.id
-- Type: external
-- ============================================

-- External FK: Typecard not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #81: OrderPayments.CardId -> Card.id
-- Type: external
-- ============================================

-- External FK: Card not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #82: OrderPayments.AuthorizationCode -> Authorization.code
-- Type: external
-- ============================================

-- External FK: Authorization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #83: OrderPayments.ProfileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #84: OrderPayments.RoomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #85: OrderPayments.ReservationId -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #86: OrderPayments.FolioNo -> Folio.id
-- Type: external
-- ============================================

-- External FK: Folio not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #87: OrderPayments.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPayments.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPayments s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #88: OrderPayments.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPayments.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPayments s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #89: OrderPayments.StaffId -> Users.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPayments.StaffId -> Users.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.StaffId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPayments s
LEFT JOIN vp_prod_pms_fnb.Users t ON s.StaffId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #90: OrderPayments.CrossPostingPropertyId -> Crosspostingproperty.id
-- Type: external
-- ============================================

-- External FK: Crosspostingproperty not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #91: OrderPayments.TransactionId -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #92: OrderPayments.PaymentAppCode -> Paymentapp.code
-- Type: external
-- ============================================

-- External FK: Paymentapp not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #93: OrderPayments.QrTransactionId -> Qrtransaction.id
-- Type: external
-- ============================================

-- External FK: Qrtransaction not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #94: OrderPayments.ARId -> AccountsReceivable.id
-- Type: external
-- ============================================

-- External FK: AccountsReceivable not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #95: OrderPayments.ARCode -> AccountsReceivable.id
-- Type: external
-- ============================================

-- External FK: AccountsReceivable not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #96: OrderPayments.AccountCode -> Account.code
-- Type: external
-- ============================================

-- External FK: Account not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #97: OrderPayments.TaxCode -> Tax.code
-- Type: external
-- ============================================

-- External FK: Tax not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #98: OrderPayments.InvoiceNo -> Invoice.id
-- Type: external
-- ============================================

-- External FK: Invoice not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #99: OrderPayments.EmployeeCode -> Employee.code
-- Type: external
-- ============================================

-- External FK: Employee not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #100: OrderPayments.ComboCode -> Products.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPayments.ComboCode -> Products.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ComboCode IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPayments s
LEFT JOIN vp_prod_pms_fnb.Products t ON s.ComboCode = t.id
LIMIT 1000;

-- ============================================
-- Relationship #101: OrderPayments.TicketCode -> Ticket.code
-- Type: external
-- ============================================

-- External FK: Ticket not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #102: OrderPayments.TicketId -> Ticket.id
-- Type: external
-- ============================================

-- External FK: Ticket not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #103: OrderPayments.ComboCodeString -> Products.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPayments.ComboCodeString -> Products.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ComboCodeString IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPayments s
LEFT JOIN vp_prod_pms_fnb.Products t ON s.ComboCodeString = t.id
LIMIT 1000;

-- ============================================
-- Relationship #104: OrderPayments.ProfileNo -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #105: OrderPayments.OriginalProfileId -> Originalprofile.id
-- Type: external
-- ============================================

-- External FK: Originalprofile not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #106: OrderPayments.OriginalRoomId -> Originalroom.id
-- Type: external
-- ============================================

-- External FK: Originalroom not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #107: OrderPayments.OriginalReservationId -> Originalreservation.id
-- Type: external
-- ============================================

-- External FK: Originalreservation not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #108: OrderPayments.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #109: OrderPayments.SourceCode -> Source.id
-- Type: external
-- ============================================

-- External FK: Source not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #110: OrderPayments.MarketCode -> Market.id
-- Type: external
-- ============================================

-- External FK: Market not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #111: OrderPayments.UserId -> Users.id
-- Type: internal
-- ============================================

SELECT 
    'OrderPayments.UserId -> Users.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.UserId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderPayments s
LEFT JOIN vp_prod_pms_fnb.Users t ON s.UserId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #112: OrderSaps.OrderId -> Orders.id
-- Type: internal
-- ============================================

SELECT 
    'OrderSaps.OrderId -> Orders.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OrderId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderSaps s
LEFT JOIN vp_prod_pms_fnb.Orders t ON s.OrderId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #113: OrderSaps.OrderItemId -> Orderitem.id
-- Type: external
-- ============================================

-- External FK: Orderitem not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #114: OrderSaps.OrderDetailId -> Orderdetail.id
-- Type: external
-- ============================================

-- External FK: Orderdetail not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #115: OrderSaps.LocationCode -> Location.code
-- Type: external
-- ============================================

-- External FK: Location not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #116: OrderSaps.PropertyId -> Properties.id
-- Type: internal
-- ============================================

SELECT 
    'OrderSaps.PropertyId -> Properties.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.PropertyId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderSaps s
LEFT JOIN vp_prod_pms_fnb.Properties t ON s.PropertyId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #117: OrderSaps.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'OrderSaps.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderSaps s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #118: OrderSaps.ItemCode -> Items.id
-- Type: external
-- ============================================

-- External FK: Items not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #119: OrderSaps.CheckNo -> Check.number
-- Type: external
-- ============================================

-- External FK: Check not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #120: OrderSaps.UomCode -> Uoms.id
-- Type: internal
-- ============================================

SELECT 
    'OrderSaps.UomCode -> Uoms.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.UomCode IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.OrderSaps s
LEFT JOIN vp_prod_pms_fnb.Uoms t ON s.UomCode = t.id
LIMIT 1000;

-- ============================================
-- Relationship #121: OrderSaps.CondimentCode -> Condiment.code
-- Type: external
-- ============================================

-- External FK: Condiment not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #122: OrderSaps.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #123: Periods.OutletId -> Outlets.id
-- Type: internal
-- ============================================

SELECT 
    'Periods.OutletId -> Outlets.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.OutletId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_fnb.Periods s
LEFT JOIN vp_prod_pms_fnb.Outlets t ON s.OutletId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #124: Periods.TransactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #125: Periods.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #126: Prices.ItemId -> Items.id
-- Type: external
-- ============================================

-- External FK: Items not in vp_prod_pms_fnb - cannot validate

-- ============================================
-- Relationship #127: Prices.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_fnb - cannot validate

