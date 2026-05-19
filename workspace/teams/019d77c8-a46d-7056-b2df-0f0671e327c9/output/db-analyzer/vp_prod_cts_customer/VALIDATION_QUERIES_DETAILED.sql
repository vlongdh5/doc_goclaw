-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_cts_customer
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'user' AS table_name, count(*) AS record_count FROM vp_prod_cts_customer.user
UNION ALL
SELECT 'cts_organization', count(*) FROM vp_prod_cts_customer.cts_organization;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 user.organizationId → cts_organization.id
-- Purpose: Validate all users reference valid organizations
-- Expected: 2,258 rows (orphaned users)
SELECT 
    'user → cts_organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_cts_customer.user u
LEFT JOIN vp_prod_cts_customer.cts_organization o ON u.organizationId = o.id
WHERE o.id IS NULL AND u.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 cts_organization.userId → user.id
-- Purpose: Validate organization admin users exist
SELECT 
    'cts_organization → user (userId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_cts_customer.cts_organization o
LEFT JOIN vp_prod_cts_customer.user u ON o.userId = u.id
WHERE u.id IS NULL AND o.userId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 user → Profile (guestId)
-- Purpose: Validate guest profile references
SELECT 
    'user → Profile (guestId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_cts_customer.user u
LEFT JOIN vp_prod_ops_pms_profile.Profile p ON u.guestId = p.id
WHERE p.id IS NULL AND u.guestId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: DATA QUALITY CHECKS
-- ============================================================

-- 4.1 user ID uniqueness
SELECT 
    'user ID Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT id, count(*) AS cnt
    FROM vp_prod_cts_customer.user
    GROUP BY id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.2 user active valid values
SELECT 
    'user Active Values' AS check_name,
    active,
    count(*) AS count
FROM vp_prod_cts_customer.user
WHERE active IS NOT NULL
  AND active NOT IN (0, 1)
GROUP BY active;

-- 4.3 user isEmailVerify valid values
SELECT 
    'user isEmailVerify Values' AS check_name,
    isEmailVerify,
    count(*) AS count
FROM vp_prod_cts_customer.user
WHERE isEmailVerify IS NOT NULL
  AND isEmailVerify NOT IN (0, 1)
GROUP BY isEmailVerify;

-- 4.4 cts_organization status valid values
SELECT 
    'cts_organization Status Values' AS check_name,
    status,
    count(*) AS count
FROM vp_prod_cts_customer.cts_organization
WHERE status IS NOT NULL
  AND status NOT IN (0, 1)
GROUP BY status;

-- 4.5 cts_organization isDeleted valid values
SELECT 
    'cts_organization isDeleted Values' AS check_name,
    isDeleted,
    count(*) AS count
FROM vp_prod_cts_customer.cts_organization
WHERE isDeleted IS NOT NULL
  AND isDeleted NOT IN (0, 1)
GROUP BY isDeleted;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 user email NULL rate
SELECT 
    'user Email NULL' AS check_name,
    countIf(email IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_cts_customer.user;

-- 5.2 user firstname NULL rate
SELECT 
    'user Firstname NULL' AS check_name,
    countIf(firstname IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_cts_customer.user;

-- 5.3 user lastname NULL rate
SELECT 
    'user Lastname NULL' AS check_name,
    countIf(lastname IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_cts_customer.user;

-- 5.4 user phone NULL rate
SELECT 
    'user Phone NULL' AS check_name,
    countIf(phone IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_cts_customer.user;

-- 5.5 user dob NULL rate
SELECT 
    'user DOB NULL' AS check_name,
    countIf(dob IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_cts_customer.user;

-- 5.6 cts_organization email NULL rate
SELECT 
    'cts_organization Email NULL' AS check_name,
    countIf(email IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_cts_customer.cts_organization;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 user by active status
SELECT 
    active,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_cts_customer.user
GROUP BY active
ORDER BY active;

-- 6.2 user by organizationId
SELECT 
    organizationId,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_cts_customer.user
GROUP BY organizationId
ORDER BY count DESC
LIMIT 10;

-- 6.3 user by gender
SELECT 
    gender,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_cts_customer.user
WHERE gender IS NOT NULL
GROUP BY gender
ORDER BY count DESC;

-- 6.4 user numberProperty stats
SELECT 
    'user numberProperty Stats' AS metric,
    avg(numberProperty) AS avg_properties,
    median(numberProperty) AS median_properties,
    min(numberProperty) AS min_properties,
    max(numberProperty) AS max_properties
FROM vp_prod_cts_customer.user
WHERE numberProperty IS NOT NULL;

-- 6.5 cts_organization by provider
SELECT 
    provider,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_cts_customer.cts_organization
GROUP BY provider
ORDER BY count DESC;

-- 6.6 cts_organization by status
SELECT 
    status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_cts_customer.cts_organization
GROUP BY status
ORDER BY status;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
