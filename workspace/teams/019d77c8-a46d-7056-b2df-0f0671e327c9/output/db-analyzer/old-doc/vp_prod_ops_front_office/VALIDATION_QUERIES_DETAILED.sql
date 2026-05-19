-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ops_front_office
-- Generated: 2026-05-03
-- Total Relationships: 130

-- ============================================
-- INTERNAL FK VALIDATION (13 FKs)
-- ============================================

-- Relationship #1: Reservation.OriginId -> ReservationOrigin.Id
-- Type: internal
-- Expected Status: WARN (57.95% match)

SELECT 
    'Reservation.OriginId -> ReservationOrigin.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.OriginId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.Reservation s
LEFT JOIN vp_prod_ops_front_office.ReservationOrigin t ON s.OriginId = t.Id
LIMIT 1000;


-- Relationship #2: PmsProfile.ParentId -> PmsProfile.Id
-- Type: internal
-- Expected Status: NOT_USED (0% match - self-reference not populated)

SELECT 
    'PmsProfile.ParentId -> PmsProfile.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ParentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.PmsProfile s
LEFT JOIN vp_prod_ops_front_office.PmsProfile t ON s.ParentId = t.Id
LIMIT 1000;


-- Relationship #3: PmsProfile.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: NOT_USED (0% match - FK not populated)

SELECT 
    'PmsProfile.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.PmsProfile s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- Relationship #4: ReservationAlert.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: FAIL (0% match - encoding mismatch)

SELECT 
    'ReservationAlert.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.ReservationAlert s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- Relationship #5: RoomAssignment.RoomId -> Room.Id
-- Type: internal
-- Expected Status: PASS (100% match)

SELECT 
    'RoomAssignment.RoomId -> Room.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.RoomId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.RoomAssignment s
LEFT JOIN vp_prod_ops_front_office.Room t ON s.RoomId = t.Id
LIMIT 1000;


-- Relationship #6: RoomAssignment.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: FAIL (0% match - encoding mismatch)

SELECT 
    'RoomAssignment.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.RoomAssignment s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- Relationship #7: ReservationRoomRate.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: FAIL (0% match - encoding mismatch)

SELECT 
    'ReservationRoomRate.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.ReservationRoomRate s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- Relationship #8: Staying.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: FAIL (0% match - encoding mismatch)

SELECT 
    'Staying.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.Staying s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- Relationship #9: Cancellation.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: FAIL (0% match - encoding mismatch)

SELECT 
    'Cancellation.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.Cancellation s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- Relationship #10: SpecialRequest.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: FAIL (0% match - encoding mismatch)

SELECT 
    'SpecialRequest.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.SpecialRequest s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- Relationship #11: ReservationPayment.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: PASS (100% match)

SELECT 
    'ReservationPayment.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.ReservationPayment s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- Relationship #12: CheckIn.ReservationId -> Reservation.Id
-- Type: internal
-- Expected Status: FAIL (0% match - encoding mismatch)

SELECT 
    'CheckIn.ReservationId -> Reservation.Id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.Id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.Id IS NULL AND s.ReservationId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_front_office.CheckIn s
LEFT JOIN vp_prod_ops_front_office.Reservation t ON s.ReservationId = t.Id
LIMIT 1000;


-- ============================================
-- EXTERNAL FK VALIDATION (117 FKs)
-- ============================================
-- Note: External FKs reference tables in other databases
-- Cannot be validated within this database context
-- See EXTERNAL_JOIN_VALIDATION.sql for cross-database validation

-- External FKs to vp_prod_pms_property:
-- - Reservation.PropertyId -> pro_hotel.id
-- - Reservation.RoomTypeId -> pro_room_type.id
-- - Reservation.RoomClassId -> pro_room_class.id
-- - Room.RoomTypeId -> pro_room_type.id
-- - Room.RoomClassId -> pro_room_class.id
-- - Room.PropertyId -> pro_hotel.id
-- - Room.FloorId -> pro_floor.id
-- - Room.BlockId -> pro_block.id
-- ... (see RELATIONSHIP_MATRIX.csv for complete list)

-- External FKs to vp_prod_pms_rate:
-- - Reservation.RatePlanId -> RatePlan.ratePlanId
-- - Reservation.RateCode -> RatePlan.ratePlanCode
-- - Reservation.SourceCode -> Source.id
-- - Reservation.MarketCode -> Market.id
-- - Reservation.BlockBookingId -> Allotment.id
-- ... (see RELATIONSHIP_MATRIX.csv for complete list)

-- External FKs to Organization (unknown database):
-- - Reservation.OrganizationId -> Organization.id
-- - PmsProfile.OrganizationId -> Organization.id
-- - Staying.OrganizationId -> Organization.id
-- ... (see RELATIONSHIP_MATRIX.csv for complete list)


-- ============================================
-- END OF VALIDATION QUERIES
-- ============================================