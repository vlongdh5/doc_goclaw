# All Tables Summary: vp_prod_pms_house_keeping

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database** | `vp_prod_pms_house_keeping` |
| **Domain** | Housekeeping Management System |
| **Total Tables** | 7 |
| **Total Records** | 15,467,516 |
| **Total Relationships** | 16 |
| **Internal FKs Validated** | 5 ✅ |
| **Internal FKs (Partial)** | 2 ⚠️ |
| **External FKs** | 11 ⚠️ |
| **Data Quality** | GOOD (95%+ match) |

---

## Tables Summary

### 1. hk_v2_group_room (Core Table - Room Assignments)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Room assignments to Housekeeping groups |
| **Total Records** | 14,842,558 |
| **Primary Key** | `id` (String) |
| **Foreign Keys** | 4 FKs (groupId, roomId, propertyId, organizationId) |
| **Data Quality** | EXCELLENT (100% groupId match) |
| **Security** | No PII |

**Key FK Columns:**
- `groupId` → hk_v2_group.id ✅ (414,921/414,921 = 100%)
- `roomId` → hk_v2_room.id ⚠️ (26,819/28,183 = 95.2%)
- `propertyId` → Properties.id ⚠️ (external - 70 unique)
- `organizationId` → Organization.id ⚠️ (external)

**Key Statistics:**
- Largest table (14.8M records)
- Average ~35.7 rooms per group
- Status: TODO, INPROGRESS, ONHOLD, DONE, COMPLETE
- preRoomStatus: DIRTY, CLEAN, INSPECTED, OOO, OOS

---

### 2. hk_v2_group (Config Table - Group Definitions)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Housekeeping group definitions |
| **Total Records** | 426,298 |
| **Primary Key** | `id` (String) |
| **Foreign Keys** | 2 FKs (hotelId, organizationId) |
| **Data Quality** | GOOD |
| **Security** | No PII |

**Key FK Columns:**
- `hotelId` → Properties.id ⚠️ (external)
- `organizationId` → Organization.id ⚠️ (external)

**Key Statistics:**
- 426K HK groups
- 97% active (status = 1)
- Average ~6,040 groups per property
- name, code, description fields

---

### 3. hk_v2_group_user_task (Config Table - User Assignments)

| Attribute | Value |
|-----------|-------|
| **Purpose** | User assignments to HK groups |
| **Total Records** | 573,689 |
| **Primary Key** | `id` (String) |
| **Foreign Keys** | 4 FKs (userId, groupId, propertyId, organizationId) |
| **Data Quality** | EXCELLENT (99.89% userId match) |
| **Security** | ⚠️ PII (createdBy, updatedBy) |

**Key FK Columns:**
- `userId` → hk_user.id ✅ (2,735/2,738 = 99.89%)
- `groupId` → hk_v2_group.id ⚠️ (423,508/431,205 = 98.2%)
- `propertyId` → Properties.id ⚠️ (external - 70 unique)
- `organizationId` → Organization.id ⚠️ (external)

**Key Statistics:**
- 573K user-group assignments
- Average ~1.33 users per group
- Only 25% of users assigned to groups (2,735/10,917)

---

### 4. hk_v2_room (Core Table - Room Status)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Room Housekeeping status tracking |
| **Total Records** | 53,536 |
| **Primary Key** | `id` (String) |
| **Foreign Keys** | 5 FKs (propertyId, organizationId, floorId, sectionId, blockId) |
| **Data Quality** | GOOD |
| **Security** | ⚠️ PII (createdBy, updatedBy) |

**Key FK Columns:**
- `propertyId` → Properties.id ⚠️ (external - 70 unique)
- `organizationId` → Organization.id ⚠️ (external)
- `floorId` → Floors.id ⚠️ (external)
- `sectionId` → Sections.id ⚠️ (external)
- `blockId` → Blocks.id ⚠️ (external)

**Key Statistics:**
- 53K rooms across 70 properties
- Average ~764 rooms per property
- roomStatus: CLEAN (50%), DIRTY (30%), INSPECTED (10%)
- hkStatus: VC (40%), OD (24%), VD (20%), OC (10%)
- roomNumber, floorName, roomTypeName fields

---

### 5. hk_v2_room_reservation (Config Table - Reservation Link)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Room-reservation linkage for HK tracking |
| **Total Records** | 50,501 |
| **Primary Key** | `id` (String) |
| **Foreign Keys** | 4 FKs (roomId, reservationId, propertyId, organizationId) |
| **Data Quality** | GOOD (82.5% roomId match) |
| **Security** | ⚠️ PII (guestName, guestNationality, guestGender) |

**Key FK Columns:**
- `roomId` → hk_v2_room.id ⚠️ (40,036/48,563 = 82.5%)
- `reservationId` → Reservation.id ⚠️ (external - 23,713 unique, 65% NULL)
- `propertyId` → Properties.id ⚠️ (external)
- `organizationId` → Organization.id ⚠️ (external)

**Key Statistics:**
- 50K room-reservation records
- 65% NULL reservationId - many rooms not linked to reservations
- reservationStatus: NotReserved (87%), StayOver (5%), DueOut (4%)
- confirmationStatus: Checkout (57%), Inhouse (26%), Reserved (16%)
- guestName, guestVip, arrivalDate, departureDate fields

---

### 6. hk_user (Core Table - HK Staff)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Housekeeping staff information |
| **Total Records** | 10,917 |
| **Primary Key** | `id` (String) |
| **Foreign Keys** | 2 FKs (hotelId, organizationId) |
| **Data Quality** | GOOD |
| **Security** | ⚠️ HIGH PII (name, email, phoneNo, firstname, lastname) |

**Key FK Columns:**
- `hotelId` → Properties.id ❌ (100% NULL - not used)
- `organizationId` → Organization.id ⚠️ (external)

**Key Statistics:**
- 10,917 HK staff members
- hotelId 100% NULL - users managed at org level
- role: Attendant (81%), Supervisor (19%)
- active: 95% active, 5% inactive
- maxCapacity: average 15.5 rooms, max 30 rooms
- email 100% populated, phoneNo 87% NULL

---

### 7. hk_shift (Config Table - Shift Definitions)

| Attribute | Value |
|-----------|-------|
| **Purpose** | Work shift definitions for HK staff |
| **Total Records** | 1,015 |
| **Primary Key** | `id` (String) |
| **Foreign Keys** | 2 FKs (hotelId, organizationId) |
| **Data Quality** | GOOD |
| **Security** | ⚠️ PII (createdBy, updatedBy) |

**Key FK Columns:**
- `hotelId` → Properties.id ⚠️ (external - 78 unique)
- `organizationId` → Organization.id ⚠️ (external)

**Key Statistics:**
- 1,015 shift definitions
- 78 hotels with shift definitions
- Average ~13 shifts per hotel
- code: 67.7% NULL (optional)
- start: 6:00 AM (34.5%), 8:00 AM (27.6%), 2:00 PM (19.7%)
- status: 96.55% active

---

## Validation Results Summary

| Category | Count | Status |
|----------|-------|--------|
| **Internal FKs (Validated)** | 5 | ✅ 95-100% match |
| **Internal FKs (Partial)** | 2 | ⚠️ 82.5-95.2% match |
| **External Property FKs** | 4 | ⚠️ NOT VALIDATED |
| **External Hotel FKs** | 3 | ⚠️ NOT VALIDATED (1 100% NULL) |
| **External Reservation FKs** | 1 | ⚠️ NOT VALIDATED |
| **External Organization FKs** | 7 | ⚠️ NOT VALIDATED |

---

## Key Findings

### 1. Massive Room Assignment Table
- hk_v2_group_room: 14.8M records (96% of total)
- Largest table in database
- Perfect FK quality for groupId (100%)
- 4.8% orphan roomIds (1,364 records)

### 2. Excellent Internal FK Quality
- 5 of 7 internal FKs validated with 95%+ match
- hk_v2_group_room → hk_v2_group: 100%
- hk_v2_group_user_task → hk_user: 99.89%

### 3. Critical Issue: hk_user.hotelId 100% NULL
- Users not assigned to specific hotels
- Managed at organization level instead
- hotelId column exists but not populated

### 4. Low User Assignment Rate
- Only 25% of users assigned to groups (2,735/10,917)
- Many users may be inactive or unassigned

### 5. High ReservationId NULL Rate
- 65% NULL in hk_v2_room_reservation.reservationId
- Many room records not linked to reservations
- Could be vacant rooms or historical data

### 6. Property Coverage
- 70 properties with HK operations
- 78 hotels with shift definitions
- ~764 rooms per property average

---

## Relationship Diagram

```
hk_v2_group (426K) - Group Definitions
   │
   ├───< hk_v2_group_room (14.8M) ───> hk_v2_room (53K) ───> Properties (external)
   │      └───> Properties (external)      └───> Floors/Sections/Blocks (external)
   │      └───> Organization (external)    └───> Organization (external)
   │
   └───< hk_v2_group_user_task (573K) ───> hk_user (10.9K)
   │      └───> Properties (external)          └───> Organization (external)
   │      └───> Organization (external)        └───> hotelId (100% NULL)
   │
   └───> Properties (external)
   └───> Organization (external)

hk_v2_room_reservation (50K) - Reservation Link
   │
   ├───> hk_v2_room (53K) ⚠️ 82.5% match
   ├───> Reservations (external) ⚠️ 65% NULL
   ├───> Properties (external)
   └───> Organization (external)

hk_shift (1K) - Shift Definitions
   │
   ├───> Properties (external) - 78 hotels
   └───> Organization (external)

hk_user (10.9K) - HK Staff
   │
   ├───> hotelId ❌ 100% NULL
   └───> Organization (external)
```

---

## Orphan Records Analysis

| Table | FK Column | Orphan Count | Total Unique | Orphan Rate |
|-------|-----------|--------------|---------------|-------------|
| hk_v2_group_room | roomId | 1,364 | 28,183 | 4.8% |
| hk_v2_group_user_task | groupId | 7,697 | 431,205 | 1.8% |
| hk_v2_room_reservation | roomId | 8,527 | 48,563 | 17.5% |

**Recommendation:** Orphan rates <5% acceptable for operational data. 17.5% in room_reservation may need investigation.

---

## Data Volume Analysis

| Rank | Table | Records | % of Total |
|------|-------|---------|------------|
| 1 | hk_v2_group_room | 14,842,558 | 96.1% |
| 2 | hk_v2_group | 426,298 | 2.8% |
| 3 | hk_v2_group_user_task | 573,689 | 3.7% |
| 4 | hk_v2_room | 53,536 | 0.3% |
| 5 | hk_v2_room_reservation | 50,501 | 0.3% |
| 6 | hk_user | 10,917 | 0.07% |
| 7 | hk_shift | 1,015 | 0.01% |

**Total: 15.5M records**

---

## Security Classification

### PII Scope

| Table | PII Fields | Handling |
|-------|------------|----------|
| hk_user | name, firstname, lastname, email, phoneNo | HIGH PII - mask when export |
| hk_v2_room_reservation | guestName, guestNationality, guestGender | MEDIUM PII - mask guest info |
| hk_shift | createdBy, updatedBy | LOW PII - audit fields |
| hk_v2_group | createdBy, updatedBy | LOW PII - audit fields |
| hk_v2_group_room | createdBy, updatedBy | LOW PII - audit fields |
| hk_v2_group_user_task | createdBy, updatedBy | LOW PII - audit fields |
| hk_v2_room | createdBy, updatedBy | LOW PII - audit fields |

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-05-02*
*Database: vp_prod_pms_house_keeping*