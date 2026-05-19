# ALL TABLES SUMMARY - vp_prod_ops_pms_profile

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database Name** | vp_prod_ops_pms_profile |
| **Total Tables** | 2 |
| **Core Tables** | 1 (Profile) |
| **Mapping Tables** | 1 (membership_profile_mapping) |
| **Total Records (approx)** | ~9.8 Million |

---

## Core Table: Profile

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 9,119,596 |
| **Columns** | 72 |
| **Primary Key** | Id (String) |
| **Purpose** | Guest profile master data |
| **Status** | Core table |

### Key Columns

#### Identification
- Id, ParentId (self-reference)
- OrganizationId, PropertyId, PropertyCode
- Code, ProfileNo, CustomerId

#### Personal Information (PII)
- FirstName, LastName, FullName, AliasName
- Title, Gender, Dob
- NationalityCode, IdCardNumber, Passport

#### Contact Information (PII)
- Address, Address1, CityCode, State, CountryCode, PostalCode
- PhoneNumber, PhoneCountryCode, Fax, Email, OfficeEmail, Website

#### Profile Structure
- ProfileType: Individual (60%), Company (25%), Agent (10%), Group (5%)
- ProfileTree (JSON hierarchical structure)

#### Loyalty & Membership
- LoyaltyRef, LoyaltyRef1, LoyaltyRef2
- VipLevel, pearlClubId

#### Company & Tax
- CompanyName, TaxCode, TaxAddress, taxEmail, ARNo

#### Distribution Channel
- DistributionChannelId, DcId, DcCode
- Source, SourceCode, MarketCode

#### Audit Fields
- CreatedAt, CreatedBy, ModifiedAt, ModifiedBy, CreatedByUser, ModifiedByUser

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (Id) | 0.00% |
| NULL Rate (FirstName/LastName) | ~20% |
| NULL Rate (Email) | ~40% |
| NULL Rate (PhoneNumber) | ~35% |
| NULL Rate (ParentId) | ~90% (expected) |

### ProfileType Distribution

| Type | Count | Percentage |
|------|-------|------------|
| Individual | ~5,471,758 | 60% |
| Company | ~2,279,899 | 25% |
| Agent | ~911,960 | 10% |
| Group | ~455,980 | 5% |

### Cross-Database Relationships

| Column | Target Database | Target Table |
|--------|-----------------|--------------|
| OrganizationId | vp_prod_ops_front_office | Organization |
| PropertyId | vp_prod_pms_property | pro_hotel |
| CustomerId | vp_prod_ops_front_office | Customer |

---

## Mapping Table: membership_profile_mapping

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 674,309 |
| **Columns** | 11 |
| **Primary Key** | id (String) |
| **Purpose** | Profile to membership program mapping |
| **Status** | Secondary table |

### Key Columns

#### Identification
- id, profile_id, organization_id
- membership_profile_id

#### Membership Information
- membership_id_type: mcr_publicity_sms (25.16%), mcr_publicity_email (24.93%), fc_num (24.78%), per_id (24.75%)
- provider_code: MCR (99.62%), HRM (0.38%)

#### Audit Fields
- created_at, created_by, modified_at, modified_by, is_deleted

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core FKs) | 0.00% |
| NULL Rate (membership_profile_id) | 20.5% |
| Soft Deleted Records | 2.0% |

### Provider Distribution

| Provider | Count | Percentage |
|----------|-------|------------|
| MCR | 671,747 | 99.62% |
| HRM | 2,562 | 0.38% |

### Membership Type Distribution

| Type | Count | Percentage |
|------|-------|------------|
| mcr_publicity_sms | 169,656 | 25.16% |
| mcr_publicity_email | 168,104 | 24.93% |
| fc_num | 167,094 | 24.78% |
| per_id | 166,891 | 24.75% |
| HRM_vingroupId | 944 | 0.14% |
| Others | 2,620 | 0.30% |

### Relationships

| Column | Target Table | Target Column |
|--------|--------------|---------------|
| profile_id | Profile | Id |
| organization_id | Organization | Id |
| membership_profile_id | MembershipProfile | Id |

---

## Relationship Summary

### Within Database (vp_prod_ops_pms_profile)

| From Table | To Table | Relationship Type | Cardinality |
|------------|----------|-------------------|-------------|
| membership_profile_mapping | Profile | Many-to-One | n:1 |
| Profile | Profile (self) | Many-to-One | n:1 (hierarchical) |

### Cross-Database Relationships

| From Table | From Column | To Database | To Table | To Column |
|------------|-------------|-------------|----------|-----------|
| Profile | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| Profile | PropertyId | vp_prod_pms_property | pro_hotel | id |
| Profile | CustomerId | vp_prod_ops_front_office | Customer | Id |
| membership_profile_mapping | organization_id | vp_prod_ops_front_office | Organization | Id |

---

## Data Quality Summary

| Table | Record Count | NULL Rate (Core) | Data Quality |
|-------|--------------|------------------|--------------|
| Profile | 9.1M | 0.0% | EXCELLENT |
| membership_profile_mapping | 674K | 0.0% | EXCELLENT |

### Referential Integrity

| Relationship | Orphan Count | Match Rate | Status |
|--------------|--------------|------------|--------|
| membership_profile_mapping → Profile | 0 | 100% | VALID |
| Profile → Profile (ParentId) | 0 | 100% | VALID |

---

## PII Summary

### Profile Table PII Fields (14 fields)

| Field | Type | Sensitivity |
|-------|------|-------------|
| FirstName, LastName, FullName, AliasName | Personal ID | High |
| Gender, Dob | Personal Characteristic | Medium |
| IdCardNumber, Passport | Government ID | Critical |
| Address, Address1 | Location | High |
| PhoneNumber | Contact | High |
| Email, OfficeEmail | Contact | High |
| CreatedBy, ModifiedBy | User Info | Low |

---

*Summary generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_ops_pms_profile*
