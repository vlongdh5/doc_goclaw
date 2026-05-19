-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_ops_end_of_day
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'BizDate' AS table_name, count(*) AS record_count FROM vp_prod_ops_end_of_day.BizDate
UNION ALL
SELECT 'NightAuditLog', count(*) FROM vp_prod_ops_end_of_day.NightAuditLog;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- NOTE: No explicit FK relationship exists between NightAuditLog and BizDate
-- NightAuditLog has 'bizDate' (Date) and 'propertyId' fields
-- BizDate has 'BizDate' (Date) and 'PropertyId' fields
-- Testing if composite relationship exists:

-- 2.1 NightAuditLog.propertyId+bizDate → BizDate.PropertyId+BizDate
-- Purpose: Check if NightAuditLog records match BizDate via composite key
-- Expected: 117,838 rows (100% orphans - no relationship)
SELECT 
    'NightAuditLog → BizDate (propertyId+bizDate)' AS relationship,
    count(*) AS orphan_count,
    'NO_RELATIONSHIP' AS status
FROM vp_prod_ops_end_of_day.NightAuditLog nal
LEFT JOIN vp_prod_ops_end_of_day.BizDate bd ON nal.propertyId = bd.PropertyId AND nal.bizDate = bd.BizDate
WHERE bd.Id IS NULL AND nal.propertyId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 NightAuditLog → pro_hotel (propertyId)
-- Purpose: Validate hotel references
SELECT 
    'NightAuditLog → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_end_of_day.NightAuditLog nal
LEFT JOIN vp_prod_pms_property.pro_hotel h ON nal.propertyId = h.id
WHERE h.id IS NULL AND nal.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 NightAuditLog → Organization (organizationId)
-- Purpose: Validate organization references
SELECT 
    'NightAuditLog → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_end_of_day.NightAuditLog nal
LEFT JOIN vp_prod_ops_front_office.Organization o ON nal.organizationId = o.Id
WHERE o.Id IS NULL AND nal.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 BizDate → pro_hotel (PropertyId)
-- Purpose: Validate hotel references
SELECT 
    'BizDate → pro_hotel (PropertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_end_of_day.BizDate bd
LEFT JOIN vp_prod_pms_property.pro_hotel h ON bd.PropertyId = h.id
WHERE h.id IS NULL AND bd.PropertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 BizDate → Organization (OrganizationId)
-- Purpose: Validate organization references
SELECT 
    'BizDate → Organization (OrganizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_end_of_day.BizDate bd
LEFT JOIN vp_prod_ops_front_office.Organization o ON bd.OrganizationId = o.Id
WHERE o.Id IS NULL AND bd.OrganizationId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: DATA QUALITY CHECKS
-- ============================================================

-- 4.1 BizDate Id uniqueness
SELECT 
    'BizDate Id Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT Id, count(*) AS cnt
    FROM vp_prod_ops_end_of_day.BizDate
    GROUP BY Id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.2 BizDate State valid values
SELECT 
    'BizDate State Values' AS check_name,
    State,
    count(*) AS count
FROM vp_prod_ops_end_of_day.BizDate
WHERE State IS NOT NULL
  AND State NOT IN ('ACTIVE', 'INACTIVE')
GROUP BY State;

-- 4.3 BizDate status valid values
SELECT 
    'BizDate Status Values' AS check_name,
    status,
    count(*) AS count
FROM vp_prod_ops_end_of_day.BizDate
WHERE status IS NOT NULL
  AND status NOT IN ('NORMAL', 'CLOSED', 'PENDING')
GROUP BY status;

-- 4.4 NightAuditLog step analysis
SELECT 
    'NightAuditLog Step Values' AS check_name,
    step,
    count(*) AS count
FROM vp_prod_ops_end_of_day.NightAuditLog
GROUP BY step
ORDER BY count DESC;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 BizDate CreatedAt NULL rate
SELECT 
    'BizDate CreatedAt NULL' AS check_name,
    countIf(CreatedAt IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_end_of_day.BizDate;

-- 5.2 BizDate ModifiedAt NULL rate
SELECT 
    'BizDate ModifiedAt NULL' AS check_name,
    countIf(ModifiedAt IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_end_of_day.BizDate;

-- 5.3 BizDate PropertyCode NULL rate
SELECT 
    'BizDate PropertyCode NULL' AS check_name,
    countIf(PropertyCode IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_end_of_day.BizDate;

-- 5.4 BizDate PropertyName NULL rate
SELECT 
    'BizDate PropertyName NULL' AS check_name,
    countIf(PropertyName IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_end_of_day.BizDate;

-- 5.5 NightAuditLog email NULL rate
SELECT 
    'NightAuditLog Email NULL' AS check_name,
    countIf(email IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_end_of_day.NightAuditLog;

-- 5.6 NightAuditLog lastName NULL rate
SELECT 
    'NightAuditLog LastName NULL' AS check_name,
    countIf(lastName IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_end_of_day.NightAuditLog;

-- 5.7 NightAuditLog firstName NULL rate
SELECT 
    'NightAuditLog FirstName NULL' AS check_name,
    countIf(firstName IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_end_of_day.NightAuditLog;

-- 5.8 NightAuditLog userId NULL rate
SELECT 
    'NightAuditLog UserId NULL' AS check_name,
    countIf(userId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_end_of_day.NightAuditLog;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 BizDate by State
SELECT 
    State,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_end_of_day.BizDate
GROUP BY State
ORDER BY count DESC;

-- 6.2 BizDate by status
SELECT 
    status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_end_of_day.BizDate
GROUP BY status
ORDER BY count DESC;

-- 6.3 BizDate by IsAutoRoll
SELECT 
    IsAutoRoll,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_end_of_day.BizDate
GROUP BY IsAutoRoll
ORDER BY count DESC;

-- 6.4 BizDate date range
SELECT 
    'BizDate DateRange' AS metric,
    min(BizDate) AS min_date,
    max(BizDate) AS max_date,
    dateDiff('day', min_date, max_date) AS days_span
FROM vp_prod_ops_end_of_day.BizDate;

-- 6.5 NightAuditLog by step
SELECT 
    step,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_end_of_day.NightAuditLog
GROUP BY step
ORDER BY count DESC;

-- 6.6 NightAuditLog daily stats
SELECT 
    toDate(createdAt) AS log_date,
    count(*) AS total_logs,
    uniq(userId) AS unique_users
FROM vp_prod_ops_end_of_day.NightAuditLog
WHERE createdAt >= today() - 30
GROUP BY log_date
ORDER BY log_date DESC;

-- 6.7 NightAuditLog date range
SELECT 
    'NightAuditLog DateRange' AS metric,
    min(createdAt) AS min_date,
    max(createdAt) AS max_date,
    dateDiff('day', min_date, max_date) AS days_span
FROM vp_prod_ops_end_of_day.NightAuditLog;

-- 6.8 BizDate top properties
SELECT 
    PropertyCode,
    PropertyName,
    count(*) AS count
FROM vp_prod_ops_end_of_day.BizDate
GROUP BY PropertyCode, PropertyName
ORDER BY count DESC
LIMIT 20;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
