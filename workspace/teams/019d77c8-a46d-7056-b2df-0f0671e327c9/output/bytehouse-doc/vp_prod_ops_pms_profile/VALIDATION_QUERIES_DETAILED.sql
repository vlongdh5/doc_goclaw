-- VALIDATION_QUERIES_DETAILED.sql
-- Database: vp_prod_ops_pms_profile
-- Generated: 2026-05-03
-- Total Relationships: 27

-- ============================================
-- Relationship #1: membership_profile_mapping.profile_id -> Profile_.id
-- Type: external
-- ============================================

-- External FK: Profile_ not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #2: membership_profile_mapping.organization_id -> Organization_.id
-- Type: external
-- ============================================

-- External FK: Organization_ not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #3: membership_profile_mapping.membership_profile_id -> Membership_profile_.id
-- Type: external
-- ============================================

-- External FK: Membership_profile_ not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #4: membership_profile_mapping.membership_id_type -> Membership_.id
-- Type: external
-- ============================================

-- External FK: Membership_ not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #5: membership_profile_mapping.provider_code -> Prov.id
-- Type: external
-- ============================================

-- External FK: Prov not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #6: Profile.ParentId -> Profile.id
-- Type: internal
-- ============================================

SELECT 
    'Profile.ParentId -> Profile.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ParentId IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_pms_profile.Profile s
LEFT JOIN vp_prod_ops_pms_profile.Profile t ON s.ParentId = t.id
LIMIT 1000;

-- ============================================
-- Relationship #7: Profile.OrganizationId -> Organization.id
-- Type: external
-- ============================================

-- External FK: Organization not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #8: Profile.PropertyId -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #9: Profile.PropertyCode -> Properties.id
-- Type: external
-- ============================================

-- External FK: Properties not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #10: Profile.ProfileNo -> Profile.id
-- Type: internal
-- ============================================

SELECT 
    'Profile.ProfileNo -> Profile.id' as relationship,
    COUNT(*) as total,
    SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) as matched,
    ROUND(SUM(CASE WHEN t.id IS NOT NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as match_rate,
    SUM(CASE WHEN t.id IS NULL AND s.ProfileNo IS NOT NULL THEN 1 ELSE 0 END) as orphans
FROM vp_prod_ops_pms_profile.Profile s
LEFT JOIN vp_prod_ops_pms_profile.Profile t ON s.ProfileNo = t.id
LIMIT 1000;

-- ============================================
-- Relationship #11: Profile.CustomerId -> Customer.id
-- Type: external
-- ============================================

-- External FK: Customer not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #12: Profile.NationalityCode -> Nationality.code
-- Type: external
-- ============================================

-- External FK: Nationality not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #13: Profile.CityCode -> City.code
-- Type: external
-- ============================================

-- External FK: City not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #14: Profile.CountryCode -> Country.id
-- Type: external
-- ============================================

-- External FK: Country not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #15: Profile.PostalCode -> Postal.code
-- Type: external
-- ============================================

-- External FK: Postal not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #16: Profile.ZipCode -> Zip.code
-- Type: external
-- ============================================

-- External FK: Zip not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #17: Profile.PhoneCountryCode -> Phonecountry.code
-- Type: external
-- ============================================

-- External FK: Phonecountry not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #18: Profile.pearlClubId -> Pearlclub.id
-- Type: external
-- ============================================

-- External FK: Pearlclub not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #19: Profile.TaxCode -> Tax.code
-- Type: external
-- ============================================

-- External FK: Tax not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #20: Profile.ARNo -> AccountsReceivable.id
-- Type: external
-- ============================================

-- External FK: AccountsReceivable not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #21: Profile.DistributionChannelId -> Distributionchannel.id
-- Type: external
-- ============================================

-- External FK: Distributionchannel not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #22: Profile.DcId -> Dc.id
-- Type: external
-- ============================================

-- External FK: Dc not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #23: Profile.DcCode -> Dc.code
-- Type: external
-- ============================================

-- External FK: Dc not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #24: Profile.SourceCode -> Source.id
-- Type: external
-- ============================================

-- External FK: Source not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #25: Profile.MarketCode -> Market.id
-- Type: external
-- ============================================

-- External FK: Market not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #26: Profile.ReferenceId -> Reference.id
-- Type: external
-- ============================================

-- External FK: Reference not in vp_prod_ops_pms_profile - cannot validate

-- ============================================
-- Relationship #27: Profile.vinGroupId -> Vingroup.id
-- Type: external
-- ============================================

-- External FK: Vingroup not in vp_prod_ops_pms_profile - cannot validate

