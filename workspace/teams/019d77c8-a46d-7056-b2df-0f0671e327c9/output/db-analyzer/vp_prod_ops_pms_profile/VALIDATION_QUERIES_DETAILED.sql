-- ============================================================
-- VALIDATION QUERIES DETAILED
-- Database: vp_prod_ops_pms_profile
-- Generated: 2026-05-03
-- Purpose: SQL validation queries for referential integrity
-- ============================================================

-- ============================================================
-- SECTION 1: CORE TABLE RELATIONSHIPS
-- ============================================================

-- 1.1 membership_profile_mapping → Profile
-- Purpose: Validate all mappings reference valid profiles
-- Expected: 0 rows
SELECT 
    'membership_profile_mapping → Profile' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_pms_profile.membership_profile_mapping m
LEFT JOIN vp_prod_ops_pms_profile.Profile p ON m.profile_id = p.Id
WHERE p.Id IS NULL
HAVING count(*) > 0;

-- 1.2 Profile → Profile (ParentId self-reference)
-- Purpose: Validate parent profiles exist
-- Expected: 0 rows
SELECT 
    'Profile → Profile (ParentId)' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_pms_profile.Profile parent ON p.ParentId = parent.Id
WHERE parent.Id IS NULL 
  AND p.ParentId IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 2: CROSS-DATABASE RELATIONSHIPS
-- ============================================================

-- 2.1 Profile → Organization (cross-db to front_office)
-- Purpose: Validate organization references
SELECT 
    'Profile → Organization' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.Organization o ON p.OrganizationId = o.Id
WHERE o.Id IS NULL 
  AND p.OrganizationId IS NOT NULL
HAVING count(*) > 0;

-- 2.2 Profile → pro_hotel (cross-db to pms_property)
-- Purpose: Validate property references
SELECT 
    'Profile → pro_hotel' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_pms_property.pro_hotel h ON p.PropertyId = h.id
WHERE h.id IS NULL 
  AND p.PropertyId IS NOT NULL
HAVING count(*) > 0;

-- 2.3 Profile → Customer (cross-db to front_office)
-- Purpose: Validate customer references
SELECT 
    'Profile → Customer' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.Customer c ON p.CustomerId = c.Id
WHERE c.Id IS NULL 
  AND p.CustomerId IS NOT NULL
HAVING count(*) > 0;

-- 2.4 membership_profile_mapping → Organization
-- Purpose: Validate organization references in mappings
SELECT 
    'membership_profile_mapping → Organization' AS relationship,
    count(*) AS orphan_count,
    'FAIL' AS status
FROM vp_prod_ops_pms_profile.membership_profile_mapping m
LEFT JOIN vp_prod_ops_front_office.Organization o ON m.organization_id = o.Id
WHERE o.Id IS NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 3: CODE-BASED RELATIONSHIP VALIDATIONS
-- ============================================================

-- 3.1 Profile PropertyCode validation
SELECT 
    'Profile PropertyCode → Property' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.Property prop ON p.PropertyCode = prop.Code
WHERE prop.Code IS NULL 
  AND p.PropertyCode IS NOT NULL
HAVING count(*) > 0;

-- 3.2 Profile DcCode validation
SELECT 
    'Profile DcCode → DistributionChannel' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.DistributionChannel dc ON p.DcCode = dc.Code
WHERE dc.Code IS NULL 
  AND p.DcCode IS NOT NULL
HAVING count(*) > 0;

-- 3.3 Profile SourceCode validation
SELECT 
    'Profile SourceCode → SourceMaster' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.SourceMaster sm ON p.SourceCode = sm.Code
WHERE sm.Code IS NULL 
  AND p.SourceCode IS NOT NULL
HAVING count(*) > 0;

-- 3.4 Profile MarketCode validation
SELECT 
    'Profile MarketCode → MarketSegment' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.MarketSegment ms ON p.MarketCode = ms.Code
WHERE ms.Code IS NULL 
  AND p.MarketCode IS NOT NULL
HAVING count(*) > 0;

-- 3.5 Profile NationalityCode validation
SELECT 
    'Profile NationalityCode → Country' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.Country c ON p.NationalityCode = c.Code
WHERE c.Code IS NULL 
  AND p.NationalityCode IS NOT NULL
HAVING count(*) > 0;

-- 3.6 Profile CountryCode validation
SELECT 
    'Profile CountryCode → Country' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.Country c ON p.CountryCode = c.Code
WHERE c.Code IS NULL 
  AND p.CountryCode IS NOT NULL
HAVING count(*) > 0;

-- 3.7 Profile CityCode validation
SELECT 
    'Profile CityCode → City' AS relationship,
    count(*) AS orphan_count,
    'WARNING' AS status
FROM vp_prod_ops_pms_profile.Profile p
LEFT JOIN vp_prod_ops_front_office.City c ON p.CityCode = c.Code
WHERE c.Code IS NULL 
  AND p.CityCode IS NOT NULL
HAVING count(*) > 0;

-- ============================================================
-- SECTION 4: DATA QUALITY CHECKS
-- ============================================================

-- 4.1 Profile Id uniqueness
SELECT 
    'Profile Id Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT Id, count(*) AS cnt
    FROM vp_prod_ops_pms_profile.Profile
    GROUP BY Id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.2 membership_profile_mapping id uniqueness
SELECT 
    'membership_profile_mapping Id Uniqueness' AS check_name,
    count(*) AS duplicate_count,
    'FAIL' AS status
FROM (
    SELECT id, count(*) AS cnt
    FROM vp_prod_ops_pms_profile.membership_profile_mapping
    GROUP BY id
    HAVING count(*) > 1
)
WHERE cnt > 1;

-- 4.3 ProfileType valid values
SELECT 
    'Profile ProfileType Values' AS check_name,
    ProfileType,
    count(*) AS count
FROM vp_prod_ops_pms_profile.Profile
WHERE ProfileType IS NOT NULL
  AND ProfileType NOT IN ('Individual', 'Company', 'Agent', 'Group')
GROUP BY ProfileType;

-- 4.4 membership_id_type valid values
SELECT 
    'membership_id_type Values' AS check_name,
    membership_id_type,
    count(*) AS count
FROM vp_prod_ops_pms_profile.membership_profile_mapping
WHERE membership_id_type IS NOT NULL
  AND membership_id_type NOT IN ('mcr_publicity_sms', 'mcr_publicity_email', 'fc_num', 'per_id', 'HRM_vingroupId')
GROUP BY membership_id_type;

-- 4.5 provider_code valid values
SELECT 
    'provider_code Values' AS check_name,
    provider_code,
    count(*) AS count
FROM vp_prod_ops_pms_profile.membership_profile_mapping
WHERE provider_code IS NOT NULL
  AND provider_code NOT IN ('MCR', 'HRM')
GROUP BY provider_code;

-- ============================================================
-- SECTION 5: NULL ANALYSIS
-- ============================================================

-- 5.1 Profile required fields NULL check
SELECT 
    'Profile Required Fields NULL' AS check_name,
    countIf(Id IS NULL) AS id_null,
    countIf(FirstName IS NULL) AS firstname_null,
    countIf(LastName IS NULL) AS lastname_null,
    countIf(Email IS NULL) AS email_null,
    countIf(PhoneNumber IS NULL) AS phone_null
FROM vp_prod_ops_pms_profile.Profile;

-- 5.2 membership_profile_mapping required fields NULL check
SELECT 
    'membership_profile_mapping Required Fields NULL' AS check_name,
    countIf(id IS NULL) AS id_null,
    countIf(profile_id IS NULL) AS profile_id_null,
    countIf(organization_id IS NULL) AS org_id_null,
    countIf(membership_id_type IS NULL) AS type_null,
    countIf(provider_code IS NULL) AS provider_null,
    countIf(membership_profile_id IS NULL) AS membership_profile_id_null
FROM vp_prod_ops_pms_profile.membership_profile_mapping;

-- ============================================================
-- SECTION 6: ORPHAN SUMMARY QUERY
-- ============================================================

-- Summary of all orphan relationships
WITH orphan_checks AS (
    -- Core relationships
    SELECT 'membership_profile_mapping → Profile' AS relationship, count(*) AS orphans
    FROM vp_prod_ops_pms_profile.membership_profile_mapping m
    LEFT JOIN vp_prod_ops_pms_profile.Profile p ON m.profile_id = p.Id
    WHERE p.Id IS NULL
    UNION ALL
    SELECT 'Profile → Profile (ParentId)', count(*)
    FROM vp_prod_ops_pms_profile.Profile p
    LEFT JOIN vp_prod_ops_pms_profile.Profile parent ON p.ParentId = parent.Id
    WHERE parent.Id IS NULL AND p.ParentId IS NOT NULL
)
SELECT * FROM orphan_checks WHERE orphans > 0;

-- ============================================================
-- END OF VALIDATION QUERIES
-- ============================================================
