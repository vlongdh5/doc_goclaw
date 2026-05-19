-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_aux_task_management
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'task' AS table_name, count(*) AS record_count FROM vp_prod_aux_task_management.task
UNION ALL
SELECT 'department', count(*) FROM vp_prod_aux_task_management.department;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 task.groupId → department.id
-- Purpose: Validate all tasks reference valid departments
-- Expected: 20,801 rows (orphaned tasks)
SELECT 
    'task → department (groupId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_management.task t
LEFT JOIN vp_prod_aux_task_management.department d ON t.groupId = d.id
WHERE d.id IS NULL AND t.groupId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 task.linkTaskId → task.id (Self-reference)
-- Purpose: Validate linked tasks exist
SELECT 
    'task → task (linkTaskId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_management.task t
LEFT JOIN vp_prod_aux_task_management.task linked ON t.linkTaskId = linked.id
WHERE linked.id IS NULL AND t.linkTaskId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 task → Profile (guestId)
-- Purpose: Validate guest references
SELECT 
    'task → Profile (guestId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_management.task t
LEFT JOIN vp_prod_ops_pms_profile.Profile p ON t.guestId = p.id
WHERE p.id IS NULL AND t.guestId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 task → Reservation (reservationId)
-- Purpose: Validate reservation references
SELECT 
    'task → Reservation (reservationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_management.task t
LEFT JOIN vp_prod_res_booking.Reservation r ON t.reservationId = r.ID
WHERE r.ID IS NULL AND t.reservationId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 task → pro_hotel (hotelId)
-- Purpose: Validate hotel references
SELECT 
    'task → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_management.task t
LEFT JOIN vp_prod_pms_property.pro_hotel h ON t.hotelId = h.id
WHERE h.id IS NULL AND t.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 task → Organization (organizationId)
-- Purpose: Validate organization references
SELECT 
    'task → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_management.task t
LEFT JOIN vp_prod_ops_front_office.Organization o ON t.organizationId = o.Id
WHERE o.Id IS NULL AND t.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.5 department → pro_hotel (hotelId)
-- Purpose: Validate hotel references
SELECT 
    'department → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_management.department d
LEFT JOIN vp_prod_pms_property.pro_hotel h ON d.hotelId = h.id
WHERE h.id IS NULL AND d.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.6 department → Organization (organizationId)
-- Purpose: Validate organization references
SELECT 
    'department → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_management.department d
LEFT JOIN vp_prod_ops_front_office.Organization o ON d.organizationId = o.Id
WHERE o.Id IS NULL AND d.organizationId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: DATA QUALITY CHECKS
-- ============================================================

-- 4.1 task ID uniqueness
SELECT 
    'task ID Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT id, count(*) AS cnt
    FROM vp_prod_aux_task_management.task
    GROUP BY id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.2 task state valid values
SELECT 
    'task State Values' AS check_name,
    state,
    count(*) AS count
FROM vp_prod_aux_task_management.task
WHERE state IS NOT NULL
  AND state NOT IN ('NEW', 'INPROGRESS', 'ONHOLD', 'DONE', 'COMPLETE', 'CANCEL')
GROUP BY state;

-- 4.3 task priority valid values
SELECT 
    'task Priority Values' AS check_name,
    priority,
    count(*) AS count
FROM vp_prod_aux_task_management.task
WHERE priority IS NOT NULL
  AND priority NOT IN ('high', 'medium', 'low')
GROUP BY priority;

-- 4.4 task taskLevel valid values
SELECT 
    'task TaskLevel Values' AS check_name,
    taskLevel,
    count(*) AS count
FROM vp_prod_aux_task_management.task
WHERE taskLevel IS NOT NULL
  AND taskLevel NOT IN ('default', 'subtask')
GROUP BY taskLevel;

-- 4.5 task taskType valid values
SELECT 
    'task TaskType Values' AS check_name,
    taskType,
    count(*) AS count
FROM vp_prod_aux_task_management.task
WHERE taskType IS NOT NULL
  AND taskType NOT IN ('SETUP', 'RELEASE', 'ROOM-CHECK')
GROUP BY taskType;

-- 4.6 task areaType valid values
SELECT 
    'task AreaType Values' AS check_name,
    areaType,
    count(*) AS count
FROM vp_prod_aux_task_management.task
WHERE areaType IS NOT NULL
  AND areaType NOT IN ('room', 'area', 'location')
GROUP BY areaType;

-- 4.7 task userType valid values
SELECT 
    'task UserType Values' AS check_name,
    userType,
    count(*) AS count
FROM vp_prod_aux_task_management.task
WHERE userType IS NOT NULL
  AND userType NOT IN ('GUEST', 'INTERNAL')
GROUP BY userType;

-- 4.8 department status valid values
SELECT 
    'department Status Values' AS check_name,
    status,
    count(*) AS count
FROM vp_prod_aux_task_management.department
WHERE status IS NOT NULL
  AND status NOT IN (0, 1)
GROUP BY status;

-- 4.9 department isDeleted valid values
SELECT 
    'department isDeleted Values' AS check_name,
    isDeleted,
    count(*) AS count
FROM vp_prod_aux_task_management.department
WHERE isDeleted IS NOT NULL
  AND isDeleted NOT IN (0, 1)
GROUP BY isDeleted;

-- 4.10 department useTaskList valid values
SELECT 
    'department useTaskList Values' AS check_name,
    useTaskList,
    count(*) AS count
FROM vp_prod_aux_task_management.department
WHERE useTaskList IS NOT NULL
  AND useTaskList NOT IN (0, 1)
GROUP BY useTaskList;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 task guestId NULL rate
SELECT 
    'task guestId NULL' AS check_name,
    countIf(guestId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_management.task;

-- 5.2 task assigneedId NULL rate
SELECT 
    'task assigneedId NULL' AS check_name,
    countIf(assigneedId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_management.task;

-- 5.3 task roomId NULL rate
SELECT 
    'task roomId NULL' AS check_name,
    countIf(roomId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_management.task;

-- 5.4 task groupId NULL rate
SELECT 
    'task groupId NULL' AS check_name,
    countIf(groupId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_management.task;

-- 5.5 department defaultAssigneeId NULL rate
SELECT 
    'department defaultAssigneeId NULL' AS check_name,
    countIf(defaultAssigneeId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_management.department;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 task by state
SELECT 
    state,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_management.task
GROUP BY state
ORDER BY count DESC;

-- 6.2 task by priority
SELECT 
    priority,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_management.task
GROUP BY priority
ORDER BY count DESC;

-- 6.3 task by taskLevel
SELECT 
    taskLevel,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_management.task
GROUP BY taskLevel
ORDER BY count DESC;

-- 6.4 task by taskType
SELECT 
    taskType,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_management.task
GROUP BY taskType
ORDER BY count DESC;

-- 6.5 task by areaType
SELECT 
    areaType,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_management.task
GROUP BY areaType
ORDER BY count DESC;

-- 6.6 department by status
SELECT 
    status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_management.department
GROUP BY status
ORDER BY status;

-- 6.7 department by applicationCode
SELECT 
    applicationCode,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_management.department
GROUP BY applicationCode
ORDER BY count DESC;

-- 6.8 task SLA statistics
SELECT 
    'task SLA Stats' AS metric,
    avg(totalSLA) AS avg_sla,
    median(totalSLA) AS median_sla,
    min(totalSLA) AS min_sla,
    max(totalSLA) AS max_sla
FROM vp_prod_aux_task_management.task
WHERE totalSLA IS NOT NULL;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
