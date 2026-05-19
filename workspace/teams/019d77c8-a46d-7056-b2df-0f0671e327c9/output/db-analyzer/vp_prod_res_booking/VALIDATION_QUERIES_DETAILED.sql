-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_res_booking
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'Reservation' AS table_name, count(*) AS record_count FROM vp_prod_res_booking.Reservation
UNION ALL
SELECT 'ReservationProfile', count(*) FROM vp_prod_res_booking.ReservationProfile
UNION ALL
SELECT 'ReservationRoomRate', count(*) FROM vp_prod_res_booking.ReservationRoomRate
UNION ALL
SELECT 'ReservationCancellationInfo', count(*) FROM vp_prod_res_booking.ReservationCancellationInfo
UNION ALL
SELECT 'ReservationGuaranteeInfo', count(*) FROM vp_prod_res_booking.ReservationGuaranteeInfo
UNION ALL
SELECT 'ReservationPaymentHistoryInfo', count(*) FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
UNION ALL
SELECT 'ReservationReferenceID', count(*) FROM vp_prod_res_booking.ReservationReferenceID
UNION ALL
SELECT 'ReservationRequest', count(*) FROM vp_prod_res_booking.ReservationRequest
UNION ALL
SELECT 'ReservationExtra', count(*) FROM vp_prod_res_booking.ReservationExtra;

-- ============================================================
-- SECTION 2: CHILD-TO-PARENT RELATIONSHIPS (WITHIN DATABASE)
-- ============================================================

-- 2.1 ReservationProfile → Reservation
-- Purpose: Validate all profiles reference valid reservations
-- Expected: 450 rows (orphaned profiles)
SELECT 
    'ReservationProfile → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationProfile rp
LEFT JOIN vp_prod_res_booking.Reservation r ON rp.ReservationID = r.ID
WHERE r.ID IS NULL
HAVING count(*) > 0;

-- 2.2 ReservationRoomRate → Reservation
-- Purpose: Validate all room rates reference valid reservations
-- Expected: 587 rows
SELECT 
    'ReservationRoomRate → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationRoomRate rr
LEFT JOIN vp_prod_res_booking.Reservation r ON rr.ReservationID = r.ID
WHERE r.ID IS NULL
HAVING count(*) > 0;

-- 2.3 ReservationCancellationInfo → Reservation
-- Purpose: Validate all cancellations reference valid reservations
-- Expected: 0 rows
SELECT 
    'ReservationCancellationInfo → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationCancellationInfo rc
LEFT JOIN vp_prod_res_booking.Reservation r ON rc.ReservationID = r.ID
WHERE r.ID IS NULL
HAVING count(*) > 0;

-- 2.4 ReservationGuaranteeInfo → Reservation
-- Purpose: Validate all guarantees reference valid reservations
-- Expected: 9 rows
SELECT 
    'ReservationGuaranteeInfo → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationGuaranteeInfo rg
LEFT JOIN vp_prod_res_booking.Reservation r ON rg.ReservationID = r.ID
WHERE r.ID IS NULL
HAVING count(*) > 0;

-- 2.5 ReservationPaymentHistoryInfo → Reservation
-- Purpose: Validate all payment history references valid reservations
-- Expected: 1 row
SELECT 
    'ReservationPaymentHistoryInfo → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo rp
LEFT JOIN vp_prod_res_booking.Reservation r ON rp.ReservationID = r.ID
WHERE r.ID IS NULL
HAVING count(*) > 0;

-- 2.6 ReservationReferenceID → Reservation
-- Purpose: Validate all reference IDs reference valid reservations
-- Expected: 275 rows
SELECT 
    'ReservationReferenceID → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationReferenceID ref
LEFT JOIN vp_prod_res_booking.Reservation r ON ref.ReservationID = r.ID
WHERE r.ID IS NULL
HAVING count(*) > 0;

-- 2.7 ReservationRequest → Reservation
-- Purpose: Validate all requests reference valid reservations
-- Expected: 119 rows
SELECT 
    'ReservationRequest → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationRequest req
LEFT JOIN vp_prod_res_booking.Reservation r ON req.ReservationID = r.ID
WHERE r.ID IS NULL
HAVING count(*) > 0;

-- 2.8 ReservationExtra → Reservation
-- Purpose: Validate all extras reference valid reservations
-- Expected: 585 rows
SELECT 
    'ReservationExtra → Reservation' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationExtra ex
LEFT JOIN vp_prod_res_booking.Reservation r ON ex.ReservationID = r.ID
WHERE r.ID IS NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 ReservationProfile → Profile (IdentityID)
-- Purpose: Validate identity references
SELECT 
    'ReservationProfile → Profile (IdentityID)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationProfile rp
LEFT JOIN vp_prod_ops_pms_profile.Profile p ON rp.IdentityID = p.Id
WHERE p.Id IS NULL AND rp.IdentityID IS NOT NULL
HAVING count(*) > 0;

-- 3.2 Reservation → Organization
-- Purpose: Validate organization references
SELECT 
    'Reservation → Organization' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.Reservation r
LEFT JOIN vp_prod_ops_front_office.Organization o ON r.OrganizationId = o.Id
WHERE o.Id IS NULL AND r.OrganizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 Reservation → pro_hotel (PropertyID)
-- Purpose: Validate property ID references
SELECT 
    'Reservation → pro_hotel (PropertyID)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.Reservation r
LEFT JOIN vp_prod_pms_property.pro_hotel h ON r.PropertyID = h.id
WHERE h.id IS NULL AND r.PropertyID IS NOT NULL
HAVING count(*) > 0;

-- 3.4 Reservation → pro_hotel (PropertyCode)
-- Purpose: Validate property code references
SELECT 
    'Reservation → pro_hotel (PropertyCode)' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_res_booking.Reservation r
LEFT JOIN vp_prod_pms_property.pro_hotel h ON r.PropertyCode = h.code
WHERE h.code IS NULL AND r.PropertyCode IS NOT NULL
HAVING count(*) > 0;

-- 3.5 ReservationRoomRate → pro_roomtype (RoomTypeCode)
-- Purpose: Validate room type code references
SELECT 
    'ReservationRoomRate → pro_roomtype' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_res_booking.ReservationRoomRate rr
LEFT JOIN vp_prod_pms_property.pro_roomtype rt ON rr.RoomTypeCode = rt.code
WHERE rt.code IS NULL AND rr.RoomTypeCode IS NOT NULL
HAVING count(*) > 0;

-- 3.6 ReservationRoomRate → pro_rateplan (RatePlanCode)
-- Purpose: Validate rate plan code references
SELECT 
    'ReservationRoomRate → pro_rateplan' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_res_booking.ReservationRoomRate rr
LEFT JOIN vp_prod_pms_property.pro_rateplan rp ON rr.RatePlanCode = rp.code
WHERE rp.code IS NULL AND rr.RatePlanCode IS NOT NULL
HAVING count(*) > 0;

-- 3.7 ReservationExtra → pro_extra (ExtraCode)
-- Purpose: Validate extra code references
SELECT 
    'ReservationExtra → pro_extra' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_res_booking.ReservationExtra ex
LEFT JOIN vp_prod_pms_property.pro_extra e ON ex.ExtraCode = e.code
WHERE e.code IS NULL AND ex.ExtraCode IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: CODE-BASED VALIDATIONS
-- ============================================================

-- 4.1 Reservation MarketCode → MarketSegment
SELECT 
    'Reservation MarketCode → MarketSegment' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_res_booking.Reservation r
LEFT JOIN vp_prod_ops_front_office.MarketSegment ms ON r.MarketCode = ms.code
WHERE ms.code IS NULL AND r.MarketCode IS NOT NULL
HAVING count(*) > 0;

-- 4.2 Reservation SourceCode → SourceMaster
SELECT 
    'Reservation SourceCode → SourceMaster' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_res_booking.Reservation r
LEFT JOIN vp_prod_ops_front_office.SourceMaster sm ON r.SourceCode = sm.code
WHERE sm.code IS NULL AND r.SourceCode IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 5: POLICY TABLE VALIDATIONS
-- ============================================================

-- 5.1 ReservationCancellationInfo → CancellationPolicy
-- Purpose: Validate cancellation policy references
SELECT 
    'ReservationCancellationInfo → CancellationPolicy' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationCancellationInfo rc
LEFT JOIN vp_prod_ops_front_office.CancellationPolicy cp ON rc.ReservationCancellationPolicyID = cp.Id
WHERE cp.Id IS NULL
HAVING count(*) > 0;

-- 5.2 ReservationGuaranteeInfo → GuaranteePolicy
-- Purpose: Validate guarantee policy references
SELECT 
    'ReservationGuaranteeInfo → GuaranteePolicy' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_res_booking.ReservationGuaranteeInfo rg
LEFT JOIN vp_prod_ops_front_office.GuaranteePolicy gp ON rg.ReservationGuaranteePolicyID = gp.Id
WHERE gp.Id IS NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 6: DATA QUALITY CHECKS
-- ============================================================

-- 6.1 Reservation ID uniqueness
SELECT 
    'Reservation ID Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT ID, count(*) AS cnt
    FROM vp_prod_res_booking.Reservation
    GROUP BY ID
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 6.2 Reservation Status valid values
SELECT 
    'Reservation Status Values' AS check_name,
    Status,
    count(*) AS count
FROM vp_prod_res_booking.Reservation
WHERE Status IS NOT NULL
  AND Status NOT IN (1, 2, 3, 4, 5)
GROUP BY Status;

-- 6.3 Reservation BookingType valid values
SELECT 
    'Reservation BookingType Values' AS check_name,
    BookingType,
    count(*) AS count
FROM vp_prod_res_booking.Reservation
WHERE BookingType IS NOT NULL
  AND BookingType NOT IN (0, 1, 2, 3)
GROUP BY BookingType;

-- 6.4 ReservationProfile ProfileType valid values
SELECT 
    'ReservationProfile ProfileType Values' AS check_name,
    ProfileType,
    count(*) AS count
FROM vp_prod_res_booking.ReservationProfile
WHERE ProfileType IS NOT NULL
  AND ProfileType NOT IN (1, 2, 3)
GROUP BY ProfileType;

-- 6.5 ReservationPaymentHistoryInfo PaymentMethod valid values
SELECT 
    'ReservationPaymentHistoryInfo PaymentMethod Values' AS check_name,
    PaymentMethod,
    count(*) AS count
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
WHERE PaymentMethod IS NOT NULL
  AND PaymentMethod NOT IN (0, 1, 2, 3, 4)
GROUP BY PaymentMethod;

-- 6.6 ReservationReferenceID Type valid values
SELECT 
    'ReservationReferenceID Type Values' AS check_name,
    Type,
    count(*) AS count
FROM vp_prod_res_booking.ReservationReferenceID
WHERE Type IS NOT NULL
  AND Type NOT IN (1, 2, 3, 4)
GROUP BY Type;

-- 6.7 ReservationRequest RequestType valid values
SELECT 
    'ReservationRequest RequestType Values' AS check_name,
    RequestType,
    count(*) AS count
FROM vp_prod_res_booking.ReservationRequest
WHERE RequestType IS NOT NULL
  AND RequestType NOT IN (1, 2, 3, 4, 5, 6)
GROUP BY RequestType;

-- 6.8 ReservationExtra Type valid values
SELECT 
    'ReservationExtra Type Values' AS check_name,
    Type,
    count(*) AS count
FROM vp_prod_res_booking.ReservationExtra
WHERE Type IS NOT NULL
  AND Type NOT IN (1, 2, 3, 4, 5)
GROUP BY Type;

-- ============================================================
-- SECTION 7: ORPHAN SUMMARY QUERY
-- ============================================================

-- Summary of all orphan relationships within database
WITH orphan_checks AS (
    SELECT 'ReservationProfile → Reservation' AS relationship, count(*) AS orphans
    FROM vp_prod_res_booking.ReservationProfile rp
    LEFT JOIN vp_prod_res_booking.Reservation r ON rp.ReservationID = r.ID
    WHERE r.ID IS NULL
    UNION ALL
    SELECT 'ReservationRoomRate → Reservation', count(*)
    FROM vp_prod_res_booking.ReservationRoomRate rr
    LEFT JOIN vp_prod_res_booking.Reservation r ON rr.ReservationID = r.ID
    WHERE r.ID IS NULL
    UNION ALL
    SELECT 'ReservationCancellationInfo → Reservation', count(*)
    FROM vp_prod_res_booking.ReservationCancellationInfo rc
    LEFT JOIN vp_prod_res_booking.Reservation r ON rc.ReservationID = r.ID
    WHERE r.ID IS NULL
    UNION ALL
    SELECT 'ReservationGuaranteeInfo → Reservation', count(*)
    FROM vp_prod_res_booking.ReservationGuaranteeInfo rg
    LEFT JOIN vp_prod_res_booking.Reservation r ON rg.ReservationID = r.ID
    WHERE r.ID IS NULL
    UNION ALL
    SELECT 'ReservationPaymentHistoryInfo → Reservation', count(*)
    FROM vp_prod_res_booking.ReservationPaymentHistoryInfo rp
    LEFT JOIN vp_prod_res_booking.Reservation r ON rp.ReservationID = r.ID
    WHERE r.ID IS NULL
    UNION ALL
    SELECT 'ReservationReferenceID → Reservation', count(*)
    FROM vp_prod_res_booking.ReservationReferenceID ref
    LEFT JOIN vp_prod_res_booking.Reservation r ON ref.ReservationID = r.ID
    WHERE r.ID IS NULL
    UNION ALL
    SELECT 'ReservationRequest → Reservation', count(*)
    FROM vp_prod_res_booking.ReservationRequest req
    LEFT JOIN vp_prod_res_booking.Reservation r ON req.ReservationID = r.ID
    WHERE r.ID IS NULL
    UNION ALL
    SELECT 'ReservationExtra → Reservation', count(*)
    FROM vp_prod_res_booking.ReservationExtra ex
    LEFT JOIN vp_prod_res_booking.Reservation r ON ex.ReservationID = r.ID
    WHERE r.ID IS NULL
)
SELECT * FROM orphan_checks WHERE orphans > 0 ORDER BY orphans DESC;

-- ============================================================
-- SECTION 8: STATISTICS QUERIES
-- ============================================================

-- 8.1 Reservation by Status
SELECT 
    Status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_res_booking.Reservation
GROUP BY Status
ORDER BY Status;

-- 8.2 Reservation by DistributionChannel
SELECT 
    DistributionChannel,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_res_booking.Reservation
GROUP BY DistributionChannel
ORDER BY count DESC;

-- 8.3 ReservationProfile by ProfileType
SELECT 
    ProfileType,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_res_booking.ReservationProfile
GROUP BY ProfileType
ORDER BY ProfileType;

-- 8.4 ReservationPaymentHistoryInfo by PaymentMethod
SELECT 
    PaymentMethod,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_res_booking.ReservationPaymentHistoryInfo
GROUP BY PaymentMethod
ORDER BY PaymentMethod;

-- 8.5 ReservationReferenceID by Type
SELECT 
    Type,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_res_booking.ReservationReferenceID
GROUP BY Type
ORDER BY Type;

-- 8.6 ReservationRequest by RequestType
SELECT 
    RequestType,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_res_booking.ReservationRequest
GROUP BY RequestType
ORDER BY RequestType;

-- 8.7 ReservationExtra by Type
SELECT 
    Type,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_res_booking.ReservationExtra
GROUP BY Type
ORDER BY Type;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
