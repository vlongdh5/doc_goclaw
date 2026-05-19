-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ops_end_of_day
-- Generated: 2026-05-03
-- Total Relationships: 6

-- ============================================
-- Relationship #1: NightAuditLog.userId -> Users.id
-- Type: external
-- ============================================

-- External FK: Users not in vp_prod_ops_end_of_day - cannot validate

-- ============================================
-- Relationship #2: NightAuditLog.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_end_of_day - cannot validate

-- ============================================
-- Relationship #3: NightAuditLog.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_end_of_day - cannot validate

-- ============================================
-- Relationship #4: BizDate.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_end_of_day - cannot validate

-- ============================================
-- Relationship #5: BizDate.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_end_of_day - cannot validate

-- ============================================
-- Relationship #6: BizDate.PropertyCode -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_end_of_day - cannot validate

