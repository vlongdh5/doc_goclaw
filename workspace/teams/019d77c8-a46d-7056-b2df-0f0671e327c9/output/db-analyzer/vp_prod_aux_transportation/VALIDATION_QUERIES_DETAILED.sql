-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_aux_transportation
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'task' AS table_name, count(*) AS record_count FROM vp_prod_aux_transportation.task
UNION ALL
SELECT 'vehicle', count(*) FROM vp_prod_aux_transportation.vehicle
UNION ALL
SELECT 'vehicle_type', count(*) FROM vp_prod_aux_transportation.vehicle_type
UNION ALL
SELECT 'route', count(*) FROM vp_prod_aux_transportation.route
UNION ALL
SELECT 'pickup_location', count(*) FROM vp_prod_aux_transportation.pickup_location;

-- ============================================================
-- SECTION 2: WITHIN-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 task.vehicleId → vehicle.id
-- Purpose: Validate all tasks reference valid vehicles
-- Expected: 0 rows
SELECT 
    'task → vehicle (vehicleId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_aux_transportation.vehicle v ON t.vehicleId = v.id
WHERE v.id IS NULL AND t.vehicleId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 task.vehicleTypeId → vehicle_type.id
-- Purpose: Validate all tasks reference valid vehicle types
-- Expected: 42 rows
SELECT 
    'task → vehicle_type (vehicleTypeId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_aux_transportation.vehicle_type vt ON t.vehicleTypeId = vt.id
WHERE vt.id IS NULL AND t.vehicleTypeId IS NOT NULL
HAVING count(*) > 0;

-- 2.3 task.routeId → route.id
-- Purpose: Validate all tasks reference valid routes
-- Expected: 0 rows
SELECT 
    'task → route (routeId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_aux_transportation.route r ON t.routeId = r.id
WHERE r.id IS NULL AND t.routeId IS NOT NULL
HAVING count(*) > 0;

-- 2.4 task.pickupLocationId → pickup_location.id
-- Purpose: Validate all tasks reference valid pickup locations
-- Expected: 0 rows
SELECT 
    'task → pickup_location (pickupLocationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_aux_transportation.pickup_location pl ON t.pickupLocationId = pl.id
WHERE pl.id IS NULL AND t.pickupLocationId IS NOT NULL
HAVING count(*) > 0;

-- 2.5 vehicle.typeId → vehicle_type.id
-- Purpose: Validate all vehicles reference valid vehicle types
-- Expected: 0 rows
SELECT 
    'vehicle → vehicle_type (typeId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.vehicle v
LEFT JOIN vp_prod_aux_transportation.vehicle_type vt ON v.typeId = vt.id
WHERE vt.id IS NULL AND v.typeId IS NOT NULL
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
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_ops_pms_profile.Profile p ON t.guestId = p.id
WHERE p.id IS NULL AND t.guestId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 task → Reservation (reservationId)
-- Purpose: Validate reservation references
SELECT 
    'task → Reservation (reservationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_res_booking.Reservation r ON t.reservationId = r.ID
WHERE r.ID IS NULL AND t.reservationId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 task → pro_hotel (hotelId)
-- Purpose: Validate hotel references
SELECT 
    'task → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_pms_property.pro_hotel h ON t.hotelId = h.id
WHERE h.id IS NULL AND t.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 task → Organization (organizationId)
-- Purpose: Validate organization references
SELECT 
    'task → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.task t
LEFT JOIN vp_prod_ops_front_office.Organization o ON t.organizationId = o.Id
WHERE o.Id IS NULL AND t.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.5 vehicle → pro_hotel (propertyId)
SELECT 
    'vehicle → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.vehicle v
LEFT JOIN vp_prod_pms_property.pro_hotel h ON v.propertyId = h.id
WHERE h.id IS NULL AND v.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.6 vehicle → Organization (organizationId)
SELECT 
    'vehicle → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.vehicle v
LEFT JOIN vp_prod_ops_front_office.Organization o ON v.organizationId = o.Id
WHERE o.Id IS NULL AND v.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.7 route → pro_hotel (propertyId)
SELECT 
    'route → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.route r
LEFT JOIN vp_prod_pms_property.pro_hotel h ON r.propertyId = h.id
WHERE h.id IS NULL AND r.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.8 route → Organization (organizationId)
SELECT 
    'route → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.route r
LEFT JOIN vp_prod_ops_front_office.Organization o ON r.organizationId = o.Id
WHERE o.Id IS NULL AND r.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.9 pickup_location → pro_hotel (propertyId)
SELECT 
    'pickup_location → pro_hotel (propertyId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.pickup_location pl
LEFT JOIN vp_prod_pms_property.pro_hotel h ON pl.propertyId = h.id
WHERE h.id IS NULL AND pl.propertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.10 pickup_location → Organization (organizationId)
SELECT 
    'pickup_location → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_aux_transportation.pickup_location pl
LEFT JOIN vp_prod_ops_front_office.Organization o ON pl.organizationId = o.Id
WHERE o.Id IS NULL AND pl.organizationId IS NOT NULL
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
    FROM vp_prod_aux_transportation.task
    GROUP BY id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.2 task state valid values
SELECT 
    'task State Values' AS check_name,
    state,
    count(*) AS count
FROM vp_prod_aux_transportation.task
WHERE state IS NOT NULL
  AND state NOT IN ('NEW', 'INPROGRESS', 'ONHOLD', 'DONE', 'COMPLETE', 'CANCEL')
GROUP BY state;

-- 4.3 task priority valid values
SELECT 
    'task Priority Values' AS check_name,
    priority,
    count(*) AS count
FROM vp_prod_aux_transportation.task
WHERE priority IS NOT NULL
  AND priority NOT IN ('high', 'medium', 'low')
GROUP BY priority;

-- 4.4 task transportType valid values
SELECT 
    'task TransportType Values' AS check_name,
    transportType,
    count(*) AS count
FROM vp_prod_aux_transportation.task
WHERE transportType IS NOT NULL
  AND transportType NOT IN ('arrival', 'departure', 'round-trip', 'internal_transfer')
GROUP BY transportType;

-- 4.5 vehicle status valid values
SELECT 
    'vehicle Status Values' AS check_name,
    status,
    count(*) AS count
FROM vp_prod_aux_transportation.vehicle
WHERE status IS NOT NULL
  AND status NOT IN (0, 1)
GROUP BY status;

-- 4.6 vehicle isDeleted valid values
SELECT 
    'vehicle isDeleted Values' AS check_name,
    isDeleted,
    count(*) AS count
FROM vp_prod_aux_transportation.vehicle
WHERE isDeleted IS NOT NULL
  AND isDeleted NOT IN (0, 1)
GROUP BY isDeleted;

-- 4.7 route status valid values
SELECT 
    'route Status Values' AS check_name,
    status,
    count(*) AS count
FROM vp_prod_aux_transportation.route
WHERE status IS NOT NULL
  AND status NOT IN (0, 1)
GROUP BY status;

-- 4.8 route isDeleted valid values
SELECT 
    'route isDeleted Values' AS check_name,
    isDeleted,
    count(*) AS count
FROM vp_prod_aux_transportation.route
WHERE isDeleted IS NOT NULL
  AND isDeleted NOT IN (0, 1)
GROUP BY isDeleted;

-- 4.9 pickup_location isDeleted valid values
SELECT 
    'pickup_location isDeleted Values' AS check_name,
    isDeleted,
    count(*) AS count
FROM vp_prod_aux_transportation.pickup_location
WHERE isDeleted IS NOT NULL
  AND isDeleted NOT IN (0, 1)
GROUP BY isDeleted;

-- 4.10 pickup_location countryCode valid values
SELECT 
    'pickup_location CountryCode Values' AS check_name,
    countryCode,
    count(*) AS count
FROM vp_prod_aux_transportation.pickup_location
WHERE countryCode IS NOT NULL
  AND countryCode NOT IN ('VN', 'PH', 'KH')
GROUP BY countryCode;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 task guestId NULL rate
SELECT 
    'task guestId NULL' AS check_name,
    countIf(guestId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_transportation.task;

-- 5.2 task vehicleId NULL rate
SELECT 
    'task vehicleId NULL' AS check_name,
    countIf(vehicleId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_transportation.task;

-- 5.3 task routeId NULL rate
SELECT 
    'task routeId NULL' AS check_name,
    countIf(routeId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_transportation.task;

-- 5.4 task pickupLocationId NULL rate
SELECT 
    'task pickupLocationId NULL' AS check_name,
    countIf(pickupLocationId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_transportation.task;

-- 5.5 vehicle typeId NULL rate
SELECT 
    'vehicle typeId NULL' AS check_name,
    countIf(typeId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_aux_transportation.vehicle;

-- ============================================================
-- SECTION 6: STATISTICS QUERIES
-- ============================================================

-- 6.1 task by state
SELECT 
    state,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_transportation.task
GROUP BY state
ORDER BY count DESC;

-- 6.2 task by priority
SELECT 
    priority,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_transportation.task
GROUP BY priority
ORDER BY count DESC;

-- 6.3 task by transportType
SELECT 
    transportType,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_transportation.task
GROUP BY transportType
ORDER BY count DESC;

-- 6.4 vehicle by status
SELECT 
    status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_transportation.vehicle
GROUP BY status
ORDER BY status;

-- 6.5 vehicle_type by numberOfSeats
SELECT 
    numberOfSeats,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_transportation.vehicle_type
GROUP BY numberOfSeats
ORDER BY numberOfSeats;

-- 6.6 route by status
SELECT 
    status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_transportation.route
GROUP BY status
ORDER BY status;

-- 6.7 pickup_location by countryCode
SELECT 
    countryCode,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_aux_transportation.pickup_location
GROUP BY countryCode
ORDER BY count DESC;

-- 6.8 task passenger stats
SELECT 
    'task Passenger Stats' AS metric,
    avg(numOfAdult) AS avg_adults,
    avg(numOfChild) AS avg_children,
    avg(numOfFOC) AS avg_foc,
    max(numOfAdult) AS max_adults,
    max(numOfChild) AS max_children
FROM vp_prod_aux_transportation.task
WHERE numOfAdult IS NOT NULL;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
