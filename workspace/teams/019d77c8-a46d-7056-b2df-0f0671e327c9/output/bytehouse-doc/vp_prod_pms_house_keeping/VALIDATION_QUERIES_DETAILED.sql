-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_pms_house_keeping
-- Generated: 2026-05-03
-- Total Relationships: 28

-- ============================================
-- Relationship #1: hk_v2_group_room.groupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #2: hk_v2_group_room.roomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #3: hk_v2_group_room.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #4: hk_v2_group_room.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #5: hk_v2_room_reservation.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #6: hk_v2_room_reservation.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #7: hk_v2_room_reservation.reservationId -> Reservation.id
-- Type: external
-- ============================================

-- External FK: Reservation not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #8: hk_v2_room_reservation.roomId -> Room.id
-- Type: external
-- ============================================

-- External FK: Room not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #9: hk_user.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #10: hk_user.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #11: hk_user.phoneNo -> Phone.number
-- Type: external
-- ============================================

-- External FK: Phone not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #12: hk_user.teamId -> Team.id
-- Type: external
-- ============================================

-- External FK: Team not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #13: hk_shift.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #14: hk_shift.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #15: hk_v2_group.hotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #16: hk_v2_group.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #17: hk_v2_group_user_task.userId -> Users.id
-- Type: external
-- ============================================

-- External FK: Users not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #18: hk_v2_group_user_task.groupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #19: hk_v2_group_user_task.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #20: hk_v2_group_user_task.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #21: hk_v2_room.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #22: hk_v2_room.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #23: hk_v2_room.floorId -> Floors.id
-- Type: external
-- ============================================

-- External FK: Floors not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #24: hk_v2_room.sectionId -> pro_section.id
-- Type: external
-- ============================================

-- External FK: pro_section not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #25: hk_v2_room.blockId -> pro_block.id
-- Type: external
-- ============================================

-- External FK: pro_block not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #26: hk_v2_room.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #27: hk_v2_room.roomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_house_keeping - cannot validate

-- ============================================
-- Relationship #28: hk_v2_room.roomClassId -> Roomclass.id
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_pms_house_keeping - cannot validate

