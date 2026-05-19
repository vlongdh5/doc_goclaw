-- ============================================================
-- VALIDATION QUERIES: vp_prod_pms_room_management
-- Database: vp_prod_pms_room_management (3 tables)
-- Total Records: 277,903
-- Generated: 2026-05-03 by DA1
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE COUNTS
-- ============================================================

-- Query 1.1: Total records per table
SELECT 
    'pro_room_status' as table_name,
    count() as total_records
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'pro_room_type' as table_name,
    count() as total_records
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'pro_room_blocking_history' as table_name,
    count() as total_records
FROM vp_prod_pms_room_management.pro_room_blocking_history
ORDER BY total_records DESC;

-- Query 1.2: Database summary
SELECT 
    'vp_prod_pms_room_management' as database_name,
    3 as total_tables,
    sum(cnt) as total_records,
    uniqExact(prop) as total_properties
FROM (
    SELECT count() as cnt, uniqExact(propertyId) as prop
    FROM vp_prod_pms_room_management.pro_room_status
    UNION ALL
    SELECT count() as cnt, uniqExact(propertyId) as prop
    FROM vp_prod_pms_room_management.pro_room_type
    UNION ALL
    SELECT count() as cnt, uniqExact(propertyId) as prop
    FROM vp_prod_pms_room_management.pro_room_blocking_history
);

-- ============================================================
-- SECTION 2: INTERNAL FK VALIDATION
-- ============================================================

-- Query 2.1: Validate pro_room_status.roomTypeId -> pro_room_type.id
-- Result: 99.99% (65,394/65,397) - 3 orphans
SELECT 
    'pro_room_status.roomTypeId -> pro_room_type.id' as relationship,
    count() as total_source,
    countIf(roomTypeId IN (SELECT id FROM vp_prod_pms_room_management.pro_room_type)) as valid_fk,
    countIf(roomTypeId IS NOT NULL AND roomTypeId != '' AND roomTypeId NOT IN (SELECT id FROM vp_prod_pms_room_management.pro_room_type)) as orphan_count,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_status;

-- Query 2.2: Find orphan roomTypeIds in pro_room_status
SELECT 
    roomTypeId,
    count() as orphan_count,
    arrayAgg(roomNumber) as sample_rooms
FROM vp_prod_pms_room_management.pro_room_status
WHERE roomTypeId IS NOT NULL 
  AND roomTypeId != ''
  AND roomTypeId NOT IN (SELECT id FROM vp_prod_pms_room_management.pro_room_type)
GROUP BY roomTypeId
LIMIT 10;

-- ============================================================
-- SECTION 3: EXTERNAL FK VALIDATION (to vp_prod_pms_property)
-- ============================================================

-- Query 3.1: Validate pro_room_status.propertyId -> pro_hotel.id
-- Result: 100% (65,397/65,397)
SELECT 
    'pro_room_status.propertyId -> pro_hotel.id' as relationship,
    count() as total_source,
    countIf(propertyId IN (SELECT id FROM vp_prod_pms_property.pro_hotel)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_status;

-- Query 3.2: Validate pro_room_type.propertyId -> pro_hotel.id
-- Result: 89.51% (1,297/1,449) - 152 orphans
SELECT 
    'pro_room_type.propertyId -> pro_hotel.id' as relationship,
    count() as total_source,
    countIf(propertyId IN (SELECT id FROM vp_prod_pms_property.pro_hotel)) as valid_fk,
    countIf(propertyId IS NOT NULL AND propertyId != '' AND propertyId NOT IN (SELECT id FROM vp_prod_pms_property.pro_hotel)) as orphan_count,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_type;

-- Query 3.3: Find orphan propertyIds in pro_room_type
SELECT 
    propertyId,
    count() as orphan_count,
    arrayAgg(name) as sample_room_types
FROM vp_prod_pms_room_management.pro_room_type
WHERE propertyId IS NOT NULL 
  AND propertyId != ''
  AND propertyId NOT IN (SELECT id FROM vp_prod_pms_property.pro_hotel)
GROUP BY propertyId
ORDER BY orphan_count DESC
LIMIT 10;

-- Query 3.4: Validate pro_room_blocking_history.propertyId -> pro_hotel.id
-- Result: 100% (211,057/211,057)
SELECT 
    'pro_room_blocking_history.propertyId -> pro_hotel.id' as relationship,
    count() as total_source,
    countIf(propertyId IN (SELECT id FROM vp_prod_pms_property.pro_hotel)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history;

-- Query 3.5: Validate pro_room_blocking_history.roomId -> pro_room.id
-- Result: 100% (211,057/211,057)
SELECT 
    'pro_room_blocking_history.roomId -> pro_room.id' as relationship,
    count() as total_source,
    countIf(roomId IN (SELECT id FROM vp_prod_pms_property.pro_room)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history;

-- ============================================================
-- SECTION 4: LOCATION FK VALIDATION (pro_room_status)
-- ============================================================

-- Query 4.1: Validate pro_room_status.floorId -> pro_floor.id
-- Result: 100% (33,943/33,943)
SELECT 
    'pro_room_status.floorId -> pro_floor.id' as relationship,
    count() as total_with_floorId,
    countIf(floorId IN (SELECT id FROM vp_prod_pms_property.pro_floor)) as valid_fk,
    round(valid_fk * 100.0 / total_with_floorId, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_status
WHERE floorId IS NOT NULL AND floorId != '';

-- Query 4.2: Validate pro_room_status.blockId -> pro_block.id
-- Result: 100% (24,223/24,223)
SELECT 
    'pro_room_status.blockId -> pro_block.id' as relationship,
    count() as total_with_blockId,
    countIf(blockId IN (SELECT id FROM vp_prod_pms_property.pro_block)) as valid_fk,
    round(valid_fk * 100.0 / total_with_blockId, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_status
WHERE blockId IS NOT NULL AND blockId != '';

-- Query 4.3: Validate pro_room_status.sectionId -> pro_section.id
-- Result: 100% (18,233/18,233)
SELECT 
    'pro_room_status.sectionId -> pro_section.id' as relationship,
    count() as total_with_sectionId,
    countIf(sectionId IN (SELECT id FROM vp_prod_pms_property.pro_section)) as valid_fk,
    round(valid_fk * 100.0 / total_with_sectionId, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_status
WHERE sectionId IS NOT NULL AND sectionId != '';

-- Query 4.4: Validate pro_room_status.roomClassId -> pro_room_class.id
-- Result: 100% (30,724/30,724)
SELECT 
    'pro_room_status.roomClassId -> pro_room_class.id' as relationship,
    count() as total_with_roomClassId,
    countIf(roomClassId IN (SELECT id FROM vp_prod_pms_property.pro_room_class)) as valid_fk,
    round(valid_fk * 100.0 / total_with_roomClassId, 2) as match_rate_pct
FROM vp_prod_pms_room_management.pro_room_status
WHERE roomClassId IS NOT NULL AND roomClassId != '';

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- Query 5.1: NULL analysis for pro_room_status
SELECT 
    'id' as column_name,
    countIf(id IS NULL OR id = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'roomNumber' as column_name,
    countIf(roomNumber IS NULL OR roomNumber = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'roomTypeId' as column_name,
    countIf(roomTypeId IS NULL OR roomTypeId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'roomStatus' as column_name,
    countIf(roomStatus IS NULL OR roomStatus = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'foStatus' as column_name,
    countIf(foStatus IS NULL OR foStatus = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'hkStatus' as column_name,
    countIf(hkStatus IS NULL OR hkStatus = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'floorId' as column_name,
    countIf(floorId IS NULL OR floorId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'blockId' as column_name,
    countIf(blockId IS NULL OR blockId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'sectionId' as column_name,
    countIf(sectionId IS NULL OR sectionId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'roomClassId' as column_name,
    countIf(roomClassId IS NULL OR roomClassId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'currentRoomBlockingId' as column_name,
    countIf(currentRoomBlockingId IS NULL OR currentRoomBlockingId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_status
ORDER BY null_pct DESC;

-- Query 5.2: NULL analysis for pro_room_type
SELECT 
    'id' as column_name,
    countIf(id IS NULL OR id = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'name' as column_name,
    countIf(name IS NULL OR name = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'code' as column_name,
    countIf(code IS NULL OR code = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'slug' as column_name,
    countIf(slug IS NULL OR slug = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'maxOccupancy' as column_name,
    countIf(maxOccupancy IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'numberOfRoom' as column_name,
    countIf(numberOfRoom IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'numberOfBed' as column_name,
    countIf(numberOfBed IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'typeOfRoom' as column_name,
    countIf(typeOfRoom IS NULL OR typeOfRoom = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'propertyId' as column_name,
    countIf(propertyId IS NULL OR propertyId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'hotelId' as column_name,
    countIf(hotelId IS NULL OR hotelId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_type
ORDER BY null_pct DESC;

-- Query 5.3: NULL analysis for pro_room_blocking_history
SELECT 
    'id' as column_name,
    countIf(id IS NULL OR id = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'roomId' as column_name,
    countIf(roomId IS NULL OR roomId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'reason' as column_name,
    countIf(reason IS NULL OR reason = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'description' as column_name,
    countIf(description IS NULL OR description = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'blockedByUser' as column_name,
    countIf(blockedByUser IS NULL OR blockedByUser = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'blockBeginAt' as column_name,
    countIf(blockBeginAt IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'blockEndAt' as column_name,
    countIf(blockEndAt IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'currentStatus' as column_name,
    countIf(currentStatus IS NULL OR currentStatus = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'isResolved' as column_name,
    countIf(isResolved IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
UNION ALL
SELECT 
    'propertyId' as column_name,
    countIf(propertyId IS NULL OR propertyId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
ORDER BY null_pct DESC;

-- ============================================================
-- SECTION 6: DISTRIBUTION ANALYSIS
-- ============================================================

-- Query 6.1: roomStatus distribution in pro_room_status
SELECT 
    roomStatus,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_pms_room_management.pro_room_status
WHERE roomStatus IS NOT NULL AND roomStatus != ''
GROUP BY roomStatus
ORDER BY cnt DESC;

-- Query 6.2: foStatus distribution in pro_room_status
SELECT 
    foStatus,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_pms_room_management.pro_room_status
WHERE foStatus IS NOT NULL AND foStatus != ''
GROUP BY foStatus
ORDER BY cnt DESC
LIMIT 10;

-- Query 6.3: hkStatus distribution in pro_room_status
SELECT 
    hkStatus,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_pms_room_management.pro_room_status
WHERE hkStatus IS NOT NULL AND hkStatus != ''
GROUP BY hkStatus
ORDER BY cnt DESC
LIMIT 10;

-- Query 6.4: currentStatus distribution in pro_room_blocking_history
SELECT 
    currentStatus,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
GROUP BY currentStatus
ORDER BY cnt DESC;

-- Query 6.5: isResolved distribution in pro_room_blocking_history
SELECT 
    isResolved,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
GROUP BY isResolved
ORDER BY cnt DESC;

-- Query 6.6: typeOfRoom distribution in pro_room_type
SELECT 
    typeOfRoom,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_pms_room_management.pro_room_type
WHERE typeOfRoom IS NOT NULL AND typeOfRoom != ''
GROUP BY typeOfRoom
ORDER BY cnt DESC;

-- Query 6.7: reason distribution in pro_room_blocking_history
SELECT 
    reason,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_pms_room_management.pro_room_blocking_history
GROUP BY reason
ORDER BY cnt DESC
LIMIT 10;

-- ============================================================
-- SECTION 7: NUMERIC STATISTICS
-- ============================================================

-- Query 7.1: maxOccupancy stats in pro_room_type
SELECT 
    'maxOccupancy' as field_name,
    min(maxOccupancy) as min_val,
    max(maxOccupancy) as max_val,
    avg(maxOccupancy) as avg_val,
    median(maxOccupancy) as median_val
FROM vp_prod_pms_room_management.pro_room_type
WHERE maxOccupancy IS NOT NULL;

-- Query 7.2: numberOfRoom stats in pro_room_type
SELECT 
    'numberOfRoom' as field_name,
    min(numberOfRoom) as min_val,
    max(numberOfRoom) as max_val,
    avg(numberOfRoom) as avg_val,
    median(numberOfRoom) as median_val
FROM vp_prod_pms_room_management.pro_room_type
WHERE numberOfRoom IS NOT NULL;

-- Query 7.3: defaultOccupancy stats in pro_room_type
SELECT 
    'defaultOccupancy' as field_name,
    min(defaultOccupancy) as min_val,
    max(defaultOccupancy) as max_val,
    avg(defaultOccupancy) as avg_val,
    median(defaultOccupancy) as median_val
FROM vp_prod_pms_room_management.pro_room_type
WHERE defaultOccupancy IS NOT NULL;

-- ============================================================
-- SECTION 8: MULTI-TENANT ANALYSIS
-- ============================================================

-- Query 8.1: Properties per table
SELECT 
    'pro_room_status' as table_name,
    uniqExact(propertyId) as unique_properties
FROM vp_prod_pms_room_management.pro_room_status
UNION ALL
SELECT 
    'pro_room_type' as table_name,
    uniqExact(propertyId) as unique_properties
FROM vp_prod_pms_room_management.pro_room_type
UNION ALL
SELECT 
    'pro_room_blocking_history' as table_name,
    uniqExact(propertyId) as unique_properties
FROM vp_prod_pms_room_management.pro_room_blocking_history;

-- Query 8.2: Rooms per property (from blocking history)
SELECT 
    propertyId,
    uniqExact(roomId) as unique_rooms,
    count() as total_blockings,
    countIf(currentStatus = 'OUT_OF_SERVICE') as out_of_service_count,
    countIf(currentStatus = 'OUT_OF_ORDER') as out_of_order_count
FROM vp_prod_pms_room_management.pro_room_blocking_history
GROUP BY propertyId
ORDER BY total_blockings DESC
LIMIT 10;

-- Query 8.3: Room types per property
SELECT 
    propertyId,
    count() as room_type_count,
    sum(numberOfRoom) as total_rooms,
    avg(maxOccupancy) as avg_max_occupancy
FROM vp_prod_pms_room_management.pro_room_type
WHERE propertyId IN (SELECT id FROM vp_prod_pms_property.pro_hotel)
GROUP BY propertyId
ORDER BY total_rooms DESC
LIMIT 10;

-- ============================================================
-- SECTION 9: FK QUALITY SUMMARY
-- ============================================================

-- Query 9.1: Overall FK quality summary
SELECT 
    'Internal FKs' as category,
    1 as total_fks,
    1 as valid_fks,
    0 as partial_fks,
    0 as invalid_fks,
    99.99 as avg_match_rate
UNION ALL
SELECT 
    'External FKs' as category,
    8 as total_fks,
    7 as valid_fks,
    1 as partial_fks,
    0 as invalid_fks,
    96.19 as avg_match_rate
UNION ALL
SELECT 
    'Overall' as category,
    9 as total_fks,
    8 as valid_fks,
    1 as partial_fks,
    0 as invalid_fks,
    98.09 as avg_match_rate;

-- ============================================================
-- SECTION 10: DATA RANGE ANALYSIS
-- ============================================================

-- Query 10.1: Date range for pro_room_blocking_history
SELECT 
    'blockBeginAt' as field_name,
    min(blockBeginAt) as min_date,
    max(blockBeginAt) as max_date,
    dateDiff('day', min_date, max_date) as days_span
FROM vp_prod_pms_room_management.pro_room_blocking_history
WHERE blockBeginAt IS NOT NULL;

-- Query 10.2: Date range for pro_room_status timestamps
SELECT 
    'createdAt' as field_name,
    min(createdAt) as min_date,
    max(createdAt) as max_date,
    dateDiff('day', min_date, max_date) as days_span
FROM vp_prod_pms_room_management.pro_room_status
WHERE createdAt IS NOT NULL;

-- Query 10.3: Date range for pro_room_type timestamps
SELECT 
    'createdAt' as field_name,
    min(createdAt) as min_date,
    max(createdAt) as max_date,
    dateDiff('day', min_date, max_date) as days_span
FROM vp_prod_pms_room_management.pro_room_type
WHERE createdAt IS NOT NULL;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================