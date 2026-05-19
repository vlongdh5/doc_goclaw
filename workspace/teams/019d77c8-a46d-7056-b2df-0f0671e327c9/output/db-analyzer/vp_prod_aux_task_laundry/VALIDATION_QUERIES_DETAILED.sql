-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_aux_task_laundry
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'task' AS table_name, count(*) AS record_count FROM vp_prod_aux_task_laundry.task
UNION ALL
SELECT 'task_item', count(*) FROM vp_prod_aux_task_laundry.task_item
UNION ALL
SELECT 'task_service', count(*) FROM vp_prod_aux_task_laundry.task_service
UNION ALL
SELECT 'task_job', count(*) FROM vp_prod_aux_task_laundry.task_job
UNION ALL
SELECT 'task_group', count(*) FROM vp_prod_aux_task_laundry.task_group
UNION ALL
SELECT 'task_discount', count(*) FROM vp_prod_aux_task_laundry.task_discount
UNION ALL
SELECT 'task_cancel_reason', count(*) FROM vp_prod_aux_task_laundry.task_cancel_reason;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 task.serviceId → task_service.id
-- Purpose: Validate all tasks reference valid services
-- Expected: 0 rows
SELECT 
    'task → task_service (serviceId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task t
LEFT JOIN vp_prod_aux_task_laundry.task_service ts ON t.serviceId = ts.id
WHERE ts.id IS NULL AND t.serviceId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 task.cancelReasonId → task_cancel_reason.id
-- Purpose: Validate cancel reasons exist
-- Expected: 0 rows (all NULL in task table)
SELECT 
    'task → task_cancel_reason (cancelReasonId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task t
LEFT JOIN vp_prod_aux_task_laundry.task_cancel_reason tcr ON t.cancelReasonId = tcr.id
WHERE tcr.id IS NULL AND t.cancelReasonId IS NOT NULL
HAVING count(*) > 0;

-- 2.3 task.parentTaskId → task.id (Self-reference)
-- Purpose: Validate parent tasks exist
SELECT 
    'task → task (parentTaskId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task t
LEFT JOIN vp_prod_aux_task_laundry.task parent ON t.parentTaskId = parent.id
WHERE parent.id IS NULL AND t.parentTaskId IS NOT NULL
HAVING count(*) > 0;

-- 2.4 task_group.parentGroupId → task_group.id (Self-reference)
-- Purpose: Validate parent groups exist
SELECT 
    'task_group → task_group (parentGroupId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_group tg
LEFT JOIN vp_prod_aux_task_laundry.task_group parent ON tg.parentGroupId = parent.id
WHERE parent.id IS NULL AND tg.parentGroupId IS NOT NULL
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
FROM vp_prod_aux_task_laundry.task t
LEFT JOIN vp_prod_ops_pms_profile.Profile p ON t.guestId = p.id
WHERE p.id IS NULL AND t.guestId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 task → Reservation (reservationId)
-- Purpose: Validate reservation references
SELECT 
    'task → Reservation (reservationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task t
LEFT JOIN vp_prod_res_booking.Reservation r ON t.reservationId = r.ID
WHERE r.ID IS NULL AND t.reservationId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 task → pro_hotel (hotelId)
-- Purpose: Validate hotel references
SELECT 
    'task → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task t
LEFT JOIN vp_prod_pms_property.pro_hotel h ON t.hotelId = h.id
WHERE h.id IS NULL AND t.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 task → Organization (organizationId)
-- Purpose: Validate organization references
SELECT 
    'task → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task t
LEFT JOIN vp_prod_ops_front_office.Organization o ON t.organizationId = o.Id
WHERE o.Id IS NULL AND t.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.5 task_item → pro_hotel (hotelId)
SELECT 
    'task_item → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_item ti
LEFT JOIN vp_prod_pms_property.pro_hotel h ON ti.hotelId = h.id
WHERE h.id IS NULL AND ti.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.6 task_item → Organization (organizationId)
SELECT 
    'task_item → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_item ti
LEFT JOIN vp_prod_ops_front_office.Organization o ON ti.organizationId = o.Id
WHERE o.Id IS NULL AND ti.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.7 task_service → pro_hotel (hotelId)
SELECT 
    'task_service → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_service ts
LEFT JOIN vp_prod_pms_property.pro_hotel h ON ts.hotelId = h.id
WHERE h.id IS NULL AND ts.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.8 task_service → Organization (organizationId)
SELECT 
    'task_service → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_service ts
LEFT JOIN vp_prod_ops_front_office.Organization o ON ts.organizationId = o.Id
WHERE o.Id IS NULL AND ts.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.9 task_job → pro_hotel (hotelId)
SELECT 
    'task_job → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_job tj
LEFT JOIN vp_prod_pms_property.pro_hotel h ON tj.hotelId = h.id
WHERE h.id IS NULL AND tj.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.10 task_job → Organization (organizationId)
SELECT 
    'task_job → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_job tj
LEFT JOIN vp_prod_ops_front_office.Organization o ON tj.organizationId = o.Id
WHERE o.Id IS NULL AND tj.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.11 task_group → pro_hotel (hotelId)
SELECT 
    'task_group → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_group tg
LEFT JOIN vp_prod_pms_property.pro_hotel h ON tg.hotelId = h.id
WHERE h.id IS NULL AND tg.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.12 task_group → Organization (organizationId)
SELECT 
    'task_group → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_group tg
LEFT JOIN vp_prod_ops_front_office.Organization o ON tg.organizationId = o.Id
WHERE o.Id IS NULL AND tg.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.13 task_discount → pro_hotel (hotelId)
SELECT 
    'task_discount → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_discount td
LEFT JOIN vp_prod_pms_property.pro_hotel h ON td.hotelId = h.id
WHERE h.id IS NULL AND td.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.14 task_discount → Organization (organizationId)
SELECT 
    'task_discount → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_discount td
LEFT JOIN vp_prod_ops_front_office.Organization o ON td.organizationId = o.Id
WHERE o.Id IS NULL AND td.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.15 task_cancel_reason → pro_hotel (hotelId)
SELECT 
    'task_cancel_reason → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_cancel_reason tcr
LEFT JOIN vp_prod_pms_property.pro_hotel h ON tcr.hotelId = h.id
WHERE h.id IS NULL AND tcr.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.16 task_cancel_reason → Organization (organizationId)
SELECT 
    'task_cancel_reason → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_task_laundry.task_cancel_reason tcr
LEFT JOIN vp_prod_ops_front_office.Organization o ON tcr.organizationId = o.Id
WHERE o.Id IS NULL AND tcr.organizationId IS NOT NULL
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
    FROM vp_prod_aux_task_laundry.task
    GROUP BY id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.2 task state valid values
SELECT 
    'task State Values' AS check_name,
    state,
    count(*) AS count
FROM vp_prod_aux_task_laundry.task
WHERE state IS NOT NULL
  AND state NOT IN ('NEW', 'INPROGRESS', 'ONHOLD', 'DONE', 'COMPLETE', 'CANCEL')
GROUP BY state;

-- 4.3 task priority valid values
SELECT 
    'task Priority Values' AS check_name,
    priority,
    count(*) AS count
FROM vp_prod_aux_task_laundry.task
WHERE priority IS NOT NULL
  AND priority NOT IN ('high', 'medium', 'low')
GROUP BY priority;

-- 4.4 task group valid values
SELECT 
    'task Group Values' AS check_name,
    group,
    count(*) AS count
FROM vp_prod_aux_task_laundry.task
WHERE group IS NOT NULL
  AND group NOT IN ('CUSTOMER', 'HOTEL', 'RESTAURANT')
GROUP BY group;

-- 4.5 task_item isDeleted valid values
SELECT 
    'task_item isDeleted Values' AS check_name,
    isDeleted,
    count(*) AS count
FROM vp_prod_aux_task_laundry.task_item
WHERE isDeleted IS NOT NULL
  AND isDeleted NOT IN (0, 1)
GROUP BY isDeleted;

-- 4.6 task_service costType valid values
SELECT 
    'task_service costType Values' AS check_name,
    costType,
    count(*) AS count
FROM vp_prod_aux_task_laundry.task_service
WHERE costType IS NOT NULL
  AND costType NOT IN ('percent', 'cost')
GROUP BY costType;

-- 4.7 task_job type valid values
SELECT 
    'task_job type Values' AS check_name,
    type,
    count(*) AS count
FROM vp_prod_aux_task_laundry.task_job
WHERE type IS NOT NULL
  AND type NOT IN ('JOB', 'EXTRA')
GROUP BY type;

-- 4.8 task_group category valid values
SELECT 
    'task_group category Values' AS check_name,
    category,
    count(*) AS count
FROM vp_prod_aux_task_laundry.task_group
WHERE category IS NOT NULL
  AND category NOT IN ('GROUP', 'DEPARTMENT')
GROUP BY category;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 task fields with high NULL rates
SELECT 
    'task guestId NULL' AS check_name,
    countIf(guestId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_laundry.task;

-- 5.2 task roomId NULL rate
SELECT 
    'task roomId NULL' AS check_name,
    countIf(roomId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_laundry.task;

-- 5.3 task cancelReasonId NULL rate
SELECT 
    'task cancelReasonId NULL' AS check_name,
    countIf(cancelReasonId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_laundry.task;

-- 5.4 task reporterId NULL rate
SELECT 
    'task reporterId NULL' AS check_name,
    countIf(reporterId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_task_laundry.task;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 task by state
SELECT 
    state,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_laundry.task
GROUP BY state
ORDER BY count DESC;

-- 6.2 task by priority
SELECT 
    priority,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_laundry.task
GROUP BY priority
ORDER BY count DESC;

-- 6.3 task by group
SELECT 
    group,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_laundry.task
GROUP BY group
ORDER BY count DESC;

-- 6.4 task_item by source
SELECT 
    source,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_laundry.task_item
GROUP BY source
ORDER BY count DESC;

-- 6.5 task_service by SLA
SELECT 
    sla,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_laundry.task_service
GROUP BY sla
ORDER BY sla;

-- 6.6 task_job by type
SELECT 
    type,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_laundry.task_job
GROUP BY type
ORDER BY count DESC;

-- 6.7 task_group by category
SELECT 
    category,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_laundry.task_group
GROUP BY category
ORDER BY count DESC;

-- 6.8 task_discount by percent
SELECT 
    percent,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_task_laundry.task_discount
GROUP BY percent
ORDER BY percent;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
