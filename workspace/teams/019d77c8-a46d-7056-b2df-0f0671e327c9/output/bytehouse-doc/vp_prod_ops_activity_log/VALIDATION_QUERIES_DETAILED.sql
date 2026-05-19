-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ops_activity_log
-- Generated: 2026-05-03
-- Total Relationships: 5

-- ============================================
-- Relationship #1: activity_type.activity_group_id -> Activity_group_.id
-- Type: external
-- ============================================

-- External FK: Activity_group_ not in vp_prod_ops_activity_log - cannot validate

-- ============================================
-- Relationship #2: activity_log.activity_group_id -> Activity_group_.id
-- Type: external
-- ============================================

-- External FK: Activity_group_ not in vp_prod_ops_activity_log - cannot validate

-- ============================================
-- Relationship #3: activity_log.activity_type_id -> Activity_type_.id
-- Type: external
-- ============================================

-- External FK: Activity_type_ not in vp_prod_ops_activity_log - cannot validate

-- ============================================
-- Relationship #4: activity_log.organization_id -> Organization_.id
-- Type: external
-- ============================================

-- External FK: Organization_ not in vp_prod_ops_activity_log - cannot validate

-- ============================================
-- Relationship #5: activity_log.property_id -> Property_.id
-- Type: external
-- ============================================

-- External FK: Property_ not in vp_prod_ops_activity_log - cannot validate

