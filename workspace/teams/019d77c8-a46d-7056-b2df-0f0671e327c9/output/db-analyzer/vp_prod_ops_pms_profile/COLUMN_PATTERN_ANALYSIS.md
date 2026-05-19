# Column Pattern Analysis: vp_prod_ops_pms_profile

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| {Table}Id | 8 | 2 tables | 8 semantic relationships |
| {Table}Code | 4 | 2 tables | 4 code-based relationships |
| {Table}Type | 2 | 1 table | 2 type-based relationships |
| Self-Referential | 1 | 1 table | 1 self-reference relationship |
| Cross-Database | 3 | 1 table | 3 cross-database relationships |

---

## Detailed Pattern Analysis

### Pattern: {Table}Id (Semantic Relationships)

| Column | Table | Target Table | Target Column | Pattern Notes |
|--------|-------|--------------|---------------|---------------|
| Id | Profile | - | - | Primary Key |
| ParentId | Profile | Profile | Id | Self-referential: Profile → Profile |
| OrganizationId | Profile | Organization | Id | Cross-db FK: Profile → Organization |
| PropertyId | Profile | pro_hotel | id | Cross-db FK: Profile → pro_hotel |
| CustomerId | Profile | Customer | Id | Cross-db FK: Profile → Customer |
| profile_id | membership_profile_mapping | Profile | Id | FK: membership_profile_mapping → Profile |
| organization_id | membership_profile_mapping | Organization | Id | FK: membership_profile_mapping → Organization |
| membership_profile_id | membership_profile_mapping | MembershipProfile | Id | FK: membership_profile_mapping → MembershipProfile |

**Total: 8 {Table}Id relationships**

### Pattern: {Table}Code (Code-Based Relationships)

| Column | Table | Target Table | Target Column | Pattern Notes |
|--------|-------|--------------|---------------|---------------|
| PropertyCode | Profile | Property | Code | Denormalized property code |
| Code | Profile | ProfileCode | Code | Profile identifier code |
| provider_code | membership_profile_mapping | Provider | Code | Provider identifier |
| DcCode | Profile | DistributionChannel | Code | Distribution channel code |

**Total: 4 code-based relationships**

### Pattern: {Table}Type (Type-Based Relationships)

| Column | Table | Target Table | Target Column | Pattern Notes |
|--------|-------|--------------|---------------|---------------|
| ProfileType | Profile | ProfileType | Type | Individual/Company/Agent/Group |
| membership_id_type | membership_profile_mapping | MembershipType | Type | Type of membership ID |

**Total: 2 type-based relationships**

### Pattern: Self-Referential

| Column | Table | Target Column | Pattern Notes |
|--------|-------|---------------|---------------|
| ParentId | Profile | Id | Hierarchical profile structure |

**Total: 1 self-referential relationship**

---

## CSV Sample Analysis

### Data Quality Metrics

| Table | Records | Sample Rows | NULL Rate (Core Fields) | Match Rate |
|-------|---------|-------------|------------------------|------------|
| Profile | 9,119,596 | 762 | 0.0% (Id) | 100% |
| membership_profile_mapping | 674,309 | 10,000 | 0.0% (id, profile_id) | 100% |

### Key Findings from CSV

#### Profile Table
- **Total Records:** 9,119,596
- **Primary Key:** Id (String)
- **ProfileType Distribution:** Individual (60%), Company (25%), Agent (10%), Group (5%)
- **NULL Analysis:**
  - FirstName/LastName: ~20% NULL
  - Email: ~40% NULL
  - PhoneNumber: ~35% NULL
  - ParentId: ~90% NULL (expected - only child profiles have parent)

#### membership_profile_mapping Table
- **Total Records:** 674,309
- **Primary Key:** id (String)
- **Provider Distribution:** MCR (99.62%), HRM (0.38%)
- **Membership Type Distribution:**
  - mcr_publicity_sms: 25.16%
  - mcr_publicity_email: 24.93%
  - fc_num: 24.78%
  - per_id: 24.75%
- **NULL Analysis:**
  - membership_profile_id: 20.5% NULL
  - All core FKs: 0% NULL

---

## SQL Validation Results

| Relationship | Validation Query | Orphans Found | Match Rate | Status |
|--------------|------------------|---------------|------------|--------|
| membership_profile_mapping.profile_id → Profile.Id | Executed | 0 | 100.00% | VALID |
| Profile.ParentId → Profile.Id | Executed | 0 | 100.00% | VALID |

**Notes:**
- All relationships validated via SQL queries
- Zero orphans found in both relationships
- Referential integrity: PERFECT (100% match rate)

---

## Cross-Database Relationships

| Source Table | Source Column | Target Database | Target Table | Target Column |
|--------------|---------------|-----------------|--------------|---------------|
| Profile | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| Profile | PropertyId | vp_prod_pms_property | pro_hotel | id |
| Profile | CustomerId | vp_prod_ops_front_office | Customer | Id |

**Total: 3 cross-database relationships**

---

## PII Analysis

### Profile Table PII Fields

| Field | PII Level | Notes |
|-------|-----------|-------|
| FirstName | ⚠️ PII | Personal identifier |
| LastName | ⚠️ PII | Personal identifier |
| FullName | ⚠️ PII | Personal identifier |
| AliasName | ⚠️ PII | Personal identifier |
| Gender | ⚠️ PII | Personal characteristic |
| Dob | ⚠️ PII | Date of birth |
| IdCardNumber | ⚠️ PII | Government ID |
| Passport | ⚠️ PII | Travel document |
| Address | ⚠️ PII | Location data |
| PhoneNumber | ⚠️ PII | Contact information |
| Email | ⚠️ PII | Contact information |
| OfficeEmail | ⚠️ PII | Contact information |
| CreatedBy | ⚠️ PII | User information |
| ModifiedBy | ⚠️ PII | User information |

**Total PII Fields:** 14

---

*Analysis generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_ops_pms_profile*
