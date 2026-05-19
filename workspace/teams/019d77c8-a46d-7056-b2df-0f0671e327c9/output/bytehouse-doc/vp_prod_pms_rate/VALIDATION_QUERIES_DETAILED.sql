-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_pms_rate
-- Generated: 2026-05-03
-- Total Relationships: 188

-- ============================================
-- Relationship #1: DistributionChannel.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #2: DistributionChannel.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #3: DistributionChannel.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #4: RoomBlockingDetails.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #5: RoomBlockingDetails.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #6: Allotment.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #7: Allotment.sourceProfileId -> Sourceprofile.id
-- Type: external
-- ============================================

-- External FK: Sourceprofile not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #8: Allotment.dcId -> Dc.id
-- Type: external
-- ============================================

-- External FK: Dc not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #9: Allotment.uuid_dcId -> Uuid_dc.id
-- Type: external
-- ============================================

-- External FK: Uuid_dc not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #10: Allotment.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #11: Allotment.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #12: Allotment.contractId -> Contract.id
-- Type: external
-- ============================================

-- External FK: Contract not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #13: Allotment.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #14: Allotment.marketId -> Market.id
-- Type: internal
-- ============================================

SELECT 
    'Allotment.marketId -> Market.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.marketId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.Allotment s
LEFT JOIN vp_prod_pms_rate.Market t ON s.marketId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #15: Allotment.sourceId -> Source.id
-- Type: internal
-- ============================================

SELECT 
    'Allotment.sourceId -> Source.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.sourceId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.Allotment s
LEFT JOIN vp_prod_pms_rate.Source t ON s.sourceId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #16: Allotment.campaignId -> Campaign.id
-- Type: external
-- ============================================

-- External FK: Campaign not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #17: Allotment.resvTypeId -> Resvtype.id
-- Type: external
-- ============================================

-- External FK: Resvtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #18: Allotment.groupId -> Group.id
-- Type: external
-- ============================================

-- External FK: Group not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #19: Allotment.uuid_groupId -> Uuid_group.id
-- Type: external
-- ============================================

-- External FK: Uuid_group not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #20: Allotment.operaBlockCode -> Operablock.code
-- Type: external
-- ============================================

-- External FK: Operablock not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #21: Allotment.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #22: Allotment.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #23: Allotment.profileId -> Profile.id
-- Type: external
-- ============================================

-- External FK: Profile not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #24: Allotment.comCatId -> Comcat.id
-- Type: external
-- ============================================

-- External FK: Comcat not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #25: AllotmentDetail.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #26: AllotmentDetail.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #27: AllotmentDetail.uuid_roomTypeId -> Uuid_roomtype.id
-- Type: external
-- ============================================

-- External FK: Uuid_roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #28: AllotmentDetail.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #29: AllotmentDetail.uuid_ratePlanId -> Uuid_rateplan.id
-- Type: external
-- ============================================

-- External FK: Uuid_rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #30: AllotmentDetail.allotmentId -> Allotment.id
-- Type: internal
-- ============================================

SELECT 
    'AllotmentDetail.allotmentId -> Allotment.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.allotmentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.AllotmentDetail s
LEFT JOIN vp_prod_pms_rate.Allotment t ON s.allotmentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #31: AllotmentDetail.uuid_allotmentId -> Uuid_allotment.id
-- Type: external
-- ============================================

-- External FK: Uuid_allotment not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #32: PropertyCapacityDetail.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #33: PropertyCapacityDetail.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #34: PropertyCapacityDetail.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #35: PropertyCapacityDetail.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #36: RatePlan.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #37: RatePlan.uuid_ratePlanId -> Uuid_rateplan.id
-- Type: external
-- ============================================

-- External FK: Uuid_rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #38: RatePlan.rateCode -> Rate.id
-- Type: internal
-- ============================================

SELECT 
    'RatePlan.rateCode -> Rate.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.rateCode IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.RatePlan s
LEFT JOIN vp_prod_pms_rate.Rate t ON s.rateCode = t.id
LIMIT 1000;

-- ============================================
-- Relationship #39: RatePlan.ratePlanCategoryId -> Rateplancategory.id
-- Type: external
-- ============================================

-- External FK: Rateplancategory not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #40: RatePlan.uuid_ratePlanCategoryId -> Uuid_rateplancategory.id
-- Type: external
-- ============================================

-- External FK: Uuid_rateplancategory not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #41: RatePlan.marketId -> Market.id
-- Type: internal
-- ============================================

SELECT 
    'RatePlan.marketId -> Market.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.marketId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.RatePlan s
LEFT JOIN vp_prod_pms_rate.Market t ON s.marketId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #42: RatePlan.uuid_marketId -> Uuid_market.id
-- Type: external
-- ============================================

-- External FK: Uuid_market not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #43: RatePlan.sourceId -> Source.id
-- Type: internal
-- ============================================

SELECT 
    'RatePlan.sourceId -> Source.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.sourceId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.RatePlan s
LEFT JOIN vp_prod_pms_rate.Source t ON s.sourceId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #44: RatePlan.uuid_sourceId -> Uuid_source.id
-- Type: external
-- ============================================

-- External FK: Uuid_source not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #45: RatePlan.cancelPolicyId -> Cancelpolicy.id
-- Type: external
-- ============================================

-- External FK: Cancelpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #46: RatePlan.uuid_cancelPolicyId -> Uuid_cancelpolicy.id
-- Type: external
-- ============================================

-- External FK: Uuid_cancelpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #47: RatePlan.guaranteePolicyId -> Guaranteepolicy.id
-- Type: external
-- ============================================

-- External FK: Guaranteepolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #48: RatePlan.uuid_guaranteePolicyId -> Uuid_guaranteepolicy.id
-- Type: external
-- ============================================

-- External FK: Uuid_guaranteepolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #49: RatePlan.depositPolicyId -> Depositpolicy.id
-- Type: external
-- ============================================

-- External FK: Depositpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #50: RatePlan.uuid_depositPolicyId -> Uuid_depositpolicy.id
-- Type: external
-- ============================================

-- External FK: Uuid_depositpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #51: RatePlan.amendmentPolicyId -> Amendmentpolicy.id
-- Type: external
-- ============================================

-- External FK: Amendmentpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #52: RatePlan.uuid_amendmentPolicyId -> Uuid_amendmentpolicy.id
-- Type: external
-- ============================================

-- External FK: Uuid_amendmentpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #53: RatePlan.childPolicyId -> Childpolicy.id
-- Type: external
-- ============================================

-- External FK: Childpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #54: RatePlan.uuid_childPolicyId -> Uuid_childpolicy.id
-- Type: external
-- ============================================

-- External FK: Uuid_childpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #55: RatePlan.otherPolicyId -> Otherpolicy.id
-- Type: external
-- ============================================

-- External FK: Otherpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #56: RatePlan.uuid_otherPolicyId -> Uuid_otherpolicy.id
-- Type: external
-- ============================================

-- External FK: Uuid_otherpolicy not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #57: RatePlan.parentId -> RatePlan.id
-- Type: internal
-- ============================================

SELECT 
    'RatePlan.parentId -> RatePlan.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.parentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.RatePlan s
LEFT JOIN vp_prod_pms_rate.RatePlan t ON s.parentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #58: RatePlan.uuid_parentId -> Uuid_parent.id
-- Type: external
-- ============================================

-- External FK: Uuid_parent not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #59: RatePlan.ratePlanGroupId -> Rateplangroup.id
-- Type: external
-- ============================================

-- External FK: Rateplangroup not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #60: RatePlan.uuid_ratePlanGroupId -> Uuid_rateplangroup.id
-- Type: external
-- ============================================

-- External FK: Uuid_rateplangroup not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #61: RatePlan.transactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #62: RatePlan.pkgTransactionCode -> Pkgtransaction.code
-- Type: external
-- ============================================

-- External FK: Pkgtransaction not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #63: RatePlan.transactionCodeId -> Transactioncode.id
-- Type: external
-- ============================================

-- External FK: Transactioncode not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #64: RatePlan.uuid_transactionCodeId -> Uuid_transactioncode.id
-- Type: external
-- ============================================

-- External FK: Uuid_transactioncode not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #65: RatePlan.pkgTransactionCodeId -> Pkgtransactioncode.id
-- Type: external
-- ============================================

-- External FK: Pkgtransactioncode not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #66: RatePlan.uuid_pkgTransactionCodeId -> Uuid_pkgtransactioncode.id
-- Type: external
-- ============================================

-- External FK: Uuid_pkgtransactioncode not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #67: RatePlan.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #68: RatePlan.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #69: RatePlan.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #70: RatePlan.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #71: RatePlan.exchangeTypeId -> Exchangetype.id
-- Type: external
-- ============================================

-- External FK: Exchangetype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #72: RatePlan.uuid_exchangeTypeId -> Uuid_exchangetype.id
-- Type: external
-- ============================================

-- External FK: Uuid_exchangetype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #73: RatePlan.promotionId -> Promotion.id
-- Type: internal
-- ============================================

SELECT 
    'RatePlan.promotionId -> Promotion.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.promotionId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.RatePlan s
LEFT JOIN vp_prod_pms_rate.Promotion t ON s.promotionId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #74: RatePlan.subPromotionId -> Subpromotion.id
-- Type: external
-- ============================================

-- External FK: Subpromotion not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #75: AllotmentRatePlan.allotmentId -> Allotment.id
-- Type: internal
-- ============================================

SELECT 
    'AllotmentRatePlan.allotmentId -> Allotment.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.allotmentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.AllotmentRatePlan s
LEFT JOIN vp_prod_pms_rate.Allotment t ON s.allotmentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #76: AllotmentRatePlan.uuid_allotmentId -> Uuid_allotment.id
-- Type: external
-- ============================================

-- External FK: Uuid_allotment not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #77: AllotmentRatePlan.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #78: AllotmentRatePlan.uuid_ratePlanId -> Uuid_rateplan.id
-- Type: external
-- ============================================

-- External FK: Uuid_rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #79: AllotmentRatePlan.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #80: Property.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #81: Property.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #82: Property.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #83: Promotion.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #84: Promotion.parentId -> Promotion.id
-- Type: internal
-- ============================================

SELECT 
    'Promotion.parentId -> Promotion.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.parentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.Promotion s
LEFT JOIN vp_prod_pms_rate.Promotion t ON s.parentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #85: ReportOnTheBook.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #86: ReportOnTheBook.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #87: ReportOnTheBook.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #88: ReportOnTheBook.roomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #89: ReportOnTheBook.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #90: ReportOnTheBook.ratePlanCode -> Rateplan.code
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #91: ReportOnTheBook.allotmentId -> Allotment.id
-- Type: internal
-- ============================================

SELECT 
    'ReportOnTheBook.allotmentId -> Allotment.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.allotmentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.ReportOnTheBook s
LEFT JOIN vp_prod_pms_rate.Allotment t ON s.allotmentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #92: ReportOnTheBook.allotmentCode -> Allotment.id
-- Type: internal
-- ============================================

SELECT 
    'ReportOnTheBook.allotmentCode -> Allotment.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.allotmentCode IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.ReportOnTheBook s
LEFT JOIN vp_prod_pms_rate.Allotment t ON s.allotmentCode = t.id
LIMIT 1000;

-- ============================================
-- Relationship #93: ReportOnTheBook.propertyCode -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #94: ReportOnTheBook.allotmentGroupCode -> Allotmentgroup.code
-- Type: external
-- ============================================

-- External FK: Allotmentgroup not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #95: ReportOnTheBook.dcCode -> Dc.code
-- Type: external
-- ============================================

-- External FK: Dc not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #96: PackageDetail.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #97: PackageDetail.packageId -> Package.id
-- Type: internal
-- ============================================

SELECT 
    'PackageDetail.packageId -> Package.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.packageId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.PackageDetail s
LEFT JOIN vp_prod_pms_rate.Package t ON s.packageId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #98: PackageDetail.uuid_packageId -> Uuid_package.id
-- Type: external
-- ============================================

-- External FK: Uuid_package not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #99: PackageDetail.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #100: PackageDetail.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #101: ComCat.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #102: Source.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #103: Source.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #104: Source.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #105: RateDetailConfigRoomTypeAssignment.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #106: RateDetailConfigRoomTypeAssignment.rateDetailConfigId -> Ratedetailconfig.id
-- Type: external
-- ============================================

-- External FK: Ratedetailconfig not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #107: RateDetailConfigRoomTypeAssignment.uuid_rateDetailConfigId -> Uuid_ratedetailconfig.id
-- Type: external
-- ============================================

-- External FK: Uuid_ratedetailconfig not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #108: RateDetailConfigRoomTypeAssignment.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #109: RateDetailConfigRoomTypeAssignment.uuid_roomTypeId -> Uuid_roomtype.id
-- Type: external
-- ============================================

-- External FK: Uuid_roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #110: RateSeasonDetail.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #111: RateSeasonDetail.rateSeasonId -> Rateseason.id
-- Type: external
-- ============================================

-- External FK: Rateseason not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #112: RateSeasonDetail.uuid_rateSeasonId -> Uuid_rateseason.id
-- Type: external
-- ============================================

-- External FK: Uuid_rateseason not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #113: Category.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #114: DataGenerateRateJobDetail.jobId -> Job.id
-- Type: external
-- ============================================

-- External FK: Job not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #115: DataGenerateRateJobDetail.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #116: DataGenerateRateJobDetail.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #117: DataGenerateRateJobDetail.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #118: DataGenerateRate.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #119: DataGenerateRate.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #120: DataGenerateRate.jobId -> Job.id
-- Type: external
-- ============================================

-- External FK: Job not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #121: DataGenerateRate.referenceParentJobId -> Referenceparentjob.id
-- Type: external
-- ============================================

-- External FK: Referenceparentjob not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #122: DataGenerateRate.propertyCode -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #123: DataGenerateRate.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #124: CancelPolicy.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #125: CancelPolicy.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #126: CancelPolicy.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #127: RoomTypeCapacity.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #128: RoomTypeCapacity.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #129: RoomTypeCapacity.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #130: RoomTypeCapacity.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #131: RoomTypeCapacity.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #132: RoomTypeCapacity.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #133: RoomTypeCapacity.uuid_roomTypeId -> Uuid_roomtype.id
-- Type: external
-- ============================================

-- External FK: Uuid_roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #134: RoomTypeCapacity.roomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #135: Rate.rateId -> Rate.id
-- Type: internal
-- ============================================

SELECT 
    'Rate.rateId -> Rate.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.rateId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.Rate s
LEFT JOIN vp_prod_pms_rate.Rate t ON s.rateId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #136: Rate.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #137: Rate.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #138: Rate.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #139: Rate.usedRatePlanId -> Usedrateplan.id
-- Type: external
-- ============================================

-- External FK: Usedrateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #140: RateDetailAmountConfig.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #141: RateDetailAmountConfig.rateDetailConfigId -> Ratedetailconfig.id
-- Type: external
-- ============================================

-- External FK: Ratedetailconfig not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #142: RateDetailAmountConfig.uuid_rateDetailConfigId -> Uuid_ratedetailconfig.id
-- Type: external
-- ============================================

-- External FK: Uuid_ratedetailconfig not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #143: RoomType.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #144: RoomType.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #145: RoomType.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #146: RoomType.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #147: RoomType.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #148: RoomType.roomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #149: RoomInventoryRecord.validatedAt -> Val.id
-- Type: external
-- ============================================

-- External FK: Val not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #150: RoomInventoryRecord.validated -> Val.id
-- Type: external
-- ============================================

-- External FK: Val not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #151: Package.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #152: Package.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #153: Package.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #154: Package.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #155: Package.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #156: Package.packageGroupId -> Packagegroup.id
-- Type: external
-- ============================================

-- External FK: Packagegroup not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #157: Package.uuid_packageGroupId -> Uuid_packagegroup.id
-- Type: external
-- ============================================

-- External FK: Uuid_packagegroup not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #158: Package.transactionCodeId -> Transactioncode.id
-- Type: external
-- ============================================

-- External FK: Transactioncode not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #159: Package.uuid_transactionCodeId -> Uuid_transactioncode.id
-- Type: external
-- ============================================

-- External FK: Uuid_transactioncode not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #160: Package.transactionCode -> Transactions.id
-- Type: external
-- ============================================

-- External FK: Transactions not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #161: Package.categoryCode -> Categories.id
-- Type: external
-- ============================================

-- External FK: Categories not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #162: DCPropertyRoomType.orgId -> Org.id
-- Type: external
-- ============================================

-- External FK: Org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #163: DCPropertyRoomType.uuid_orgId -> Uuid_org.id
-- Type: external
-- ============================================

-- External FK: Uuid_org not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #164: DCPropertyRoomType.dcId -> Dc.id
-- Type: external
-- ============================================

-- External FK: Dc not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #165: DCPropertyRoomType.uuid_dcId -> Uuid_dc.id
-- Type: external
-- ============================================

-- External FK: Uuid_dc not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #166: DCPropertyRoomType.dcCode -> Dc.code
-- Type: external
-- ============================================

-- External FK: Dc not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #167: DCPropertyRoomType.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #168: DCPropertyRoomType.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #169: DCPropertyRoomType.propertyCode -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #170: DCPropertyRoomType.roomTypeId -> Roomtype.id
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #171: DCPropertyRoomType.uuid_roomTypeId -> Uuid_roomtype.id
-- Type: external
-- ============================================

-- External FK: Uuid_roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #172: DCPropertyRoomType.roomTypeCode -> Roomtype.code
-- Type: external
-- ============================================

-- External FK: Roomtype not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #173: CancelPolicyDetail.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #174: CancelPolicyDetail.parentId -> CancelPolicyDetail.id
-- Type: internal
-- ============================================

SELECT 
    'CancelPolicyDetail.parentId -> CancelPolicyDetail.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.parentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.CancelPolicyDetail s
LEFT JOIN vp_prod_pms_rate.CancelPolicyDetail t ON s.parentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #175: CancelPolicyDetail.uuid_parentId -> Uuid_parent.id
-- Type: external
-- ============================================

-- External FK: Uuid_parent not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #176: GuaranteePolicy.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #177: GuaranteePolicy.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #178: GuaranteePolicy.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #179: DistributionChannelRatePlan.ratePlanId -> Rateplan.id
-- Type: external
-- ============================================

-- External FK: Rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #180: DistributionChannelRatePlan.uuid_ratePlanId -> Uuid_rateplan.id
-- Type: external
-- ============================================

-- External FK: Uuid_rateplan not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #181: DistributionChannelRatePlan.distributionChannelId -> Distributionchannel.id
-- Type: external
-- ============================================

-- External FK: Distributionchannel not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #182: DistributionChannelRatePlan.uuid_distributionChannelId -> Uuid_distributionchannel.id
-- Type: external
-- ============================================

-- External FK: Uuid_distributionchannel not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #183: RateSeason.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #184: RateSeason.propertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #185: RateSeason.uuid_propertyId -> Uuid_property.id
-- Type: external
-- ============================================

-- External FK: Uuid_property not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #186: AllotmentDateLimit.uuid_id -> Uuid_.id
-- Type: external
-- ============================================

-- External FK: Uuid_ not in vp_prod_pms_rate - cannot validate

-- ============================================
-- Relationship #187: AllotmentDateLimit.allotmentId -> Allotment.id
-- Type: internal
-- ============================================

SELECT 
    'AllotmentDateLimit.allotmentId -> Allotment.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.allotmentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_pms_rate.AllotmentDateLimit s
LEFT JOIN vp_prod_pms_rate.Allotment t ON s.allotmentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #188: AllotmentDateLimit.uuid_allotmentId -> Uuid_allotment.id
-- Type: external
-- ============================================

-- External FK: Uuid_allotment not in vp_prod_pms_rate - cannot validate

