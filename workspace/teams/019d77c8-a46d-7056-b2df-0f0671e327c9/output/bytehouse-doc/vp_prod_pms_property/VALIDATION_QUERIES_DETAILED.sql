-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_pms_property
-- Generated: 2026-05-03
-- Total Relationships: 65

-- ============================================
-- Relationship #1: pro_minibar.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_minibar.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_minibar s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #2: pro_minibar.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #3: pro_minibar.transactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #4: pro_country.phoneCode -> Phone.code
-- Type: external
-- ============================================

-- External FK: Phone not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #5: pro_floor.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_floor.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_floor s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #6: pro_floor.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #7: pro_block.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_block.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_block s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #8: pro_block.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #9: pro_block.areaId -> Areas.id
-- Type: external
-- ============================================

-- External FK: Areas not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #10: pro_block.floorId -> Floors.id
-- Type: external
-- ============================================

-- External FK: Floors not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #11: pro_room.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_room.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_room s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #12: pro_room.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #13: pro_room.floorId -> Floors.id
-- Type: external
-- ============================================

-- External FK: Floors not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #14: pro_room.blockId -> pro_block.id
-- Type: internal
-- ============================================

SELECT 
    'pro_room.blockId -> pro_block.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.blockId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_room s
LEFT JOIN vp_prod_pms_property.pro_block t ON s.blockId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #15: pro_room.roomClassId -> Roomclass.id
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #16: pro_room.sectionId -> pro_section.id
-- Type: internal
-- ============================================

SELECT 
    'pro_room.sectionId -> pro_section.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.sectionId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_room s
LEFT JOIN vp_prod_pms_property.pro_section t ON s.sectionId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #17: pro_room.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #18: pro_room.hkAssignId -> Hkassign.id
-- Type: external
-- ============================================

-- External FK: Hkassign not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #19: pro_room.lockerId -> Locker.id
-- Type: external
-- ============================================

-- External FK: Locker not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #20: pro_hotel.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #21: pro_hotel.chainId -> Chain.id
-- Type: external
-- ============================================

-- External FK: Chain not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #22: pro_hotel.postCode -> Post.code
-- Type: external
-- ============================================

-- External FK: Post not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #23: pro_hotel.countryId -> Country.id
-- Type: external
-- ============================================

-- External FK: Country not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #24: pro_hotel.countryStateId -> Countrystate.id
-- Type: external
-- ============================================

-- External FK: Countrystate not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #25: pro_hotel.regionId -> Region.id
-- Type: external
-- ============================================

-- External FK: Region not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #26: pro_hotel.hotelTypeId -> Hoteltype.id
-- Type: external
-- ============================================

-- External FK: Hoteltype not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #27: pro_area.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_area.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_area s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #28: pro_area.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #29: pro_area.blockId -> pro_block.id
-- Type: internal
-- ============================================

SELECT 
    'pro_area.blockId -> pro_block.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.blockId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_area s
LEFT JOIN vp_prod_pms_property.pro_block t ON s.blockId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #30: pro_post_relation.itemId -> Items.id
-- Type: external
-- ============================================

-- External FK: Items not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #31: pro_post_relation.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_post_relation.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_post_relation s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #32: pro_post_relation.postId -> Post.id
-- Type: external
-- ============================================

-- External FK: Post not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #33: pro_post_relation.codeId -> Code.id
-- Type: external
-- ============================================

-- External FK: Code not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #34: pro_post_relation.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #35: pro_miscellaneous_item.minibarId -> Minibar.id
-- Type: external
-- ============================================

-- External FK: Minibar not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #36: pro_miscellaneous_item.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_miscellaneous_item.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_miscellaneous_item s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #37: pro_miscellaneous_item.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #38: pro_miscellaneous_item.transactionGroupCode -> Transactiongroup.code
-- Type: external
-- ============================================

-- External FK: Transactiongroup not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #39: pro_minibar_item.minibarId -> Minibar.id
-- Type: external
-- ============================================

-- External FK: Minibar not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #40: pro_minibar_item.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_minibar_item.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_minibar_item s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #41: pro_minibar_item.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #42: pro_room_class.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_room_class.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_room_class s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #43: pro_room_class.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #44: pro_code.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #45: pro_code.groupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #46: pro_code.standardCode -> Standard.code
-- Type: external
-- ============================================

-- External FK: Standard not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #47: pro_room_type.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_room_type.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_room_type s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #48: pro_room_type.roomClassId -> Roomclass.id
-- Type: external
-- ============================================

-- External FK: Roomclass not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #49: pro_room_type.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #50: pro_miscellaneous_article.miscellaneousId -> Miscellaneous.id
-- Type: external
-- ============================================

-- External FK: Miscellaneous not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #51: pro_miscellaneous_article.miscellaneousItemId -> Miscellaneousitem.id
-- Type: external
-- ============================================

-- External FK: Miscellaneousitem not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #52: pro_miscellaneous_article.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_miscellaneous_article.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_miscellaneous_article s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #53: pro_miscellaneous_article.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #54: pro_miscellaneous_article.transactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #55: pro_miscellaneous_article.transactionGroupCode -> Transactiongroup.code
-- Type: external
-- ============================================

-- External FK: Transactiongroup not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #56: pro_miscellaneous.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_miscellaneous.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_miscellaneous s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #57: pro_miscellaneous.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #58: pro_miscellaneous.transactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #59: pro_miscellaneous.transactionGroupCode -> Transactiongroup.code
-- Type: external
-- ============================================

-- External FK: Transactiongroup not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #60: pro_code_relation.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_code_relation.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_code_relation s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #61: pro_code_relation.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #62: pro_code_relation.itemId -> Items.id
-- Type: external
-- ============================================

-- External FK: Items not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #63: pro_code_relation.codeId -> Code.id
-- Type: external
-- ============================================

-- External FK: Code not in vp_prod_pms_property - cannot validate

-- ============================================
-- Relationship #64: pro_section.hotelId -> pro_hotel.id
-- Type: internal
-- ============================================

SELECT 
    'pro_section.hotelId -> pro_hotel.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.hotelId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_property.pro_section s
LEFT JOIN vp_prod_pms_property.pro_hotel t ON s.hotelId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #65: pro_section.organizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_pms_property - cannot validate

