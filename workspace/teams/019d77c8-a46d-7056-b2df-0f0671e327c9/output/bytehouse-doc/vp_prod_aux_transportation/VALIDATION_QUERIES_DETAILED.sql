-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_aux_transportation
-- Generated: 2026-05-03
-- Total Relationships: 23

-- ============================================
-- Relationship #1: vehicle_type.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #2: vehicle_type.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #3: vehicle.typeId -> Type.id
-- Type: external
-- ============================================

-- External FK: Type not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #4: vehicle.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #5: vehicle.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #6: pickup_location.countryCode -> Country.id
-- Type: external
-- ============================================

-- External FK: Country not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #7: pickup_location.stateCode -> State.code
-- Type: external
-- ============================================

-- External FK: State not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #8: pickup_location.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #9: pickup_location.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #10: route.transactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #11: route.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #12: route.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #13: task.guestId -> Guest.id
-- Type: external
-- ============================================

-- External FK: Guest not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #14: task.reservationId -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #15: task.roomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #16: task.routeId -> route.id
-- Type: internal
-- ============================================

SELECT 
    'task.routeId -> route.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.routeId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_aux_transportation.task s
LEFT JOIN vp_prod_aux_transportation.route t ON s.routeId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #17: task.vehicleId -> vehicle.id
-- Type: internal
-- ============================================

SELECT 
    'task.vehicleId -> vehicle.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.vehicleId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_aux_transportation.task s
LEFT JOIN vp_prod_aux_transportation.vehicle t ON s.vehicleId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #18: task.vehicleTypeId -> Vehicletype.id
-- Type: external
-- ============================================

-- External FK: Vehicletype not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #19: task.pickupLocationId -> Pickuplocation.id
-- Type: external
-- ============================================

-- External FK: Pickuplocation not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #20: task.groupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #21: task.assigneedId -> Assigneed.id
-- Type: external
-- ============================================

-- External FK: Assigneed not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #22: task.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_aux_transportation - cannot validate

-- ============================================
-- Relationship #23: task.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_aux_transportation - cannot validate

