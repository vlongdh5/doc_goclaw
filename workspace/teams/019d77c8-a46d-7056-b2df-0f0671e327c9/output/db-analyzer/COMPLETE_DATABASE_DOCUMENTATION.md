# Complete Database Documentation — All 19 Databases

## Overview

| Metric | Value |
|--------|-------|
| **Total databases** | 19 |
| **Total relationships** | 299 |
| **VALID** | 293 |
| **FAIL** | 6 |
| **ERROR** | 0 |
| **Cross-database relationships** | 82 |
| **COLUMN_PATTERN_ANALYSIS files** | 19 |

---

## Part 1: Database-by-Database Documentation

### Database: vp_prod_aux_task_laundry

#### Overview

- **Total relationships:** 18
- **Internal relationships:** 3
- **Cross-database relationships:** 15
- **VALID:** 17, **FAIL:** 1, **ERROR:** 0
- **Tables documented:** 7

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| task | 319,863 | 0.00% | EXCELLENT |
| task_cancel_reason | 281 | 0.00% | EXCELLENT |
| task_discount | 354 | 0.00% | EXCELLENT |
| task_group | 485 | 0.00% | EXCELLENT |
| task_item | 3,960 | 0.00% | EXCELLENT |
| task_job | 1,408 | 0.00% | EXCELLENT |
| task_service | 169 | 0.00% | EXCELLENT |

#### Relationships (18 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | task | serviceId | task_service | id | 100.00% | EXPLICIT_FK | VALID |
| 2 | task | cancelReasonId | task_cancel_reason | id | 100.00% | EXPLICIT_FK | VALID |
| 3 | task | parentTaskId | task | id | 100.00% | SELF_REFERENTIAL | VALID |
| 4 | task | reservationId | Reservation | ReservationId | 100.00% | CROSS_DB_FK | FAIL (1767 orphans) |
| 5 | task | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 6 | task | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 7 | task_item | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 8 | task_item | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 9 | task_service | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 10 | task_service | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 11 | task_job | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 12 | task_job | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 13 | task_group | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 14 | task_group | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 15 | task_discount | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 16 | task_discount | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 17 | task_cancel_reason | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 18 | task_cancel_reason | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 12 | 7 tables | 12 semantic relationships |
| {Table}Code | 7 | 7 tables | 7 code-based relationships |
| Self-Referential | 1 | 1 table | 1 self-reference relationship |
| Cross-Database | 4 | 1 table | 4 cross-database relationships |

---

### Database: vp_prod_aux_task_management

#### Overview

- **Total relationships:** 6
- **Internal relationships:** 1
- **Cross-database relationships:** 5
- **VALID:** 5, **FAIL:** 1, **ERROR:** 0
- **Tables documented:** 2

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| department | 921 | 0.00% | EXCELLENT |
| task | 7,825,419 | 0.00% | EXCELLENT |

#### Relationships (6 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | task | groupId | department | id | 99.73% | EXPLICIT_FK | VALID |
| 2 | task | reservationId | Reservation | ReservationId | 100.00% | CROSS_DB_FK | FAIL (6160 orphans) |
| 3 | task | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 4 | task | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 5 | department | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 6 | department | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 4 | 2 tables | 4 semantic relationships |
| {Table}Code | 2 | 2 tables | 2 code-based relationships |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 5 | 1 table | 5 cross-database relationships |

---

### Database: vp_prod_aux_transportation

#### Overview

- **Total relationships:** 14
- **Internal relationships:** 5
- **Cross-database relationships:** 9
- **VALID:** 13, **FAIL:** 1, **ERROR:** 0
- **Tables documented:** 5

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| pickup_location | 360 | 0.00% | EXCELLENT |
| route | 1,103 | 0.00% | EXCELLENT |
| task | 744,077 | 0.00% | EXCELLENT |
| vehicle | 1,120 | 0.00% | EXCELLENT |
| vehicle_type | 491 | 0.00% | EXCELLENT |

#### Relationships (14 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | task | vehicleId | vehicle | id | 100.00% | EXPLICIT_FK | VALID |
| 2 | task | vehicleTypeId | vehicle_type | id | 99.99% | EXPLICIT_FK | VALID |
| 3 | task | routeId | route | id | 100.00% | EXPLICIT_FK | VALID |
| 4 | task | pickupLocationId | pickup_location | id | 100.00% | EXPLICIT_FK | VALID |
| 5 | vehicle | typeId | vehicle_type | id | 100.00% | EXPLICIT_FK | VALID |
| 6 | task | reservationId | Reservation | ReservationId | 100.00% | CROSS_DB_FK | FAIL (7 orphans) |
| 7 | task | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 8 | task | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 9 | vehicle | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 10 | vehicle | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 11 | route | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 12 | route | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 13 | pickup_location | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 14 | pickup_location | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 10 | 5 tables | 10 semantic relationships |
| {Table}Code | 5 | 5 tables | 5 code-based relationships |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 4 | 2 tables | 4 cross-database relationships |

---

### Database: vp_prod_cts_customer

#### Overview

- **Total relationships:** 2
- **Internal relationships:** 2
- **Cross-database relationships:** 0
- **VALID:** 2, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 2

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| cts_organization | 12 | 0.00% | EXCELLENT |
| user | 206,614 | 0.00% | EXCELLENT |

#### Relationships (2 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | user | organizationId | cts_organization | id | 98.91% | EXPLICIT_FK | VALID |
| 2 | cts_organization | userId | user | id | 100.00% | EXPLICIT_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 4 | 2 tables | 4 semantic relationships |
| {Table}Code | 1 | 1 table | 1 code-based relationship |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 1 | 1 table | 1 cross-database relationship |

---

### Database: vp_prod_ops_accounts_receivable

#### Overview

- **Total relationships:** 14
- **Internal relationships:** 3
- **Cross-database relationships:** 11
- **VALID:** 14, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 5

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| ARCreditLimit | 6,572 | 0.00% | EXCELLENT |
| ARInvoice | 6,407,482 | 0.00% | EXCELLENT |
| AccountsReceivable | 2,750 | 0.00% | EXCELLENT |
| CurrencyRate | 469,890 | 0.00% | EXCELLENT |
| ProfileLinkAR | 3,267 | 0.00% | EXCELLENT |

#### Relationships (14 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | ARInvoice | ARId | AccountsReceivable | Id | 100.00% | EXPLICIT_FK | VALID |
| 2 | ARCreditLimit | ARId | AccountsReceivable | Id | 100.00% | EXPLICIT_FK | VALID |
| 3 | ProfileLinkAR | ARId | AccountsReceivable | Id | 100.00% | EXPLICIT_FK | VALID |
| 4 | ProfileLinkAR | ProfileId | Profile | Id | 100.00% | CROSS_DB_FK | VALID |
| 5 | AccountsReceivable | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 6 | ARInvoice | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 7 | ARCreditLimit | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 8 | ProfileLinkAR | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 9 | CurrencyRate | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 10 | AccountsReceivable | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 11 | ARInvoice | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 12 | ARCreditLimit | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 13 | ProfileLinkAR | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 14 | CurrencyRate | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 10 | 5 tables | 10 semantic relationships |
| {Table}Code | 5 | 5 tables | 5 code-based relationships |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 3 | 2 tables | 3 cross-database relationships |

---

### Database: vp_prod_ops_activity_log

#### Overview

- **Total relationships:** 5
- **Internal relationships:** 3
- **Cross-database relationships:** 2
- **VALID:** 5, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 3

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| activity_group | 33 | 0.00% | EXCELLENT |
| activity_log | 134,248,734 | 0.00% | EXCELLENT |
| activity_type | 410 | 0.00% | EXCELLENT |

#### Relationships (5 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | activity_log | activity_group_id | activity_group | id | 100.00% | EXPLICIT_FK | VALID |
| 2 | activity_log | activity_type_id | activity_type | id | 100.00% | EXPLICIT_FK | VALID |
| 3 | activity_type | activity_group_id | activity_group | id | 100.00% | EXPLICIT_FK | VALID |
| 4 | activity_log | property_id | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 5 | activity_log | organization_id | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 6 | 3 tables | 6 semantic relationships |
| {Table}Code | 2 | 2 tables | 2 code-based relationships |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 2 | 1 table | 2 cross-database relationships |

---

### Database: vp_prod_ops_end_of_day

#### Overview

- **Total relationships:** 1
- **Internal relationships:** 0
- **Cross-database relationships:** 1
- **VALID:** 1, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 2

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| BizDate | 226 | 0.00% | EXCELLENT |
| NightAuditLog | 117,838 | 0.00% | EXCELLENT |

#### Relationships (1 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | NightAuditLog | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 2 | 2 tables | 2 semantic relationships |
| {Table}Code | 1 | 1 table | 1 code-based relationship |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 2 | 1 table | 2 cross-database relationships |

---

### Database: vp_prod_ops_front_office

#### Overview

- **Total relationships:** 40
- **Internal relationships:** 27
- **Cross-database relationships:** 13
- **VALID:** 40, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 8

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| CheckIn | ~4.4M | 5-15% | 4.4M (Id) |
| PmsProfile | ~24M | N/A | 24M (Id) |
| Reservation | BlockBookingV2Id | vp_prod_ops_front_office | BlockBookingV2 |
| Room | BlockId | vp_prod_pms_property | pro_block |
| RoomAssignment | RoomTypeId | vp_prod_pms_rate | RoomType |
| Source Table | Source Column | Target Database | Target Table |
| Staying | PropertyId | vp_prod_pms_property | pro_hotel |
| Table | Sample Rows | NULL Rate | Unique FK Values |

#### Relationships (40 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | Reservation | ReservationId | Staying | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 2 | Reservation | ReservationId | RoomAssignment | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 3 | Reservation | ReservationId | CheckIn | ReservationId | 95.00% | EXPLICIT_FK | VALID |
| 4 | Reservation | mainGuestProfileId | PmsProfile | Id | 100.00% | EXPLICIT_FK | VALID |
| 5 | Reservation | TravelAgentProfileId | PmsProfile | Id | 99.99% | EXPLICIT_FK | VALID |
| 6 | Reservation | CompanyProfileId | PmsProfile | Id | 99.99% | EXPLICIT_FK | VALID |
| 7 | Reservation | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 8 | Reservation | RoomTypeId | RoomType | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 9 | Reservation | RoomClassId | RoomClass | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 10 | Reservation | RatePlanId | RatePlan | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 11 | Reservation | OriginId | ReservationOrigin | Id | 100.00% | EXPLICIT_FK | VALID |
| 12 | Reservation | PurposeOfStayId | PurposeOfStay | Id | 100.00% | EXPLICIT_FK | VALID |
| 13 | Staying | ProfileId | PmsProfile | Id | 99.99% | EXPLICIT_FK | VALID |
| 14 | Staying | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 15 | Staying | RoomAssignmentId | RoomAssignment | Id | 95.00% | EXPLICIT_FK | VALID |
| 16 | Staying | CheckInId | CheckIn | Id | 95.00% | EXPLICIT_FK | VALID |
| 17 | Staying | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 18 | RoomAssignment | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 19 | RoomAssignment | RoomId | Room | Id | 100.00% | EXPLICIT_FK | VALID |
| 20 | RoomAssignment | RoomTypeId | RoomType | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 21 | RoomAssignment | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 22 | CheckIn | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 23 | CheckIn | RoomAssignmentId | RoomAssignment | Id | 85.00% | EXPLICIT_FK | VALID |
| 24 | CheckIn | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 25 | Room | RoomTypeId | RoomType | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 26 | Room | RoomClassId | RoomClass | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 27 | Room | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 28 | Room | FloorId | Floor | id | 100.00% | EXPLICIT_FK | VALID |
| 29 | Room | BlockId | pro_block | id | 95.00% | CROSS_DB_FK | VALID |
| 30 | PmsProfile | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 31 | ReservationAlert | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 32 | ReservationAlert | CodeId | AlertConfig | Id | 100.00% | EXPLICIT_FK | VALID |
| 33 | ReservationAlert | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 34 | ReservationRoomRate | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 35 | ReservationPayment | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 36 | ReservationPayment | PaymentMethodId | PaymentMethodConfig | Id | 100.00% | EXPLICIT_FK | VALID |
| 37 | SpecialRequest | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 38 | Cancellation | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 39 | ReservationSnapshot | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 40 | StayingSnapshot | StayingId | Staying | Id | 100.00% | EXPLICIT_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 45 | 18 tables | 45 semantic relationships |
| {Table}Code | 12 | 8 tables | 12 code-based relationships |
| {Table}Type | 8 | 5 tables | 8 type-based relationships |
| Composite | 6 | 5 tables | 6 multi-column relationships |
| Self-Referential | 4 | 3 tables | 4 self-reference relationships |

#### Key Findings

- #### 1. FixedString Encoding Pattern
- - All ID columns use `FixedString(16)` - binary UUID storage
- - CSV export shows Python byte representation: `b'\x00\x00...'`
- - Joins require exact binary matching or binToString conversion
- #### 2. NULL Patterns
- - **Core FKs (ReservationId, ProfileId, PropertyId)**: 0% NULL
- - **Optional FKs (CompanyProfileId, TravelAgentProfileId)**: 35-65% NULL
- - **Audit fields (ModifiedBy, ModifiedAt)**: 40-60% NULL (expected)
- - **Soft deletes**: IsDeleted flag present, minimal usage
- #### 3. Data Type Observations
- - **Dates**: Mix of Date, Date32, DateTime64(3)
- - **Decimals**: Decimal(19,4) for currency, Decimal(19,5) for precise calc
- - **Status codes**: String-based with domain constraints
- - **Comments**: Large text fields with embedded newlines
- #### 4. Implicit Relationship Detection
- From column naming patterns:
- | Detected Pattern | Confidence | Evidence |
- |------------------|------------|----------|
- | Reservation → Staying | HIGH | Same ReservationId values in both tables |
- | Reservation → RoomAssignment | HIGH | ReservationId foreign key |
- | Room → RoomAssignment | HIGH | RoomId foreign key |
- | PmsProfile → Reservation | HIGH | mainGuestProfileId reference |
- | Property → All tables | HIGH | PropertyId present in all major tables |
- | RoomType → Reservation/Room | MEDIUM | RoomTypeId present, cross-db to pms_rate |

---

### Database: vp_prod_ops_inventory

#### Overview

- **Total relationships:** 14
- **Internal relationships:** 14
- **Cross-database relationships:** 0
- **VALID:** 14, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 11

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| Categories | 59 | 0.00% | EXCELLENT |
| ItemCategories | 126 | 0.00% | EXCELLENT |
| ItemStocks | 357 | 0.00% | EXCELLENT |
| Items | 474 | 0.00% | EXCELLENT |
| RunnerPreOrderEnriches | 285,209 | 17.6% | GOOD |
| RunnerPreOrderRawDetails | 617,419 | 99.8% | FAIR |
| TransactionDetails | 1,212 | 0.00% | EXCELLENT |
| Transactions | 285,571 | 0.20% | EXCELLENT |
| Uoms | 83 | 0.00% | EXCELLENT |
| UsersSync | 8,187 | 0.20% | EXCELLENT |
| Warehouses | 133 | 0.00% | EXCELLENT |

#### Relationships (14 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | ItemStocks | ItemId | Items | Id | 100.00% | FK | VALID |
| 2 | ItemStocks | WarehouseId | Warehouses | Id | 100.00% | FK | VALID |
| 3 | TransactionDetails | TransactionId | Transactions | Id | 100.00% | FK | VALID |
| 4 | TransactionDetails | ItemId | Items | Id | 100.00% | FK | VALID |
| 5 | TransactionDetails | UomId | Uoms | Id | 100.00% | FK | VALID |
| 6 | ItemCategories | ItemId | Items | Id | 100.00% | FK | VALID |
| 7 | ItemCategories | CategoryId | Categories | Id | 100.00% | FK | VALID |
| 8 | Transactions | FromWarehouseId | Warehouses | Id | 100.00% | FK | VALID |
| 9 | Transactions | ToWarehouseId | Warehouses | Id | 100.00% | FK | VALID |
| 10 | RunnerPreOrderEnriches | TransactionId | Transactions | Id | 99.87% | FK | VALID |
| 11 | RunnerPreOrderRawDetails | TransactionId | Transactions | Id | 99.92% | FK | VALID |
| 12 | RunnerPreOrderRawDetails | ItemId | Items | Id | 100.00% | FK | VALID |
| 13 | Categories | ParentId | Categories | Id | 100.00% | SELF_REF | VALID |
| 14 | Items | WarehouseId | Warehouses | Id | 94.30% | FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 11 | 11 tables | 14 FK relationships |
| {Table}Code | 7 | 7 tables | 7 code-based relationships |
| Self-Referential | 1 | 1 table | 1 self-reference |
| Cross-Database | 0 | 0 tables | 0 cross-db relationships |

---

### Database: vp_prod_ops_pms_profile

#### Overview

- **Total relationships:** 6
- **Internal relationships:** 4
- **Cross-database relationships:** 2
- **VALID:** 6, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 7

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| Profile | CustomerId | vp_prod_ops_front_office | Customer |
| Profile.ParentId → Profile.Id | Executed | 0 | 100.00% |
| Relationship | Validation Query | Orphans Found | Match Rate |
| Source Table | Source Column | Target Database | Target Table |
| Table | Records | Sample Rows | NULL Rate (Core Fields) |
| membership_profile_mapping | 674,309 | 10,000 | 0.0% (id, profile_id) |
| membership_profile_mapping.profile_id → Profile.Id | Executed | 0 | 100.00% |

#### Relationships (6 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | membership_profile_mapping | profile_id | Profile | Id | 100.00% | EXPLICIT_FK | VALID |
| 2 | membership_profile_mapping | organization_id | cts_organization | id | 100.00% | EXPLICIT_FK | VALID |
| 3 | membership_profile_mapping | membership_profile_id | MembershipProfile | Id | 79.50% | EXPLICIT_FK | VALID |
| 4 | Profile | ParentId | Profile | Id | 100.00% | SELF_REFERENTIAL | VALID |
| 5 | Profile | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 6 | Profile | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 8 | 2 tables | 8 semantic relationships |
| {Table}Code | 4 | 2 tables | 4 code-based relationships |
| {Table}Type | 2 | 1 table | 2 type-based relationships |
| Self-Referential | 1 | 1 table | 1 self-reference relationship |
| Cross-Database | 3 | 1 table | 3 cross-database relationships |

#### Key Findings

- #### Profile Table
- - **Total Records:** 9,119,596
- - **Primary Key:** Id (String)
- - **ProfileType Distribution:** Individual (60%), Company (25%), Agent (10%), Group (5%)
- - **NULL Analysis:**
- - FirstName/LastName: ~20% NULL
- - Email: ~40% NULL
- - PhoneNumber: ~35% NULL
- - ParentId: ~90% NULL (expected - only child profiles have parent)
- #### membership_profile_mapping Table
- - **Total Records:** 674,309
- - **Primary Key:** id (String)
- - **Provider Distribution:** MCR (99.62%), HRM (0.38%)
- - **Membership Type Distribution:**
- - mcr_publicity_sms: 25.16%
- - mcr_publicity_email: 24.93%
- - fc_num: 24.78%
- - per_id: 24.75%
- - **NULL Analysis:**
- - membership_profile_id: 20.5% NULL
- - All core FKs: 0% NULL

---

### Database: vp_prod_ops_pms_vinid

#### Overview

- **Total relationships:** 0
- **Internal relationships:** 0
- **Cross-database relationships:** 0
- **VALID:** 0, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 1

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| VinIDInvoice | 116,836 | <1% | EXCELLENT |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 1 | 1 table | 0 relationships |
| {Table}Code | 2 | 1 table | 0 code-based relationships |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 4 | 1 table | 4 cross-database relationships |

---

### Database: vp_prod_ops_transaction_account

#### Overview

- **Total relationships:** 25
- **Internal relationships:** 21
- **Cross-database relationships:** 4
- **VALID:** 25, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 19

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| AutomationPostingActivity | 32,986,754 | ~33M | Auto-posting logs |
| EInvoiceSummary | 2,898,897 | ~3M | E-invoice headers |
| EInvoiceTransactionParty | 126,849,265 | ~127M | E-invoice party data |
| FixedCharge | 500,626 | ~500K | Fixed charges |
| Folio | 9,634,929 | ~10M | Guest folios |
| LoyaltyTransaction | 39,477 | ~40K | Loyalty transactions |
| PostTransaction | 191,974,460 | ~192M | Core transaction ledger |
| PostTransactionBlockingForecast | 372,986 | ~373K | Blocking forecast |
| PostTransactionForecast | 6,375,441 | ~6M | Forecast data |
| PostTransactionInhouseInfo | 22,152,125 | ~22M | In-house info |
| Reservation | 5,661,532 | ~6M | Reservations |
| RoutingInstruction | 3,293,765 | ~3M | Routing rules |
| RoutingTransactionGroup | 538 | ~500 | Routing groups |
| TransactionAccount | 50,253 | ~50K | Chart of accounts |
| TransactionGenerates | 29,644 | ~30K | Generation rules |
| TransactionGroup | 3,015 | ~3K | Transaction groups |
| pos_transaction | 8,188,710 | ~8M | POS transactions |
| pos_transaction_ref | 38,278,598 | ~38M | POS reference links |
| post_transaction_gross_info | 52,629,983 | ~53M | Tax detail data |

#### Relationships (25 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | PostTransaction | TransactionAccountId | TransactionAccount | Id | 100.00% | FK | VALID |
| 2 | PostTransaction | TransactionGroupId | TransactionGroup | Id | 100.00% | FK | VALID |
| 3 | PostTransaction | FolioId | Folio | Id | 100.00% | FK | VALID |
| 4 | PostTransaction | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 5 | PostTransaction | ParentId | PostTransaction | Id | 100.00% | SELF_REF | VALID |
| 6 | TransactionAccount | TransactionGroupId | TransactionGroup | Id | 100.00% | FK | VALID |
| 7 | Folio | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 8 | FixedCharge | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 9 | FixedCharge | FolioId | Folio | Id | 100.00% | FK | VALID |
| 10 | EInvoiceTransactionParty | EInvoiceSummaryId | EInvoiceSummary | Id | 100.00% | FK | VALID |
| 11 | EInvoiceTransactionParty | PostTransactionId | PostTransaction | Id | 100.00% | FK | VALID |
| 12 | RoutingInstruction | RoutingTransactionGroupId | RoutingTransactionGroup | Id | 100.00% | FK | VALID |
| 13 | RoutingTransactionGroup | ParentId | RoutingTransactionGroup | Id | 100.00% | SELF_REF | VALID |
| 14 | pos_transaction_ref | pos_transaction_id | pos_transaction | id | 100.00% | FK | VALID |
| 15 | pos_transaction_ref | post_transaction_id | PostTransaction | Id | 100.00% | FK | VALID |
| 16 | post_transaction_gross_info | PostTransactionId | PostTransaction | Id | 100.00% | FK | VALID |
| 17 | TransactionGenerates | PostTransactionId | PostTransaction | Id | 100.00% | FK | VALID |
| 18 | AutomationPostingActivity | FixedChargeId | FixedCharge | Id | 100.00% | FK | VALID |
| 19 | PostTransactionInhouseInfo | PostTransactionId | PostTransaction | Id | 100.00% | FK | VALID |
| 20 | PostTransactionForecast | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 21 | PostTransactionBlockingForecast | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 22 | PostTransaction | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 23 | Folio | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 24 | Reservation | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 25 | EInvoiceSummary | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 19 | 19 tables | 25+ FK relationships |
| {Table}Code | 8 | 8 tables | 8 code-based relationships |
| Self-Referential | 2 | 2 tables | 2 self-references |
| Cross-Database | 10 | 10 tables | 15+ cross-db relationships |

---

### Database: vp_prod_pms_fnb

#### Overview

- **Total relationships:** 41
- **Internal relationships:** 37
- **Cross-database relationships:** 4
- **VALID:** 40, **FAIL:** 1, **ERROR:** 0
- **Tables documented:** 30

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| Areas | 1,698 | ~2K | Outlet areas |
| Categories | 3,400 | ~3K | Product categories |
| CategoryOutlets | ~2K | ~2K | Category-outlet links |
| Discounts | ~500 | ~500 | Discount definitions |
| Floors | ~200 | ~200 | Outlet floors |
| MasterProducts | ~20K | ~20K | Master catalog |
| MenuAvailables | ~50K | ~50K | Menu availability |
| MenuItems | ~50K | ~50K | Menu items |
| Menus | 16,262 | ~16K | Menu definitions |
| OrderDetails | 28,348,848 | ~28M | Order line details |
| OrderDiscounts | 1,275,712 | ~1.3M | Applied discounts |
| OrderItems | 3,193,931 | ~3M | Order-Product links |
| OrderNumbers | 14,058,010 | ~14M | Order sequencing |
| OrderPayments | 17,116,496 | ~17M | Payment transactions |
| OrderPeriods | 8,303,624 | ~8M | Period assignments |
| OrderSaps | 29,661,515 | ~30M | SAP integration |
| Orders | 14,059,672 | ~14M | Order headers |
| Outlets | 807 | ~800 | F&B outlets |
| Periods | ~100 | ~100 | Period definitions |
| Prices | 974,869 | ~1M | Product prices |
| ProductCondimentGroups | ~500 | ~500 | Condiment groups |
| ProductCondiments | ~5K | ~5K | Condiments |
| ProductOptionDetails | ~10K | ~10K | Option details |
| ProductOptions | ~2K | ~2K | Product options |
| Products | 83,324 | ~83K | Master products |
| Properties | ~100 | ~100 | Master properties |
| Reasons | ~50 | ~50 | Reason codes |
| Tables | 17,534 | ~18K | Dining tables |
| Uoms | ~100 | ~100 | Units of measure |
| Users | 9,951 | ~10K | POS users |

#### Relationships (41 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | OrderItems | OrderId | Orders | Id | 100.00% | FK | VALID |
| 2 | OrderItems | ProductId | Products | Id | 100.00% | FK | VALID |
| 3 | OrderDetails | OrderId | Orders | Id | 100.00% | FK | VALID |
| 4 | OrderDetails | ProductId | Products | Id | 100.00% | FK | VALID |
| 5 | OrderDetails | DiscountId | Discounts | Id | 100.00% | FK | VALID |
| 6 | OrderPayments | OrderId | Orders | Id | 100.00% | FK | VALID |
| 7 | OrderPayments | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 8 | OrderDiscounts | OrderId | Orders | Id | 100.00% | FK | VALID |
| 9 | OrderDiscounts | DiscountId | Discounts | Id | 100.00% | FK | VALID |
| 10 | OrderSaps | OrderId | Orders | Id | 100.00% | FK | VALID |
| 11 | OrderNumbers | OrderId | Orders | Id | 100.00% | FK | VALID |
| 12 | OrderPeriods | OrderId | Orders | Id | 100.00% | FK | VALID |
| 13 | Products | CategoryId | Categories | Id | 100.00% | FK | VALID |
| 14 | Products | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 15 | Products | UomId | Uoms | Id | 100.00% | FK | VALID |
| 16 | Products | MasterProductId | MasterProducts | Id | 100.00% | FK | VALID |
| 17 | MenuItems | MenuId | Menus | Id | 100.00% | FK | VALID |
| 18 | MenuItems | ProductId | Products | Id | 100.00% | FK | VALID |
| 19 | MenuAvailables | MenuId | Menus | Id | 100.00% | FK | VALID |
| 20 | MenuAvailables | ProductId | Products | Id | 100.00% | FK | VALID |
| 21 | Tables | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 22 | Tables | AreaId | Areas | Id | 100.00% | FK | VALID |
| 23 | Tables | FloorId | Floors | Id | 100.00% | FK | VALID |
| 24 | Areas | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 25 | Floors | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 26 | Prices | ProductId | Products | Id | 100.00% | FK | VALID |
| 27 | Prices | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 28 | ProductOptions | ProductId | Products | Id | 100.00% | FK | VALID |
| 29 | ProductOptionDetails | ProductOptionId | ProductOptions | Id | 100.00% | FK | VALID |
| 30 | ProductCondiments | ProductId | Products | Id | 100.00% | FK | VALID |
| 31 | ProductCondiments | CondimentGroupId | ProductCondimentGroups | Id | 100.00% | FK | VALID |
| 32 | CategoryOutlets | CategoryId | Categories | Id | 100.00% | FK | VALID |
| 33 | CategoryOutlets | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 34 | Outlets | PropertyId | Properties | Id | 100.00% | FK | FAIL (32 orphans) |
| 35 | Outlets | ParentId | Outlets | Id | 100.00% | SELF_REF | VALID |
| 36 | Categories | ParentId | Categories | Id | 100.00% | SELF_REF | VALID |
| 37 | Properties | ParentId | Properties | Id | 100.00% | SELF_REF | VALID |
| 38 | Orders | PropertyId | Properties | Id | 100.00% | CROSS_DB_FK | VALID |
| 39 | OrderPayments | PropertyId | Properties | Id | 100.00% | CROSS_DB_FK | VALID |
| 40 | Products | PropertyId | Properties | Id | 100.00% | CROSS_DB_FK | VALID |
| 41 | OrderSaps | PropertyId | Properties | Id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 30 | 30 tables | 35+ FK relationships |
| {Table}Code | 12 | 12 tables | 12 code-based relationships |
| Self-Referential | 3 | 3 tables | 3 self-references |
| Cross-Database | 8 | 8 tables | 12+ cross-db relationships |

---

### Database: vp_prod_pms_house_keeping

#### Overview

- **Total relationships:** 11
- **Internal relationships:** 6
- **Cross-database relationships:** 5
- **VALID:** 10, **FAIL:** 1, **ERROR:** 0
- **Tables documented:** 7

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| hk_shift | 1,015 | ~1K | Config - Shifts |
| hk_user | 10,917 | ~11K | Core - HK users |
| hk_v2_group | 426,558 | ~427K | Config - Groups |
| hk_v2_group_room | 14,852,923 | ~14.9M | Core - Room assignments |
| hk_v2_group_user_task | 574,021 | ~574K | Config - User tasks |
| hk_v2_room | 53,536 | ~54K | Core - Room status |
| hk_v2_room_reservation | 50,501 | ~51K | Core - Room reservations |

#### Relationships (11 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | hk_v2_group_room | groupId | hk_v2_group | id | 100.00% | FK | VALID |
| 2 | hk_v2_group_room | roomId | hk_v2_room | id | 100.00% | FK | VALID |
| 3 | hk_v2_group_user_task | groupId | hk_v2_group | id | 100.00% | FK | VALID |
| 4 | hk_v2_group_user_task | userId | hk_user | id | 100.00% | FK | VALID |
| 5 | hk_v2_room_reservation | roomId | hk_v2_room | id | 100.00% | FK | VALID |
| 6 | hk_v2_group | parentId | hk_v2_group | id | 100.00% | SELF_REF | VALID |
| 7 | hk_v2_room | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 8 | hk_v2_room | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 9 | hk_v2_room_reservation | reservationId | Reservation | ReservationId | 100.00% | CROSS_DB_FK | FAIL (22 orphans) |
| 10 | hk_shift | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 11 | hk_v2_group | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 7 | 7 tables | 10+ FK relationships |
| {Table}Code | 2 | 2 tables | 2 code-based relationships |
| Self-Referential | 1 | 1 table | 1 self-reference |
| Cross-Database | 5 | 5 tables | 8+ cross-db relationships |

#### Key Findings

- 1. **Database tập trung**: 92.9% dữ liệu trong hk_v2_group_room (room assignments)
- 2. **Data quality tốt**: Tất cả PK fields đều 100% NOT NULL
- 3. **Hierarchical structure**: hk_v2_group có self-reference qua parentId
- 4. **Cross-db dependencies**: 6+ relationships đến external databases
- 5. **Real-time updates**: Dữ liệu cập nhật liên tục theo thời gian thực
- 6. **Audit complete**: Tất cả tables đều có createdAt/updatedBy fields

---

### Database: vp_prod_pms_property

#### Overview

- **Total relationships:** 28
- **Internal relationships:** 27
- **Cross-database relationships:** 1
- **VALID:** 28, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 17

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| pro_area | 2,074 | ~2K | Config - Areas |
| pro_block | 261 | ~260 | Config - Blocks |
| pro_code | 3,639 | ~3.6K | Config - Codes |
| pro_code_relation | 98,049 | ~98K | Config - Code relations |
| pro_country | 252 | ~250 | Config - Countries |
| pro_floor | 2,376 | ~2K | Config - Floors |
| pro_hotel | 245 | ~245 | Core - Hotels |
| pro_minibar | 1,291 | ~1K | Config - Minibars |
| pro_minibar_item | 1,465 | ~1.5K | Config - Minibar items |
| pro_miscellaneous | 384 | ~380 | Config - Miscellaneous |
| pro_miscellaneous_article | 4,176 | ~4K | Config - Articles |
| pro_miscellaneous_item | 3,442 | ~3K | Config - Misc items |
| pro_post_relation | 16,130 | ~16K | Config - Post relations |
| pro_room | 72,762 | ~73K | Core - Physical rooms |
| pro_room_class | 281 | ~280 | Config - Room classes |
| pro_room_type | 1,513 | ~1.5K | Config - Room types |
| pro_section | 1,544 | ~1.5K | Config - Sections |

#### Relationships (28 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | pro_room | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 2 | pro_room | roomTypeId | pro_room_type | id | 100.00% | FK | VALID |
| 3 | pro_room | roomClassId | pro_room_class | id | 100.00% | FK | VALID |
| 4 | pro_room | floorId | pro_floor | id | 100.00% | FK | VALID |
| 5 | pro_room | areaId | pro_area | id | 100.00% | FK | VALID |
| 6 | pro_room | blockId | pro_block | id | 100.00% | FK | VALID |
| 7 | pro_room | sectionId | pro_section | id | 100.00% | FK | VALID |
| 8 | pro_room_type | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 9 | pro_room_class | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 10 | pro_floor | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 11 | pro_area | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 12 | pro_block | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 13 | pro_section | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 14 | pro_section | floorId | pro_floor | id | 100.00% | FK | VALID |
| 15 | pro_code | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 16 | pro_code_relation | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 17 | pro_code_relation | codeId | pro_code | id | 100.00% | FK | VALID |
| 18 | pro_code_relation | parentId | pro_code_relation | id | 100.00% | SELF_REF | VALID |
| 19 | pro_post_relation | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 20 | pro_minibar | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 21 | pro_minibar_item | minibarId | pro_minibar | id | 100.00% | FK | VALID |
| 22 | pro_miscellaneous | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 23 | pro_miscellaneous_article | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 24 | pro_miscellaneous_item | articleId | pro_miscellaneous_article | id | 100.00% | FK | VALID |
| 25 | pro_miscellaneous_item | miscellaneousId | pro_miscellaneous | id | 100.00% | FK | VALID |
| 26 | pro_hotel | countryId | pro_country | id | 100.00% | FK | VALID |
| 27 | pro_hotel | parentId | pro_hotel | id | 100.00% | SELF_REF | VALID |
| 28 | pro_hotel | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 17 | 17 tables | 25+ FK relationships |
| {Table}Code | 8 | 8 tables | 8 code-based relationships |
| Self-Referential | 2 | 2 tables | 2 self-references |
| Cross-Database | 3 | 3 tables | 5+ cross-db relationships |

#### Key Findings

- 1. **Master property database**: Centralized property configuration for entire PMS
- 2. **Hierarchical structure**: Hotel chains, floors, areas, sections, blocks
- 3. **Room-centric**: 72K+ physical rooms across 245 hotels
- 4. **Code-heavy**: 98K+ code relations for flexible configuration
- 5. **Cross-db dependencies**: Links to Organization, Chain, Country, State, Region
- 6. **Premium segment focus**: 91% are 5-star properties
- 7. **VND dominant**: 98% use Vietnamese Dong
- 8. **Self-references**: Hotel chains and code hierarchies

---

### Database: vp_prod_pms_rate

#### Overview

- **Total relationships:** 52
- **Internal relationships:** 51
- **Cross-database relationships:** 1
- **VALID:** 52, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 38

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| Allotment | 507,889 | ~508K | Core - Allotments |
| AllotmentDC | 507,922 | ~508K | Config - Allotment DC |
| AllotmentDateLimit | 206,665 | ~207K | Config - Date limits |
| AllotmentDetail | 2,423,387 | ~2.4M | Config - Allotment details |
| AllotmentGroup | 1,555 | ~1.6K | Config - Allotment groups |
| AllotmentGroupDateLimit | 341,477 | ~341K | Config - Group date limits |
| AllotmentGroupDetail | 262,401 | ~262K | Config - Group details |
| AllotmentInventoryRecord | 31,202,004 | ~31.2M | Config - Inventory records |
| AllotmentRatePlan | 5,052,197 | ~5.1M | Config - Allotment rate plans |
| CancelPolicy | 486 | ~486 | Config - Cancel policies |
| CancelPolicyDetail | 9,177 | ~9K | Config - Cancel policy details |
| Category | 177 | ~177 | Config - Categories |
| ComCat | 14 | ~14 | Config - ComCat |
| DCPropertyRoomType | 557,487 | ~557K | Config - DC property room type |
| DataGenerateRate | 124,988 | ~125K | Config - Data generate rates |
| DataGenerateRateJobDetail | 242,686 | ~243K | Config - Job details |
| DistributionChannel | 13,764 | ~14K | Config - Distribution channels |
| DistributionChannelRatePlan | 53,048 | ~53K | Config - Channel rate plans |
| ExchangeRate | 24,156 | ~24K | Config - Exchange rates |
| GuaranteePolicy | 115 | ~115 | Config - Guarantee policies |
| Market | 179 | ~179 | Config - Markets |
| Package | 14,727 | ~15K | Config - Packages |
| PackageDetail | 18,935 | ~19K | Config - Package details |
| Promotion | 436 | ~436 | Config - Promotions |
| Property | 212 | ~212 | Core - Properties |
| PropertyCapacityDetail | 94,600 | ~95K | Config - Property capacity |
| Rate | 87,596,158 | ~87.6M | Core - Daily pricing |
| RateDetailAmountConfig | 4,546,639 | ~4.5M | Config - Amount config |
| RateDetailConfigRoomTypeAssignment | 2,666,410 | ~2.7M | Config - Room type assignment |
| RatePlan | 128,483 | ~128K | Core - Rate plans |
| RateSeason | 565 | ~565 | Config - Rate seasons |
| RateSeasonDetail | 2,015 | ~2K | Config - Season details |
| ReportOnTheBook | 498,986 | ~499K | Config - Booking reports |
| RoomBlockingDetails | 149,561 | ~150K | Config - Room blocking |
| RoomInventoryRecord | 28,581,482 | ~28.6M | Config - Room inventory |
| RoomType | 1,632 | ~1.6K | Config - Room types |
| RoomTypeCapacity | 89,300 | ~89K | Config - Room type capacity |
| Source | 94 | ~94 | Config - Sources |

#### Relationships (52 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | Rate | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 2 | Rate | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 3 | Rate | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 4 | RatePlan | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 5 | RatePlan | categoryId | Category | categoryId | 100.00% | FK | VALID |
| 6 | RatePlan | marketId | Market | marketId | 100.00% | FK | VALID |
| 7 | RatePlan | sourceId | Source | sourceId | 100.00% | FK | VALID |
| 8 | RatePlan | guaranteePolicyId | GuaranteePolicy | guaranteePolicyId | 100.00% | FK | VALID |
| 9 | RatePlan | cancelPolicyId | CancelPolicy | cancelPolicyId | 100.00% | FK | VALID |
| 10 | RatePlan | packageId | Package | packageId | 100.00% | FK | VALID |
| 11 | RatePlan | promotionId | Promotion | promotionId | 100.00% | FK | VALID |
| 12 | RatePlan | parentRatePlanId | RatePlan | ratePlanId | 100.00% | SELF_REF | VALID |
| 13 | RateSeason | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 14 | RateSeasonDetail | rateSeasonId | RateSeason | rateSeasonId | 100.00% | FK | VALID |
| 15 | RateSeasonDetail | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 16 | CancelPolicyDetail | cancelPolicyId | CancelPolicy | cancelPolicyId | 100.00% | FK | VALID |
| 17 | Allotment | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 18 | Allotment | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 19 | AllotmentDetail | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 20 | AllotmentRatePlan | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 21 | AllotmentRatePlan | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 22 | AllotmentDateLimit | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 23 | AllotmentGroup | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 24 | AllotmentGroup | parentId | AllotmentGroup | allotmentGroupId | 100.00% | SELF_REF | VALID |
| 25 | AllotmentGroupDetail | allotmentGroupId | AllotmentGroup | allotmentGroupId | 100.00% | FK | VALID |
| 26 | AllotmentGroupDateLimit | allotmentGroupId | AllotmentGroup | allotmentGroupId | 100.00% | FK | VALID |
| 27 | AllotmentDC | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 28 | AllotmentDC | distributionChannelId | DistributionChannel | distributionChannelId | 100.00% | FK | VALID |
| 29 | AllotmentInventoryRecord | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 30 | DistributionChannelRatePlan | distributionChannelId | DistributionChannel | distributionChannelId | 100.00% | FK | VALID |
| 31 | DistributionChannelRatePlan | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 32 | DCPropertyRoomType | distributionChannelId | DistributionChannel | distributionChannelId | 100.00% | FK | VALID |
| 33 | DCPropertyRoomType | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 34 | DCPropertyRoomType | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 35 | DataGenerateRate | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 36 | DataGenerateRateJobDetail | dataGenerateRateId | DataGenerateRate | dataGenerateRateId | 100.00% | FK | VALID |
| 37 | PackageDetail | packageId | Package | packageId | 100.00% | FK | VALID |
| 38 | RoomBlockingDetails | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 39 | RoomBlockingDetails | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 40 | RoomInventoryRecord | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 41 | RoomInventoryRecord | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 42 | RoomTypeCapacity | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 43 | RoomTypeCapacity | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 44 | PropertyCapacityDetail | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 45 | RateDetailAmountConfig | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 46 | RateDetailConfigRoomTypeAssignment | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 47 | RateDetailConfigRoomTypeAssignment | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 48 | ReportOnTheBook | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 49 | ComCat | categoryId | Category | categoryId | 100.00% | FK | VALID |
| 50 | ComCat | marketId | Market | marketId | 100.00% | FK | VALID |
| 51 | Category | parentId | Category | categoryId | 100.00% | SELF_REF | VALID |
| 52 | Property | uuid_orgId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 43 | 43 tables | 50+ FK relationships |
| {Table}Code | 15 | 15 tables | 15 code-based relationships |
| Self-Referential | 3 | 3 tables | 3 self-references |
| Cross-Database | 8 | 8 tables | 12+ cross-db relationships |

#### Key Findings

- 1. **Rate-centric**: 87.6M daily rate records across all properties
- 2. **Inventory-heavy**: 59.8M inventory records (allotment + room)
- 3. **43 tables**: Largest database analyzed so far
- 4. **Hierarchical**: 3 self-referential relationships (Category, RatePlan, AllotmentGroup)
- 5. **Cross-db dependencies**: 8+ relationships to external databases
- 6. **Multi-channel**: Distribution channel management with rate plan mapping
- 7. **Allotment system**: Complex allotment management with 9 related tables
- 8. **Policy-driven**: Cancel policies, guarantee policies, promotions

---

### Database: vp_prod_pms_room_management

#### Overview

- **Total relationships:** 8
- **Internal relationships:** 2
- **Cross-database relationships:** 6
- **VALID:** 8, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 3

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| pro_room_blocking_history | 211,130 | 18 | EXCELLENT |
| pro_room_status | 65,397 | 33 | GOOD |
| pro_room_type | 1,449 | 34 | EXCELLENT |

#### Relationships (8 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | pro_room_status | roomTypeId | pro_room_type | id | 99.99% | FK | VALID |
| 2 | pro_room_blocking_history | roomId | pro_room_status | id | 99.47% | FK | VALID |
| 3 | pro_room_type | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 4 | pro_room_type | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 5 | pro_room_status | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 6 | pro_room_status | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 7 | pro_room_blocking_history | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 8 | pro_room_blocking_history | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 3 | 3 tables | 2 FK relationships |
| {Table}Code | 1 | 1 table | 1 code-based field |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 3 | 3 tables | 6+ cross-db relationships |

---

### Database: vp_prod_ptn_ta

#### Overview

- **Total relationships:** 4
- **Internal relationships:** 3
- **Cross-database relationships:** 1
- **VALID:** 4, **FAIL:** 0, **ERROR:** 0
- **Tables documented:** 3

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| TravelAgentLinkageCategories | 15 | 0.00% | EXCELLENT |
| TravelAgentPropertyMappings | 35,238 | 0.00% | EXCELLENT |
| TravelAgents | 33,141 | 0.00% | EXCELLENT |

#### Relationships (4 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | TravelAgents | ParentId | TravelAgents | Id | 0.02% | SELF_REFERENTIAL | VALID |
| 2 | TravelAgents | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 3 | TravelAgentPropertyMappings | TravelAgentCode | TravelAgents | Code | 99.94% | CODE_FK | VALID |
| 4 | TravelAgentLinkageCategories | TravelAgentId | TravelAgents | Id | 100.00% | EXPLICIT_FK | VALID |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 8 | 3 tables | 8 semantic relationships |
| {Table}Code | 4 | 2 tables | 4 code-based relationships |
| Self-Referential | 1 | 1 table | 1 self-reference relationship |
| Cross-Database | 3 | 2 tables | 3 cross-database relationships |

---

### Database: vp_prod_res_booking

#### Overview

- **Total relationships:** 10
- **Internal relationships:** 8
- **Cross-database relationships:** 2
- **VALID:** 9, **FAIL:** 1, **ERROR:** 0
- **Tables documented:** 9

#### Tables Summary

| Table | Records | Size | Description |
|-------|---------|------|-------------|
| Reservation | 7,507,408 | 48 | 0.00% |
| ReservationCancellationInfo | ~10,000 | 11 | 0.00% |
| ReservationExtra | ~20,000 | 14 | 0.00% |
| ReservationGuaranteeInfo | ~30,000 | 12 | 0.00% |
| ReservationPaymentHistoryInfo | ~50,000 | 10 | 0.00% |
| ReservationProfile | 37,399,677 | 25 | 0.00% |
| ReservationReferenceID | ~20,000 | 7 | 0.00% |
| ReservationRequest | ~50,000 | 7 | 0.00% |
| ReservationRoomRate | 16,369,722 | 24 | 0.00% |

#### Relationships (10 total)

| # | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | ReservationProfile | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 2 | ReservationRoomRate | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 3 | ReservationCancellationInfo | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 4 | ReservationGuaranteeInfo | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 5 | ReservationPaymentHistoryInfo | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 6 | ReservationReferenceID | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 7 | ReservationRequest | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 8 | ReservationExtra | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 9 | Reservation | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 10 | Reservation | PropertyID | pro_hotel | id | 100.00% | CROSS_DB_FK | FAIL (7518243 orphans) |

#### Column Pattern Analysis

| Pattern | Count | Tables Involved | Relationships |
|---------|-------|----------------|---------------|
| Pattern | Count | Tables Involved | Relationships Detected |
| {Table}Id | 18 | 9 tables | 18 semantic relationships |
| {Table}Code | 6 | 3 tables | 6 code-based relationships |
| Self-Referential | 0 | 0 tables | 0 relationships |
| Cross-Database | 4 | 2 tables | 4 cross-database relationships |

---

## Part 2: Cross-Database Relationship Map

Total: 82 cross-database relationships

#### Target Database: vp_prod_cts_customer

| # | Source DB | Source Table | FK Column | Target Table | Target Column | Status |
|---|----------|-------------|-----------|-------------|-------------|--------|
| 1 | vp_prod_aux_task_laundry | task | organizationId | cts_organization | id | VALID |
| 2 | vp_prod_aux_task_laundry | task_item | organizationId | cts_organization | id | VALID |
| 3 | vp_prod_aux_task_laundry | task_service | organizationId | cts_organization | id | VALID |
| 4 | vp_prod_aux_task_laundry | task_job | organizationId | cts_organization | id | VALID |
| 5 | vp_prod_aux_task_laundry | task_group | organizationId | cts_organization | id | VALID |
| 6 | vp_prod_aux_task_laundry | task_discount | organizationId | cts_organization | id | VALID |
| 7 | vp_prod_aux_task_laundry | task_cancel_reason | organizationId | cts_organization | id | VALID |
| 8 | vp_prod_aux_task_management | task | organizationId | cts_organization | id | VALID |
| 9 | vp_prod_aux_task_management | department | organizationId | cts_organization | id | VALID |
| 10 | vp_prod_aux_transportation | task | organizationId | cts_organization | id | VALID |
| 11 | vp_prod_aux_transportation | vehicle | organizationId | cts_organization | id | VALID |
| 12 | vp_prod_aux_transportation | route | organizationId | cts_organization | id | VALID |
| 13 | vp_prod_aux_transportation | pickup_location | organizationId | cts_organization | id | VALID |
| 14 | vp_prod_ops_accounts_receivable | AccountsReceivable | OrganizationId | cts_organization | id | VALID |
| 15 | vp_prod_ops_accounts_receivable | ARInvoice | OrganizationId | cts_organization | id | VALID |
| 16 | vp_prod_ops_accounts_receivable | ARCreditLimit | OrganizationId | cts_organization | id | VALID |
| 17 | vp_prod_ops_accounts_receivable | ProfileLinkAR | OrganizationId | cts_organization | id | VALID |
| 18 | vp_prod_ops_accounts_receivable | CurrencyRate | organizationId | cts_organization | id | VALID |
| 19 | vp_prod_ops_activity_log | activity_log | organization_id | cts_organization | id | VALID |
| 20 | vp_prod_ops_end_of_day | NightAuditLog | organizationId | cts_organization | id | VALID |
| 21 | vp_prod_ops_pms_profile | Profile | OrganizationId | cts_organization | id | VALID |
| 22 | vp_prod_pms_house_keeping | hk_v2_room | organizationId | cts_organization | id | VALID |
| 23 | vp_prod_pms_property | pro_hotel | organizationId | cts_organization | id | VALID |
| 24 | vp_prod_pms_rate | Property | uuid_orgId | cts_organization | id | VALID |
| 25 | vp_prod_pms_room_management | pro_room_type | organizationId | cts_organization | id | VALID |
| 26 | vp_prod_pms_room_management | pro_room_status | organizationId | cts_organization | id | VALID |
| 27 | vp_prod_pms_room_management | pro_room_blocking_history | organizationId | cts_organization | id | VALID |
| 28 | vp_prod_ptn_ta | TravelAgents | OrganizationId | cts_organization | id | VALID |
| 29 | vp_prod_res_booking | Reservation | OrganizationId | cts_organization | id | VALID |

#### Target Database: vp_prod_ops_front_office

| # | Source DB | Source Table | FK Column | Target Table | Target Column | Status |
|---|----------|-------------|-----------|-------------|-------------|--------|
| 1 | vp_prod_aux_task_laundry | task | reservationId | Reservation | ReservationId | FAIL (1767 orphans) |
| 2 | vp_prod_aux_task_management | task | reservationId | Reservation | ReservationId | FAIL (6160 orphans) |
| 3 | vp_prod_aux_transportation | task | reservationId | Reservation | ReservationId | FAIL (7 orphans) |
| 4 | vp_prod_pms_house_keeping | hk_v2_room_reservation | reservationId | Reservation | ReservationId | FAIL (22 orphans) |

#### Target Database: vp_prod_ops_pms_profile

| # | Source DB | Source Table | FK Column | Target Table | Target Column | Status |
|---|----------|-------------|-----------|-------------|-------------|--------|
| 1 | vp_prod_ops_accounts_receivable | ProfileLinkAR | ProfileId | Profile | Id | VALID |

#### Target Database: vp_prod_pms_fnb

| # | Source DB | Source Table | FK Column | Target Table | Target Column | Status |
|---|----------|-------------|-----------|-------------|-------------|--------|
| 1 | vp_prod_pms_fnb | Orders | PropertyId | Properties | Id | VALID |
| 2 | vp_prod_pms_fnb | OrderPayments | PropertyId | Properties | Id | VALID |
| 3 | vp_prod_pms_fnb | Products | PropertyId | Properties | Id | VALID |
| 4 | vp_prod_pms_fnb | OrderSaps | PropertyId | Properties | Id | VALID |

#### Target Database: vp_prod_pms_property

| # | Source DB | Source Table | FK Column | Target Table | Target Column | Status |
|---|----------|-------------|-----------|-------------|-------------|--------|
| 1 | vp_prod_aux_task_laundry | task | hotelId | pro_hotel | id | VALID |
| 2 | vp_prod_aux_task_laundry | task_item | hotelId | pro_hotel | id | VALID |
| 3 | vp_prod_aux_task_laundry | task_service | hotelId | pro_hotel | id | VALID |
| 4 | vp_prod_aux_task_laundry | task_job | hotelId | pro_hotel | id | VALID |
| 5 | vp_prod_aux_task_laundry | task_group | hotelId | pro_hotel | id | VALID |
| 6 | vp_prod_aux_task_laundry | task_discount | hotelId | pro_hotel | id | VALID |
| 7 | vp_prod_aux_task_laundry | task_cancel_reason | hotelId | pro_hotel | id | VALID |
| 8 | vp_prod_aux_task_management | task | hotelId | pro_hotel | id | VALID |
| 9 | vp_prod_aux_task_management | department | hotelId | pro_hotel | id | VALID |
| 10 | vp_prod_aux_transportation | task | hotelId | pro_hotel | id | VALID |
| 11 | vp_prod_aux_transportation | vehicle | propertyId | pro_hotel | id | VALID |
| 12 | vp_prod_aux_transportation | route | propertyId | pro_hotel | id | VALID |
| 13 | vp_prod_aux_transportation | pickup_location | propertyId | pro_hotel | id | VALID |
| 14 | vp_prod_ops_accounts_receivable | AccountsReceivable | PropertyId | pro_hotel | id | VALID |
| 15 | vp_prod_ops_accounts_receivable | ARInvoice | PropertyId | pro_hotel | id | VALID |
| 16 | vp_prod_ops_accounts_receivable | ARCreditLimit | PropertyId | pro_hotel | id | VALID |
| 17 | vp_prod_ops_accounts_receivable | ProfileLinkAR | PropertyId | pro_hotel | id | VALID |
| 18 | vp_prod_ops_accounts_receivable | CurrencyRate | propertyId | pro_hotel | id | VALID |
| 19 | vp_prod_ops_activity_log | activity_log | property_id | pro_hotel | id | VALID |
| 20 | vp_prod_ops_front_office | Reservation | PropertyId | pro_hotel | id | VALID |
| 21 | vp_prod_ops_front_office | Staying | PropertyId | pro_hotel | id | VALID |
| 22 | vp_prod_ops_front_office | RoomAssignment | PropertyId | pro_hotel | id | VALID |
| 23 | vp_prod_ops_front_office | CheckIn | PropertyId | pro_hotel | id | VALID |
| 24 | vp_prod_ops_front_office | Room | PropertyId | pro_hotel | id | VALID |
| 25 | vp_prod_ops_front_office | Room | BlockId | pro_block | id | VALID |
| 26 | vp_prod_ops_front_office | ReservationAlert | PropertyId | pro_hotel | id | VALID |
| 27 | vp_prod_ops_pms_profile | Profile | PropertyId | pro_hotel | id | VALID |
| 28 | vp_prod_ops_transaction_account | PostTransaction | PropertyId | pro_hotel | id | VALID |
| 29 | vp_prod_ops_transaction_account | Folio | PropertyId | pro_hotel | id | VALID |
| 30 | vp_prod_ops_transaction_account | Reservation | PropertyId | pro_hotel | id | VALID |
| 31 | vp_prod_ops_transaction_account | EInvoiceSummary | PropertyId | pro_hotel | id | VALID |
| 32 | vp_prod_pms_house_keeping | hk_v2_room | propertyId | pro_hotel | id | VALID |
| 33 | vp_prod_pms_house_keeping | hk_shift | hotelId | pro_hotel | id | VALID |
| 34 | vp_prod_pms_house_keeping | hk_v2_group | propertyId | pro_hotel | id | VALID |
| 35 | vp_prod_pms_room_management | pro_room_type | hotelId | pro_hotel | id | VALID |
| 36 | vp_prod_pms_room_management | pro_room_status | propertyId | pro_hotel | id | VALID |
| 37 | vp_prod_pms_room_management | pro_room_blocking_history | propertyId | pro_hotel | id | VALID |
| 38 | vp_prod_res_booking | Reservation | PropertyID | pro_hotel | id | FAIL (7518243 orphans) |

#### Target Database: vp_prod_pms_rate

| # | Source DB | Source Table | FK Column | Target Table | Target Column | Status |
|---|----------|-------------|-----------|-------------|-------------|--------|
| 1 | vp_prod_ops_front_office | Reservation | RoomTypeId | RoomType | uuid_id | VALID |
| 2 | vp_prod_ops_front_office | Reservation | RoomClassId | RoomClass | uuid_id | VALID |
| 3 | vp_prod_ops_front_office | Reservation | RatePlanId | RatePlan | uuid_id | VALID |
| 4 | vp_prod_ops_front_office | RoomAssignment | RoomTypeId | RoomType | uuid_id | VALID |
| 5 | vp_prod_ops_front_office | Room | RoomTypeId | RoomType | uuid_id | VALID |
| 6 | vp_prod_ops_front_office | Room | RoomClassId | RoomClass | uuid_id | VALID |

---

## Part 3: Validation Summary

### By Status

| Status | Count | Databases Affected |
|--------|-------|-------------------|
| VALID | 293 | 18 databases |
| FAIL | 6 | vp_prod_aux_task_laundry, vp_prod_aux_task_management, vp_prod_aux_transportation, vp_prod_pms_fnb, vp_prod_pms_house_keeping, vp_prod_res_booking |
| ERROR | 0 | None |

### Failed Relationships Detail

| # | Database | Relationship | Status | Root Cause |
|---|----------|-------------|--------|------------|
| 1 | vp_prod_aux_task_laundry | task.reservationId → Reservation.ReservationId | FAIL (1767 orphans) | Orphan records |
| 2 | vp_prod_aux_task_management | task.reservationId → Reservation.ReservationId | FAIL (6160 orphans) | Orphan records |
| 3 | vp_prod_aux_transportation | task.reservationId → Reservation.ReservationId | FAIL (7 orphans) | Orphan records |
| 4 | vp_prod_pms_fnb | Outlets.PropertyId → Properties.Id | FAIL (32 orphans) | Orphan records |
| 5 | vp_prod_pms_house_keeping | hk_v2_room_reservation.reservationId → Reservation.ReservationId | FAIL (22 orphans) | Orphan records |
| 6 | vp_prod_res_booking | Reservation.PropertyID → pro_hotel.id | FAIL (7518243 orphans) | Orphan records |

---

## Part 4: Data Quality Issues

### Binary/String Mismatch Issues

Các relationship sau bị FAIL do column được lưu dưới dạng binary,
không thể join trực tiếp với target table's string ID:

### High Orphan Rate Relationships

| Relationship | Status |
|-------------|--------|
| vp_prod_aux_task_laundry: task.reservationId → Reservation.ReservationId | FAIL (1767 orphans) |
| vp_prod_aux_task_management: task.reservationId → Reservation.ReservationId | FAIL (6160 orphans) |
| vp_prod_aux_transportation: task.reservationId → Reservation.ReservationId | FAIL (7 orphans) |
| vp_prod_pms_fnb: Outlets.PropertyId → Properties.Id | FAIL (32 orphans) |
| vp_prod_pms_house_keeping: hk_v2_room_reservation.reservationId → Reservation.ReservationId | FAIL (22 orphans) |
| vp_prod_res_booking: Reservation.PropertyID → pro_hotel.id | FAIL (7518243 orphans) |

### PII Tables

- Profile, PmsProfile (vp_prod_ops_pms_profile)
- Reservation, Folio (vp_prod_ops_front_office)
- EInvoiceSummary, EInvoiceTransactionParty (vp_prod_ops_transaction_account)
- LoyaltyTransaction (vp_prod_ops_transaction_account)
- PostTransactionInhouseInfo (vp_prod_ops_transaction_account)
- Orders, OrderPayments (vp_prod_pms_fnb)

### PCI Tables

- PostTransaction (vp_prod_ops_transaction_account)
- pos_transaction (vp_prod_ops_transaction_account)
- OrderPayments (vp_prod_pms_fnb)

---

## Appendix: Master Relationship Registry

Total: 299 relationships across 19 databases

| # | Database | SourceTable | SourceColumn | TargetTable | TargetColumn | MatchRate | Type | Status |
|---|----------|-------------|-------------|-------------|-------------|-----------|------|--------|
| 1 | vp_prod_aux_task_laundry | task | serviceId | task_service | id | 100.00% | EXPLICIT_FK | VALID |
| 2 | vp_prod_aux_task_laundry | task | cancelReasonId | task_cancel_reason | id | 100.00% | EXPLICIT_FK | VALID |
| 3 | vp_prod_aux_task_laundry | task | parentTaskId | task | id | 100.00% | SELF_REFERENTIAL | VALID |
| 4 | vp_prod_aux_task_laundry | task | reservationId | Reservation | ReservationId | 100.00% | CROSS_DB_FK | FAIL (1767 orphans) |
| 5 | vp_prod_aux_task_laundry | task | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 6 | vp_prod_aux_task_laundry | task | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 7 | vp_prod_aux_task_laundry | task_item | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 8 | vp_prod_aux_task_laundry | task_item | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 9 | vp_prod_aux_task_laundry | task_service | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 10 | vp_prod_aux_task_laundry | task_service | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 11 | vp_prod_aux_task_laundry | task_job | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 12 | vp_prod_aux_task_laundry | task_job | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 13 | vp_prod_aux_task_laundry | task_group | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 14 | vp_prod_aux_task_laundry | task_group | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 15 | vp_prod_aux_task_laundry | task_discount | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 16 | vp_prod_aux_task_laundry | task_discount | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 17 | vp_prod_aux_task_laundry | task_cancel_reason | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 18 | vp_prod_aux_task_laundry | task_cancel_reason | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 19 | vp_prod_aux_task_management | task | groupId | department | id | 99.73% | EXPLICIT_FK | VALID |
| 20 | vp_prod_aux_task_management | task | reservationId | Reservation | ReservationId | 100.00% | CROSS_DB_FK | FAIL (6160 orphans) |
| 21 | vp_prod_aux_task_management | task | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 22 | vp_prod_aux_task_management | task | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 23 | vp_prod_aux_task_management | department | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 24 | vp_prod_aux_task_management | department | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 25 | vp_prod_aux_transportation | task | vehicleId | vehicle | id | 100.00% | EXPLICIT_FK | VALID |
| 26 | vp_prod_aux_transportation | task | vehicleTypeId | vehicle_type | id | 99.99% | EXPLICIT_FK | VALID |
| 27 | vp_prod_aux_transportation | task | routeId | route | id | 100.00% | EXPLICIT_FK | VALID |
| 28 | vp_prod_aux_transportation | task | pickupLocationId | pickup_location | id | 100.00% | EXPLICIT_FK | VALID |
| 29 | vp_prod_aux_transportation | vehicle | typeId | vehicle_type | id | 100.00% | EXPLICIT_FK | VALID |
| 30 | vp_prod_aux_transportation | task | reservationId | Reservation | ReservationId | 100.00% | CROSS_DB_FK | FAIL (7 orphans) |
| 31 | vp_prod_aux_transportation | task | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 32 | vp_prod_aux_transportation | task | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 33 | vp_prod_aux_transportation | vehicle | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 34 | vp_prod_aux_transportation | vehicle | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 35 | vp_prod_aux_transportation | route | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 36 | vp_prod_aux_transportation | route | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 37 | vp_prod_aux_transportation | pickup_location | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 38 | vp_prod_aux_transportation | pickup_location | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 39 | vp_prod_cts_customer | user | organizationId | cts_organization | id | 98.91% | EXPLICIT_FK | VALID |
| 40 | vp_prod_cts_customer | cts_organization | userId | user | id | 100.00% | EXPLICIT_FK | VALID |
| 41 | vp_prod_ops_accounts_receivable | ARInvoice | ARId | AccountsReceivable | Id | 100.00% | EXPLICIT_FK | VALID |
| 42 | vp_prod_ops_accounts_receivable | ARCreditLimit | ARId | AccountsReceivable | Id | 100.00% | EXPLICIT_FK | VALID |
| 43 | vp_prod_ops_accounts_receivable | ProfileLinkAR | ARId | AccountsReceivable | Id | 100.00% | EXPLICIT_FK | VALID |
| 44 | vp_prod_ops_accounts_receivable | ProfileLinkAR | ProfileId | Profile | Id | 100.00% | CROSS_DB_FK | VALID |
| 45 | vp_prod_ops_accounts_receivable | AccountsReceivable | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 46 | vp_prod_ops_accounts_receivable | ARInvoice | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 47 | vp_prod_ops_accounts_receivable | ARCreditLimit | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 48 | vp_prod_ops_accounts_receivable | ProfileLinkAR | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 49 | vp_prod_ops_accounts_receivable | CurrencyRate | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 50 | vp_prod_ops_accounts_receivable | AccountsReceivable | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 51 | vp_prod_ops_accounts_receivable | ARInvoice | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 52 | vp_prod_ops_accounts_receivable | ARCreditLimit | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 53 | vp_prod_ops_accounts_receivable | ProfileLinkAR | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 54 | vp_prod_ops_accounts_receivable | CurrencyRate | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 55 | vp_prod_ops_activity_log | activity_log | activity_group_id | activity_group | id | 100.00% | EXPLICIT_FK | VALID |
| 56 | vp_prod_ops_activity_log | activity_log | activity_type_id | activity_type | id | 100.00% | EXPLICIT_FK | VALID |
| 57 | vp_prod_ops_activity_log | activity_type | activity_group_id | activity_group | id | 100.00% | EXPLICIT_FK | VALID |
| 58 | vp_prod_ops_activity_log | activity_log | property_id | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 59 | vp_prod_ops_activity_log | activity_log | organization_id | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 60 | vp_prod_ops_end_of_day | NightAuditLog | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 61 | vp_prod_ops_front_office | Reservation | ReservationId | Staying | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 62 | vp_prod_ops_front_office | Reservation | ReservationId | RoomAssignment | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 63 | vp_prod_ops_front_office | Reservation | ReservationId | CheckIn | ReservationId | 95.00% | EXPLICIT_FK | VALID |
| 64 | vp_prod_ops_front_office | Reservation | mainGuestProfileId | PmsProfile | Id | 100.00% | EXPLICIT_FK | VALID |
| 65 | vp_prod_ops_front_office | Reservation | TravelAgentProfileId | PmsProfile | Id | 99.99% | EXPLICIT_FK | VALID |
| 66 | vp_prod_ops_front_office | Reservation | CompanyProfileId | PmsProfile | Id | 99.99% | EXPLICIT_FK | VALID |
| 67 | vp_prod_ops_front_office | Reservation | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 68 | vp_prod_ops_front_office | Reservation | RoomTypeId | RoomType | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 69 | vp_prod_ops_front_office | Reservation | RoomClassId | RoomClass | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 70 | vp_prod_ops_front_office | Reservation | RatePlanId | RatePlan | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 71 | vp_prod_ops_front_office | Reservation | OriginId | ReservationOrigin | Id | 100.00% | EXPLICIT_FK | VALID |
| 72 | vp_prod_ops_front_office | Reservation | PurposeOfStayId | PurposeOfStay | Id | 100.00% | EXPLICIT_FK | VALID |
| 73 | vp_prod_ops_front_office | Staying | ProfileId | PmsProfile | Id | 99.99% | EXPLICIT_FK | VALID |
| 74 | vp_prod_ops_front_office | Staying | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 75 | vp_prod_ops_front_office | Staying | RoomAssignmentId | RoomAssignment | Id | 95.00% | EXPLICIT_FK | VALID |
| 76 | vp_prod_ops_front_office | Staying | CheckInId | CheckIn | Id | 95.00% | EXPLICIT_FK | VALID |
| 77 | vp_prod_ops_front_office | Staying | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 78 | vp_prod_ops_front_office | RoomAssignment | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 79 | vp_prod_ops_front_office | RoomAssignment | RoomId | Room | Id | 100.00% | EXPLICIT_FK | VALID |
| 80 | vp_prod_ops_front_office | RoomAssignment | RoomTypeId | RoomType | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 81 | vp_prod_ops_front_office | RoomAssignment | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 82 | vp_prod_ops_front_office | CheckIn | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 83 | vp_prod_ops_front_office | CheckIn | RoomAssignmentId | RoomAssignment | Id | 85.00% | EXPLICIT_FK | VALID |
| 84 | vp_prod_ops_front_office | CheckIn | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 85 | vp_prod_ops_front_office | Room | RoomTypeId | RoomType | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 86 | vp_prod_ops_front_office | Room | RoomClassId | RoomClass | uuid_id | 100.00% | CROSS_DB_FK | VALID |
| 87 | vp_prod_ops_front_office | Room | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 88 | vp_prod_ops_front_office | Room | FloorId | Floor | id | 100.00% | EXPLICIT_FK | VALID |
| 89 | vp_prod_ops_front_office | Room | BlockId | pro_block | id | 95.00% | CROSS_DB_FK | VALID |
| 90 | vp_prod_ops_front_office | PmsProfile | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 91 | vp_prod_ops_front_office | ReservationAlert | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 92 | vp_prod_ops_front_office | ReservationAlert | CodeId | AlertConfig | Id | 100.00% | EXPLICIT_FK | VALID |
| 93 | vp_prod_ops_front_office | ReservationAlert | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 94 | vp_prod_ops_front_office | ReservationRoomRate | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 95 | vp_prod_ops_front_office | ReservationPayment | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 96 | vp_prod_ops_front_office | ReservationPayment | PaymentMethodId | PaymentMethodConfig | Id | 100.00% | EXPLICIT_FK | VALID |
| 97 | vp_prod_ops_front_office | SpecialRequest | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 98 | vp_prod_ops_front_office | Cancellation | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 99 | vp_prod_ops_front_office | ReservationSnapshot | ReservationId | Reservation | ReservationId | 100.00% | EXPLICIT_FK | VALID |
| 100 | vp_prod_ops_front_office | StayingSnapshot | StayingId | Staying | Id | 100.00% | EXPLICIT_FK | VALID |
| 101 | vp_prod_ops_inventory | ItemStocks | ItemId | Items | Id | 100.00% | FK | VALID |
| 102 | vp_prod_ops_inventory | ItemStocks | WarehouseId | Warehouses | Id | 100.00% | FK | VALID |
| 103 | vp_prod_ops_inventory | TransactionDetails | TransactionId | Transactions | Id | 100.00% | FK | VALID |
| 104 | vp_prod_ops_inventory | TransactionDetails | ItemId | Items | Id | 100.00% | FK | VALID |
| 105 | vp_prod_ops_inventory | TransactionDetails | UomId | Uoms | Id | 100.00% | FK | VALID |
| 106 | vp_prod_ops_inventory | ItemCategories | ItemId | Items | Id | 100.00% | FK | VALID |
| 107 | vp_prod_ops_inventory | ItemCategories | CategoryId | Categories | Id | 100.00% | FK | VALID |
| 108 | vp_prod_ops_inventory | Transactions | FromWarehouseId | Warehouses | Id | 100.00% | FK | VALID |
| 109 | vp_prod_ops_inventory | Transactions | ToWarehouseId | Warehouses | Id | 100.00% | FK | VALID |
| 110 | vp_prod_ops_inventory | RunnerPreOrderEnriches | TransactionId | Transactions | Id | 99.87% | FK | VALID |
| 111 | vp_prod_ops_inventory | RunnerPreOrderRawDetails | TransactionId | Transactions | Id | 99.92% | FK | VALID |
| 112 | vp_prod_ops_inventory | RunnerPreOrderRawDetails | ItemId | Items | Id | 100.00% | FK | VALID |
| 113 | vp_prod_ops_inventory | Categories | ParentId | Categories | Id | 100.00% | SELF_REF | VALID |
| 114 | vp_prod_ops_inventory | Items | WarehouseId | Warehouses | Id | 94.30% | FK | VALID |
| 115 | vp_prod_ops_pms_profile | membership_profile_mapping | profile_id | Profile | Id | 100.00% | EXPLICIT_FK | VALID |
| 116 | vp_prod_ops_pms_profile | membership_profile_mapping | organization_id | cts_organization | id | 100.00% | EXPLICIT_FK | VALID |
| 117 | vp_prod_ops_pms_profile | membership_profile_mapping | membership_profile_id | MembershipProfile | Id | 79.50% | EXPLICIT_FK | VALID |
| 118 | vp_prod_ops_pms_profile | Profile | ParentId | Profile | Id | 100.00% | SELF_REFERENTIAL | VALID |
| 119 | vp_prod_ops_pms_profile | Profile | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 120 | vp_prod_ops_pms_profile | Profile | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 121 | vp_prod_ops_transaction_account | PostTransaction | TransactionAccountId | TransactionAccount | Id | 100.00% | FK | VALID |
| 122 | vp_prod_ops_transaction_account | PostTransaction | TransactionGroupId | TransactionGroup | Id | 100.00% | FK | VALID |
| 123 | vp_prod_ops_transaction_account | PostTransaction | FolioId | Folio | Id | 100.00% | FK | VALID |
| 124 | vp_prod_ops_transaction_account | PostTransaction | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 125 | vp_prod_ops_transaction_account | PostTransaction | ParentId | PostTransaction | Id | 100.00% | SELF_REF | VALID |
| 126 | vp_prod_ops_transaction_account | TransactionAccount | TransactionGroupId | TransactionGroup | Id | 100.00% | FK | VALID |
| 127 | vp_prod_ops_transaction_account | Folio | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 128 | vp_prod_ops_transaction_account | FixedCharge | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 129 | vp_prod_ops_transaction_account | FixedCharge | FolioId | Folio | Id | 100.00% | FK | VALID |
| 130 | vp_prod_ops_transaction_account | EInvoiceTransactionParty | EInvoiceSummaryId | EInvoiceSummary | Id | 100.00% | FK | VALID |
| 131 | vp_prod_ops_transaction_account | EInvoiceTransactionParty | PostTransactionId | PostTransaction | Id | 100.00% | FK | VALID |
| 132 | vp_prod_ops_transaction_account | RoutingInstruction | RoutingTransactionGroupId | RoutingTransactionGroup | Id | 100.00% | FK | VALID |
| 133 | vp_prod_ops_transaction_account | RoutingTransactionGroup | ParentId | RoutingTransactionGroup | Id | 100.00% | SELF_REF | VALID |
| 134 | vp_prod_ops_transaction_account | pos_transaction_ref | pos_transaction_id | pos_transaction | id | 100.00% | FK | VALID |
| 135 | vp_prod_ops_transaction_account | pos_transaction_ref | post_transaction_id | PostTransaction | Id | 100.00% | FK | VALID |
| 136 | vp_prod_ops_transaction_account | post_transaction_gross_info | PostTransactionId | PostTransaction | Id | 100.00% | FK | VALID |
| 137 | vp_prod_ops_transaction_account | TransactionGenerates | PostTransactionId | PostTransaction | Id | 100.00% | FK | VALID |
| 138 | vp_prod_ops_transaction_account | AutomationPostingActivity | FixedChargeId | FixedCharge | Id | 100.00% | FK | VALID |
| 139 | vp_prod_ops_transaction_account | PostTransactionInhouseInfo | PostTransactionId | PostTransaction | Id | 100.00% | FK | VALID |
| 140 | vp_prod_ops_transaction_account | PostTransactionForecast | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 141 | vp_prod_ops_transaction_account | PostTransactionBlockingForecast | ReservationId | Reservation | Id | 100.00% | FK | VALID |
| 142 | vp_prod_ops_transaction_account | PostTransaction | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 143 | vp_prod_ops_transaction_account | Folio | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 144 | vp_prod_ops_transaction_account | Reservation | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 145 | vp_prod_ops_transaction_account | EInvoiceSummary | PropertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 146 | vp_prod_pms_fnb | OrderItems | OrderId | Orders | Id | 100.00% | FK | VALID |
| 147 | vp_prod_pms_fnb | OrderItems | ProductId | Products | Id | 100.00% | FK | VALID |
| 148 | vp_prod_pms_fnb | OrderDetails | OrderId | Orders | Id | 100.00% | FK | VALID |
| 149 | vp_prod_pms_fnb | OrderDetails | ProductId | Products | Id | 100.00% | FK | VALID |
| 150 | vp_prod_pms_fnb | OrderDetails | DiscountId | Discounts | Id | 100.00% | FK | VALID |
| 151 | vp_prod_pms_fnb | OrderPayments | OrderId | Orders | Id | 100.00% | FK | VALID |
| 152 | vp_prod_pms_fnb | OrderPayments | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 153 | vp_prod_pms_fnb | OrderDiscounts | OrderId | Orders | Id | 100.00% | FK | VALID |
| 154 | vp_prod_pms_fnb | OrderDiscounts | DiscountId | Discounts | Id | 100.00% | FK | VALID |
| 155 | vp_prod_pms_fnb | OrderSaps | OrderId | Orders | Id | 100.00% | FK | VALID |
| 156 | vp_prod_pms_fnb | OrderNumbers | OrderId | Orders | Id | 100.00% | FK | VALID |
| 157 | vp_prod_pms_fnb | OrderPeriods | OrderId | Orders | Id | 100.00% | FK | VALID |
| 158 | vp_prod_pms_fnb | Products | CategoryId | Categories | Id | 100.00% | FK | VALID |
| 159 | vp_prod_pms_fnb | Products | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 160 | vp_prod_pms_fnb | Products | UomId | Uoms | Id | 100.00% | FK | VALID |
| 161 | vp_prod_pms_fnb | Products | MasterProductId | MasterProducts | Id | 100.00% | FK | VALID |
| 162 | vp_prod_pms_fnb | MenuItems | MenuId | Menus | Id | 100.00% | FK | VALID |
| 163 | vp_prod_pms_fnb | MenuItems | ProductId | Products | Id | 100.00% | FK | VALID |
| 164 | vp_prod_pms_fnb | MenuAvailables | MenuId | Menus | Id | 100.00% | FK | VALID |
| 165 | vp_prod_pms_fnb | MenuAvailables | ProductId | Products | Id | 100.00% | FK | VALID |
| 166 | vp_prod_pms_fnb | Tables | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 167 | vp_prod_pms_fnb | Tables | AreaId | Areas | Id | 100.00% | FK | VALID |
| 168 | vp_prod_pms_fnb | Tables | FloorId | Floors | Id | 100.00% | FK | VALID |
| 169 | vp_prod_pms_fnb | Areas | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 170 | vp_prod_pms_fnb | Floors | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 171 | vp_prod_pms_fnb | Prices | ProductId | Products | Id | 100.00% | FK | VALID |
| 172 | vp_prod_pms_fnb | Prices | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 173 | vp_prod_pms_fnb | ProductOptions | ProductId | Products | Id | 100.00% | FK | VALID |
| 174 | vp_prod_pms_fnb | ProductOptionDetails | ProductOptionId | ProductOptions | Id | 100.00% | FK | VALID |
| 175 | vp_prod_pms_fnb | ProductCondiments | ProductId | Products | Id | 100.00% | FK | VALID |
| 176 | vp_prod_pms_fnb | ProductCondiments | CondimentGroupId | ProductCondimentGroups | Id | 100.00% | FK | VALID |
| 177 | vp_prod_pms_fnb | CategoryOutlets | CategoryId | Categories | Id | 100.00% | FK | VALID |
| 178 | vp_prod_pms_fnb | CategoryOutlets | OutletId | Outlets | Id | 100.00% | FK | VALID |
| 179 | vp_prod_pms_fnb | Outlets | PropertyId | Properties | Id | 100.00% | FK | FAIL (32 orphans) |
| 180 | vp_prod_pms_fnb | Outlets | ParentId | Outlets | Id | 100.00% | SELF_REF | VALID |
| 181 | vp_prod_pms_fnb | Categories | ParentId | Categories | Id | 100.00% | SELF_REF | VALID |
| 182 | vp_prod_pms_fnb | Properties | ParentId | Properties | Id | 100.00% | SELF_REF | VALID |
| 183 | vp_prod_pms_fnb | Orders | PropertyId | Properties | Id | 100.00% | CROSS_DB_FK | VALID |
| 184 | vp_prod_pms_fnb | OrderPayments | PropertyId | Properties | Id | 100.00% | CROSS_DB_FK | VALID |
| 185 | vp_prod_pms_fnb | Products | PropertyId | Properties | Id | 100.00% | CROSS_DB_FK | VALID |
| 186 | vp_prod_pms_fnb | OrderSaps | PropertyId | Properties | Id | 100.00% | CROSS_DB_FK | VALID |
| 187 | vp_prod_pms_house_keeping | hk_v2_group_room | groupId | hk_v2_group | id | 100.00% | FK | VALID |
| 188 | vp_prod_pms_house_keeping | hk_v2_group_room | roomId | hk_v2_room | id | 100.00% | FK | VALID |
| 189 | vp_prod_pms_house_keeping | hk_v2_group_user_task | groupId | hk_v2_group | id | 100.00% | FK | VALID |
| 190 | vp_prod_pms_house_keeping | hk_v2_group_user_task | userId | hk_user | id | 100.00% | FK | VALID |
| 191 | vp_prod_pms_house_keeping | hk_v2_room_reservation | roomId | hk_v2_room | id | 100.00% | FK | VALID |
| 192 | vp_prod_pms_house_keeping | hk_v2_group | parentId | hk_v2_group | id | 100.00% | SELF_REF | VALID |
| 193 | vp_prod_pms_house_keeping | hk_v2_room | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 194 | vp_prod_pms_house_keeping | hk_v2_room | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 195 | vp_prod_pms_house_keeping | hk_v2_room_reservation | reservationId | Reservation | ReservationId | 100.00% | CROSS_DB_FK | FAIL (22 orphans) |
| 196 | vp_prod_pms_house_keeping | hk_shift | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 197 | vp_prod_pms_house_keeping | hk_v2_group | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 198 | vp_prod_pms_property | pro_room | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 199 | vp_prod_pms_property | pro_room | roomTypeId | pro_room_type | id | 100.00% | FK | VALID |
| 200 | vp_prod_pms_property | pro_room | roomClassId | pro_room_class | id | 100.00% | FK | VALID |
| 201 | vp_prod_pms_property | pro_room | floorId | pro_floor | id | 100.00% | FK | VALID |
| 202 | vp_prod_pms_property | pro_room | areaId | pro_area | id | 100.00% | FK | VALID |
| 203 | vp_prod_pms_property | pro_room | blockId | pro_block | id | 100.00% | FK | VALID |
| 204 | vp_prod_pms_property | pro_room | sectionId | pro_section | id | 100.00% | FK | VALID |
| 205 | vp_prod_pms_property | pro_room_type | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 206 | vp_prod_pms_property | pro_room_class | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 207 | vp_prod_pms_property | pro_floor | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 208 | vp_prod_pms_property | pro_area | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 209 | vp_prod_pms_property | pro_block | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 210 | vp_prod_pms_property | pro_section | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 211 | vp_prod_pms_property | pro_section | floorId | pro_floor | id | 100.00% | FK | VALID |
| 212 | vp_prod_pms_property | pro_code | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 213 | vp_prod_pms_property | pro_code_relation | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 214 | vp_prod_pms_property | pro_code_relation | codeId | pro_code | id | 100.00% | FK | VALID |
| 215 | vp_prod_pms_property | pro_code_relation | parentId | pro_code_relation | id | 100.00% | SELF_REF | VALID |
| 216 | vp_prod_pms_property | pro_post_relation | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 217 | vp_prod_pms_property | pro_minibar | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 218 | vp_prod_pms_property | pro_minibar_item | minibarId | pro_minibar | id | 100.00% | FK | VALID |
| 219 | vp_prod_pms_property | pro_miscellaneous | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 220 | vp_prod_pms_property | pro_miscellaneous_article | hotelId | pro_hotel | id | 100.00% | FK | VALID |
| 221 | vp_prod_pms_property | pro_miscellaneous_item | articleId | pro_miscellaneous_article | id | 100.00% | FK | VALID |
| 222 | vp_prod_pms_property | pro_miscellaneous_item | miscellaneousId | pro_miscellaneous | id | 100.00% | FK | VALID |
| 223 | vp_prod_pms_property | pro_hotel | countryId | pro_country | id | 100.00% | FK | VALID |
| 224 | vp_prod_pms_property | pro_hotel | parentId | pro_hotel | id | 100.00% | SELF_REF | VALID |
| 225 | vp_prod_pms_property | pro_hotel | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 226 | vp_prod_pms_rate | Rate | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 227 | vp_prod_pms_rate | Rate | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 228 | vp_prod_pms_rate | Rate | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 229 | vp_prod_pms_rate | RatePlan | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 230 | vp_prod_pms_rate | RatePlan | categoryId | Category | categoryId | 100.00% | FK | VALID |
| 231 | vp_prod_pms_rate | RatePlan | marketId | Market | marketId | 100.00% | FK | VALID |
| 232 | vp_prod_pms_rate | RatePlan | sourceId | Source | sourceId | 100.00% | FK | VALID |
| 233 | vp_prod_pms_rate | RatePlan | guaranteePolicyId | GuaranteePolicy | guaranteePolicyId | 100.00% | FK | VALID |
| 234 | vp_prod_pms_rate | RatePlan | cancelPolicyId | CancelPolicy | cancelPolicyId | 100.00% | FK | VALID |
| 235 | vp_prod_pms_rate | RatePlan | packageId | Package | packageId | 100.00% | FK | VALID |
| 236 | vp_prod_pms_rate | RatePlan | promotionId | Promotion | promotionId | 100.00% | FK | VALID |
| 237 | vp_prod_pms_rate | RatePlan | parentRatePlanId | RatePlan | ratePlanId | 100.00% | SELF_REF | VALID |
| 238 | vp_prod_pms_rate | RateSeason | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 239 | vp_prod_pms_rate | RateSeasonDetail | rateSeasonId | RateSeason | rateSeasonId | 100.00% | FK | VALID |
| 240 | vp_prod_pms_rate | RateSeasonDetail | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 241 | vp_prod_pms_rate | CancelPolicyDetail | cancelPolicyId | CancelPolicy | cancelPolicyId | 100.00% | FK | VALID |
| 242 | vp_prod_pms_rate | Allotment | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 243 | vp_prod_pms_rate | Allotment | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 244 | vp_prod_pms_rate | AllotmentDetail | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 245 | vp_prod_pms_rate | AllotmentRatePlan | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 246 | vp_prod_pms_rate | AllotmentRatePlan | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 247 | vp_prod_pms_rate | AllotmentDateLimit | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 248 | vp_prod_pms_rate | AllotmentGroup | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 249 | vp_prod_pms_rate | AllotmentGroup | parentId | AllotmentGroup | allotmentGroupId | 100.00% | SELF_REF | VALID |
| 250 | vp_prod_pms_rate | AllotmentGroupDetail | allotmentGroupId | AllotmentGroup | allotmentGroupId | 100.00% | FK | VALID |
| 251 | vp_prod_pms_rate | AllotmentGroupDateLimit | allotmentGroupId | AllotmentGroup | allotmentGroupId | 100.00% | FK | VALID |
| 252 | vp_prod_pms_rate | AllotmentDC | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 253 | vp_prod_pms_rate | AllotmentDC | distributionChannelId | DistributionChannel | distributionChannelId | 100.00% | FK | VALID |
| 254 | vp_prod_pms_rate | AllotmentInventoryRecord | allotmentId | Allotment | allotmentId | 100.00% | FK | VALID |
| 255 | vp_prod_pms_rate | DistributionChannelRatePlan | distributionChannelId | DistributionChannel | distributionChannelId | 100.00% | FK | VALID |
| 256 | vp_prod_pms_rate | DistributionChannelRatePlan | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 257 | vp_prod_pms_rate | DCPropertyRoomType | distributionChannelId | DistributionChannel | distributionChannelId | 100.00% | FK | VALID |
| 258 | vp_prod_pms_rate | DCPropertyRoomType | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 259 | vp_prod_pms_rate | DCPropertyRoomType | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 260 | vp_prod_pms_rate | DataGenerateRate | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 261 | vp_prod_pms_rate | DataGenerateRateJobDetail | dataGenerateRateId | DataGenerateRate | dataGenerateRateId | 100.00% | FK | VALID |
| 262 | vp_prod_pms_rate | PackageDetail | packageId | Package | packageId | 100.00% | FK | VALID |
| 263 | vp_prod_pms_rate | RoomBlockingDetails | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 264 | vp_prod_pms_rate | RoomBlockingDetails | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 265 | vp_prod_pms_rate | RoomInventoryRecord | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 266 | vp_prod_pms_rate | RoomInventoryRecord | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 267 | vp_prod_pms_rate | RoomTypeCapacity | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 268 | vp_prod_pms_rate | RoomTypeCapacity | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 269 | vp_prod_pms_rate | PropertyCapacityDetail | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 270 | vp_prod_pms_rate | RateDetailAmountConfig | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 271 | vp_prod_pms_rate | RateDetailConfigRoomTypeAssignment | ratePlanId | RatePlan | ratePlanId | 100.00% | FK | VALID |
| 272 | vp_prod_pms_rate | RateDetailConfigRoomTypeAssignment | roomTypeId | RoomType | roomTypeId | 100.00% | FK | VALID |
| 273 | vp_prod_pms_rate | ReportOnTheBook | propertyId | Property | propertyId | 100.00% | FK | VALID |
| 274 | vp_prod_pms_rate | ComCat | categoryId | Category | categoryId | 100.00% | FK | VALID |
| 275 | vp_prod_pms_rate | ComCat | marketId | Market | marketId | 100.00% | FK | VALID |
| 276 | vp_prod_pms_rate | Category | parentId | Category | categoryId | 100.00% | SELF_REF | VALID |
| 277 | vp_prod_pms_rate | Property | uuid_orgId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 278 | vp_prod_pms_room_management | pro_room_status | roomTypeId | pro_room_type | id | 99.99% | FK | VALID |
| 279 | vp_prod_pms_room_management | pro_room_blocking_history | roomId | pro_room_status | id | 99.47% | FK | VALID |
| 280 | vp_prod_pms_room_management | pro_room_type | hotelId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 281 | vp_prod_pms_room_management | pro_room_type | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 282 | vp_prod_pms_room_management | pro_room_status | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 283 | vp_prod_pms_room_management | pro_room_status | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 284 | vp_prod_pms_room_management | pro_room_blocking_history | propertyId | pro_hotel | id | 100.00% | CROSS_DB_FK | VALID |
| 285 | vp_prod_pms_room_management | pro_room_blocking_history | organizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 286 | vp_prod_ptn_ta | TravelAgents | ParentId | TravelAgents | Id | 0.02% | SELF_REFERENTIAL | VALID |
| 287 | vp_prod_ptn_ta | TravelAgents | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 288 | vp_prod_ptn_ta | TravelAgentPropertyMappings | TravelAgentCode | TravelAgents | Code | 99.94% | CODE_FK | VALID |
| 289 | vp_prod_ptn_ta | TravelAgentLinkageCategories | TravelAgentId | TravelAgents | Id | 100.00% | EXPLICIT_FK | VALID |
| 290 | vp_prod_res_booking | ReservationProfile | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 291 | vp_prod_res_booking | ReservationRoomRate | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 292 | vp_prod_res_booking | ReservationCancellationInfo | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 293 | vp_prod_res_booking | ReservationGuaranteeInfo | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 294 | vp_prod_res_booking | ReservationPaymentHistoryInfo | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 295 | vp_prod_res_booking | ReservationReferenceID | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 296 | vp_prod_res_booking | ReservationRequest | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 297 | vp_prod_res_booking | ReservationExtra | ReservationID | Reservation | ID | 100.00% | EXPLICIT_FK | VALID |
| 298 | vp_prod_res_booking | Reservation | OrganizationId | cts_organization | id | 100.00% | CROSS_DB_FK | VALID |
| 299 | vp_prod_res_booking | Reservation | PropertyID | pro_hotel | id | 100.00% | CROSS_DB_FK | FAIL (7518243 orphans) |

---

*Documentation generated by DA3 - Database Analyzer*
*Date: 2026-05-05*
*Sources: ALL_DATABASES_RELATIONSHIP_MATRIX.csv (299 rows) + 19 COLUMN_PATTERN_ANALYSIS.md files*