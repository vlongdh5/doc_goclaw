-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_ops_activity_log
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'activity_log' AS table_name, count(*) AS record_count FROM vp_prod_ops_activity_log.activity_log
UNION ALL
SELECT 'activity_group', count(*) FROM vp_prod_ops_activity_log.activity_group
UNION ALL
SELECT 'activity_type', count(*) FROM vp_prod_ops_activity_log.activity_type;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 activity_log.activity_group_id → activity_group.id
-- Purpose: Validate all activity logs reference valid groups
-- Expected: 0 rows
SELECT 
    'activity_log → activity_group (activity_group_id)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_activity_log.activity_log al
LEFT JOIN vp_prod_ops_activity_log.activity_group ag ON al.activity_group_id = ag.id
WHERE ag.id IS NULL
HAVING count(*) > 0;

-- 2.2 activity_log.activity_type_id → activity_type.id
-- Purpose: Validate all activity logs reference valid types
-- Expected: 0 rows
SELECT 
    'activity_log → activity_type (activity_type_id)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_activity_log.activity_log al
LEFT JOIN vp_prod_ops_activity_log.activity_type at ON al.activity_type_id = at.id
WHERE at.id IS NULL
HAVING count(*) > 0;

-- 2.3 activity_type.activity_group_id → activity_group.id
-- Purpose: Validate all activity types reference valid groups
-- Expected: 0 rows
SELECT 
    'activity_type → activity_group (activity_group_id)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_activity_log.activity_type at
LEFT JOIN vp_prod_ops_activity_log.activity_group ag ON at.activity_group_id = ag.id
WHERE ag.id IS NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 activity_log → pro_hotel (property_id)
-- Purpose: Validate hotel references
SELECT 
    'activity_log → pro_hotel (property_id)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_activity_log.activity_log al
LEFT JOIN vp_prod_pms_property.pro_hotel h ON al.property_id = h.id
WHERE h.id IS NULL AND al.property_id IS NOT NULL
HAVING count(*) > 0;

-- 3.2 activity_log → Organization (organization_id)
-- Purpose: Validate organization references
SELECT 
    'activity_log → Organization (organization_id)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_activity_log.activity_log al
LEFT JOIN vp_prod_ops_front_office.Organization o ON al.organization_id = o.Id
WHERE o.Id IS NULL AND al.organization_id IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: DATA QUALITY CHECKS
-- ============================================================

-- 4.1 activity_log id uniqueness
SELECT 
    'activity_log Id Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT id, count(*) AS cnt
    FROM vp_prod_ops_activity_log.activity_log
    GROUP BY id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.2 activity_log category valid values
SELECT 
    'activity_log Category Values' AS check_name,
    category,
    count(*) AS count
FROM vp_prod_ops_activity_log.activity_log
WHERE category IS NOT NULL
  AND category NOT IN ('PMS', 'RATE', 'CiPOS', 'PCM_TICKET', 'MICE', 'LOYALTY')
GROUP BY category;

-- 4.3 activity_group category valid values
SELECT 
    'activity_group Category Values' AS check_name,
    category,
    count(*) AS count
FROM vp_prod_ops_activity_log.activity_group
WHERE category IS NOT NULL
  AND category NOT IN ('PMS', 'RATE', 'CiPOS', 'PCM_TICKET', 'MICE', 'LOYALTY')
GROUP BY category;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 activity_log email NULL rate
SELECT 
    'activity_log Email NULL' AS check_name,
    countIf(email IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.2 activity_log room_number NULL rate
SELECT 
    'activity_log RoomNumber NULL' AS check_name,
    countIf(room_number IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.3 activity_log reference NULL rate
SELECT 
    'activity_log Reference NULL' AS check_name,
    countIf(reference IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.4 activity_log others NULL rate
SELECT 
    'activity_log Others NULL' AS check_name,
    countIf(others IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.5 activity_log first_name NULL rate
SELECT 
    'activity_log FirstName NULL' AS check_name,
    countIf(first_name IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.6 activity_log last_name NULL rate
SELECT 
    'activity_log LastName NULL' AS check_name,
    countIf(last_name IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.7 activity_log full_name NULL rate
SELECT 
    'activity_log FullName NULL' AS check_name,
    countIf(full_name IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.8 activity_log property_id NULL rate
SELECT 
    'activity_log PropertyId NULL' AS check_name,
    countIf(property_id IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.9 activity_log organization_id NULL rate
SELECT 
    'activity_log OrganizationId NULL' AS check_name,
    countIf(organization_id IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- 5.10 activity_log confirmation_no NULL rate
SELECT 
    'activity_log ConfirmationNo NULL' AS check_name,
    countIf(confirmation_no IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_ops_activity_log.activity_log;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 activity_log by category
SELECT 
    category,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_activity_log.activity_log
GROUP BY category
ORDER BY count DESC;

-- 6.2 activity_log by activity_group_id
SELECT 
    activity_group_id,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_activity_log.activity_log
GROUP BY activity_group_id
ORDER BY count DESC
LIMIT 20;

-- 6.3 activity_log by activity_type_id
SELECT 
    activity_type_id,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_activity_log.activity_log
GROUP BY activity_type_id
ORDER BY count DESC
LIMIT 20;

-- 6.4 activity_group by category
SELECT 
    category,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_activity_log.activity_group
GROUP BY category
ORDER BY count DESC;

-- 6.5 activity_type by activity_group_id
SELECT 
    activity_group_id,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ops_activity_log.activity_type
GROUP BY activity_group_id
ORDER BY count DESC;

-- 6.6 activity_log daily stats (last 7 days)
SELECT 
    toDate(created_at) AS log_date,
    count(*) AS total_logs,
    uniq(created_by) AS unique_users
FROM vp_prod_ops_activity_log.activity_log
WHERE created_at >= today() - 7
GROUP BY log_date
ORDER BY log_date DESC;

-- 6.7 activity_log execution_time stats
SELECT 
    'activity_log ExecutionTime Stats' AS metric,
    min(execution_time) AS min_time,
    max(execution_time) AS max_time,
    avg(execution_time) AS avg_time,
    median(execution_time) AS median_time
FROM vp_prod_ops_activity_log.activity_log;

-- 6.8 activity_log created_at range
SELECT 
    'activity_log DateRange' AS metric,
    min(created_at) AS min_date,
    max(created_at) AS max_date,
    dateDiff('day', min_date, max_date) AS days_span
FROM vp_prod_ops_activity_log.activity_log;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
