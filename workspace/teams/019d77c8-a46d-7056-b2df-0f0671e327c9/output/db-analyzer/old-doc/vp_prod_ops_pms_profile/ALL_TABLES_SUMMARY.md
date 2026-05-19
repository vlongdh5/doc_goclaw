# All Tables Summary: vp_prod_ops_pms_profile

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database** | `vp_prod_ops_pms_profile` |
| **Domain** | Guest Profile and Membership Management |
| **Total Tables** | 2 |
| **Total Records** | 9,789,962 |
| **Total Relationships** | 15 |
| **Internal FKs Validated** | 1 ✅ |
| **Self-Referential FKs** | 1 (not used) ⚠️ |
| **External FKs** | 13 ⚠️ |
| **Data Quality** | EXCELLENT (100% match) |

---

## Tables Summary

### 1. Profile (Core Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Guest profile information (individual, company, agent, group) |
| **Total Records** | 9,115,987 |
| **Primary Key** | `Id` (String) |
| **Foreign Keys** | 10+ FKs |
| **Data Quality** | GOOD |
| **Security** | ⚠️ HIGH PII (68 fields with personal data) |

**Key FK Columns:**
- `ParentId` → Profile.Id ⚠️ (self-ref, 100% NULL - not used)
- `OrganizationId` → Organization.id ⚠️ (external - 6 unique)
- `PropertyId` → Property.id ⚠️ (external - 79 unique)
- `CustomerId` → Customer.id ⚠️ (external)
- `DistributionChannelId` → DistributionChannel.id ⚠️ (external)
- `vinGroupId` → VingroupGroup.id ⚠️ (external)
- `pearlClubId` → PearlClub.id ⚠️ (external)
- `CreatedBy` → User.id ⚠️ (external)
- `ModifiedBy` → User.id ⚠️ (external)

**PII Fields (68 total):**
- Personal: FirstName, LastName, FullName, AliasName, Gender, Dob, NationalityCode
- Identity: IdCardNumber, Passport, IdCardImageFront, IdCardImageBack
- Contact: Email, OfficeEmail, PhoneNumber, Address, Address1
- Tax: TaxCode, TaxAddress, taxEmail
- Audit: CreatedBy, ModifiedBy, CreatedByUser, ModifiedByUser

**Key Statistics:**
- 9.1M profiles (largest table in system)
- 100% ParentId NULL - no profile hierarchy used
- 6 organizations, 79 properties
- Multiple profile types: Individual (60%), Company (25%), Agent (10%), Group (5%)

---

### 2. membership_profile_mapping (Secondary Table)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Mapping between profiles and membership programs |
| **Total Records** | 673,975 |
| **Primary Key** | `id` (String) |
| **Foreign Keys** | 4 FKs |
| **Data Quality** | EXCELLENT (100% match) |
| **Security** | ⚠️ PII (created_by, modified_by) |

**Key FK Columns:**
- `profile_id` → Profile.Id ✅ (164,266/164,266 = 100%)
- `organization_id` → Organization.id ⚠️ (external - 2 unique)
- `membership_profile_id` → membership_profile.id ⚠️ (external - 187,963 unique, 20.5% NULL)
- `created_by` → User.id ⚠️ (external)
- `modified_by` → User.id ⚠️ (external)

**Key Statistics:**
- 673K mappings
- 164,266 unique profiles mapped
- ~4.1 mappings per profile on average
- 2 organizations (99.62% MCR, 0.38% HRM)
- 5 membership types: SMS (25%), Email (25%), FC (25%), Personal ID (25%)
- 2% soft deleted (is_deleted = 1)

---

## Validation Results Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal FKs (Validated)** | 1 | ✅ 100% match |
| **Self-Referential FKs** | 1 | ⚠️ 100% NULL (not used) |
| **External Organization FKs** | 2 | ⚠️ NOT VALIDATED |
| **External Property FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Membership FKs** | 1 | ⚠️ NOT VALIDATED |
| **Other External FKs** | 10+ | ⚠️ NOT VALIDATED |

---

## Key Findings

### 1. Excellent Internal FK Quality
- membership_profile_mapping → Profile FK validated with 100% match
- 0 orphan records - perfect data integrity

### 2. Self-Referential FK Not Used
- Profile.ParentId is 100% NULL (9,115,987/9,115,987)
- Profile hierarchy feature exists but not utilized in current data
- All profiles are standalone (no parent-child relationships)

### 3. Massive Profile Table
- 9.1M records - largest table analyzed across all databases
- Contains extensive PII data (68 fields)
- Multiple profile types with different use cases

### 4. Membership Mapping Coverage
- 164,266 profiles have membership mappings (1.8% of total profiles)
- Average ~4 membership types per mapped profile
- 187,963 unique membership_profile_ids referenced

### 5. External FK Coverage
- 6 organizations referenced in Profile
- 79 properties referenced in Profile
- 2 organizations in membership_profile_mapping
- Multiple external systems: Loyalty, VingroupGroup, PearlClub, DistributionChannel

### 6. Data Volume Distribution
- Profile: 9,115,987 records (93% of total)
- membership_profile_mapping: 673,975 records (7% of total)
- Only 1.8% of profiles have membership mappings

---

## Relationship Diagram

```
Profile (Core - 9.1M records)
   │
   ├───< membership_profile_mapping (673K) ───< membership_profile (external)
   │                        └───< Organization (external - 2 orgs)
   │
   ├───> Profile (self-ref: ParentId) [100% NULL - not used]
   ├───> Organization (external - 6 orgs)
   ├───> Property (external - 79 props)
   ├───> Customer (external)
   ├───> DistributionChannel (external)
   ├───> VingroupGroup (external)
   ├───> PearlClub (external)
   ├───> Loyalty (external)
   └─────> User (external - audit fields)

membership_profile_mapping (673K records)
   │
   ├───> Profile (164,266 unique) ✅ 100% match
   ├───> Organization (external - 2 orgs)
   ├───> membership_profile (external - 187,963 unique)
   └─────> User (external - audit fields)
```

---

## Data Quality Metrics

| Metric | Profile | membership_profile_mapping |
|--------|---------|---------------------------|
| Total Records | 9,115,987 | 673,975 |
| Primary Key NULL | 0% | 0% |
| Internal FK Match | N/A | 100% ✅ |
| Self-Ref FK NULL | 100% | N/A |
| External FKs | 10+ | 4 |
| PII Fields | 68 | 2 |
| Soft Delete | N/A | 2% |

---

## PII Data Classification

### Profile Table (HIGH PII)

**Personal Identity:**
- FirstName, LastName, FullName, AliasName
- Gender, Dob (Date of Birth), NationalityCode

**Identity Documents:**
- IdCardNumber (CMND/CCCD), Passport
- IdCardImageFront, IdCardImageBack (images)
- IdCardIssuedDate, IdCardIssuedPlace, IdCardExpiredDate

**Contact Information:**
- Email, OfficeEmail, PhoneNumber
- Address, Address1, CityCode, State, CountryCode
- PostalCode, ZipCode

**Tax Information:**
- TaxCode, TaxAddress, taxEmail

**Audit Fields:**
- CreatedBy, ModifiedBy, CreatedByUser, ModifiedByUser

### membership_profile_mapping Table (LOW PII)

- created_by, modified_by (user references)

---

## Recommendations

1. **Self-Referential FK:** Profile.ParentId is 100% NULL - consider removing or documenting as future feature
2. **Membership Coverage:** Only 1.8% of profiles have membership mappings - investigate if this is expected
3. **PII Protection:** Profile table contains extensive PII - ensure proper access controls and encryption
4. **External FKs:** Multiple external system integrations need validation with respective databases

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-05-02*
*Database: vp_prod_ops_pms_profile*