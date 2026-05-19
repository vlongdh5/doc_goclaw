-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_ptn_ta
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: SELF-REFERENTIAL RELATIONSHIPS
-- ============================================================

-- 1.1 TravelAgents ParentId self-reference
-- Purpose: Validate parent agents exist (note: root agents have no parent)
-- Expected: 33136 rows (all agents except 5 root agents)
SELECT 
    'TravelAgents → TravelAgents (ParentId)' AS relationship,
    count(*) AS orphan_count,
    'INFO' AS status
FROM vp_prod_ptn_ta.TravelAgents ta
LEFT JOIN vp_prod_ptn_ta.TravelAgents parent ON ta.ParentId = parent.Id
WHERE parent.Id IS NULL AND ta.ParentId IS NOT NULL
HAVING count(*) > 0;

-- Count root agents (no parent)
SELECT 
    'TravelAgents Root Count' AS metric,
    count(*) AS root_count
FROM vp_prod_ptn_ta.TravelAgents
WHERE ParentId IS NULL OR ParentId = '';

-- ============================================================
-- SECTION 2: CROSS-TABLE RELATIONSHIPS
-- ============================================================

-- 2.1 TravelAgentPropertyMappings → TravelAgents (via Code)
-- Purpose: Validate all mappings reference valid travel agents
-- Expected: 21 rows (orphaned mappings)
SELECT 
    'TravelAgentPropertyMappings → TravelAgents' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings m
LEFT JOIN vp_prod_ptn_ta.TravelAgents ta ON m.TravelAgentCode = ta.Code
WHERE ta.Code IS NULL
HAVING count(*) > 0;

-- 2.2 TravelAgentLinkageCategories → TravelAgents
-- Purpose: Validate all linkages reference valid travel agents
-- Expected: 0 rows
SELECT 
    'TravelAgentLinkageCategories → TravelAgents' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories lc
LEFT JOIN vp_prod_ptn_ta.TravelAgents ta ON lc.TravelAgentId = ta.Id
WHERE ta.Id IS NULL
HAVING count(*) > 0;

-- 2.3 TravelAgentLinkageCategories → LinkageCategory
-- Purpose: Validate linkage categories exist
SELECT 
    'TravelAgentLinkageCategories → LinkageCategory' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ptn_ta.TravelAgentLinkageCategories lc
LEFT JOIN vp_prod_ops_front_office.LinkageCategory lc2 ON lc.LinkageCategoryId = lc2.Id
WHERE lc2.Id IS NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 3.1 TravelAgents → Organization
-- Purpose: Validate organization references
SELECT 
    'TravelAgents → Organization' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ptn_ta.TravelAgents ta
LEFT JOIN vp_prod_ops_front_office.Organization o ON ta.OrganizationId = o.Id
WHERE o.Id IS NULL AND ta.OrganizationId IS NOT NULL
HAVING count(*) > 0;

-- 3.2 TravelAgents → pro_hotel
-- Purpose: Validate hotel references
SELECT 
    'TravelAgents → pro_hotel' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ptn_ta.TravelAgents ta
LEFT JOIN vp_prod_pms_property.pro_hotel h ON ta.HotelId = h.id
WHERE h.id IS NULL AND ta.HotelId IS NOT NULL
HAVING count(*) > 0;

-- 3.3 TravelAgents → DistributionChannel
-- Purpose: Validate distribution channel references
SELECT 
    'TravelAgents → DistributionChannel' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ptn_ta.TravelAgents ta
LEFT JOIN vp_prod_ops_front_office.DistributionChannel dc ON ta.DistributionChannelId = dc.Id
WHERE dc.Id IS NULL AND ta.DistributionChannelId IS NOT NULL
HAVING count(*) > 0;

-- 3.4 TravelAgentPropertyMappings → pro_hotel (via PropertyId)
-- Purpose: Validate property references
SELECT 
    'TravelAgentPropertyMappings → pro_hotel (Id)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings m
LEFT JOIN vp_prod_pms_property.pro_hotel h ON m.PMSPropertyPropertyId = h.id
WHERE h.id IS NULL AND m.PMSPropertyPropertyId IS NOT NULL
HAVING count(*) > 0;

-- 3.5 TravelAgentPropertyMappings → pro_hotel (via PropertyCode)
-- Purpose: Validate property code references
SELECT 
    'TravelAgentPropertyMappings → pro_hotel (Code)' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings m
LEFT JOIN vp_prod_pms_property.pro_hotel h ON m.PMSPropertyPropertyCode = h.code
WHERE h.code IS NULL AND m.PMSPropertyPropertyCode IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: CODE-BASED VALIDATIONS
-- ============================================================

-- 4.1 TravelAgents SourceCode validation
SELECT 
    'TravelAgents SourceCode → SourceMaster' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ptn_ta.TravelAgents ta
LEFT JOIN vp_prod_ops_front_office.SourceMaster sm ON ta.SourceCode = sm.code
WHERE sm.code IS NULL AND ta.SourceCode IS NOT NULL
HAVING count(*) > 0;

-- 4.2 TravelAgents MarketCode validation
SELECT 
    'TravelAgents MarketCode → MarketSegment' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ptn_ta.TravelAgents ta
LEFT JOIN vp_prod_ops_front_office.MarketSegment ms ON ta.MarketCode = ms.code
WHERE ms.code IS NULL AND ta.MarketCode IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 5: DATA QUALITY CHECKS
-- ============================================================

-- 5.1 TravelAgents Id uniqueness
SELECT 
    'TravelAgents Id Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT Id, count(*) AS cnt
    FROM vp_prod_ptn_ta.TravelAgents
    GROUP BY Id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 5.2 TravelAgents Code uniqueness
SELECT 
    'TravelAgents Code Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT Code, count(*) AS cnt
    FROM vp_prod_ptn_ta.TravelAgents
    GROUP BY Code
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 5.3 TravelAgentPropertyMappings Id uniqueness
SELECT 
    'TravelAgentPropertyMappings Id Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT Id, count(*) AS cnt
    FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
    GROUP BY Id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 5.4 TravelAgentLinkageCategories Id uniqueness
SELECT 
    'TravelAgentLinkageCategories Id Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT Id, count(*) AS cnt
    FROM vp_prod_ptn_ta.TravelAgentLinkageCategories
    GROUP BY Id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 5.5 TravelAgents Status valid values
SELECT 
    'TravelAgents Status Values' AS check_name,
    Status,
    count(*) AS count
FROM vp_prod_ptn_ta.TravelAgents
WHERE Status IS NOT NULL
  AND Status NOT IN (0, 1)
GROUP BY Status;

-- 5.6 TravelAgents Type valid values
SELECT 
    'TravelAgents Type Values' AS check_name,
    Type,
    count(*) AS count
FROM vp_prod_ptn_ta.TravelAgents
WHERE Type IS NOT NULL
  AND Type NOT IN (1, 2, 3, 4)
GROUP BY Type;

-- 5.7 TravelAgentPropertyMappings IsActive valid values
SELECT 
    'TravelAgentPropertyMappings IsActive Values' AS check_name,
    IsActive,
    count(*) AS count
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
WHERE IsActive IS NOT NULL
  AND IsActive NOT IN (0, 1)
GROUP BY IsActive;

-- ============================================================
-- SECTION 6: ORPHAN SUMMARY QUERY
-- ============================================================

-- Summary of all orphan relationships
WITH orphan_checks AS (
    -- Self-referential (root agents - not really orphans)
    SELECT 'TravelAgents → TravelAgents (ParentId)' AS relationship, count(*) AS orphans
    FROM vp_prod_ptn_ta.TravelAgents ta
    LEFT JOIN vp_prod_ptn_ta.TravelAgents parent ON ta.ParentId = parent.Id
    WHERE parent.Id IS NULL AND ta.ParentId IS NOT NULL
    UNION ALL
    -- Cross-table relationships
    SELECT 'TravelAgentPropertyMappings → TravelAgents', count(*)
    FROM vp_prod_ptn_ta.TravelAgentPropertyMappings m
    LEFT JOIN vp_prod_ptn_ta.TravelAgents ta ON m.TravelAgentCode = ta.Code
    WHERE ta.Code IS NULL
    UNION ALL
    SELECT 'TravelAgentLinkageCategories → TravelAgents', count(*)
    FROM vp_prod_ptn_ta.TravelAgentLinkageCategories lc
    LEFT JOIN vp_prod_ptn_ta.TravelAgents ta ON lc.TravelAgentId = ta.Id
    WHERE ta.Id IS NULL
)
SELECT * FROM orphan_checks WHERE orphans > 0;

-- ============================================================
-- SECTION 7: STATISTICS QUERIES
-- ============================================================

-- 7.1 TravelAgents by Status
SELECT 
    Status,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ptn_ta.TravelAgents
GROUP BY Status
ORDER BY Status;

-- 7.2 TravelAgents by Type
SELECT 
    Type,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ptn_ta.TravelAgents
GROUP BY Type
ORDER BY Type;

-- 7.3 TravelAgentPropertyMappings by IsActive
SELECT 
    IsActive,
    count(*) AS count,
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) AS percentage
FROM vp_prod_ptn_ta.TravelAgentPropertyMappings
GROUP BY IsActive
ORDER BY IsActive;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
