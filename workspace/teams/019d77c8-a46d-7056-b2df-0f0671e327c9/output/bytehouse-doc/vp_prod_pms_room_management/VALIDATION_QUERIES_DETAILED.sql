-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_pms_room_management
-- Generated: 2026-05-03
-- Total Relationships: 16

-- ============================================
-- Relationship #1: pro_room_type.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #2: pro_room_type.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #3: pro_room_type.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #4: pro_room_blocking_history.roomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #5: pro_room_blocking_history.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #6: pro_room_blocking_history.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #7: pro_room_status.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #8: pro_room_status.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #9: pro_room_status.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #10: pro_room_status.roomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #11: pro_room_status.roomClassId -> Roomclass.id
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #12: pro_room_status.floorId -> Floors.id
-- Type: external
-- ============================================

-- External FK: Floors not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #13: pro_room_status.blockId -> pro_block.id
-- Type: external
-- ============================================

-- External FK: pro_block not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #14: pro_room_status.sectionId -> pro_section.id
-- Type: external
-- ============================================

-- External FK: pro_section not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #15: pro_room_status.discrepancyNote -> Discrepancy.number
-- Type: external
-- ============================================

-- External FK: Discrepancy not in vp_prod_pms_room_management - cannot validate

-- ============================================
-- Relationship #16: pro_room_status.currentRoomBlockingId -> Currentroomblocking.id
-- Type: external
-- ============================================

-- External FK: Currentroomblocking not in vp_prod_pms_room_management - cannot validate

