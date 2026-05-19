# Column Pattern Analysis: vp_prod_ops_pms_profile

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| `profile_id` | 1 | 1 table | 1 relationship (validated) |
| `ParentId` | 1 | 1 table | 1 self-referential (100% NULL) |
| `OrganizationId` | 2 | 2 tables | 2 external relationships |
| `PropertyId` | 1 | 1 table | 1 external relationship |
| `membership_profile_id` | 1 | 1 table | 1 external relationship |

---

## Detailed Pattern Analysis

### Pattern: profile_id (Profile Reference - Internal)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| profile_id | membership_profile_mapping | Profile | Id | ✅ VALID (164,266/164,266 = 100%) |

**SQL Validation:**
```sql
SELECT 
    count(DISTINCT m.profile_id) as source_ids,
    count(DISTINCT p.Id) as target_ids,
    count(DISTINCT CASE WHEN p.Id IS NOT NULL THEN m.profile_id END) as matched
FROM vp_prod_ops_pms_profile.membership_profile_mapping m
LEFT JOIN vp_prod_ops_pms_profile.Profile p ON m.profile_id = p.Id
```

**Result:** 164,266/164,266 = 100% ✅

**Orphan Check:**
```sql
SELECT count(*) as orphan_count
FROM vp_prod_ops_pms_profile.membership_profile_mapping m
WHERE m.profile_id NOT IN (SELECT Id FROM vp_prod_ops_pms_profile.Profile)
```

**Result:** 0 orphan records ✅

---

### Pattern: ParentId (Self-Referential - Profile)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| ParentId | Profile | Profile | Id | ⚠️ 100% NULL (not used) |

**SQL Validation:**
```sql
SELECT 
    count(*) as total,
    countIf(ParentId IS NULL OR ParentId = '') as null_count
FROM vp_prod_ops_pms_profile.Profile
```

**Result:** 9,115,987/9,115,987 = 100% NULL ⚠️

**Analysis:**
- Self-referential relationship for parent-child profile hierarchy
- 100% NULL indicates feature not used in current data
- All profiles are standalone (no parent profile)

---

### Pattern: OrganizationId (Organization Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| organization_id | membership_profile_mapping | Organization | id | ⚠️ EXTERNAL (2 unique) |
| OrganizationId | Profile | Organization | id | ⚠️ EXTERNAL (6 unique) |

**SQL Validation (membership_profile_mapping):**
```sql
SELECT count(DISTINCT m.organization_id) as source_ids
FROM vp_prod_ops_pms_profile.membership_profile_mapping m
WHERE m.organization_id IS NOT NULL AND m.organization_id != ''
```

**Result:** 2 unique organization_ids ⚠️

**SQL Validation (Profile):**
```sql
SELECT count(DISTINCT p.OrganizationId) as source_ids
FROM vp_prod_ops_pms_profile.Profile p
WHERE p.OrganizationId IS NOT NULL AND p.OrganizationId != ''
```

**Result:** 6 unique OrganizationIds ⚠️

---

### Pattern: PropertyId (Property Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| PropertyId | Profile | Property | id | ⚠️ EXTERNAL (79 unique) |

**SQL Validation:**
```sql
SELECT count(DISTINCT p.PropertyId) as source_ids
FROM vp_prod_ops_pms_profile.Profile p
WHERE p.PropertyId IS NOT NULL AND p.PropertyId != ''
```

**Result:** 79 unique PropertyIds ⚠️

---

### Pattern: membership_profile_id (Membership Profile Reference - External)

| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| membership_profile_id | membership_profile_mapping | membership_profile | id | ⚠️ EXTERNAL (187,963 unique) |

**SQL Validation:**
```sql
SELECT count(DISTINCT m.membership_profile_id) as source_ids
FROM vp_prod_ops_pms_profile.membership_profile_mapping m
WHERE m.membership_profile_id IS NOT NULL AND m.membership_profile_id != ''
```

**Result:** 187,963 unique membership_profile_ids ⚠️

**Note:** 20.5% NULL in membership_profile_mapping documentation - external FK to membership system.

---

## Other External FKs (Not Validated)

| Column | Table | Target Table | Validation |
|--------|-------|--------------|------------|
| CustomerId | Profile | Customer | ⚠️ EXTERNAL |
| DistributionChannelId | Profile | DistributionChannel | ⚠️ EXTERNAL |
| DcId | Profile | DistributionChannel | ⚠️ EXTERNAL |
| vinGroupId | Profile | VingroupGroup | ⚠️ EXTERNAL |
| pearlClubId | Profile | PearlClub | ⚠️ EXTERNAL |
| LoyaltyRef | Profile | Loyalty | ⚠️ EXTERNAL |
| VipLevel | Profile | VipLevel | ⚠️ EXTERNAL |
| CreatedBy | Profile | User | ⚠️ EXTERNAL |
| ModifiedBy | Profile | User | ⚠️ EXTERNAL |
| created_by | membership_profile_mapping | User | ⚠️ EXTERNAL |
| modified_by | membership_profile_mapping | User | ⚠️ EXTERNAL |

---

## Relationship Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal FKs (Validated)** | 1 | ✅ 100% match |
| **Self-Referential FKs** | 1 | ⚠️ 100% NULL (not used) |
| **External Organization FKs** | 2 | ⚠️ NOT VALIDATED |
| **External Property FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Membership FKs** | 1 | ⚠️ NOT VALIDATED |
| **Other External FKs** | 10+ | ⚠️ NOT VALIDATED |

**Total relationships detected: 15+**
**Internal validated: 1 (perfect)**
**Self-referential: 1 (not used)**
**External: 13+**

---

## CSV Sample Analysis

### Data Quality Metrics

| Table | Total Records | Sample Rows | NULL Rate | Unique FK Values |
|-------|---------------|-------------|-----------|------------------|
| Profile | 9,115,987 | 1 (header only) | N/A | 6 (OrganizationId), 79 (PropertyId) |
| membership_profile_mapping | 673,975 | 10,001 | ~20.5% | 164,266 (profile_id), 187,963 (membership_profile_id) |

**Note:** Profile sample CSV contains only header row - no data rows sampled.

---

## Data Volume Analysis

| Table | Total Records | Unique FK Values | Avg Children |
|-------|---------------|------------------|--------------|
| Profile | 9,115,987 | 6 orgs, 79 props | N/A |
| membership_profile_mapping | 673,975 | 164,266 profiles | ~4.1 mappings/profile |

**Key Insights:**
- Profile is the largest table analyzed (9.1M records)
- Each profile has ~4 membership mappings on average
- 100% ParentId NULL - no profile hierarchy used

---

*Document generated by DA1 - Data Analysis Agent*
*Database: vp_prod_ops_pms_profile*
*Last updated: 2026-05-02*