-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_pms_house_keeping
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'hk_shift' AS table_name, count(*) AS record_count FROM vp_prod_pms_house_keeping.hk_shift
UNION ALL
SELECT 'hk_user', count(*) FROM vp_prod_pms_house_keeping.hk_user
UNION ALL
SELECT 'hk_v2_group', count(*) FROM vp_prod_pms_house_keeping.hk_v2_group
UNION ALL
SELECT 'hk_v2_group_room', count(*) FROM vp_prod_pms_house_keeping.hk_v2_group_room
UNION ALL
SELECT 'hk_v2_group_user_task', count(*) FROM vp_prod_pms_house_keeping.hk_v2_group_user_task
UNION ALL
SELECT 'hk_v2_room', count(*) FROM vp_prod_pms_house_keeping.hk_v2_room
UNION ALL
SELECT 'hk_v2_room_reservation', count(*) FROM vp_prod_pms_house_keeping.hk_v2_room_reservation;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 hk_v2_group_room → hk_v2_group (groupId)
-- Result: 0 orphans (100% match)
SELECT 
    'hk_v2_group_room → hk_v2_group (groupId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_house_keeping.hk_v2_group_room gr
LEFT JOIN vp_prod_pms_house_keeping.hk_v2_group g ON gr.groupId = g.id
WHERE g.id IS NULL AND gr.groupId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 hk_v2_group_room → hk_v2_room (roomId)
-- Result: 0 orphans (100% match)
SELECT 
    'hk_v2_group_room → hk_v2_room (roomId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_house_keeping.hk_v2_group_room gr
LEFT JOIN vp_prod_pms_house_keeping.hk_v2_room r ON gr.roomId = r.id
WHERE r.id IS NULL AND gr.roomId IS NOT NULL
HAVING count(*) > 0;

-- 2.3 hk_v2_group_user_task → hk_v2_group (groupId)
SELECT 
    'hk_v2_group_user_task → hk_v2_group (groupId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_house_keeping.hk_v2_group_user_task gut
LEFT JOIN vp_prod_pms_house_keeping.hk_v2_group g ON gut.groupId = g.id
WHERE g.id IS NULL AND gut.groupId IS NOT NULL
HAVING count(*) > 0;

-- 2.4 hk_v2_group_user_task → hk_user (userId)
SELECT 
    'hk_v2_group_user_task → hk_user (userId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_house_keeping.hk_v2_group_user_task gut
LEFT JOIN vp_prod_pms_house_keeping.hk_user u ON gut.userId = u.id
WHERE u.id IS NULL AND gut.userId IS NOT NULL
HAVING count(*) > 0;

-- 2.5 hk_v2_room_reservation → hk_v2_room (roomId)
SELECT 
    'hk_v2_room_reservation → hk_v2_room (roomId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_house_keeping.hk_v2_room_reservation rr
LEFT JOIN vp_prod_pms_house_keeping.hk_v2_room r ON rr.roomId = r.id
WHERE r.id IS NULL AND rr.roomId IS NOT NULL
HAVING count(*) > 0;

-- 2.6 hk_v2_group → hk_v2_group (parentId - self-ref)
SELECT 
    'hk_v2_group → hk_v2_group (parentId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_house_keeping.hk_v2_group g
LEFT JOIN vp_prod_pms_house_keeping.hk_v2_group parent ON g.parentId = parent.id
WHERE parent.id IS NULL AND g.parentId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 hk_v2_room → pro_hotel (propertyId)
SELECT 
    'hk_v2_room → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_house_keeping.hk_v2_room r
LEFT JOIN vp_prod_pms_property.pro_hotel h ON r.propertyId = h.id
WHERE h.id IS NULL AND r.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 hk_v2_room → Organization (organizationId)
SELECT 
    'hk_v2_room → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_house_keeping.hk_v2_room r
LEFT JOIN vp_prod_ops_front_office.Organization o ON r.organizationId = o.Id
WHERE o.Id IS NULL AND r.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 hk_v2_room_reservation → Reservation (reservationId)
SELECT 
    'hk_v2_room_reservation → Reservation (reservationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_house_keeping.hk_v2_room_reservation rr
LEFT JOIN vp_prod_ops_front_office.Reservation r ON rr.reservationId = r.Id
WHERE r.Id IS NULL AND rr.reservationId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 hk_user → pro_hotel (propertyId)
SELECT 
    'hk_user → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_house_keeping.hk_user u
LEFT JOIN vp_prod_pms_property.pro_hotel h ON u.propertyId = h.id
WHERE h.id IS NULL AND u.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.5 hk_shift → pro_hotel (propertyId)
SELECT 
    'hk_shift → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_house_keeping.hk_shift s
LEFT JOIN vp_prod_pms_property.pro_hotel h ON s.propertyId = h.id
WHERE h.id IS NULL AND s.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.6 hk_v2_group → pro_hotel (propertyId)
SELECT 
    'hk_v2_group → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_house_keeping.hk_v2_group g
LEFT JOIN vp_prod_pms_property.pro_hotel h ON g.propertyId = h.id
WHERE h.id IS NULL AND g.propertyId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: DATA QUALITY CHECKS
-- ============================================================

-- 4.1 hk_v2_room roomStatus distribution
SELECT 
    roomStatus,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_house_keeping.hk_v2_room
GROUP BY roomStatus
ORDER BY count DESC;

-- 4.2 hk_v2_room hkStatus distribution
SELECT 
    hkStatus,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_house_keeping.hk_v2_room
GROUP BY hkStatus
ORDER BY count DESC;

-- 4.3 hk_v2_room foStatus distribution
SELECT 
    foStatus,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_house_keeping.hk_v2_room
GROUP BY foStatus
ORDER BY count DESC;

-- 4.4 hk_v2_room discrepancy rate
SELECT 
    'Discrepancy Rate' AS metric,
    countIf(isRoomDiscrepancy = 1) AS discrepancy_count,
    count(*) AS total_count,
    round(discrepancy_count * 100.0 / total_count, 2) AS discrepancy_rate
FROM vp_prod_pms_house_keeping.hk_v2_room;

-- 4.5 hk_shift shift distribution
SELECT 
    name,
    count(*) AS count
FROM vp_prod_pms_house_keeping.hk_shift
GROUP BY name
ORDER BY count DESC;

-- 4.6 hk_user activated distribution
SELECT 
    activated,
    count(*) AS count
FROM vp_prod_pms_house_keeping.hk_user
GROUP BY activated
ORDER BY count DESC;

-- 4.7 hk_v2_group count by property
SELECT 
    propertyId,
    count(*) AS group_count
FROM vp_prod_pms_house_keeping.hk_v2_group
GROUP BY propertyId
ORDER BY group_count DESC
LIMIT 20;

-- 4.8 hk_v2_group_user_task stats
SELECT 
    count(*) AS total_tasks,
    countIf(status = 'COMPLETED') AS completed_tasks,
    countIf(status = 'PENDING') AS pending_tasks,
    countIf(status = 'IN_PROGRESS') AS in_progress_tasks
FROM vp_prod_pms_house_keeping.hk_v2_group_user_task;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 hk_v2_room roomStatus NULL rate
SELECT 
    'hk_v2_room roomStatus NULL' AS check_name,
    countIf(roomStatus IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_house_keeping.hk_v2_room;

-- 5.2 hk_v2_room foStatus NULL rate
SELECT 
    'hk_v2_room foStatus NULL' AS check_name,
    countIf(foStatus IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_house_keeping.hk_v2_room;

-- 5.3 hk_v2_room hkStatus NULL rate
SELECT 
    'hk_v2_room hkStatus NULL' AS check_name,
    countIf(hkStatus IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_house_keeping.hk_v2_room;

-- 5.4 hk_user email NULL rate
SELECT 
    'hk_user Email NULL' AS check_name,
    countIf(email IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_house_keeping.hk_user;

-- 5.5 hk_user phone NULL rate
SELECT 
    'hk_user Phone NULL' AS check_name,
    countIf(phone IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_house_keeping.hk_user;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 hk_v2_room by property
SELECT 
    propertyId,
    count(*) AS total_rooms,
    countIf(roomStatus = 'CLEAN') AS clean_rooms,
    countIf(roomStatus = 'DIRTY') AS dirty_rooms,
    countIf(roomStatus = 'OUT_OF_ORDER') AS ooo_rooms,
    round(clean_rooms * 100.0 / total_rooms, 2) AS clean_rate
FROM vp_prod_pms_house_keeping.hk_v2_room
GROUP BY propertyId
ORDER BY total_rooms DESC
LIMIT 20;

-- 6.2 hk_v2_room by floor
SELECT 
    floorName,
    count(*) AS total_rooms,
    countIf(roomStatus = 'CLEAN') AS clean_rooms,
    round(clean_rooms * 100.0 / total_rooms, 2) AS clean_rate
FROM vp_prod_pms_house_keeping.hk_v2_room
GROUP BY floorName
ORDER BY total_rooms DESC
LIMIT 20;

-- 6.3 hk_v2_room by roomType
SELECT 
    roomTypeCode,
    roomTypeName,
    count(*) AS room_count,
    countIf(roomStatus = 'CLEAN') AS clean_rooms
FROM vp_prod_pms_house_keeping.hk_v2_room
GROUP BY roomTypeCode, roomTypeName
ORDER BY room_count DESC
LIMIT 20;

-- 6.4 hk_v2_room_reservation stats
SELECT 
    count(*) AS total_reservations,
    countIf(status = 'CHECKED_IN') AS checked_in,
    countIf(status = 'CHECKED_OUT') AS checked_out,
    countIf(status = 'RESERVED') AS reserved
FROM vp_prod_pms_house_keeping.hk_v2_room_reservation;

-- 6.5 hk_v2_group_room stats
SELECT 
    'hk_v2_group_room Stats' AS metric,
    count(*) AS total_assignments,
    count(DISTINCT groupId) AS unique_groups,
    count(DISTINCT roomId) AS unique_rooms
FROM vp_prod_pms_house_keeping.hk_v2_group_room;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
