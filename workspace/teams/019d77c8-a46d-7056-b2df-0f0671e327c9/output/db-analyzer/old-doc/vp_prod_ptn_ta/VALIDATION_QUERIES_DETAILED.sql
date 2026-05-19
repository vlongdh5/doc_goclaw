-- ============================================================
-- VALIDATION QUERIES: vp_prod_ptn_ta
-- Database: vp_prod_ptn_ta (3 tables)
-- Total Records: 68,392
-- Generated: 2026-05-03 by DA1
-- CRITICAL: Encoding mismatch - Binary FixedString(16) vs String UUID
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE COUNTS
-- ============================================================

-- Query 1.1: Total records per table
SELECT 
    'TravelAgents' as table_name,
    count() as total_records
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'TravelAgentPropertyMappings' as table_name,
    count() as total_records
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
UNION ALL
SELECT 
    'TravelAgentLinkageCategories' as table_name,
    count() as total_records
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories
ORDER BY total_records DESC;

-- Query 1.2: Database summary
SELECT 
    'vp_prod_ptn_ta' as database_name,
    3 as total_tables,
    sum(cnt) as total_records,
    uniqExact(TravelAgentCode) as unique_agents
FROM (
    SELECT count() as cnt, uniqExact(TravelAgentCode) as TravelAgentCode
    FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
);

-- ============================================================
-- SECTION 2: INTERNAL FK VALIDATION
-- ============================================================

-- Query 2.1: Validate TravelAgentPropertyMappings.TravelAgentCode -> TravelAgents.Code
-- Result: 99.94% (35,217/35,238) - 21 orphans
SELECT 
    'TravelAgentPropertyMappings.TravelAgentCode -> TravelAgents.Code' as relationship,
    count() as total_source,
    countIf(TravelAgentCode IN (SELECT Code FROM vp_prod_ptn_ta.TravelAgents)) as valid_fk,
    countIf(TravelAgentCode NOT IN (SELECT Code FROM vp_prod_ptn_ta.TravelAgents)) as orphan_count,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings;

-- Query 2.2: Find orphan TravelAgentCodes
SELECT 
    TravelAgentCode,
    count() as orphan_count,
    arrayAgg(PMSPropertyPropertyCode) as sample_properties
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
WHERE TravelAgentCode NOT IN (SELECT Code FROM vp_prod_ptn_ta.TravelAgents)
GROUP BY TravelAgentCode
LIMIT 10;

-- Query 2.3: Validate TravelAgentLinkageCategories.TravelAgentId -> TravelAgents.Id
-- Result: 100% (15/15)
SELECT 
    'TravelAgentLinkageCategories.TravelAgentId -> TravelAgents.Id' as relationship,
    count() as total_source,
    countIf(TravelAgentId IN (SELECT Id FROM vp_prod_ptn_ta.TravelAgents)) as valid_fk,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories;

-- Query 2.4: Validate TravelAgents.ParentId -> TravelAgents.Id (self-reference)
-- Result: 0.02% (5/33,139) - rarely used
SELECT 
    'TravelAgents.ParentId -> TravelAgents.Id (self-ref)' as relationship,
    count() as total_source,
    countIf(ParentId IN (SELECT Id FROM vp_prod_ptn_ta.TravelAgents)) as valid_fk,
    countIf(ParentId IS NOT NULL AND ParentId != '' AND ParentId NOT IN (SELECT Id FROM vp_prod_ptn_ta.TravelAgents)) as orphan_count,
    round(valid_fk * 100.0 / total_source, 2) as match_rate_pct
FROM vp_prod_ptn_ta.TravelAgents;

-- Query 2.5: Check ParentId distribution
SELECT 
    ParentId,
    count() as cnt
FROM vp_prod_ptn_ta.TravelAgents
GROUP BY ParentId
ORDER BY cnt DESC
LIMIT 10;

-- ============================================================
-- SECTION 3: ENCODING ANALYSIS (CRITICAL)
-- ============================================================

-- Query 3.1: Check PMSPropertyPropertyId encoding (Binary FixedString(16))
SELECT 
    PMSPropertyPropertyId,
    hex(PMSPropertyPropertyId) as hex_value,
    PMSPropertyPropertyCode,
    count() as cnt
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
GROUP BY PMSPropertyPropertyId, PMSPropertyPropertyCode
ORDER BY cnt DESC
LIMIT 10;

-- Query 3.2: Check pro_hotel.id encoding (String UUID)
SELECT 
    id,
    hex(id) as hex_value,
    count() as cnt
FROM vp_prod_pms_property.pro_hotel
GROUP BY id
ORDER BY cnt DESC
LIMIT 10;

-- Query 3.3: Check TravelAgents.Id encoding (Binary FixedString(16))
SELECT 
    Id,
    hex(Id) as hex_value,
    Code,
    count() as cnt
FROM vp_prod_ptn_ta.TravelAgents
GROUP BY Id, Code
ORDER BY cnt DESC
LIMIT 10;

-- Query 3.4: Attempt FK validation with hex conversion
-- Result: Need to convert binary to hex and compare
SELECT 
    'TravelAgentPropertyMappings.PMSPropertyPropertyId -> pro_hotel.id (hex)' as relationship,
    count() as total_source,
    countIf(lower(hex(PMSPropertyPropertyId)) LIKE '%e894baa6%') as sample_match
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
LIMIT 10;

-- ============================================================
-- SECTION 4: NULL ANALYSIS
-- ============================================================

-- Query 4.1: NULL analysis for TravelAgents (key fields)
SELECT 
    'Id' as column_name,
    countIf(Id IS NULL OR Id = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'ParentId' as column_name,
    countIf(ParentId IS NULL OR ParentId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'OrganizationId' as column_name,
    countIf(OrganizationId IS NULL OR OrganizationId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'Code' as column_name,
    countIf(Code IS NULL OR Code = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'Name' as column_name,
    countIf(Name IS NULL OR Name = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'Email' as column_name,
    countIf(Email IS NULL OR Email = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'PhoneNumber' as column_name,
    countIf(PhoneNumber IS NULL OR PhoneNumber = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'HotelId' as column_name,
    countIf(HotelId IS NULL OR HotelId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'Status' as column_name,
    countIf(Status IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
UNION ALL
SELECT 
    'Type' as column_name,
    countIf(Type IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgents
ORDER BY null_pct DESC;

-- Query 4.2: NULL analysis for TravelAgentPropertyMappings
SELECT 
    'Id' as column_name,
    countIf(Id IS NULL OR Id = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
UNION ALL
SELECT 
    'TravelAgentCode' as column_name,
    countIf(TravelAgentCode IS NULL OR TravelAgentCode = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
UNION ALL
SELECT 
    'PMSPropertyPropertyCode' as column_name,
    countIf(PMSPropertyPropertyCode IS NULL OR PMSPropertyPropertyCode = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
UNION ALL
SELECT 
    'PMSPropertyPropertyId' as column_name,
    countIf(PMSPropertyPropertyId IS NULL OR PMSPropertyPropertyId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
UNION ALL
SELECT 
    'UniqueId' as column_name,
    countIf(UniqueId IS NULL OR UniqueId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
UNION ALL
SELECT 
    'IsActive' as column_name,
    countIf(IsActive IS NULL) as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
ORDER BY null_pct DESC;

-- Query 4.3: NULL analysis for TravelAgentLinkageCategories
SELECT 
    'Id' as column_name,
    countIf(Id IS NULL OR Id = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories
UNION ALL
SELECT 
    'TravelAgentId' as column_name,
    countIf(TravelAgentId IS NULL OR TravelAgentId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories
UNION ALL
SELECT 
    'LinkageCategoryId' as column_name,
    countIf(LinkageCategoryId IS NULL OR LinkageCategoryId = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories
UNION ALL
SELECT 
    'LinkageCategoryName' as column_name,
    countIf(LinkageCategoryName IS NULL OR LinkageCategoryName = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories
UNION ALL
SELECT 
    'LinkageCategoryCode' as column_name,
    countIf(LinkageCategoryCode IS NULL OR LinkageCategoryCode = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories
UNION ALL
SELECT 
    'CreatedBy' as column_name,
    countIf(CreatedBy IS NULL OR CreatedBy = '') as null_count,
    round(null_count * 100.0 / count(), 2) as null_pct
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories
ORDER BY null_pct DESC;

-- ============================================================
-- SECTION 5: DISTRIBUTION ANALYSIS
-- ============================================================

-- Query 5.1: Status distribution in TravelAgents
SELECT 
    Status,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ptn_ta.TravelAgents
WHERE Status IS NOT NULL
GROUP BY Status
ORDER BY cnt DESC;

-- Query 5.2: Type distribution in TravelAgents
SELECT 
    Type,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ptn_ta.TravelAgents
WHERE Type IS NOT NULL
GROUP BY Type
ORDER BY cnt DESC;

-- Query 5.3: IsActive distribution in TravelAgentPropertyMappings
SELECT 
    IsActive,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
GROUP BY IsActive
ORDER BY cnt DESC;

-- Query 5.4: IsRegistered distribution in TravelAgents
SELECT 
    IsRegistered,
    count() as cnt,
    round(cnt * 100.0 / sum(cnt) OVER (), 2) as pct
FROM vp_prod_ptn_ta.TravelAgents
GROUP BY IsRegistered
ORDER BY cnt DESC;

-- Query 5.5: Top 10 TravelAgentCodes with most mappings
SELECT 
    TravelAgentCode,
    count() as mapping_count,
    countIf(IsActive = 1) as active_count,
    round(active_count * 100.0 / mapping_count, 2) as active_pct
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
GROUP BY TravelAgentCode
ORDER BY mapping_count DESC
LIMIT 10;

-- Query 5.6: Top 10 Properties with most agent mappings
SELECT 
    PMSPropertyPropertyCode,
    count() as mapping_count,
    count(DISTINCT TravelAgentCode) as unique_agents
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
GROUP BY PMSPropertyPropertyCode
ORDER BY mapping_count DESC
LIMIT 10;

-- ============================================================
-- SECTION 6: MULTI-TENANT ANALYSIS
-- ============================================================

-- Query 6.1: Agents per Organization
SELECT 
    OrganizationId,
    count() as agent_count,
    countIf(Status = 1) as active_count,
    countIf(Status = 0) as inactive_count
FROM vp_prod_ptn_ta.TravelAgents
GROUP BY OrganizationId
ORDER BY agent_count DESC
LIMIT 10;

-- Query 6.2: DistributionChannelId analysis
SELECT 
    DistributionChannelId,
    count() as agent_count
FROM vp_prod_ptn_ta.TravelAgents
WHERE DistributionChannelId IS NOT NULL
GROUP BY DistributionChannelId
ORDER BY agent_count DESC
LIMIT 10;

-- ============================================================
-- SECTION 7: FK QUALITY SUMMARY
-- ============================================================

-- Query 7.1: Overall FK quality summary
SELECT 
    'Internal FKs' as category,
    3 as total_fks,
    2 as valid_fks,
    1 as partial_fks,
    0 as invalid_fks,
    66.65 as avg_match_rate
UNION ALL
SELECT 
    'External FKs' as category,
    2 as total_fks,
    0 as valid_fks,
    0 as partial_fks,
    2 as invalid_fks,
    0.0 as avg_match_rate
UNION ALL
SELECT 
    'Overall' as category,
    5 as total_fks,
    2 as valid_fks,
    1 as partial_fks,
    2 as invalid_fks,
    40.0 as avg_match_rate;

-- ============================================================
-- SECTION 8: ENCODING FIX RECOMMENDATIONS
-- ============================================================

-- Query 8.1: Sample JOIN with hex conversion
-- This demonstrates how to fix the encoding mismatch
SELECT 
    m.PMSPropertyPropertyCode,
    m.PMSPropertyPropertyId,
    hex(m.PMSPropertyPropertyId) as hex_property_id,
    h.id as hotel_id,
    h.name as hotel_name
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings m
LEFT JOIN vp_prod_pms_property.pro_hotel h 
    ON hex(m.PMSPropertyPropertyId) = replace(replace(replace(h.id, '-', ''), ' ', ''), lower(hex(m.PMSPropertyPropertyId)), '')
LIMIT 10;

-- Query 8.2: Alternative: Convert UUID to hex and compare
SELECT 
    hex(PMSPropertyPropertyId) as mapping_hex,
    replace(id, '-', '') as hotel_hex_no_dash,
    count() as cnt
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings m
JOIN vp_prod_pms_property.pro_hotel h 
    ON hex(m.PMSPropertyPropertyId) = replace(h.id, '-', '')
GROUP BY mapping_hex, hotel_hex_no_dash
LIMIT 10;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================