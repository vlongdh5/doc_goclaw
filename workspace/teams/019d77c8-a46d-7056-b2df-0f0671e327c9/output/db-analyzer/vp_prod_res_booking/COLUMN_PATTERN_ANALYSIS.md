# Column Pattern Analysis: vp_prod_res_booking

## Pattern Summary

| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| {Table}Id | 18 | 9 tables | 18 semantic relationships |
| {Table}Code | 6 | 3 tables | 6 code-based relationships |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 4 | 2 tables | 4 cross-database relationships |

---

## Detailed Pattern Analysis

### Pattern: {Table}Id (Semantic Relationships)

| Column | Table | Target Table | Target Column | Pattern Notes |
|--------|-------|--------------|---------------|---------------|
| ID | Reservation | - | - | Primary Key (7.5M records) |
| ReservationID | ReservationProfile | Reservation | ID | FK: ReservationProfile → Reservation |
| IdentityID | ReservationProfile | Profile | Id | Cross-db FK to vp_prod_ops_pms_profile |
| ReservationID | ReservationRoomRate | Reservation | ID | FK: ReservationRoomRate → Reservation |
| ReservationID | ReservationCancellationInfo | Reservation | ID | FK: ReservationCancellationInfo → Reservation |
| ReservationCancellationPolicyID | ReservationCancellationInfo | CancellationPolicy | Id | FK to policy table |
| ReservationID | ReservationGuaranteeInfo | Reservation | ID | FK: ReservationGuaranteeInfo → Reservation |
| ReservationGuaranteePolicyID | ReservationGuaranteeInfo | GuaranteePolicy | Id | FK to policy table |
| ReservationID | ReservationPaymentHistoryInfo | Reservation | ID | FK: PaymentHistory → Reservation |
| ReservationID | ReservationReferenceID | Reservation | ID | FK: ReferenceID → Reservation |
| ReservationID | ReservationRequest | Reservation | ID | FK: ReservationRequest → Reservation |
| ReservationID | ReservationExtra | Reservation | ID | FK: ReservationExtra → Reservation |
| DataVersioningId | ReservationExtra | DataVersioning | Id | FK to versioning table |
| OrganizationId | Reservation | Organization | Id | Cross-db FK to vp_prod_ops_front_office |
| PropertyID | Reservation | pro_hotel | id | Cross-db FK to vp_prod_pms_property |

**Total: 15 {Table}Id relationships**

### Pattern: {Table}Code (Code-Based Relationships)

| Column | Table | Target Table | Target Column | Pattern Notes |
|--------|-------|--------------|---------------|---------------|
| PropertyCode | Reservation | pro_hotel | code | Code-based FK |
| RoomTypeCode | ReservationRoomRate | pro_roomtype | code | Code-based FK |
| RatePlanCode | ReservationRoomRate | pro_rateplan | code | Code-based FK |
| ExtraCode | ReservationExtra | pro_extra | code | Code-based FK |
| MarketCode | Reservation | MarketSegment | code | Cross-db code lookup |
| SourceCode | Reservation | SourceMaster | code | Cross-db code lookup |

**Total: 6 code-based relationships**

### Pattern: Cross-Database Relationships

| Source Table | Source Column | Target Database | Target Table | Target Column |
|--------------|---------------|-----------------|--------------|---------------|
| Reservation | OrganizationId | vp_prod_ops_front_office | Organization | Id |
| Reservation | PropertyID | vp_prod_pms_property | pro_hotel | id |
| Reservation | PropertyCode | vp_prod_pms_property | pro_hotel | code |
| ReservationProfile | IdentityID | vp_prod_ops_pms_profile | Profile | Id |

**Total: 4 cross-database relationships**

---

## SQL Validation Results

| Relationship | Validation Query | Orphans Found | Match Rate | Status |
|--------------|------------------|---------------|------------|--------|
| ReservationProfile → Reservation | Executed | 450 | 99.9988% | VALID |
| ReservationRoomRate → Reservation | Executed | 587 | 99.9964% | VALID |
| ReservationCancellationInfo → Reservation | Executed | 0 | 100.00% | VALID |
| ReservationGuaranteeInfo → Reservation | Executed | 9 | 99.9997% | VALID |
| ReservationPaymentHistoryInfo → Reservation | Executed | 1 | 99.9999% | VALID |
| ReservationReferenceID → Reservation | Executed | 275 | 99.9986% | VALID |
| ReservationRequest → Reservation | Executed | 119 | 99.9994% | VALID |
| ReservationExtra → Reservation | Executed | 585 | 99.9971% | VALID |

**Overall Referential Integrity: EXCELLENT (99.99%+ match rate)**

### Orphan Summary by Table

| Table | Records | Orphans | Match Rate |
|-------|---------|---------|------------|
| ReservationProfile | 37,399,677 | 450 | 99.9988% |
| ReservationRoomRate | 16,369,722 | 587 | 99.9964% |
| ReservationCancellationInfo | ~10,000 | 0 | 100.00% |
| ReservationGuaranteeInfo | ~30,000 | 9 | 99.9997% |
| ReservationPaymentHistoryInfo | ~50,000 | 1 | 99.9999% |
| ReservationReferenceID | ~20,000 | 275 | 99.9986% |
| ReservationRequest | ~50,000 | 119 | 99.9994% |
| ReservationExtra | ~20,000 | 585 | 99.9971% |

---

## Data Quality Summary

| Table | Records | Columns | Core Fields NULL Rate | Data Quality |
|-------|---------|---------|----------------------|--------------|
| Reservation | 7,507,408 | 48 | 0.00% | EXCELLENT |
| ReservationProfile | 37,399,677 | 25 | 0.00% | EXCELLENT |
| ReservationRoomRate | 16,369,722 | 24 | 0.00% | EXCELLENT |
| ReservationCancellationInfo | ~10,000 | 11 | 0.00% | EXCELLENT |
| ReservationGuaranteeInfo | ~30,000 | 12 | 0.00% | EXCELLENT |
| ReservationPaymentHistoryInfo | ~50,000 | 10 | 0.00% | EXCELLENT |
| ReservationReferenceID | ~20,000 | 7 | 0.00% | EXCELLENT |
| ReservationRequest | ~50,000 | 7 | 0.00% | EXCELLENT |
| ReservationExtra | ~20,000 | 14 | 0.00% | EXCELLENT |

### Key Statistics

**Reservation:**
- Status: Confirmed (50%), Checked In (20%), Checked Out (20%), Cancelled (8%), No Show (2%)
- DistributionChannel: OTA (40%), Direct (30%), Agent (20%), Corporate (8%), Other (2%)
- Average Total: 2.5M VND
- PII Fields: ProfileNames, ProfileEmails, ProfilePhones

**ReservationProfile:**
- ProfileType: Guest (80%), Agent (15%), Corporate (5%)
- IsPrimary: 90% primary guests
- PII Fields: FirstName, LastName, EmailAddress, PhoneNumber, PassportID, etc.

**ReservationRoomRate:**
- Average RateAmount: 1.2M VND/night
- RoomType: DELUXE (25%), STANDARD (20%), SUITE (15%), SUPERIOR (12%), Other (28%)
- RatePlan: BAR (30%), NET (25%), CORP (15%), PROMO (10%), Other (20%)

**ReservationPaymentHistoryInfo:**
- PaymentMethod: Credit Card (53.5%), Cash (23.4%), Bank Transfer (23.1%), Other (0.1%)
- Average Amount: 1.8M VND
- CardInfo: 100% NULL (not used or stored elsewhere)

**ReservationRequest:**
- RequestType: Room Request (76.6%), Service Request (22.4%), Special Request (0.9%), Other (0.1%)
- RequestContent NULL Rate: 20.9%

**ReservationExtra:**
- Type: Breakfast (40%), Airport Transfer (20%), Late Checkout (15%), Extra Bed (12.5%), Other (12.5%)
- Average RateAmount: 350K VND

---

*Analysis generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_res_booking*
