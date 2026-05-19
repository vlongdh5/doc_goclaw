-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_pms_room_management
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'pro_room_type' AS table_name, count(*) AS record_count FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 'pro_room_status', count(*) FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 'pro_room_blocking_history', count(*) FROM vp_prod_pms_room_management.pro_room_blocking_history;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 pro_room_status.roomTypeId → pro_room_type.id
-- Purpose: Validate room type references in room status
-- Result: 3 orphans (99.99% match rate)
SELECT 
    'pro_room_status → pro_room_type (roomTypeId)' AS relationship,
    count(*) AS orphan_count,
    'PARTIAL' AS status
FROM vp_prod_pms_room_management.pro_room_status rs
LEFT JOIN vp_prod_pms_room_management.pro_room_type rt ON rs.roomTypeId = rt.id
WHERE rt.id IS NULL AND rs.roomTypeId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 pro_room_blocking_history.roomId → pro_room_status.id
-- Purpose: Validate room references in blocking history
-- Result: 1109 orphans (99.47% match rate)
SELECT 
    'pro_room_blocking_history → pro_room_status (roomId)' AS relationship,
    count(*) AS orphan_count,
    'PARTIAL' AS status
FROM vp_prod_pms_room_management.pro_room_blocking_history rbh
LEFT JOIN vp_prod_pms_room_management.pro_room_status rs ON rbh.roomId = rs.id
WHERE rs.id IS NULL AND rbh.roomId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 pro_room_type → pro_hotel (hotelId)
SELECT 
    'pro_room_type → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_room_management.pro_room_type rt
LEFT JOIN vp_prod_pms_property.pro_hotel h ON rt.hotelId = h.id
WHERE h.id IS NULL AND rt.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 pro_room_type → pro_hotel (propertyId)
SELECT 
    'pro_room_type → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_room_management.pro_room_type rt
LEFT JOIN vp_prod_pms_property.pro_hotel h ON rt.propertyId = h.id
WHERE h.id IS NULL AND rt.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 pro_room_type → Organization (organizationId)
SELECT 
    'pro_room_type → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_room_management.pro_room_type rt
LEFT JOIN vp_prod_ops_front_office.Organization o ON rt.organizationId = o.Id
WHERE o.Id IS NULL AND rt.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 pro_room_status → pro_hotel (propertyId)
SELECT 
    'pro_room_status → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_room_management.pro_room_status rs
LEFT JOIN vp_prod_pms_property.pro_hotel h ON rs.propertyId = h.id
WHERE h.id IS NULL AND rs.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.5 pro_room_status → Organization (organizationId)
SELECT 
    'pro_room_status → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_room_management.pro_room_status rs
LEFT JOIN vp_prod_ops_front_office.Organization o ON rs.organizationId = o.Id
WHERE o.Id IS NULL AND rs.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.6 pro_room_blocking_history → pro_hotel (propertyId)
SELECT 
    'pro_room_blocking_history → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_room_management.pro_room_blocking_history rbh
LEFT JOIN vp_prod_pms_property.pro_hotel h ON rbh.propertyId = h.id
WHERE h.id IS NULL AND rbh.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.7 pro_room_blocking_history → Organization (organizationId)
SELECT 
    'pro_room_blocking_history → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_room_management.pro_room_blocking_history rbh
LEFT JOIN vp_prod_ops_front_office.Organization o ON rbh.organizationId = o.Id
WHERE o.Id IS NULL AND rbh.organizationId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: DATA QUALITY CHECKS
-- ============================================================

-- 4.1 pro_room_type typeOfRoom distribution
SELECT 
    typeOfRoom,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_room_management.pro_room_type
GROUP BY typeOfRoom
ORDER BY count DESC;

-- 4.2 pro_room_status roomStatus distribution
SELECT 
    roomStatus,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_room_management.pro_room_status
GROUP BY roomStatus
ORDER BY count DESC;

-- 4.3 pro_room_status discrepancy rate
SELECT 
    'Discrepancy Rate' AS metric,
    countIf(isRoomDiscrepancy = 1) AS discrepancy_count,
    count(*) AS total_count,
    round(discrepancy_count * 100.0 / total_count, 2) AS discrepancy_rate
FROM vp_prod_pms_room_management.pro_room_status;

-- 4.4 pro_room_blocking_history currentStatus distribution
SELECT 
    currentStatus,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_room_management.pro_room_blocking_history
GROUP BY currentStatus
ORDER BY count DESC;

-- 4.5 pro_room_blocking_history reason distribution
SELECT 
    reason,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_room_management.pro_room_blocking_history
GROUP BY reason
ORDER BY count DESC;

-- 4.6 pro_room_blocking_history overdue blocks
SELECT 
    'Overdue Blocks' AS metric,
    count(*) AS overdue_count
FROM vp_prod_pms_room_management.pro_room_blocking_history
WHERE currentStatus = 'ACTIVE'
  AND blockEndAt < now()
  AND isResolved = 0;

-- 4.7 pro_room_type maxOccupancy stats
SELECT 
    'maxOccupancy Stats' AS metric,
    min(maxOccupancy) AS min_occupancy,
    max(maxOccupancy) AS max_occupancy,
    avg(maxOccupancy) AS avg_occupancy
FROM vp_prod_pms_room_management.pro_room_type
WHERE maxOccupancy IS NOT NULL;

-- 4.8 pro_room_type numberOfRoom stats
SELECT 
    'numberOfRoom Stats' AS metric,
    min(numberOfRoom) AS min_rooms,
    max(numberOfRoom) AS max_rooms,
    sum(numberOfRoom) AS total_rooms,
    avg(numberOfRoom) AS avg_rooms
FROM vp_prod_pms_room_management.pro_room_type
WHERE numberOfRoom IS NOT NULL;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 pro_room_type NULL rates
SELECT 
    'pro_room_type maxOccupancy NULL' AS check_name,
    countIf(maxOccupancy IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_room_management.pro_room_type;

-- 5.2 pro_room_type numberOfRoom NULL rate
SELECT 
    'pro_room_type numberOfRoom NULL' AS check_name,
    countIf(numberOfRoom IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_room_management.pro_room_type;

-- 5.3 pro_room_status roomStatus NULL rate
SELECT 
    'pro_room_status roomStatus NULL' AS check_name,
    countIf(roomStatus IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_room_management.pro_room_status;

-- 5.4 pro_room_status foStatus NULL rate
SELECT 
    'pro_room_status foStatus NULL' AS check_name,
    countIf(foStatus IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_room_management.pro_room_status;

-- 5.5 pro_room_status hkStatus NULL rate
SELECT 
    'pro_room_status hkStatus NULL' AS check_name,
    countIf(hkStatus IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_room_management.pro_room_status;

-- 5.6 pro_room_blocking_history blockBeginAt NULL rate
SELECT 
    'pro_room_blocking_history blockBeginAt NULL' AS check_name,
    countIf(blockBeginAt IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_room_management.pro_room_blocking_history;

-- 5.7 pro_room_blocking_history blockEndAt NULL rate
SELECT 
    'pro_room_blocking_history blockEndAt NULL' AS check_name,
    countIf(blockEndAt IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_room_management.pro_room_blocking_history;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 pro_room_type by hotel
SELECT 
    hotelId,
    count(*) AS room_type_count,
    sum(numberOfRoom) AS total_rooms
FROM vp_prod_pms_room_management.pro_room_type
WHERE isDeleted = 0
GROUP BY hotelId
ORDER BY total_rooms DESC
LIMIT 20;

-- 6.2 pro_room_status by property
SELECT 
    propertyId,
    count(*) AS total_rooms,
    countIf(roomStatus = 'CLEAN') AS clean_rooms,
    countIf(roomStatus = 'DIRTY') AS dirty_rooms,
    countIf(roomStatus = 'OUT_OF_ORDER') AS ooo_rooms,
    round(clean_rooms * 100.0 / total_rooms, 2) AS clean_rate
FROM vp_prod_pms_room_management.pro_room_status
WHERE isDeleted = 0
GROUP BY propertyId
ORDER BY total_rooms DESC
LIMIT 20;

-- 6.3 pro_room_blocking_history by reason (last 30 days)
SELECT 
    reason,
    count(*) AS blocking_count,
    countIf(currentStatus = 'ACTIVE') AS active_count,
    countIf(currentStatus = 'RESOLVED') AS resolved_count
FROM vp_prod_pms_room_management.pro_room_blocking_history
WHERE isDeleted = 0
  AND blockBeginAt >= today() - 30
GROUP BY reason
ORDER BY blocking_count DESC;

-- 6.4 pro_room_blocking_history date range
SELECT 
    'Blocking DateRange' AS metric,
    min(blockBeginAt) AS min_date,
    max(blockBeginAt) AS max_date,
    dateDiff('day', min_date, max_date) AS days_span
FROM vp_prod_pms_room_management.pro_room_blocking_history;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
