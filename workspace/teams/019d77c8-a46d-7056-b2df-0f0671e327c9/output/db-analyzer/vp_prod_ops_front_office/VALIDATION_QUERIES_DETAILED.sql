-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_ops_front_office
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: CORE TABLE RELATIONSHIPS
-- ============================================================

-- 1.1 Reservation → Staying (Core relationship)
-- Purpose: Validate all reservations have corresponding stays
-- Expected: 0 rows (all reservations in 'Checkout' or 'Inhouse' should have stays)
SELECT 
    'Reservation → Staying' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.Staying s ON r.ReservationId = s.ReservationId
WHERE s.ReservationId IS NULL 
  AND r.Status IN ('Checkout', 'Inhouse')
HAVING count(*) > 0;

-- 1.2 Reservation → RoomAssignment
-- Purpose: Validate room assignments exist for reservations
-- Expected: 0 rows
SELECT 
    'Reservation → RoomAssignment' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.RoomAssignment ra ON r.ReservationId = ra.ReservationId
WHERE ra.ReservationId IS NULL 
  AND r.Status IN ('Checkout', 'Inhouse')
HAVING count(*) > 0;

-- 1.3 Reservation → CheckIn
-- Purpose: Validate check-in records exist
-- Expected: Small number of rows (some reservations may not have check-in yet)
SELECT 
    'Reservation → CheckIn' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.CheckIn ci ON r.ReservationId = ci.ReservationId
WHERE ci.ReservationId IS NULL 
  AND r.Status = 'Checkout'
HAVING count(*) > 0;

-- ============================================================
-- SECTION 2: PROFILE RELATIONSHIPS (PII - Cannot validate directly)
-- ============================================================

-- 2.1 Reservation → PmsProfile (mainGuestProfileId)
-- Note: PII table, validation requires special access
-- Query template for when access is available:
/*
SELECT 
    'Reservation → PmsProfile (mainGuest)' AS relationship,
    count(*) AS orphan_count
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.mainGuestProfileId = p.Id
WHERE p.Id IS NULL 
  AND r.mainGuestProfileId IS NOT NULL
HAVING count(*) > 0;
*/

-- 2.2 Staying → PmsProfile
-- Note: PII table, validation requires special access
/*
SELECT 
    'Staying → PmsProfile' AS relationship,
    count(*) AS orphan_count
FROM vp_prod_ops_front_office.Staying s
LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON s.ProfileId = p.Id
WHERE p.Id IS NULL 
  AND s.ProfileId IS NOT NULL
HAVING count(*) > 0;
*/

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 Reservation → pro_hotel (via PropertyId)
-- Purpose: Validate property references exist
-- Note: Requires binToString conversion
SELECT 
    'Reservation → pro_hotel' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(r.PropertyId) = h.id
WHERE h.id IS NULL
HAVING count(*) > 0;

-- 3.2 Staying → pro_hotel
SELECT 
    'Staying → pro_hotel' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Staying s
LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(s.PropertyId) = h.id
WHERE h.id IS NULL
HAVING count(*) > 0;

-- 3.3 Room → pro_hotel
SELECT 
    'Room → pro_hotel' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Room rm
LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(rm.PropertyId) = h.id
WHERE h.id IS NULL
HAVING count(*) > 0;

-- 3.4 RoomAssignment → pro_hotel
SELECT 
    'RoomAssignment → pro_hotel' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.RoomAssignment ra
LEFT JOIN vp_prod_pms_property.pro_hotel h ON binToString(ra.PropertyId) = h.id
WHERE h.id IS NULL
HAVING count(*) > 0;

-- 3.5 Reservation → RoomType (cross-db to pms_rate)
SELECT 
    'Reservation → RoomType' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_pms_rate.RoomType rt ON binToString(r.RoomTypeId) = rt.uuid_id
WHERE rt.uuid_id IS NULL 
  AND r.RoomTypeId IS NOT NULL
HAVING count(*) > 0;

-- 3.6 Reservation → RoomClass
SELECT 
    'Reservation → RoomClass' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_pms_rate.RoomClass rc ON binToString(r.RoomClassId) = rc.uuid_id
WHERE rc.uuid_id IS NULL 
  AND r.RoomClassId IS NOT NULL
HAVING count(*) > 0;

-- 3.7 Reservation → RatePlan
SELECT 
    'Reservation → RatePlan' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_pms_rate.RatePlan rp ON binToString(r.RatePlanId) = rp.uuid_id
WHERE rp.uuid_id IS NULL 
  AND r.RatePlanId IS NOT NULL
HAVING count(*) > 0;

-- 3.8 Room → RoomType
SELECT 
    'Room → RoomType' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Room rm
LEFT JOIN vp_prod_pms_rate.RoomType rt ON binToString(rm.RoomTypeId) = rt.uuid_id
WHERE rt.uuid_id IS NULL 
  AND rm.RoomTypeId IS NOT NULL
HAVING count(*) > 0;

-- 3.9 Room → RoomClass
SELECT 
    'Room → RoomClass' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Room rm
LEFT JOIN vp_prod_pms_rate.RoomClass rc ON binToString(rm.RoomClassId) = rc.uuid_id
WHERE rc.uuid_id IS NULL 
  AND rm.RoomClassId IS NOT NULL
HAVING count(*) > 0;

-- 3.10 RoomAssignment → RoomType
SELECT 
    'RoomAssignment → RoomType' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.RoomAssignment ra
LEFT JOIN vp_prod_pms_rate.RoomType rt ON binToString(ra.RoomTypeId) = rt.uuid_id
WHERE rt.uuid_id IS NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: CONFIGURATION TABLE RELATIONSHIPS
-- ============================================================

-- 4.1 Reservation → ReservationOrigin
SELECT 
    'Reservation → ReservationOrigin' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.ReservationOrigin ro ON r.OriginId = ro.Id
WHERE ro.Id IS NULL 
  AND r.OriginId IS NOT NULL
HAVING count(*) > 0;

-- 4.2 Reservation → PurposeOfStay
SELECT 
    'Reservation → PurposeOfStay' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.PurposeOfStay pos ON r.PurposeOfStayId = pos.Id
WHERE pos.Id IS NULL 
  AND r.PurposeOfStayId IS NOT NULL
HAVING count(*) > 0;

-- 4.3 ReservationAlert → Reservation
SELECT 
    'ReservationAlert → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.ReservationAlert ra
LEFT JOIN vp_prod_ops_front_office.Reservation r ON ra.ReservationId = r.ReservationId
WHERE r.ReservationId IS NULL
HAVING count(*) > 0;

-- 4.4 ReservationAlert → AlertConfig
SELECT 
    'ReservationAlert → AlertConfig' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.ReservationAlert ra
LEFT JOIN vp_prod_ops_front_office.AlertConfig ac ON ra.CodeId = ac.Id
WHERE ac.Id IS NULL
HAVING count(*) > 0;

-- 4.5 ReservationRoomRate → Reservation
SELECT 
    'ReservationRoomRate → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.ReservationRoomRate rrr
LEFT JOIN vp_prod_ops_front_office.Reservation r ON rrr.ReservationId = r.ReservationId
WHERE r.ReservationId IS NULL
HAVING count(*) > 0;

-- 4.6 ReservationPayment → Reservation
SELECT 
    'ReservationPayment → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.ReservationPayment rp
LEFT JOIN vp_prod_ops_front_office.Reservation r ON rp.ReservationId = r.ReservationId
WHERE r.ReservationId IS NULL
HAVING count(*) > 0;

-- 4.7 ReservationPayment → PaymentMethodConfig
SELECT 
    'ReservationPayment → PaymentMethodConfig' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.ReservationPayment rp
LEFT JOIN vp_prod_ops_front_office.PaymentMethodConfig pmc ON rp.PaymentMethodId = pmc.Id
WHERE pmc.Id IS NULL 
  AND rp.PaymentMethodId IS NOT NULL
HAVING count(*) > 0;

-- 4.8 SpecialRequest → Reservation
SELECT 
    'SpecialRequest → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.SpecialRequest sr
LEFT JOIN vp_prod_ops_front_office.Reservation r ON sr.ReservationId = r.ReservationId
WHERE r.ReservationId IS NULL
HAVING count(*) > 0;

-- 4.9 Cancellation → Reservation
SELECT 
    'Cancellation → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Cancellation c
LEFT JOIN vp_prod_ops_front_office.Reservation r ON c.ReservationId = r.ReservationId
WHERE r.ReservationId IS NULL
HAVING count(*) > 0;

-- 4.10 ReservationSnapshot → Reservation
SELECT 
    'ReservationSnapshot → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.ReservationSnapshot rs
LEFT JOIN vp_prod_ops_front_office.Reservation r ON rs.ReservationId = r.ReservationId
WHERE r.ReservationId IS NULL
HAVING count(*) > 0;

-- 4.11 StayingSnapshot → Staying
SELECT 
    'StayingSnapshot → Staying' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.StayingSnapshot ss
LEFT JOIN vp_prod_ops_front_office.Staying s ON ss.StayingId = s.Id
WHERE s.Id IS NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 5: ROOM & ASSIGNMENT RELATIONSHIPS
-- ============================================================

-- 5.1 RoomAssignment → Room
SELECT 
    'RoomAssignment → Room' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.RoomAssignment ra
LEFT JOIN vp_prod_ops_front_office.Room rm ON ra.RoomId = rm.Id
WHERE rm.Id IS NULL
HAVING count(*) > 0;

-- 5.2 Room → Floor
SELECT 
    'Room → Floor' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_front_office.Room rm
LEFT JOIN vp_prod_ops_front_office.Floor f ON rm.FloorId = f.Id
WHERE f.Id IS NULL 
  AND rm.FloorId IS NOT NULL
HAVING count(*) > 0;

-- 5.3 Room → pro_block (cross-db)
SELECT 
    'Room → pro_block' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_front_office.Room rm
LEFT JOIN vp_prod_pms_property.pro_block pb ON binToString(rm.BlockId) = pb.id
WHERE pb.id IS NULL 
  AND rm.BlockId IS NOT NULL
HAVING count(*) > 0;

-- 5.4 Staying → RoomAssignment
SELECT 
    'Staying → RoomAssignment' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_front_office.Staying s
LEFT JOIN vp_prod_ops_front_office.RoomAssignment ra ON s.RoomAssignmentId = ra.Id
WHERE ra.Id IS NULL 
  AND s.RoomAssignmentId IS NOT NULL
HAVING count(*) > 0;

-- 5.5 CheckIn → RoomAssignment
SELECT 
    'CheckIn → RoomAssignment' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_front_office.CheckIn ci
LEFT JOIN vp_prod_ops_front_office.RoomAssignment ra ON ci.RoomAssignmentId = ra.Id
WHERE ra.Id IS NULL 
  AND ci.RoomAssignmentId IS NOT NULL
HAVING count(*) > 0;

-- 5.6 Staying → CheckIn
SELECT 
    'Staying → CheckIn' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_front_office.Staying s
LEFT JOIN vp_prod_ops_front_office.CheckIn ci ON s.CheckInId = ci.Id
WHERE ci.Id IS NULL 
  AND s.CheckInId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 6: SELF-REFERENTIAL RELATIONSHIPS
-- ============================================================

-- 6.1 Reservation → Reservation (OriginalReservationId)
SELECT 
    'Reservation → Reservation (Original)' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_front_office.Reservation r
LEFT JOIN vp_prod_ops_front_office.Reservation orig ON r.OriginalReservationId = orig.ReservationId
WHERE orig.ReservationId IS NULL 
  AND r.OriginalReservationId IS NOT NULL
HAVING count(*) > 0;

-- 6.2 PmsProfile → PmsProfile (ParentId)
-- Note: PII table, validation requires special access
/*
SELECT 
    'PmsProfile → PmsProfile (Parent)' AS relationship,
    count(*) AS orphan_count
FROM vp_prod_ops_front_office.PmsProfile p
LEFT JOIN vp_prod_ops_front_office.PmsProfile parent ON p.ParentId = parent.Id
WHERE parent.Id IS NULL 
  AND p.ParentId IS NOT NULL
HAVING count(*) > 0;
*/

-- ============================================================
-- SECTION 7: COMPOSITE KEY VALIDATIONS
-- ============================================================

-- 7.1 Room uniqueness (PropertyId, RoomNumber)
SELECT 
    'Room Uniqueness (PropertyId, RoomNumber)' AS validation,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT PropertyId, RoomNumber, count(*) AS cnt
    FROM vp_prod_ops_front_office.Room
    GROUP BY PropertyId, RoomNumber
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 7.2 Reservation uniqueness (ConfirmationNumber)
SELECT 
    'Reservation Uniqueness (ConfirmationNumber)' AS validation,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT ConfirmationNumber, count(*) AS cnt
    FROM vp_prod_ops_front_office.Reservation
    GROUP BY ConfirmationNumber
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- ============================================================
-- SECTION 8: DATA QUALITY CHECKS
-- ============================================================

-- 8.1 Reservation dates consistency (ArrivalDate <= DepartureDate)
SELECT 
    'Reservation Date Consistency' AS check_name,
    count(*) AS invalid_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.Reservation
WHERE ArrivalDate > DepartureDate
HAVING count(*) > 0;

-- 8.2 RoomAssignment dates consistency
SELECT 
    'RoomAssignment Date Consistency' AS check_name,
    count(*) AS invalid_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.RoomAssignment
WHERE FromDate > ToDate
HAVING count(*) > 0;

-- 8.3 CheckIn dates consistency
SELECT 
    'CheckIn Date Consistency' AS check_name,
    count(*) AS invalid_count,
    'FAIL' AS status
FROM vp_prod_ops_front_office.CheckIn
WHERE ActualCheckoutDate IS NOT NULL 
  AND ActualCheckoutDate < ActualCheckInDate
HAVING count(*) > 0;

-- 8.4 Reservation status values
SELECT 
    'Reservation Status Values' AS check_name,
    Status,
    count(*) AS count
FROM vp_prod_ops_front_office.Reservation
WHERE Status NOT IN ('Reserved', 'Inhouse', 'Checkout', 'Canceled', 'Noshow')
GROUP BY Status;

-- 8.5 Staying status values
SELECT 
    'Staying Status Values' AS check_name,
    Status,
    count(*) AS count
FROM vp_prod_ops_front_office.Staying
WHERE Status NOT IN ('Reserved', 'Precheckin', 'Inhouse', 'Checkout', 'Noshow', 'Canceled')
GROUP BY Status;

-- 8.6 RoomAssignment state values
SELECT 
    'RoomAssignment State Values' AS check_name,
    State,
    count(*) AS count
FROM vp_prod_ops_front_office.RoomAssignment
WHERE State NOT IN ('CHECKIN', 'CHECKOUT', 'DIRTY', 'CLEAN', 'RESERVED', 'PICKUP', 'INSPECTED', 'INACTIVE', 'ACTIVE')
GROUP BY State;

-- ============================================================
-- SECTION 9: ORPHAN SUMMARY QUERY
-- ============================================================

-- Summary of all orphan relationships
WITH orphan_checks AS (
    -- Core relationships
    SELECT 'Reservation → Staying' AS relationship, count(*) AS orphans
    FROM vp_prod_ops_front_office.Reservation r
    LEFT JOIN vp_prod_ops_front_office.Staying s ON r.ReservationId = s.ReservationId
    WHERE s.ReservationId IS NULL AND r.Status IN ('Checkout', 'Inhouse')
    UNION ALL
    SELECT 'Reservation → RoomAssignment', count(*)
    FROM vp_prod_ops_front_office.Reservation r
    LEFT JOIN vp_prod_ops_front_office.RoomAssignment ra ON r.ReservationId = ra.ReservationId
    WHERE ra.ReservationId IS NULL AND r.Status IN ('Checkout', 'Inhouse')
    UNION ALL
    SELECT 'RoomAssignment → Room', count(*)
    FROM vp_prod_ops_front_office.RoomAssignment ra
    LEFT JOIN vp_prod_ops_front_office.Room rm ON ra.RoomId = rm.Id
    WHERE rm.Id IS NULL
    UNION ALL
    SELECT 'Staying → RoomAssignment', count(*)
    FROM vp_prod_ops_front_office.Staying s
    LEFT JOIN vp_prod_ops_front_office.RoomAssignment ra ON s.RoomAssignmentId = ra.Id
    WHERE ra.Id IS NULL AND s.RoomAssignmentId IS NOT NULL
)
SELECT * FROM orphan_checks WHERE orphans > 0;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
