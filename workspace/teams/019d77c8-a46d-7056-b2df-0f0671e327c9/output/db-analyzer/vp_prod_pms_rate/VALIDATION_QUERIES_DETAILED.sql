-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_pms_rate
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: TABLE RECORD COUNTS
-- ============================================================

-- 1.1 Get record counts for all tables
SELECT 'Rate' AS table_name, count(*) AS record_count FROM vp_prod_pms_rate.Rate
UNION ALL SELECT 'RatePlan', count(*) FROM vp_prod_pms_rate.RatePlan
UNION ALL SELECT 'RoomType', count(*) FROM vp_prod_pms_rate.RoomType
UNION ALL SELECT 'Property', count(*) FROM vp_prod_pms_rate.Property
UNION ALL SELECT 'Allotment', count(*) FROM vp_prod_pms_rate.Allotment
UNION ALL SELECT 'AllotmentDetail', count(*) FROM vp_prod_pms_rate.AllotmentDetail
UNION ALL SELECT 'AllotmentRatePlan', count(*) FROM vp_prod_pms_rate.AllotmentRatePlan
UNION ALL SELECT 'AllotmentDateLimit', count(*) FROM vp_prod_pms_rate.AllotmentDateLimit
UNION ALL SELECT 'AllotmentGroup', count(*) FROM vp_prod_pms_rate.AllotmentGroup
UNION ALL SELECT 'AllotmentGroupDetail', count(*) FROM vp_prod_pms_rate.AllotmentGroupDetail
UNION ALL SELECT 'AllotmentGroupDateLimit', count(*) FROM vp_prod_pms_rate.AllotmentGroupDateLimit
UNION ALL SELECT 'AllotmentDC', count(*) FROM vp_prod_pms_rate.AllotmentDC
UNION ALL SELECT 'AllotmentInventoryRecord', count(*) FROM vp_prod_pms_rate.AllotmentInventoryRecord
UNION ALL SELECT 'CancelPolicy', count(*) FROM vp_prod_pms_rate.CancelPolicy
UNION ALL SELECT 'CancelPolicyDetail', count(*) FROM vp_prod_pms_rate.CancelPolicyDetail
UNION ALL SELECT 'Category', count(*) FROM vp_prod_pms_rate.Category
UNION ALL SELECT 'ComCat', count(*) FROM vp_prod_pms_rate.ComCat
UNION ALL SELECT 'DistributionChannel', count(*) FROM vp_prod_pms_rate.DistributionChannel
UNION ALL SELECT 'DistributionChannelRatePlan', count(*) FROM vp_prod_pms_rate.DistributionChannelRatePlan
UNION ALL SELECT 'DCPropertyRoomType', count(*) FROM vp_prod_pms_rate.DCPropertyRoomType
UNION ALL SELECT 'DataGenerateRate', count(*) FROM vp_prod_pms_rate.DataGenerateRate
UNION ALL SELECT 'DataGenerateRateJobDetail', count(*) FROM vp_prod_pms_rate.DataGenerateRateJobDetail
UNION ALL SELECT 'ExchangeRate', count(*) FROM vp_prod_pms_rate.ExchangeRate
UNION ALL SELECT 'GuaranteePolicy', count(*) FROM vp_prod_pms_rate.GuaranteePolicy
UNION ALL SELECT 'Market', count(*) FROM vp_prod_pms_rate.Market
UNION ALL SELECT 'Package', count(*) FROM vp_prod_pms_rate.Package
UNION ALL SELECT 'PackageDetail', count(*) FROM vp_prod_pms_rate.PackageDetail
UNION ALL SELECT 'Promotion', count(*) FROM vp_prod_pms_rate.Promotion
UNION ALL SELECT 'RateSeason', count(*) FROM vp_prod_pms_rate.RateSeason
UNION ALL SELECT 'RateSeasonDetail', count(*) FROM vp_prod_pms_rate.RateSeasonDetail
UNION ALL SELECT 'RoomBlockingDetails', count(*) FROM vp_prod_pms_rate.RoomBlockingDetails
UNION ALL SELECT 'RoomInventoryRecord', count(*) FROM vp_prod_pms_rate.RoomInventoryRecord
UNION ALL SELECT 'RoomTypeCapacity', count(*) FROM vp_prod_pms_rate.RoomTypeCapacity
UNION ALL SELECT 'Source', count(*) FROM vp_prod_pms_rate.Source
UNION ALL SELECT 'PropertyCapacityDetail', count(*) FROM vp_prod_pms_rate.PropertyCapacityDetail
UNION ALL SELECT 'RateDetailAmountConfig', count(*) FROM vp_prod_pms_rate.RateDetailAmountConfig
UNION ALL SELECT 'RateDetailConfigRoomTypeAssignment', count(*) FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment
UNION ALL SELECT 'ReportOnTheBook', count(*) FROM vp_prod_pms_rate.ReportOnTheBook;

-- ============================================================
-- SECTION 2: CORE RELATIONSHIPS (Rate → RatePlan → Property)
-- ============================================================

-- 2.1 Rate → RatePlan
SELECT 'Rate → RatePlan (ratePlanId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.Rate r LEFT JOIN vp_prod_pms_rate.RatePlan rp ON r.ratePlanId = rp.ratePlanId WHERE rp.ratePlanId IS NULL AND r.ratePlanId IS NOT NULL;

-- 2.2 Rate → RoomType
SELECT 'Rate → RoomType (roomTypeId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.Rate r LEFT JOIN vp_prod_pms_rate.RoomType rt ON r.roomTypeId = rt.roomTypeId WHERE rt.roomTypeId IS NULL AND r.roomTypeId IS NOT NULL;

-- 2.3 Rate → Property
SELECT 'Rate → Property (propertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.Rate r LEFT JOIN vp_prod_pms_rate.Property p ON r.propertyId = p.propertyId WHERE p.propertyId IS NULL AND r.propertyId IS NOT NULL;

-- 2.4 RatePlan → Property
SELECT 'RatePlan → Property (propertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.Property p ON rp.propertyId = p.propertyId WHERE p.propertyId IS NULL AND rp.propertyId IS NOT NULL;

-- 2.5 RatePlan → Category
SELECT 'RatePlan → Category (categoryId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.Category c ON rp.categoryId = c.categoryId WHERE c.categoryId IS NULL AND rp.categoryId IS NOT NULL;

-- 2.6 RatePlan → Market
SELECT 'RatePlan → Market (marketId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.Market m ON rp.marketId = m.marketId WHERE m.marketId IS NULL AND rp.marketId IS NOT NULL;

-- 2.7 RatePlan → Source
SELECT 'RatePlan → Source (sourceId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.Source s ON rp.sourceId = s.sourceId WHERE s.sourceId IS NULL AND rp.sourceId IS NOT NULL;

-- 2.8 RatePlan → GuaranteePolicy
SELECT 'RatePlan → GuaranteePolicy (guaranteePolicyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.GuaranteePolicy gp ON rp.guaranteePolicyId = gp.guaranteePolicyId WHERE gp.guaranteePolicyId IS NULL AND rp.guaranteePolicyId IS NOT NULL;

-- 2.9 RatePlan → CancelPolicy
SELECT 'RatePlan → CancelPolicy (cancelPolicyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.CancelPolicy cp ON rp.cancelPolicyId = cp.cancelPolicyId WHERE cp.cancelPolicyId IS NULL AND rp.cancelPolicyId IS NOT NULL;

-- 2.10 RatePlan → Package
SELECT 'RatePlan → Package (packageId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.Package pkg ON rp.packageId = pkg.packageId WHERE pkg.packageId IS NULL AND rp.packageId IS NOT NULL;

-- 2.11 RatePlan → Promotion
SELECT 'RatePlan → Promotion (promotionId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.Promotion pr ON rp.promotionId = pr.promotionId WHERE pr.promotionId IS NULL AND rp.promotionId IS NOT NULL;

-- 2.12 RatePlan → RatePlan (self-ref)
SELECT 'RatePlan → RatePlan (parentRatePlanId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.RatePlan parent ON rp.parentRatePlanId = parent.ratePlanId WHERE parent.ratePlanId IS NULL AND rp.parentRatePlanId IS NOT NULL;

-- ============================================================
-- SECTION 3: RATE SEASON RELATIONSHIPS
-- ============================================================

-- 3.1 RateSeason → RatePlan
SELECT 'RateSeason → RatePlan (ratePlanId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RateSeason rs LEFT JOIN vp_prod_pms_rate.RatePlan rp ON rs.ratePlanId = rp.ratePlanId WHERE rp.ratePlanId IS NULL AND rs.ratePlanId IS NOT NULL;

-- 3.2 RateSeasonDetail → RateSeason
SELECT 'RateSeasonDetail → RateSeason (rateSeasonId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RateSeasonDetail rsd LEFT JOIN vp_prod_pms_rate.RateSeason rs ON rsd.rateSeasonId = rs.rateSeasonId WHERE rs.rateSeasonId IS NULL AND rsd.rateSeasonId IS NOT NULL;

-- 3.3 RateSeasonDetail → RatePlan
SELECT 'RateSeasonDetail → RatePlan (ratePlanId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RateSeasonDetail rsd LEFT JOIN vp_prod_pms_rate.RatePlan rp ON rsd.ratePlanId = rp.ratePlanId WHERE rp.ratePlanId IS NULL AND rsd.ratePlanId IS NOT NULL;

-- ============================================================
-- SECTION 4: CANCEL POLICY RELATIONSHIPS
-- ============================================================

-- 4.1 CancelPolicyDetail → CancelPolicy
SELECT 'CancelPolicyDetail → CancelPolicy (cancelPolicyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.CancelPolicyDetail cpd LEFT JOIN vp_prod_pms_rate.CancelPolicy cp ON cpd.cancelPolicyId = cp.cancelPolicyId WHERE cp.cancelPolicyId IS NULL AND cpd.cancelPolicyId IS NOT NULL;

-- ============================================================
-- SECTION 5: ALLOTMENT RELATIONSHIPS
-- ============================================================

-- 5.1 Allotment → Property
SELECT 'Allotment → Property (propertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.Property p ON a.propertyId = p.propertyId WHERE p.propertyId IS NULL AND a.propertyId IS NOT NULL;

-- 5.2 Allotment → RoomType
SELECT 'Allotment → RoomType (roomTypeId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.RoomType rt ON a.roomTypeId = rt.roomTypeId WHERE rt.roomTypeId IS NULL AND a.roomTypeId IS NOT NULL;

-- 5.3 AllotmentDetail → Allotment
SELECT 'AllotmentDetail → Allotment (allotmentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentDetail ad LEFT JOIN vp_prod_pms_rate.Allotment a ON ad.allotmentId = a.allotmentId WHERE a.allotmentId IS NULL AND ad.allotmentId IS NOT NULL;

-- 5.4 AllotmentRatePlan → Allotment
SELECT 'AllotmentRatePlan → Allotment (allotmentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentRatePlan arp LEFT JOIN vp_prod_pms_rate.Allotment a ON arp.allotmentId = a.allotmentId WHERE a.allotmentId IS NULL AND arp.allotmentId IS NOT NULL;

-- 5.5 AllotmentRatePlan → RatePlan
SELECT 'AllotmentRatePlan → RatePlan (ratePlanId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentRatePlan arp LEFT JOIN vp_prod_pms_rate.RatePlan rp ON arp.ratePlanId = rp.ratePlanId WHERE rp.ratePlanId IS NULL AND arp.ratePlanId IS NOT NULL;

-- 5.6 AllotmentDateLimit → Allotment
SELECT 'AllotmentDateLimit → Allotment (allotmentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentDateLimit adl LEFT JOIN vp_prod_pms_rate.Allotment a ON adl.allotmentId = a.allotmentId WHERE a.allotmentId IS NULL AND adl.allotmentId IS NOT NULL;

-- 5.7 AllotmentGroup → Property
SELECT 'AllotmentGroup → Property (propertyId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentGroup ag LEFT JOIN vp_prod_pms_rate.Property p ON ag.propertyId = p.propertyId WHERE p.propertyId IS NULL AND ag.propertyId IS NOT NULL;

-- 5.8 AllotmentGroup → AllotmentGroup (self-ref)
SELECT 'AllotmentGroup → AllotmentGroup (parentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentGroup ag LEFT JOIN vp_prod_pms_rate.AllotmentGroup parent ON ag.parentId = parent.allotmentGroupId WHERE parent.allotmentGroupId IS NULL AND ag.parentId IS NOT NULL;

-- 5.9 AllotmentGroupDetail → AllotmentGroup
SELECT 'AllotmentGroupDetail → AllotmentGroup (allotmentGroupId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentGroupDetail agd LEFT JOIN vp_prod_pms_rate.AllotmentGroup ag ON agd.allotmentGroupId = ag.allotmentGroupId WHERE ag.allotmentGroupId IS NULL AND agd.allotmentGroupId IS NOT NULL;

-- 5.10 AllotmentGroupDateLimit → AllotmentGroup
SELECT 'AllotmentGroupDateLimit → AllotmentGroup (allotmentGroupId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentGroupDateLimit agdl LEFT JOIN vp_prod_pms_rate.AllotmentGroup ag ON agdl.allotmentGroupId = ag.allotmentGroupId WHERE ag.allotmentGroupId IS NULL AND agdl.allotmentGroupId IS NOT NULL;

-- 5.11 AllotmentDC → Allotment
SELECT 'AllotmentDC → Allotment (allotmentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentDC adc LEFT JOIN vp_prod_pms_rate.Allotment a ON adc.allotmentId = a.allotmentId WHERE a.allotmentId IS NULL AND adc.allotmentId IS NOT NULL;

-- 5.12 AllotmentDC → DistributionChannel
SELECT 'AllotmentDC → DistributionChannel (distributionChannelId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentDC adc LEFT JOIN vp_prod_pms_rate.DistributionChannel dc ON adc.distributionChannelId = dc.distributionChannelId WHERE dc.distributionChannelId IS NULL AND adc.distributionChannelId IS NOT NULL;

-- 5.13 AllotmentInventoryRecord → Allotment
SELECT 'AllotmentInventoryRecord → Allotment (allotmentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.AllotmentInventoryRecord air LEFT JOIN vp_prod_pms_rate.Allotment a ON air.allotmentId = a.allotmentId WHERE a.allotmentId IS NULL AND air.allotmentId IS NOT NULL;

-- ============================================================
-- SECTION 6: DISTRIBUTION CHANNEL RELATIONSHIPS
-- ============================================================

-- 6.1 DistributionChannelRatePlan → DistributionChannel
SELECT 'DistributionChannelRatePlan → DistributionChannel' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp LEFT JOIN vp_prod_pms_rate.DistributionChannel dc ON dcrp.distributionChannelId = dc.distributionChannelId WHERE dc.distributionChannelId IS NULL AND dcrp.distributionChannelId IS NOT NULL;

-- 6.2 DistributionChannelRatePlan → RatePlan
SELECT 'DistributionChannelRatePlan → RatePlan' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.DistributionChannelRatePlan dcrp LEFT JOIN vp_prod_pms_rate.RatePlan rp ON dcrp.ratePlanId = rp.ratePlanId WHERE rp.ratePlanId IS NULL AND dcrp.ratePlanId IS NOT NULL;

-- 6.3 DCPropertyRoomType → DistributionChannel
SELECT 'DCPropertyRoomType → DistributionChannel' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.DCPropertyRoomType dcprt LEFT JOIN vp_prod_pms_rate.DistributionChannel dc ON dcprt.distributionChannelId = dc.distributionChannelId WHERE dc.distributionChannelId IS NULL AND dcprt.distributionChannelId IS NOT NULL;

-- 6.4 DCPropertyRoomType → Property
SELECT 'DCPropertyRoomType → Property' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.DCPropertyRoomType dcprt LEFT JOIN vp_prod_pms_rate.Property p ON dcprt.propertyId = p.propertyId WHERE p.propertyId IS NULL AND dcprt.propertyId IS NOT NULL;

-- 6.5 DCPropertyRoomType → RoomType
SELECT 'DCPropertyRoomType → RoomType' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.DCPropertyRoomType dcprt LEFT JOIN vp_prod_pms_rate.RoomType rt ON dcprt.roomTypeId = rt.roomTypeId WHERE rt.roomTypeId IS NULL AND dcprt.roomTypeId IS NOT NULL;

-- ============================================================
-- SECTION 7: DATA GENERATE RELATIONSHIPS
-- ============================================================

-- 7.1 DataGenerateRate → RatePlan
SELECT 'DataGenerateRate → RatePlan' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.DataGenerateRate dgr LEFT JOIN vp_prod_pms_rate.RatePlan rp ON dgr.ratePlanId = rp.ratePlanId WHERE rp.ratePlanId IS NULL AND dgr.ratePlanId IS NOT NULL;

-- 7.2 DataGenerateRateJobDetail → DataGenerateRate
SELECT 'DataGenerateRateJobDetail → DataGenerateRate' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.DataGenerateRateJobDetail dgrjd LEFT JOIN vp_prod_pms_rate.DataGenerateRate dgr ON dgrjd.dataGenerateRateId = dgr.dataGenerateRateId WHERE dgr.dataGenerateRateId IS NULL AND dgrjd.dataGenerateRateId IS NOT NULL;

-- ============================================================
-- SECTION 8: PACKAGE RELATIONSHIPS
-- ============================================================

-- 8.1 PackageDetail → Package
SELECT 'PackageDetail → Package' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.PackageDetail pd LEFT JOIN vp_prod_pms_rate.Package p ON pd.packageId = p.packageId WHERE p.packageId IS NULL AND pd.packageId IS NOT NULL;

-- ============================================================
-- SECTION 9: ROOM RELATIONSHIPS
-- ============================================================

-- 9.1 RoomBlockingDetails → Property
SELECT 'RoomBlockingDetails → Property' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RoomBlockingDetails rbd LEFT JOIN vp_prod_pms_rate.Property p ON rbd.propertyId = p.propertyId WHERE p.propertyId IS NULL AND rbd.propertyId IS NOT NULL;

-- 9.2 RoomBlockingDetails → RoomType
SELECT 'RoomBlockingDetails → RoomType' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RoomBlockingDetails rbd LEFT JOIN vp_prod_pms_rate.RoomType rt ON rbd.roomTypeId = rt.roomTypeId WHERE rt.roomTypeId IS NULL AND rbd.roomTypeId IS NOT NULL;

-- 9.3 RoomInventoryRecord → Property
SELECT 'RoomInventoryRecord → Property' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RoomInventoryRecord rir LEFT JOIN vp_prod_pms_rate.Property p ON rir.propertyId = p.propertyId WHERE p.propertyId IS NULL AND rir.propertyId IS NOT NULL;

-- 9.4 RoomInventoryRecord → RoomType
SELECT 'RoomInventoryRecord → RoomType' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RoomInventoryRecord rir LEFT JOIN vp_prod_pms_rate.RoomType rt ON rir.roomTypeId = rt.roomTypeId WHERE rt.roomTypeId IS NULL AND rir.roomTypeId IS NOT NULL;

-- 9.5 RoomTypeCapacity → Property
SELECT 'RoomTypeCapacity → Property' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RoomTypeCapacity rtc LEFT JOIN vp_prod_pms_rate.Property p ON rtc.propertyId = p.propertyId WHERE p.propertyId IS NULL AND rtc.propertyId IS NOT NULL;

-- 9.6 RoomTypeCapacity → RoomType
SELECT 'RoomTypeCapacity → RoomType' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RoomTypeCapacity rtc LEFT JOIN vp_prod_pms_rate.RoomType rt ON rtc.roomTypeId = rt.roomTypeId WHERE rt.roomTypeId IS NULL AND rtc.roomTypeId IS NOT NULL;

-- ============================================================
-- SECTION 10: CONFIGURATION RELATIONSHIPS
-- ============================================================

-- 10.1 PropertyCapacityDetail → Property
SELECT 'PropertyCapacityDetail → Property' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.PropertyCapacityDetail pcd LEFT JOIN vp_prod_pms_rate.Property p ON pcd.propertyId = p.propertyId WHERE p.propertyId IS NULL AND pcd.propertyId IS NOT NULL;

-- 10.2 RateDetailAmountConfig → RatePlan
SELECT 'RateDetailAmountConfig → RatePlan' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RateDetailAmountConfig rdac LEFT JOIN vp_prod_pms_rate.RatePlan rp ON rdac.ratePlanId = rp.ratePlanId WHERE rp.ratePlanId IS NULL AND rdac.ratePlanId IS NOT NULL;

-- 10.3 RateDetailConfigRoomTypeAssignment → RatePlan
SELECT 'RateDetailConfigRoomTypeAssignment → RatePlan' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcrt LEFT JOIN vp_prod_pms_rate.RatePlan rp ON rdcrt.ratePlanId = rp.ratePlanId WHERE rp.ratePlanId IS NULL AND rdcrt.ratePlanId IS NOT NULL;

-- 10.4 RateDetailConfigRoomTypeAssignment → RoomType
SELECT 'RateDetailConfigRoomTypeAssignment → RoomType' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.RateDetailConfigRoomTypeAssignment rdcrt LEFT JOIN vp_prod_pms_rate.RoomType rt ON rdcrt.roomTypeId = rt.roomTypeId WHERE rt.roomTypeId IS NULL AND rdcrt.roomTypeId IS NOT NULL;

-- 10.5 ReportOnTheBook → Property
SELECT 'ReportOnTheBook → Property' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.ReportOnTheBook rotb LEFT JOIN vp_prod_pms_rate.Property p ON rotb.propertyId = p.propertyId WHERE p.propertyId IS NULL AND rotb.propertyId IS NOT NULL;

-- 10.6 ComCat → Category
SELECT 'ComCat → Category' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.ComCat cc LEFT JOIN vp_prod_pms_rate.Category c ON cc.categoryId = c.categoryId WHERE c.categoryId IS NULL AND cc.categoryId IS NOT NULL;

-- 10.7 ComCat → Market
SELECT 'ComCat → Market' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.ComCat cc LEFT JOIN vp_prod_pms_rate.Market m ON cc.marketId = m.marketId WHERE m.marketId IS NULL AND cc.marketId IS NOT NULL;

-- 10.8 Category → Category (self-ref)
SELECT 'Category → Category (parentId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.Category c LEFT JOIN vp_prod_pms_rate.Category parent ON c.parentId = parent.categoryId WHERE parent.categoryId IS NULL AND c.parentId IS NOT NULL;

-- ============================================================
-- SECTION 11: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 11.1 Property → Organization (cross-db)
SELECT 'Property → Organization (organizationId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.Property p LEFT JOIN vp_prod_ops_front_office.Organization o ON p.organizationId = o.organizationId WHERE o.organizationId IS NULL AND p.organizationId IS NOT NULL;

-- 11.2 Property → Country (cross-db)
SELECT 'Property → Country (countryId)' AS relationship, count(*) AS orphan_count FROM vp_prod_pms_rate.Property p LEFT JOIN vp_prod_pms_property.pro_country c ON p.countryId = c.countryId WHERE c.countryId IS NULL AND p.countryId IS NOT NULL;

-- ============================================================
-- SECTION 12: DATA QUALITY CHECKS
-- ============================================================

-- 12.1 Rate staying date range
SELECT 'Rate DateRange' AS metric, min(stayingDate) AS min_date, max(stayingDate) AS max_date, dateDiff('day', min_date, max_date) AS days_span FROM vp_prod_pms_rate.Rate;

-- 12.2 RatePlan by status
SELECT ratePlanStatus, count(*) AS count FROM vp_prod_pms_rate.RatePlan GROUP BY ratePlanStatus ORDER BY count DESC;

-- 12.3 Property count
SELECT count(*) AS total_properties FROM vp_prod_pms_rate.Property;

-- 12.4 RoomType count
SELECT count(*) AS total_room_types FROM vp_prod_pms_rate.RoomType;

-- 12.5 DistributionChannel count
SELECT count(*) AS total_channels FROM vp_prod_pms_rate.DistributionChannel;

-- 12.6 Category hierarchy depth
SELECT countIf(parentId IS NULL) AS root_categories, countIf(parentId IS NOT NULL) AS child_categories FROM vp_prod_pms_rate.Category;

-- 12.7 RatePlan hierarchy depth
SELECT countIf(parentRatePlanId IS NULL) AS root_rate_plans, countIf(parentRatePlanId IS NOT NULL) AS child_rate_plans FROM vp_prod_pms_rate.RatePlan;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
