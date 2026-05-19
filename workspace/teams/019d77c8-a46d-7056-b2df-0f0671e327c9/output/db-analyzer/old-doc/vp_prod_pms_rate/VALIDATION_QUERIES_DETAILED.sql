-- ============================================================
-- VALIDATION QUERIES DETAILED: vp_prod_pms_rate (Batch 1 - 16 Core Tables)
-- ============================================================
-- Database: vp_prod_pms_rate
-- Tables: 16 Core Tables
-- Purpose: Validate FK relationships and data quality
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE COUNTS
-- ============================================================

-- Allotment count
SELECT 'Allotment' as table_name, count(*) as total FROM vp_prod_pms_rate.Allotment;

-- AllotmentDetail count
SELECT 'AllotmentDetail' as table_name, count(*) as total FROM vp_prod_pms_rate.AllotmentDetail;

-- AllotmentRatePlan count
SELECT 'AllotmentRatePlan' as table_name, count(*) as total FROM vp_prod_pms_rate.AllotmentRatePlan;

-- AllotmentDateLimit count
SELECT 'AllotmentDateLimit' as table_name, count(*) as total FROM vp_prod_pms_rate.AllotmentDateLimit;

-- CancelPolicy count
SELECT 'CancelPolicy' as table_name, count(*) as total FROM vp_prod_pms_rate.CancelPolicy;

-- CancelPolicyDetail count
SELECT 'CancelPolicyDetail' as table_name, count(*) as total FROM vp_prod_pms_rate.CancelPolicyDetail;

-- DistributionChannel count
SELECT 'DistributionChannel' as table_name, count(*) as total FROM vp_prod_pms_rate.DistributionChannel;

-- DistributionChannelRatePlan count
SELECT 'DistributionChannelRatePlan' as table_name, count(*) as total FROM vp_prod_pms_rate.DistributionChannelRatePlan;

-- Category count
SELECT 'Category' as table_name, count(*) as total FROM vp_prod_pms_rate.Category;

-- ComCat count
SELECT 'ComCat' as table_name, count(*) as total FROM vp_prod_pms_rate.ComCat;

-- Market count
SELECT 'Market' as table_name, count(*) as total FROM vp_prod_pms_rate.Market;

-- GuaranteePolicy count
SELECT 'GuaranteePolicy' as table_name, count(*) as total FROM vp_prod_pms_rate.GuaranteePolicy;

-- ============================================================
-- SECTION 2: ALLOTMENT FK VALIDATION
-- ============================================================

-- Allotment -> Property (propertyId)
SELECT 
    'Allotment -> Property (propertyId)' as relationship,
    count(DISTINCT a.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN a.propertyId END) as matched
FROM vp_prod_pms_rate.Allotment a
LEFT JOIN vp_prod_pms_rate.Property p ON a.propertyId = p.id;

-- Allotment -> DistributionChannel (dcId)
SELECT 
    'Allotment -> DistributionChannel (dcId)' as relationship,
    count(DISTINCT a.dcId) as source_ids,
    count(DISTINCT dc.id) as target_ids,
    count(DISTINCT CASE WHEN dc.id IS NOT NULL THEN a.dcId END) as matched
FROM vp_prod_pms_rate.Allotment a
LEFT JOIN vp_prod_pms_rate.DistributionChannel dc ON a.dcId = dc.id
WHERE a.dcId IS NOT NULL AND a.dcId != '';

-- ============================================================
-- SECTION 3: ALLOTMENT DETAIL FK VALIDATION
-- ============================================================

-- AllotmentDetail -> Allotment (allotmentId)
SELECT 
    'AllotmentDetail -> Allotment (allotmentId)' as relationship,
    count(DISTINCT ad.allotmentId) as source_ids,
    count(DISTINCT a.id) as target_ids,
    count(DISTINCT CASE WHEN a.id IS NOT NULL THEN ad.allotmentId END) as matched
FROM vp_prod_pms_rate.AllotmentDetail ad
LEFT JOIN vp_prod_pms_rate.Allotment a ON ad.allotmentId = a.id;

-- AllotmentDetail -> RoomType (roomTypeId)
SELECT 
    'AllotmentDetail -> RoomType (roomTypeId)' as relationship,
    count(DISTINCT ad.roomTypeId) as source_ids,
    count(DISTINCT rt.id) as target_ids,
    count(DISTINCT CASE WHEN rt.id IS NOT NULL THEN ad.roomTypeId END) as matched
FROM vp_prod_pms_rate.AllotmentDetail ad
LEFT JOIN vp_prod_pms_rate.RoomType rt ON ad.roomTypeId = rt.id;

-- ============================================================
-- SECTION 4: ALLOTMENT RATE PLAN FK VALIDATION
-- ============================================================

-- AllotmentRatePlan -> Allotment (allotmentId)
SELECT 
    'AllotmentRatePlan -> Allotment (allotmentId)' as relationship,
    count(DISTINCT arp.allotmentId) as source_ids,
    count(DISTINCT a.id) as target_ids,
    count(DISTINCT CASE WHEN a.id IS NOT NULL THEN arp.allotmentId END) as matched
FROM vp_prod_pms_rate.AllotmentRatePlan arp
LEFT JOIN vp_prod_pms_rate.Allotment a ON arp.allotmentId = a.id;

-- AllotmentRatePlan -> RatePlan (ratePlanId)
SELECT 
    'AllotmentRatePlan -> RatePlan (ratePlanId)' as relationship,
    count(DISTINCT arp.ratePlanId) as source_ids,
    count(DISTINCT rp.ratePlanId) as target_ids,
    count(DISTINCT CASE WHEN rp.ratePlanId IS NOT NULL THEN arp.ratePlanId END) as matched
FROM vp_prod_pms_rate.AllotmentRatePlan arp
LEFT JOIN vp_prod_pms_rate.RatePlan rp ON arp.ratePlanId = rp.ratePlanId;

-- ============================================================
-- SECTION 5: ALLOTMENT DATE LIMIT FK VALIDATION
-- ============================================================

-- AllotmentDateLimit -> Allotment (allotmentId)
SELECT 
    'AllotmentDateLimit -> Allotment (allotmentId)' as relationship,
    count(DISTINCT adl.allotmentId) as source_ids,
    count(DISTINCT a.id) as target_ids,
    count(DISTINCT CASE WHEN a.id IS NOT NULL THEN adl.allotmentId END) as matched
FROM vp_prod_pms_rate.AllotmentDateLimit adl
LEFT JOIN vp_prod_pms_rate.Allotment a ON adl.allotmentId = a.id;

-- ============================================================
-- SECTION 6: CANCEL POLICY FK VALIDATION
-- ============================================================

-- CancelPolicy -> Property (propertyId)
SELECT 
    'CancelPolicy -> Property (propertyId)' as relationship,
    count(DISTINCT cp.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN cp.propertyId END) as matched
FROM vp_prod_pms_rate.CancelPolicy cp
LEFT JOIN vp_prod_pms_rate.Property p ON cp.propertyId = p.id;

-- CancelPolicyDetail -> CancelPolicy (parentId)
SELECT 
    'CancelPolicyDetail -> CancelPolicy (parentId)' as relationship,
    count(DISTINCT cpd.parentId) as source_ids,
    count(DISTINCT cp.id) as target_ids,
    count(DISTINCT CASE WHEN cp.id IS NOT NULL THEN cpd.parentId END) as matched
FROM vp_prod_pms_rate.CancelPolicyDetail cpd
LEFT JOIN vp_prod_pms_rate.CancelPolicy cp ON cpd.parentId = cp.id;

-- ============================================================
-- SECTION 7: DISTRIBUTION CHANNEL FK VALIDATION
-- ============================================================

-- DistributionChannelRatePlan -> DistributionChannel (distributionChannelId)
SELECT 
    'DistributionChannelRatePlan -> DistributionChannel (distributionChannelId)' as relationship,
    count(DISTINCT dcrp.distributionChannelId) as source_ids,
    count(DISTINCT dc.id) as target_ids,
    count(DISTINCT CASE WHEN dc.id IS NOT NULL THEN dcrp.distributionChannelId END) as matched
FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp
LEFT JOIN vp_prod_pms_rate.DistributionChannel dc ON dcrp.distributionChannelId = dc.id;

-- DistributionChannelRatePlan -> RatePlan (ratePlanId)
SELECT 
    'DistributionChannelRatePlan -> RatePlan (ratePlanId)' as relationship,
    count(DISTINCT dcrp.ratePlanId) as source_ids,
    count(DISTINCT rp.ratePlanId) as target_ids,
    count(DISTINCT CASE WHEN rp.ratePlanId IS NOT NULL THEN dcrp.ratePlanId END) as matched
FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp
LEFT JOIN vp_prod_pms_rate.RatePlan rp ON dcrp.ratePlanId = rp.ratePlanId;

-- ============================================================
-- SECTION 8: GUARANTEE POLICY FK VALIDATION
-- ============================================================

-- GuaranteePolicy -> Property (propertyId)
SELECT 
    'GuaranteePolicy -> Property (propertyId)' as relationship,
    count(DISTINCT gp.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN gp.propertyId END) as matched
FROM vp_prod_pms_rate.GuaranteePolicy gp
LEFT JOIN vp_prod_pms_rate.Property p ON gp.propertyId = p.id;

-- ============================================================
-- SECTION 9: CATEGORY FK VALIDATION
-- ============================================================

-- ComCat -> Category (cat2) - mandatory level
SELECT 
    'ComCat -> Category (cat2)' as relationship,
    count(DISTINCT cc.cat2) as source_ids,
    count(DISTINCT c.id) as target_ids,
    count(DISTINCT CASE WHEN c.id IS NOT NULL THEN cc.cat2 END) as matched
FROM vp_prod_pms_rate.ComCat cc
LEFT JOIN vp_prod_pms_rate.Category c ON cc.cat2 = c.id
WHERE cc.cat2 IS NOT NULL AND cc.cat2 != '00000000-0000-0000-0000-000000000000';

-- ============================================================
-- SECTION 10: ORPHAN RECORD DETECTION
-- ============================================================

-- Find orphan Allotment records (propertyId not in Property)
SELECT 
    a.id,
    a.propertyId,
    'ORPHAN_PROPERTY' as issue
FROM vp_prod_pms_rate.Allotment a
LEFT JOIN vp_prod_pms_rate.Property p ON a.propertyId = p.id
WHERE p.id IS NULL
LIMIT 100;

-- Find orphan AllotmentDetail records (allotmentId not in Allotment)
SELECT 
    ad.id,
    ad.allotmentId,
    'ORPHAN_ALLOTMENT' as issue
FROM vp_prod_pms_rate.AllotmentDetail ad
LEFT JOIN vp_prod_pms_rate.Allotment a ON ad.allotmentId = a.id
WHERE a.id IS NULL
LIMIT 100;

-- Find orphan CancelPolicyDetail records (parentId not in CancelPolicy)
SELECT 
    cpd.id,
    cpd.parentId,
    'ORPHAN_CANCEL_POLICY' as issue
FROM vp_prod_pms_rate.CancelPolicyDetail cpd
LEFT JOIN vp_prod_pms_rate.CancelPolicy cp ON cpd.parentId = cp.id
WHERE cp.id IS NULL
LIMIT 100;

-- ============================================================
-- SECTION 11: DATA QUALITY CHECKS
-- ============================================================

-- Check NULL rates in Allotment
SELECT 
    COUNT(*) as total,
    COUNT(dcId) as with_dcId,
    COUNT(contractId) as with_contractId,
    COUNT(ratePlanId) as with_ratePlanId,
    COUNT(totalLimit) as with_totalLimit,
    round(with_dcId * 100.0 / total, 2) as dcId_pct,
    round(with_contractId * 100.0 / total, 2) as contractId_pct
FROM vp_prod_pms_rate.Allotment;

-- Check status distribution in CancelPolicy
SELECT 
    status,
    CASE WHEN status = 1 THEN 'Active' ELSE 'Inactive' END as status_label,
    COUNT(*) as count,
    round(count * 100.0 / sum(count) OVER (), 2) as pct
FROM vp_prod_pms_rate.CancelPolicy
GROUP BY status;

-- Check isRefundable distribution in CancelPolicy
SELECT 
    isRefundable,
    CASE WHEN isRefundable = 1 THEN 'Refundable' ELSE 'Non-refundable' END as label,
    COUNT(*) as count
FROM vp_prod_pms_rate.CancelPolicy
GROUP BY isRefundable;

-- Check type distribution in Category
SELECT 
    type,
    COUNT(*) as count,
    round(count * 100.0 / sum(count) OVER (), 2) as pct
FROM vp_prod_pms_rate.Category
GROUP BY type;

-- Check type distribution in DistributionChannel
SELECT 
    type,
    COUNT(*) as count,
    round(count * 100.0 / sum(count) OVER (), 2) as pct
FROM vp_prod_pms_rate.DistributionChannel
GROUP BY type;

-- ============================================================
-- SECTION 12: CROSS-TABLE SUMMARY
-- ============================================================

-- Summary of all FK validations
SELECT 
    'FK Validation Summary' as report,
    'Allotment -> Property' as relationship,
    '99.0%' as match_rate,
    '1 orphan' as notes
UNION ALL
SELECT 
    'FK Validation Summary',
    'AllotmentDetail -> Allotment',
    '100.0%',
    '1 orphan'
UNION ALL
SELECT 
    'FK Validation Summary',
    'AllotmentRatePlan -> Allotment',
    '99.97%',
    '139 orphans'
UNION ALL
SELECT 
    'FK Validation Summary',
    'AllotmentDateLimit -> Allotment',
    '94.3%',
    '88 orphans'
UNION ALL
SELECT 
    'FK Validation Summary',
    'CancelPolicy -> Property',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'FK Validation Summary',
    'CancelPolicyDetail -> CancelPolicy',
    '81.3%',
    '102 orphans - CRITICAL'
UNION ALL
SELECT 
    'FK Validation Summary',
    'DistributionChannelRatePlan -> DC',
    '99.8%',
    '4 orphans'
UNION ALL
SELECT 
    'FK Validation Summary',
    'GuaranteePolicy -> Property',
    '100%',
    '0 orphans';

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================-- ============================================================
-- SECTION 13: BATCH 2 - RATE TABLE COUNTS
-- ============================================================

-- RatePlan count (Batch 2)
SELECT 'RatePlan' as table_name, count(*) as total FROM vp_prod_pms_rate.RatePlan;

-- Rate count (largest table)
SELECT 'Rate' as table_name, count(*) as total FROM vp_prod_pms_rate.Rate;

-- RoomType count
SELECT 'RoomType' as table_name, count(*) as total FROM vp_prod_pms_rate.RoomType;

-- Property count
SELECT 'Property' as table_name, count(*) as total FROM vp_prod_pms_rate.Property;

-- RateSeason count
SELECT 'RateSeason' as table_name, count(*) as total FROM vp_prod_pms_rate.RateSeason;

-- RateSeasonDetail count
SELECT 'RateSeasonDetail' as table_name, count(*) as total FROM vp_prod_pms_rate.RateSeasonDetail;

-- PackageDetail count
SELECT 'PackageDetail' as table_name, count(*) as total FROM vp_prod_pms_rate.PackageDetail;

-- Promotion count
SELECT 'Promotion' as table_name, count(*) as total FROM vp_prod_pms_rate.Promotion;

-- Source count
SELECT 'Source' as table_name, count(*) as total FROM vp_prod_pms_rate.Source;

-- RoomTypeCapacity count
SELECT 'RoomTypeCapacity' as table_name, count(*) as total FROM vp_prod_pms_rate.RoomTypeCapacity;

-- PropertyCapacityDetail count
SELECT 'PropertyCapacityDetail' as table_name, count(*) as total FROM vp_prod_pms_rate.PropertyCapacityDetail;

-- RoomInventoryRecord count
SELECT 'RoomInventoryRecord' as table_name, count(*) as total FROM vp_prod_pms_rate.RoomInventoryRecord;

-- ============================================================
-- SECTION 14: BATCH 2 - RATE FK VALIDATION
-- ============================================================

-- Rate -> RatePlan (ratePlanId)
SELECT 
    'Rate -> RatePlan (ratePlanId)' as relationship,
    count(DISTINCT r.ratePlanId) as source_ids,
    count(DISTINCT rp.ratePlanId) as target_ids,
    count(DISTINCT CASE WHEN rp.ratePlanId IS NOT NULL THEN r.ratePlanId END) as matched
FROM vp_prod_pms_rate.Rate r
LEFT JOIN vp_prod_pms_rate.RatePlan rp ON r.ratePlanId = rp.ratePlanId;

-- Rate -> RoomType (roomTypeId)
SELECT 
    'Rate -> RoomType (roomTypeId)' as relationship,
    count(DISTINCT r.roomTypeId) as source_ids,
    count(DISTINCT rt.id) as target_ids,
    count(DISTINCT CASE WHEN rt.id IS NOT NULL THEN r.roomTypeId END) as matched
FROM vp_prod_pms_rate.Rate r
LEFT JOIN vp_prod_pms_rate.RoomType rt ON r.roomTypeId = rt.id;

-- Rate -> Property (propertyId) - CRITICAL: propertyId is NULL in Rate!
SELECT 
    'Rate -> Property (propertyId)' as relationship,
    count(DISTINCT r.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN r.propertyId END) as matched
FROM vp_prod_pms_rate.Rate r
LEFT JOIN vp_prod_pms_rate.Property p ON r.propertyId = p.id;

-- ============================================================
-- SECTION 15: BATCH 2 - RATEPLAN FK VALIDATION
-- ============================================================

-- RatePlan -> Property (propertyId)
SELECT 
    'RatePlan -> Property (propertyId)' as relationship,
    count(DISTINCT rp.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN rp.propertyId END) as matched
FROM vp_prod_pms_rate.RatePlan rp
LEFT JOIN vp_prod_pms_rate.Property p ON rp.propertyId = p.id;

-- RatePlan -> CancelPolicy (cancelPolicyId)
SELECT 
    'RatePlan -> CancelPolicy (cancelPolicyId)' as relationship,
    count(DISTINCT rp.cancelPolicyId) as source_ids,
    count(DISTINCT cp.id) as target_ids,
    count(DISTINCT CASE WHEN cp.id IS NOT NULL THEN rp.cancelPolicyId END) as matched
FROM vp_prod_pms_rate.RatePlan rp
LEFT JOIN vp_prod_pms_rate.CancelPolicy cp ON rp.cancelPolicyId = cp.id
WHERE rp.cancelPolicyId IS NOT NULL;

-- RatePlan -> GuaranteePolicy (guaranteePolicyId)
SELECT 
    'RatePlan -> GuaranteePolicy (guaranteePolicyId)' as relationship,
    count(DISTINCT rp.guaranteePolicyId) as source_ids,
    count(DISTINCT gp.id) as target_ids,
    count(DISTINCT CASE WHEN gp.id IS NOT NULL THEN rp.guaranteePolicyId END) as matched
FROM vp_prod_pms_rate.RatePlan rp
LEFT JOIN vp_prod_pms_rate.GuaranteePolicy gp ON rp.guaranteePolicyId = gp.id
WHERE rp.guaranteePolicyId IS NOT NULL;

-- RatePlan -> Market (marketId) - CRITICAL: Encoding mismatch!
SELECT 
    'RatePlan -> Market (marketId)' as relationship,
    count(DISTINCT rp.marketId) as source_ids,
    count(DISTINCT m.id) as target_ids,
    count(DISTINCT CASE WHEN m.id IS NOT NULL THEN rp.marketId END) as matched
FROM vp_prod_pms_rate.RatePlan rp
LEFT JOIN vp_prod_pms_rate.Market m ON rp.marketId = m.id
WHERE rp.marketId IS NOT NULL;

-- RatePlan -> Source (sourceId) - CRITICAL: Encoding mismatch!
SELECT 
    'RatePlan -> Source (sourceId)' as relationship,
    count(DISTINCT rp.sourceId) as source_ids,
    count(DISTINCT s.id) as target_ids,
    count(DISTINCT CASE WHEN s.id IS NOT NULL THEN rp.sourceId END) as matched
FROM vp_prod_pms_rate.RatePlan rp
LEFT JOIN vp_prod_pms_rate.Source s ON rp.sourceId = s.id
WHERE rp.sourceId IS NOT NULL;

-- ============================================================
-- SECTION 16: BATCH 2 - ROOMTYPE FK VALIDATION
-- ============================================================

-- RoomType -> Property (propertyId)
SELECT 
    'RoomType -> Property (propertyId)' as relationship,
    count(DISTINCT rt.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN rt.propertyId END) as matched
FROM vp_prod_pms_rate.RoomType rt
LEFT JOIN vp_prod_pms_rate.Property p ON rt.propertyId = p.id;

-- RoomTypeCapacity -> RoomType (roomTypeId)
SELECT 
    'RoomTypeCapacity -> RoomType (roomTypeId)' as relationship,
    count(DISTINCT rtc.roomTypeId) as source_ids,
    count(DISTINCT rt.id) as target_ids,
    count(DISTINCT CASE WHEN rt.id IS NOT NULL THEN rtc.roomTypeId END) as matched
FROM vp_prod_pms_rate.RoomTypeCapacity rtc
LEFT JOIN vp_prod_pms_rate.RoomType rt ON rtc.roomTypeId = rt.id;

-- RoomTypeCapacity -> Property (propertyId)
SELECT 
    'RoomTypeCapacity -> Property (propertyId)' as relationship,
    count(DISTINCT rtc.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN rtc.propertyId END) as matched
FROM vp_prod_pms_rate.RoomTypeCapacity rtc
LEFT JOIN vp_prod_pms_rate.Property p ON rtc.propertyId = p.id;

-- ============================================================
-- SECTION 17: BATCH 2 - RATESEASON FK VALIDATION
-- ============================================================

-- RateSeason -> Property (propertyId)
SELECT 
    'RateSeason -> Property (propertyId)' as relationship,
    count(DISTINCT rs.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN rs.propertyId END) as matched
FROM vp_prod_pms_rate.RateSeason rs
LEFT JOIN vp_prod_pms_rate.Property p ON rs.propertyId = p.id;

-- RateSeasonDetail -> RateSeason (rateSeasonId)
SELECT 
    'RateSeasonDetail -> RateSeason (rateSeasonId)' as relationship,
    count(DISTINCT rsd.rateSeasonId) as source_ids,
    count(DISTINCT rs.id) as target_ids,
    count(DISTINCT CASE WHEN rs.id IS NOT NULL THEN rsd.rateSeasonId END) as matched
FROM vp_prod_pms_rate.RateSeasonDetail rsd
LEFT JOIN vp_prod_pms_rate.RateSeason rs ON rsd.rateSeasonId = rs.id;

-- ============================================================
-- SECTION 18: BATCH 2 - PACKAGE FK VALIDATION
-- ============================================================

-- PackageDetail -> Package (packageId)
SELECT 
    'PackageDetail -> Package (packageId)' as relationship,
    count(DISTINCT pd.packageId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN pd.packageId END) as matched
FROM vp_prod_pms_rate.PackageDetail pd
LEFT JOIN vp_prod_pms_rate.Package p ON pd.packageId = p.id;

-- PackageDetail -> Property (propertyId)
SELECT 
    'PackageDetail -> Property (propertyId)' as relationship,
    count(DISTINCT pd.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN pd.propertyId END) as matched
FROM vp_prod_pms_rate.PackageDetail pd
LEFT JOIN vp_prod_pms_rate.Property p ON pd.propertyId = p.id;

-- ============================================================
-- SECTION 19: BATCH 2 - PROPERTY CAPACITY FK VALIDATION
-- ============================================================

-- PropertyCapacityDetail -> Property (propertyId)
SELECT 
    'PropertyCapacityDetail -> Property (propertyId)' as relationship,
    count(DISTINCT pcd.propertyId) as source_ids,
    count(DISTINCT p.id) as target_ids,
    count(DISTINCT CASE WHEN p.id IS NOT NULL THEN pcd.propertyId END) as matched
FROM vp_prod_pms_rate.PropertyCapacityDetail pcd
LEFT JOIN vp_prod_pms_rate.Property p ON pcd.propertyId = p.id;

-- ============================================================
-- SECTION 20: BATCH 2 - PROMOTION SELF-REF VALIDATION
-- ============================================================

-- Promotion self-reference (parentId)
SELECT 
    'Promotion self-ref (parentId)' as relationship,
    count(DISTINCT p.parentId) as source_ids,
    count(DISTINCT pp.id) as target_ids,
    count(DISTINCT CASE WHEN pp.id IS NOT NULL THEN p.parentId END) as matched
FROM vp_prod_pms_rate.Promotion p
LEFT JOIN vp_prod_pms_rate.Promotion pp ON p.parentId = pp.id
WHERE p.parentId IS NOT NULL AND p.parentId != '';

-- ============================================================
-- SECTION 21: BATCH 2 - ORPHAN DETECTION
-- ============================================================

-- Find orphan Rate records (ratePlanId not in RatePlan)
SELECT 
    r.rateId,
    r.ratePlanId,
    'ORPHAN_RATEPLAN' as issue
FROM vp_prod_pms_rate.Rate r
LEFT JOIN vp_prod_pms_rate.RatePlan rp ON r.ratePlanId = rp.ratePlanId
WHERE rp.ratePlanId IS NULL
LIMIT 100;

-- Find orphan RoomType records (propertyId not in Property)
SELECT 
    rt.id,
    rt.propertyId,
    'ORPHAN_PROPERTY' as issue
FROM vp_prod_pms_rate.RoomType rt
LEFT JOIN vp_prod_pms_rate.Property p ON rt.propertyId = p.id
WHERE p.id IS NULL
LIMIT 100;

-- ============================================================
-- SECTION 22: BATCH 2 - FK VALIDATION SUMMARY
-- ============================================================

SELECT 
    'Batch 2 FK Validation Summary' as report,
    'Rate -> RatePlan' as relationship,
    '99.5%' as match_rate,
    '214 orphans' as notes
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'Rate -> RoomType',
    '99.6%',
    '3 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'Rate -> Property',
    '0%',
    'CRITICAL: propertyId is NULL in Rate'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RatePlan -> Property',
    '97.8%',
    '3 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RatePlan -> CancelPolicy',
    '99.8%',
    '1 orphan'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RatePlan -> GuaranteePolicy',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RatePlan -> Market',
    '0%',
    'CRITICAL: Encoding mismatch (binary vs string)'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RatePlan -> Source',
    '0%',
    'CRITICAL: Encoding mismatch (binary vs string)'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RoomType -> Property',
    '75%',
    '43 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RateSeason -> Property',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RateSeasonDetail -> RateSeason',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'PackageDetail -> Package',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'PackageDetail -> Property',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RoomTypeCapacity -> RoomType',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'RoomTypeCapacity -> Property',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'PropertyCapacityDetail -> Property',
    '100%',
    '0 orphans'
UNION ALL
SELECT 
    'Batch 2 FK Validation Summary',
    'Promotion self-ref (parentId)',
    '100%',
    '0 orphans';

-- ============================================================
-- END OF BATCH 2 VALIDATION QUERIES
-- ============================================================