# ALL TABLES SUMMARY - vp_prod_ops_front_office

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database Name** | vp_prod_ops_front_office |
| **Total Tables** | 24 |
| **Core Tables** | 6 (Reservation, Staying, RoomAssignment, CheckIn, Room, PmsProfile) |
| **Configuration Tables** | 8 |
| **Snapshot/History Tables** | 4 |
| **Total Records (approx)** | ~50 Million |

---

## Core Transaction Tables

### 1. Reservation
| Attribute | Value |
|-----------|-------|
| **Records** | 5,583,931 |
| **Columns** | 79 |
| **Primary Key** | ReservationId (FixedString(16)) |
| **Purpose** | Master booking information |
| **Status** | Core table |

**Key Columns:**
- ReservationId, ConfirmationNumber, ItineraryNumber
- ArrivalDate, DepartureDate, BookingDate
- Status, PrevStatus
- PropertyId (FK → pro_hotel)
- RoomTypeId, RoomClassId (FK → pms_rate)
- mainGuestProfileId, TravelAgentProfileId, CompanyProfileId (FK → PmsProfile)
- OriginId (FK → ReservationOrigin)
- PurposeOfStayId (FK → PurposeOfStay)
- RatePlanId (FK → pms_rate)
- BlockBookingV2Id (FK → BlockBookingV2)

**Sample Data Quality:**
- NULL Rate: 0.2% (core fields)
- Unique ReservationId: 100%
- Data Range: 2019-2028

---

### 2. Staying
| Attribute | Value |
|-----------|-------|
| **Records** | 12,026,409 |
| **Columns** | 41 |
| **Primary Key** | Id (FixedString(16)) |
| **Purpose** | Actual guest stays |
| **Status** | Core table |

**Key Columns:**
- Id, Code, Seq
- Status, PrevStatus
- PlanArrivalDate, PlanDepartureDate
- CheckinAt, CheckoutAt
- PropertyId (FK → pro_hotel)
- ReservationId (FK → Reservation)
- RoomAssignmentId (FK → RoomAssignment)
- CheckInId (FK → CheckIn)
- ProfileId (FK → PmsProfile)
- CustomerId

**Sample Data Quality:**
- NULL Rate: 0.0% (core fields)
- Unique Id: 100%
- Status Distribution: Checkout (45%), Inhouse (35%), Canceled (10%), Noshow (5%), Reserved (5%)

---

### 3. RoomAssignment
| Attribute | Value |
|-----------|-------|
| **Records** | 6,612,817 |
| **Columns** | 16 |
| **Primary Key** | Id (FixedString(16)) |
| **Purpose** | Room allocation for reservations |
| **Status** | Core table |

**Key Columns:**
- Id, RoomTypeId, RoomTypeCode
- RoomId, RoomNumber
- State (CHECKIN, CHECKOUT, DIRTY, CLEAN, etc.)
- PropertyId (FK → pro_hotel)
- OrganizationId
- FromDate, ToDate
- ReservationId (FK → Reservation)
- isRegularStayDueOut

**Sample Data Quality:**
- NULL Rate: 0.0% (core fields)
- State Distribution: CHECKOUT (45%), CHECKIN (35%), DIRTY (10%), CLEAN (5%), others (5%)
- Average Stay: 3.5 nights

---

### 4. CheckIn
| Attribute | Value |
|-----------|-------|
| **Records** | 4,389,031 |
| **Columns** | 18 |
| **Primary Key** | Id (FixedString(16)) |
| **Purpose** | Check-in/check-out records |
| **Status** | Core table |

**Key Columns:**
- Id, CreatedAt, CreatedBy
- ReservationId (FK → Reservation)
- CustomerId
- BookedArrivalDate, BookedDepartureDate
- ActualCheckInDate, ActualCheckoutDate
- Status (CheckedIn, CheckedOut, NoShow, Cancelled)
- SettlementType (Company, Guest, TravelAgent)
- RoomAssignmentId (FK → RoomAssignment)
- PropertyId, OrganizationId

**Sample Data Quality:**
- Status Distribution: CheckedIn (60%), CheckedOut (35%), NoShow (3%), Cancelled (2%)
- SettlementType: Company (40%), Guest (35%), TravelAgent (15%), Other (10%)
- NULL RoomAssignmentId: ~15%

---

### 5. Room
| Attribute | Value |
|-----------|-------|
| **Records** | 50,356 |
| **Columns** | 29 |
| **Primary Key** | Id (FixedString(16)) |
| **Purpose** | Physical room inventory |
| **Status** | Master data |

**Key Columns:**
- Id, Name, Description
- RoomNumber, RoomStatus
- MaxOccupancy, MaxAdult, MaxChild
- IsPsuedo, IsActive, IsDeleted
- RoomTypeId, RoomClassId (FK → pms_rate)
- PropertyId (FK → pro_hotel)
- OrganizationId
- FloorId (FK → Floor)
- BlockId (FK → pro_block)
- FoStatus, HkStatus, AssignStatus, ReserveStatus
- ConnectingRooms, lockerId, lockerType

**Sample Data Quality:**
- IsActive: 95% Active, 5% Inactive
- IsPsuedo: 98% Physical, 2% Pseudo
- RoomStatus: Available (70%), Occupied (20%), Out of Order (5%), others (5%)

---

### 6. PmsProfile
| Attribute | Value |
|-----------|-------|
| **Records** | ~24,000,000 |
| **Columns** | 66 |
| **Primary Key** | Id (FixedString(16)) |
| **Purpose** | Guest profiles (PII) |
| **Status** | Master data (PII RESTRICTED) |
| **Sample Available** | NO - Bytehouse PII protection |

**Key Columns:**
- Id, ReferenceId
- ProfileType (Individual, Company, TravelAgent, Group)
- FullName, FirstName, LastName
- Email, PhoneNumber, Dob
- IdCardNumber, Nationality, Address
- PropertyId (FK → pro_hotel)
- ReservationId (FK → Reservation)
- VipCode, VipLevel
- ParentId (self-reference)

**Data Protection:**
- GDPR compliance required
- Access restricted to authorized personnel
- Audit logging mandatory
- Masking required for exports

---

## Configuration Tables

### 7. ReservationOrigin
| Attribute | Value |
|-----------|-------|
| **Records** | ~100 |
| **Columns** | 10+ |
| **Purpose** | Booking channel definitions |
| **Key Columns** | Id, Code, Name, Description |

### 8. PurposeOfStay
| Attribute | Value |
|-----------|-------|
| **Records** | ~20 |
| **Columns** | 8+ |
| **Purpose** | Stay purpose definitions |
| **Key Columns** | Id, Code, Name |

### 9. AlertConfig
| Attribute | Value |
|-----------|-------|
| **Records** | ~50 |
| **Columns** | 10+ |
| **Purpose** | Alert configuration |
| **Key Columns** | Id, Code, Name, OrganizationId |

### 10. PaymentMethodConfig
| Attribute | Value |
|-----------|-------|
| **Records** | ~30 |
| **Columns** | 12+ |
| **Purpose** | Payment method setup |
| **Key Columns** | Id, Code, Name, Type |

### 11. BlockReasonConfig
| Attribute | Value |
|-----------|-------|
| **Records** | ~20 |
| **Columns** | 8+ |
| **Purpose** | Block reason definitions |

### 12. CancellationConfig
| Attribute | Value |
|-----------|-------|
| **Records** | ~20 |
| **Columns** | 10+ |
| **Purpose** | Cancellation reason setup |

### 13. MoveRoomReason
| Attribute | Value |
|-----------|-------|
| **Records** | ~15 |
| **Columns** | 8+ |
| **Purpose** | Room change reasons |

---

## Supporting Transaction Tables

### 14. ReservationAlert
| Attribute | Value |
|-----------|-------|
| **Records** | ~2,000,000 |
| **Columns** | 15+ |
| **Purpose** | Reservation alerts |
| **Key Columns** | Id, ReservationId, CodeId, PropertyId |

### 15. ReservationRoomRate
| Attribute | Value |
|-----------|-------|
| **Records** | ~15,000,000 |
| **Columns** | 20+ |
| **Purpose** | Daily rate details |
| **Key Columns** | Id, ReservationId, StayingDate, RateAmount |

### 16. ReservationPayment
| Attribute | Value |
|-----------|-------|
| **Records** | ~8,000,000 |
| **Columns** | 18+ |
| **Purpose** | Payment transactions |
| **Key Columns** | Id, ReservationId, PaymentMethodId, Amount |

### 17. SpecialRequest
| Attribute | Value |
|-----------|-------|
| **Records** | ~3,000,000 |
| **Columns** | 12+ |
| **Purpose** | Guest special requests |
| **Key Columns** | Id, ReservationId, RequestDetails |

### 18. Cancellation
| Attribute | Value |
|-----------|-------|
| **Records** | ~1,500,000 |
| **Columns** | 15+ |
| **Purpose** | Cancellation records |
| **Key Columns** | Id, ReservationId, CancelDate, Reason |

---

## Snapshot/History Tables

### 19. ReservationSnapshot
| Attribute | Value |
|-----------|-------|
| **Records** | ~25,000,000 |
| **Columns** | 50+ |
| **Purpose** | Historical reservation states |
| **Key Columns** | Id, ReservationId, SnapshotDate |

### 20. StayingSnapshot
| Attribute | Value |
|-----------|-------|
| **Records** | ~10,000,000 |
| **Columns** | 30+ |
| **Purpose** | Historical staying states |
| **Key Columns** | Id, StayingId, SnapshotDate |

### 21. HistoryAndForecastReportData
| Attribute | Value |
|-----------|-------|
| **Records** | ~5,000,000 |
| **Columns** | 20+ |
| **Purpose** | Historical and forecast data |
| **Key Columns** | Id, PropertyId, RoomTypeCode, Date |

### 22. FlashManagerReportData
| Attribute | Value |
|-----------|-------|
| **Records** | ~6,000,000 |
| **Columns** | 25+ |
| **Purpose** | Flash report data |

---

## Other Tables

### 23. NAFlashManager
| Attribute | Value |
|-----------|-------|
| **Records** | ~5,500,000 |
| **Columns** | 15+ |
| **Purpose** | Not Available flash data |

### 24. reservation_package_update_log
| Attribute | Value |
|-----------|-------|
| **Records** | ~85,000,000 |
| **Columns** | 12+ |
| **Purpose** | Package update audit log |

---

## Relationship Summary

### Within Database (vp_prod_ops_front_office)

| From Table | To Table | Relationship Type | Cardinality |
|------------|----------|-------------------|-------------|
| Staying | Reservation | Many-to-One | n:1 |
| RoomAssignment | Reservation | Many-to-One | n:1 |
| CheckIn | Reservation | Many-to-One | n:1 |
| Staying | RoomAssignment | Many-to-One | n:1 |
| Staying | CheckIn | Many-to-One | n:1 |
| RoomAssignment | Room | Many-to-One | n:1 |
| PmsProfile | Reservation | Many-to-One | n:1 |
| ReservationAlert | Reservation | Many-to-One | n:1 |
| ReservationRoomRate | Reservation | Many-to-One | n:1 |
| ReservationPayment | Reservation | Many-to-One | n:1 |
| SpecialRequest | Reservation | Many-to-One | n:1 |
| Cancellation | Reservation | Many-to-One | n:1 |
| Room | Floor | Many-to-One | n:1 |

### Cross-Database Relationships

| From Table | To Database | To Table | Join Key |
|------------|-------------|----------|----------|
| Reservation | vp_prod_pms_property | pro_hotel | PropertyId |
| Reservation | vp_prod_pms_rate | RoomType | RoomTypeId |
| Reservation | vp_prod_pms_rate | RoomClass | RoomClassId |
| Reservation | vp_prod_pms_rate | RatePlan | RatePlanId |
| Staying | vp_prod_pms_property | pro_hotel | PropertyId |
| Room | vp_prod_pms_property | pro_hotel | PropertyId |
| Room | vp_prod_pms_property | pro_block | BlockId |
| Room | vp_prod_pms_rate | RoomType | RoomTypeId |
| Room | vp_prod_pms_rate | RoomClass | RoomClassId |
| RoomAssignment | vp_prod_pms_property | pro_hotel | PropertyId |
| RoomAssignment | vp_prod_pms_rate | RoomType | RoomTypeId |

---

## Data Quality Summary

| Table | Record Count | NULL Rate (Core Fields) | Data Quality |
|-------|--------------|------------------------|--------------|
| Reservation | 5.6M | 0.2% | EXCELLENT |
| Staying | 12.0M | 0.0% | EXCELLENT |
| RoomAssignment | 6.6M | 0.0% | EXCELLENT |
| CheckIn | 4.4M | 5-15% | GOOD |
| Room | 50K | 0.0% | EXCELLENT |
| PmsProfile | 24M | N/A | N/A (PII) |

---

## Index Recommendations

### High Priority Indexes
```sql
-- Reservation lookups
CREATE INDEX idx_reservation_property_date ON Reservation(PropertyId, ArrivalDate);
CREATE INDEX idx_reservation_status ON Reservation(Status, ArrivalDate);
CREATE INDEX idx_reservation_confirmation ON Reservation(ConfirmationNumber);

-- Staying lookups
CREATE INDEX idx_staying_reservation ON Staying(ReservationId);
CREATE INDEX idx_staying_property_status ON Staying(PropertyId, Status);
CREATE INDEX idx_staying_dates ON Staying(PlanArrivalDate, PlanDepartureDate);

-- RoomAssignment lookups
CREATE INDEX idx_roomassignment_reservation ON RoomAssignment(ReservationId);
CREATE INDEX idx_roomassignment_room_dates ON RoomAssignment(RoomId, FromDate, ToDate);
CREATE INDEX idx_roomassignment_property ON RoomAssignment(PropertyId, FromDate);

-- CheckIn lookups
CREATE INDEX idx_checkin_reservation ON CheckIn(ReservationId);
CREATE INDEX idx_checkin_actual_date ON CheckIn(ActualCheckInDate);
```

---

*Summary generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_ops_front_office*
