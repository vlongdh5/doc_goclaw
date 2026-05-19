-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_pms_property
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'pro_hotel' AS table_name, count(*) AS record_count FROM vp_prod_pms_property.pro_hotel
UNION ALL
SELECT 'pro_room', count(*) FROM vp_prod_pms_property.pro_room
UNION ALL
SELECT 'pro_floor', count(*) FROM vp_prod_pms_property.pro_floor
UNION ALL
SELECT 'pro_country', count(*) FROM vp_prod_pms_property.pro_country
UNION ALL
SELECT 'pro_area', count(*) FROM vp_prod_pms_property.pro_area
UNION ALL
SELECT 'pro_block', count(*) FROM vp_prod_pms_property.pro_block
UNION ALL
SELECT 'pro_section', count(*) FROM vp_prod_pms_property.pro_section
UNION ALL
SELECT 'pro_code', count(*) FROM vp_prod_pms_property.pro_code
UNION ALL
SELECT 'pro_code_relation', count(*) FROM vp_prod_pms_property.pro_code_relation
UNION ALL
SELECT 'pro_post_relation', count(*) FROM vp_prod_pms_property.pro_post_relation
UNION ALL
SELECT 'pro_minibar', count(*) FROM vp_prod_pms_property.pro_minibar
UNION ALL
SELECT 'pro_minibar_item', count(*) FROM vp_prod_pms_property.pro_minibar_item
UNION ALL
SELECT 'pro_miscellaneous', count(*) FROM vp_prod_pms_property.pro_miscellaneous
UNION ALL
SELECT 'pro_miscellaneous_article', count(*) FROM vp_prod_pms_property.pro_miscellaneous_article
UNION ALL
SELECT 'pro_miscellaneous_item', count(*) FROM vp_prod_pms_property.pro_miscellaneous_item
UNION ALL
SELECT 'pro_room_class', count(*) FROM vp_prod_pms_property.pro_room_class
UNION ALL
SELECT 'pro_room_type', count(*) FROM vp_prod_pms_property.pro_room_type;

-- ============================================================
-- SECTION 2: CORE RELATIONSHIPS (pro_room → ...)
-- ============================================================

-- 2.1 pro_room → pro_hotel (hotelId)
SELECT 
    'pro_room → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room r
LEFT JOIN vp_prod_pms_property.pro_hotel h ON r.hotelId = h.id
WHERE h.id IS NULL AND r.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 pro_room → pro_room_type (roomTypeId)
SELECT 
    'pro_room → pro_room_type (roomTypeId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room r
LEFT JOIN vp_prod_pms_property.pro_room_type rt ON r.roomTypeId = rt.id
WHERE rt.id IS NULL AND r.roomTypeId IS NOT NULL
HAVING count(*) > 0;

-- 2.3 pro_room → pro_room_class (roomClassId)
SELECT 
    'pro_room → pro_room_class (roomClassId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room r
LEFT JOIN vp_prod_pms_property.pro_room_class rc ON r.roomClassId = rc.id
WHERE rc.id IS NULL AND r.roomClassId IS NOT NULL
HAVING count(*) > 0;

-- 2.4 pro_room → pro_floor (floorId)
SELECT 
    'pro_room → pro_floor (floorId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room r
LEFT JOIN vp_prod_pms_property.pro_floor f ON r.floorId = f.id
WHERE f.id IS NULL AND r.floorId IS NOT NULL
HAVING count(*) > 0;

-- 2.5 pro_room → pro_area (areaId)
SELECT 
    'pro_room → pro_area (areaId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room r
LEFT JOIN vp_prod_pms_property.pro_area a ON r.areaId = a.id
WHERE a.id IS NULL AND r.areaId IS NOT NULL
HAVING count(*) > 0;

-- 2.6 pro_room → pro_block (blockId)
SELECT 
    'pro_room → pro_block (blockId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room r
LEFT JOIN vp_prod_pms_property.pro_block b ON r.blockId = b.id
WHERE b.id IS NULL AND r.blockId IS NOT NULL
HAVING count(*) > 0;

-- 2.7 pro_room → pro_section (sectionId)
SELECT 
    'pro_room → pro_section (sectionId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room r
LEFT JOIN vp_prod_pms_property.pro_section s ON r.sectionId = s.id
WHERE s.id IS NULL AND r.sectionId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: HOTEL-RELATED RELATIONSHIPS
-- ============================================================

-- 3.1 pro_room_type → pro_hotel (hotelId)
SELECT 
    'pro_room_type → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room_type rt
LEFT JOIN vp_prod_pms_property.pro_hotel h ON rt.hotelId = h.id
WHERE h.id IS NULL AND rt.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 pro_room_class → pro_hotel (hotelId)
SELECT 
    'pro_room_class → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_room_class rc
LEFT JOIN vp_prod_pms_property.pro_hotel h ON rc.hotelId = h.id
WHERE h.id IS NULL AND rc.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 pro_floor → pro_hotel (hotelId)
SELECT 
    'pro_floor → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_floor f
LEFT JOIN vp_prod_pms_property.pro_hotel h ON f.hotelId = h.id
WHERE h.id IS NULL AND f.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 pro_area → pro_hotel (hotelId)
SELECT 
    'pro_area → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_area a
LEFT JOIN vp_prod_pms_property.pro_hotel h ON a.hotelId = h.id
WHERE h.id IS NULL AND a.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.5 pro_block → pro_hotel (hotelId)
SELECT 
    'pro_block → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_block b
LEFT JOIN vp_prod_pms_property.pro_hotel h ON b.hotelId = h.id
WHERE h.id IS NULL AND b.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.6 pro_section → pro_hotel (hotelId)
SELECT 
    'pro_section → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_section s
LEFT JOIN vp_prod_pms_property.pro_hotel h ON s.hotelId = h.id
WHERE h.id IS NULL AND s.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.7 pro_section → pro_floor (floorId)
SELECT 
    'pro_section → pro_floor (floorId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_section s
LEFT JOIN vp_prod_pms_property.pro_floor f ON s.floorId = f.id
WHERE f.id IS NULL AND s.floorId IS NOT NULL
HAVING count(*) > 0;

-- 3.8 pro_hotel → pro_country (countryId)
SELECT 
    'pro_hotel → pro_country (countryId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_hotel h
LEFT JOIN vp_prod_pms_property.pro_country c ON h.countryId = c.id
WHERE c.id IS NULL AND h.countryId IS NOT NULL
HAVING count(*) > 0;

-- 3.9 pro_hotel → pro_hotel (parentId - self-ref)
SELECT 
    'pro_hotel → pro_hotel (parentId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_hotel h
LEFT JOIN vp_prod_pms_property.pro_hotel parent ON h.parentId = parent.id
WHERE parent.id IS NULL AND h.parentId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: CODE RELATIONSHIPS
-- ============================================================

-- 4.1 pro_code → pro_hotel (hotelId)
SELECT 
    'pro_code → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_code c
LEFT JOIN vp_prod_pms_property.pro_hotel h ON c.hotelId = h.id
WHERE h.id IS NULL AND c.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 4.2 pro_code_relation → pro_hotel (hotelId)
SELECT 
    'pro_code_relation → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_code_relation cr
LEFT JOIN vp_prod_pms_property.pro_hotel h ON cr.hotelId = h.id
WHERE h.id IS NULL AND cr.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 4.3 pro_code_relation → pro_code (codeId)
SELECT 
    'pro_code_relation → pro_code (codeId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_code_relation cr
LEFT JOIN vp_prod_pms_property.pro_code c ON cr.codeId = c.id
WHERE c.id IS NULL AND cr.codeId IS NOT NULL
HAVING count(*) > 0;

-- 4.4 pro_code_relation → pro_code_relation (parentId - self-ref)
SELECT 
    'pro_code_relation → pro_code_relation (parentId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_code_relation cr
LEFT JOIN vp_prod_pms_property.pro_code_relation parent ON cr.parentId = parent.id
WHERE parent.id IS NULL AND cr.parentId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 5: POST RELATIONSHIPS
-- ============================================================

-- 5.1 pro_post_relation → pro_hotel (hotelId)
SELECT 
    'pro_post_relation → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_post_relation pr
LEFT JOIN vp_prod_pms_property.pro_hotel h ON pr.hotelId = h.id
WHERE h.id IS NULL AND pr.hotelId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 6: MINIBAR RELATIONSHIPS
-- ============================================================

-- 6.1 pro_minibar → pro_hotel (hotelId)
SELECT 
    'pro_minibar → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_minibar m
LEFT JOIN vp_prod_pms_property.pro_hotel h ON m.hotelId = h.id
WHERE h.id IS NULL AND m.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 6.2 pro_minibar_item → pro_minibar (minibarId)
SELECT 
    'pro_minibar_item → pro_minibar (minibarId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_minibar_item mi
LEFT JOIN vp_prod_pms_property.pro_minibar m ON mi.minibarId = m.id
WHERE m.id IS NULL AND mi.minibarId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 7: MISCELLANEOUS RELATIONSHIPS
-- ============================================================

-- 7.1 pro_miscellaneous → pro_hotel (hotelId)
SELECT 
    'pro_miscellaneous → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_miscellaneous m
LEFT JOIN vp_prod_pms_property.pro_hotel h ON m.hotelId = h.id
WHERE h.id IS NULL AND m.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 7.2 pro_miscellaneous_article → pro_hotel (hotelId)
SELECT 
    'pro_miscellaneous_article → pro_hotel (hotelId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_miscellaneous_article ma
LEFT JOIN vp_prod_pms_property.pro_hotel h ON ma.hotelId = h.id
WHERE h.id IS NULL AND ma.hotelId IS NOT NULL
HAVING count(*) > 0;

-- 7.3 pro_miscellaneous_item → pro_miscellaneous_article (articleId)
SELECT 
    'pro_miscellaneous_item → pro_miscellaneous_article (articleId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_miscellaneous_item mi
LEFT JOIN vp_prod_pms_property.pro_miscellaneous_article ma ON mi.articleId = ma.id
WHERE ma.id IS NULL AND mi.articleId IS NOT NULL
HAVING count(*) > 0;

-- 7.4 pro_miscellaneous_item → pro_miscellaneous (miscellaneousId)
SELECT 
    'pro_miscellaneous_item → pro_miscellaneous (miscellaneousId)' AS relationship,
    count(*) AS orphan_count,
    'VALID' AS status
FROM vp_prod_pms_property.pro_miscellaneous_item mi
LEFT JOIN vp_prod_pms_property.pro_miscellaneous m ON mi.miscellaneousId = m.id
WHERE m.id IS NULL AND mi.miscellaneousId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 8: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 8.1 pro_hotel → Organization (organizationId)
SELECT 
    'pro_hotel → Organization (organizationId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_property.pro_hotel h
LEFT JOIN vp_prod_ops_front_office.Organization o ON h.organizationId = o.Id
WHERE o.Id IS NULL AND h.organizationId IS NOT NULL
HAVING count(*) > 0;

-- 8.2 pro_hotel → Chain (chainId)
SELECT 
    'pro_hotel → Chain (chainId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_property.pro_hotel h
LEFT JOIN vp_prod_ops_front_office.Chain c ON h.chainId = c.Id
WHERE c.Id IS NULL AND h.chainId IS NOT NULL
HAVING count(*) > 0;

-- 8.3 pro_hotel → CountryState (countryStateId)
SELECT 
    'pro_hotel → CountryState (countryStateId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_property.pro_hotel h
LEFT JOIN vp_prod_ops_front_office.CountryState cs ON h.countryStateId = cs.Id
WHERE cs.Id IS NULL AND h.countryStateId IS NOT NULL
HAVING count(*) > 0;

-- 8.4 pro_hotel → Region (regionId)
SELECT 
    'pro_hotel → Region (regionId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_pms_property.pro_hotel h
LEFT JOIN vp_prod_ops_front_office.Region r ON h.regionId = r.Id
WHERE r.Id IS NULL AND h.regionId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 9: DATA QUALITY CHECKS
-- ============================================================

-- 9.1 pro_hotel starRating distribution
SELECT 
    starRating,
    count(*) AS hotel_count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_property.pro_hotel
GROUP BY starRating
ORDER BY hotel_count DESC;

-- 9.2 pro_hotel currency distribution
SELECT 
    currencyCode,
    count(*) AS hotel_count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_pms_property.pro_hotel
GROUP BY currencyCode
ORDER BY hotel_count DESC;

-- 9.3 pro_hotel rooms per hotel stats
SELECT 
    'Rooms per Hotel' AS metric,
    avg(room_count) AS avg_rooms,
    max(room_count) AS max_rooms,
    min(room_count) AS min_rooms
FROM (
    SELECT h.id, count(r.id) AS room_count
    FROM vp_prod_pms_property.pro_hotel h
    LEFT JOIN vp_prod_pms_property.pro_room r ON h.id = r.hotelId
    GROUP BY h.id
);

-- 9.4 pro_room status distribution
SELECT 
    status,
    count(*) AS room_count
FROM vp_prod_pms_property.pro_room
GROUP BY status
ORDER BY room_count DESC;

-- 9.5 pro_room_type count per hotel
SELECT 
    'Room Types per Hotel' AS metric,
    avg(type_count) AS avg_types,
    max(type_count) AS max_types
FROM (
    SELECT hotelId, count(*) AS type_count
    FROM vp_prod_pms_property.pro_room_type
    GROUP BY hotelId
);

-- 9.6 pro_floor count per hotel
SELECT 
    'Floors per Hotel' AS metric,
    avg(floor_count) AS avg_floors,
    max(floor_count) AS max_floors
FROM (
    SELECT hotelId, count(*) AS floor_count
    FROM vp_prod_pms_property.pro_floor
    GROUP BY hotelId
);

-- 9.7 pro_country top countries
SELECT 
    name,
    code,
    count(*) AS hotel_count
FROM vp_prod_pms_property.pro_country c
LEFT JOIN vp_prod_pms_property.pro_hotel h ON c.id = h.countryId
GROUP BY c.name, c.code
ORDER BY hotel_count DESC
LIMIT 10;

-- ============================================================
-- SECTION 10: NULL ANALYSIS
-- ============================================================

-- 10.1 pro_hotel parentId NULL rate
SELECT 
    'pro_hotel parentId NULL' AS check_name,
    countIf(parentId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_property.pro_hotel;

-- 10.2 pro_room floorId NULL rate
SELECT 
    'pro_room floorId NULL' AS check_name,
    countIf(floorId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_property.pro_room;

-- 10.3 pro_room blockId NULL rate
SELECT 
    'pro_room blockId NULL' AS check_name,
    countIf(blockId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_property.pro_room;

-- 10.4 pro_room sectionId NULL rate
SELECT 
    'pro_room sectionId NULL' AS check_name,
    countIf(sectionId IS NULL) AS null_count,
    count(*) AS total_count,
    round(null_count * 100.0 / total_count, 2) AS null_percentage
FROM vp_prod_pms_property.pro_room;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
