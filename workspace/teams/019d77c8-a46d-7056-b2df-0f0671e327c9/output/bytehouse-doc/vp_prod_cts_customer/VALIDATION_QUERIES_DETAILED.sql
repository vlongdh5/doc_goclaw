-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_cts_customer
-- Generated: 2026-05-03
-- Total Relationships: 9

-- ============================================
-- Relationship #1: user.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_cts_customer - cannot validate

-- ============================================
-- Relationship #2: user.phoneCode -> Phone.code
-- Type: external
-- ============================================

-- External FK: Phone not in vp_prod_cts_customer - cannot validate

-- ============================================
-- Relationship #3: user.zipCode -> Zip.code
-- Type: external
-- ============================================

-- External FK: Zip not in vp_prod_cts_customer - cannot validate

-- ============================================
-- Relationship #4: user.guestId -> Guest.id
-- Type: external
-- ============================================

-- External FK: Guest not in vp_prod_cts_customer - cannot validate

-- ============================================
-- Relationship #5: cts_organization.userId -> Users.id
-- Type: external
-- ============================================

-- External FK: Users not in vp_prod_cts_customer - cannot validate

-- ============================================
-- Relationship #6: cts_organization.countryId -> Country.id
-- Type: external
-- ============================================

-- External FK: Country not in vp_prod_cts_customer - cannot validate

-- ============================================
-- Relationship #7: cts_organization.countryStateId -> Countrystate.id
-- Type: external
-- ============================================

-- External FK: Countrystate not in vp_prod_cts_customer - cannot validate

-- ============================================
-- Relationship #8: cts_organization.provider -> Prov.id
-- Type: external
-- ============================================

-- External FK: Prov not in vp_prod_cts_customer - cannot validate

-- ============================================
-- Relationship #9: cts_organization.domainId -> Domain.id
-- Type: external
-- ============================================

-- External FK: Domain not in vp_prod_cts_customer - cannot validate

