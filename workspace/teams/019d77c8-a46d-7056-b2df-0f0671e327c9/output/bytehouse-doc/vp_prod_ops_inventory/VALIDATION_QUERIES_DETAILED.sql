-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ops_inventory
-- Generated: 2026-05-03
-- Total Relationships: 50

-- ============================================
-- Relationship #1: Warehouses.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #2: Warehouses.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #3: Warehouses.TaxNo -> Tax.number
-- Type: external
-- ============================================

-- External FK: Tax not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #4: Warehouses.FaxNo -> Fax.number
-- Type: external
-- ============================================

-- External FK: Fax not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #5: Warehouses.DepartmentId -> department.id
-- Type: external
-- ============================================

-- External FK: department not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #6: Uoms.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #7: Uoms.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #8: Uoms.DepartmentId -> department.id
-- Type: external
-- ============================================

-- External FK: department not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #9: Uoms.WarehouseId -> Warehouses.id
-- Type: internal
-- ============================================

SELECT 
    'Uoms.WarehouseId -> Warehouses.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.WarehouseId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.Uoms s
LEFT JOIN vp_prod_ops_inventory.Warehouses t ON s.WarehouseId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #10: TransactionDetails.TransactionId -> Transactions.id
-- Type: internal
-- ============================================

SELECT 
    'TransactionDetails.TransactionId -> Transactions.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.TransactionId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.TransactionDetails s
LEFT JOIN vp_prod_ops_inventory.Transactions t ON s.TransactionId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #11: TransactionDetails.ItemId -> Items.id
-- Type: internal
-- ============================================

SELECT 
    'TransactionDetails.ItemId -> Items.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ItemId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.TransactionDetails s
LEFT JOIN vp_prod_ops_inventory.Items t ON s.ItemId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #12: TransactionDetails.UomId -> Uoms.id
-- Type: internal
-- ============================================

SELECT 
    'TransactionDetails.UomId -> Uoms.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.UomId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.TransactionDetails s
LEFT JOIN vp_prod_ops_inventory.Uoms t ON s.UomId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #13: TransactionDetails.TaxId -> Tax.id
-- Type: external
-- ============================================

-- External FK: Tax not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #14: Transactions.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #15: Transactions.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #16: Transactions.FromWarehouseId -> Fromwarehouse.id
-- Type: external
-- ============================================

-- External FK: Fromwarehouse not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #17: Transactions.ToWarehouseId -> Towarehouse.id
-- Type: external
-- ============================================

-- External FK: Towarehouse not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #18: Transactions.SupplierId -> Supplier.id
-- Type: external
-- ============================================

-- External FK: Supplier not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #19: Transactions.ToOrganizationId -> Toorganization.id
-- Type: external
-- ============================================

-- External FK: Toorganization not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #20: Transactions.ToPropertyId -> Toproperty.id
-- Type: external
-- ============================================

-- External FK: Toproperty not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #21: Transactions.FullPaid -> Fullpa.id
-- Type: external
-- ============================================

-- External FK: Fullpa not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #22: Transactions.OfflineCode -> Offline.code
-- Type: external
-- ============================================

-- External FK: Offline not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #23: Transactions.RefTransactionId -> Reftransaction.id
-- Type: external
-- ============================================

-- External FK: Reftransaction not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #24: Transactions.RefReservationId -> Refreservation.id
-- Type: external
-- ============================================

-- External FK: Refreservation not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #25: Transactions.OrderUserId -> Orderuser.id
-- Type: external
-- ============================================

-- External FK: Orderuser not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #26: ItemStocks.WarehouseId -> Warehouses.id
-- Type: internal
-- ============================================

SELECT 
    'ItemStocks.WarehouseId -> Warehouses.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.WarehouseId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.ItemStocks s
LEFT JOIN vp_prod_ops_inventory.Warehouses t ON s.WarehouseId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #27: ItemStocks.ItemId -> Items.id
-- Type: internal
-- ============================================

SELECT 
    'ItemStocks.ItemId -> Items.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ItemId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.ItemStocks s
LEFT JOIN vp_prod_ops_inventory.Items t ON s.ItemId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #28: RunnerPreOrderEnriches.TransactionId -> Transactions.id
-- Type: internal
-- ============================================

SELECT 
    'RunnerPreOrderEnriches.TransactionId -> Transactions.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.TransactionId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.RunnerPreOrderEnriches s
LEFT JOIN vp_prod_ops_inventory.Transactions t ON s.TransactionId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #29: RunnerPreOrderEnriches.TaskId -> task.id
-- Type: external
-- ============================================

-- External FK: task not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #30: RunnerPreOrderEnriches.TaskCode -> task.id
-- Type: external
-- ============================================

-- External FK: task not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #31: RunnerPreOrderEnriches.GroupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #32: RunnerPreOrderEnriches.GroupCode -> Group.code
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #33: RunnerPreOrderEnriches.ReservationId -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #34: RunnerPreOrderEnriches.ReservationCode -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #35: Categories.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #36: Categories.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #37: Categories.DepartmentId -> department.id
-- Type: external
-- ============================================

-- External FK: department not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #38: Categories.WarehouseId -> Warehouses.id
-- Type: internal
-- ============================================

SELECT 
    'Categories.WarehouseId -> Warehouses.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.WarehouseId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.Categories s
LEFT JOIN vp_prod_ops_inventory.Warehouses t ON s.WarehouseId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #39: Categories.ParentId -> Categories.id
-- Type: internal
-- ============================================

SELECT 
    'Categories.ParentId -> Categories.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ParentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.Categories s
LEFT JOIN vp_prod_ops_inventory.Categories t ON s.ParentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #40: UsersSync.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #41: ItemCategories.ItemId -> Items.id
-- Type: internal
-- ============================================

SELECT 
    'ItemCategories.ItemId -> Items.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ItemId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.ItemCategories s
LEFT JOIN vp_prod_ops_inventory.Items t ON s.ItemId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #42: ItemCategories.CategoryId -> Categories.id
-- Type: internal
-- ============================================

SELECT 
    'ItemCategories.CategoryId -> Categories.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.CategoryId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.ItemCategories s
LEFT JOIN vp_prod_ops_inventory.Categories t ON s.CategoryId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #43: RunnerPreOrderRawDetails.TransactionId -> Transactions.id
-- Type: internal
-- ============================================

SELECT 
    'RunnerPreOrderRawDetails.TransactionId -> Transactions.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.TransactionId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails s
LEFT JOIN vp_prod_ops_inventory.Transactions t ON s.TransactionId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #44: RunnerPreOrderRawDetails.ItemId -> Items.id
-- Type: internal
-- ============================================

SELECT 
    'RunnerPreOrderRawDetails.ItemId -> Items.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ItemId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails s
LEFT JOIN vp_prod_ops_inventory.Items t ON s.ItemId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #45: RunnerPreOrderRawDetails.UomId -> Uoms.id
-- Type: internal
-- ============================================

SELECT 
    'RunnerPreOrderRawDetails.UomId -> Uoms.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.UomId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails s
LEFT JOIN vp_prod_ops_inventory.Uoms t ON s.UomId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #46: Items.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #47: Items.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #48: Items.DepartmentId -> department.id
-- Type: external
-- ============================================

-- External FK: department not in vp_prod_ops_inventory - cannot validate

-- ============================================
-- Relationship #49: Items.WarehouseId -> Warehouses.id
-- Type: internal
-- ============================================

SELECT 
    'Items.WarehouseId -> Warehouses.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.WarehouseId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_inventory.Items s
LEFT JOIN vp_prod_ops_inventory.Warehouses t ON s.WarehouseId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #50: Items.TaxId -> Tax.id
-- Type: external
-- ============================================

-- External FK: Tax not in vp_prod_ops_inventory - cannot validate

