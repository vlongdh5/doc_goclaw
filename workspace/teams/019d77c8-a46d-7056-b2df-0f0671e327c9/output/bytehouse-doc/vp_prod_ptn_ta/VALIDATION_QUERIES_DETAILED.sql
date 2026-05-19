-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ptn_ta
-- Generated: 2026-05-03
-- Total Relationships: 19

-- ============================================
-- Relationship #1: TravelAgentLinkageCategories.TravelAgentId -> Travelagent.id
-- Type: external
-- ============================================

-- External FK: Travelagent not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #2: TravelAgentLinkageCategories.LinkageCategoryId -> Linkagecategory.id
-- Type: external
-- ============================================

-- External FK: Linkagecategory not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #3: TravelAgentLinkageCategories.LinkageCategoryCode -> Linkagecategory.code
-- Type: external
-- ============================================

-- External FK: Linkagecategory not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #4: TravelAgentPropertyMappings.TravelAgentCode -> Travelagent.code
-- Type: external
-- ============================================

-- External FK: Travelagent not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #5: TravelAgentPropertyMappings.PMSPropertyPropertyCode -> Pmspropertyproperty.code
-- Type: external
-- ============================================

-- External FK: Pmspropertyproperty not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #6: TravelAgentPropertyMappings.PMSPropertyPropertyId -> Pmspropertyproperty.id
-- Type: external
-- ============================================

-- External FK: Pmspropertyproperty not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #7: TravelAgentPropertyMappings.UniqueId -> Unique.id
-- Type: external
-- ============================================

-- External FK: Unique not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #8: TravelAgents.ParentId -> TravelAgents.id
-- Type: internal
-- ============================================

SELECT 
    'TravelAgents.ParentId -> TravelAgents.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ParentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ptn_ta.TravelAgents s
LEFT JOIN vp_prod_ptn_ta.TravelAgents t ON s.ParentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #9: TravelAgents.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #10: TravelAgents.DistributionChannelId -> Distributionchannel.id
-- Type: external
-- ============================================

-- External FK: Distributionchannel not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #11: TravelAgents.OperaId -> Opera.id
-- Type: external
-- ============================================

-- External FK: Opera not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #12: TravelAgents.HotelId -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #13: TravelAgents.PostalCode -> Postal.code
-- Type: external
-- ============================================

-- External FK: Postal not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #14: TravelAgents.TaxCode -> Tax.code
-- Type: external
-- ============================================

-- External FK: Tax not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #15: TravelAgents.SwiftCode -> Swift.code
-- Type: external
-- ============================================

-- External FK: Swift not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #16: TravelAgents.ARNo -> AccountsReceivable.id
-- Type: external
-- ============================================

-- External FK: AccountsReceivable not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #17: TravelAgents.SourceCode -> Source.id
-- Type: external
-- ============================================

-- External FK: Source not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #18: TravelAgents.MarketCode -> Market.id
-- Type: external
-- ============================================

-- External FK: Market not in vp_prod_ptn_ta - cannot validate

-- ============================================
-- Relationship #19: TravelAgents.HotelCode -> pro_hotel.id
-- Type: external
-- ============================================

-- External FK: pro_hotel not in vp_prod_ptn_ta - cannot validate

