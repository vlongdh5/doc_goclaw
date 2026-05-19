# ALL TABLES SUMMARY - vp_prod_aux_transportation

## Database Overview

| Attribute | Value |
|-----------|-------|
| **Database Name** | vp_prod_aux_transportation |
| **Total Tables** | 5 |
| **Core Tables** | 2 (task, vehicle) |
| **Config Tables** | 3 (vehicle_type, route, pickup_location) |
| **Total Records** | 747,151 |

---

## Core Table: task

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 744,077 |
| **Columns** | 66 |
| **Primary Key** | id (String) |
| **Purpose** | Transportation service tasks (airport transfers, etc.) |
| **Status** | Core table |

### Key Columns

#### Identification
- id, code (Int32), codeChar (String)

#### Guest Information (PII)
- guestId, guestName, guestPhoneNumber, guestNationality
- confirmationNumber, reservationId, roomNumber, roomId

#### Task Information
- name, note, specialRequest, comment, metadata
- state: NEW(87.32%), CANCEL(11.25%), DONE(0.80%), COMPLETE(0.45%), INPROGRESS(0.17%), ONHOLD(0.01%)
- priority: high(88.51%), medium(11.39%), low(0.06%)
- totalSLA, extendPrice

#### Transportation Details
- transportType: arrival(52.96%), departure(47.04%), round-trip, internal_transfer
- routeId (FK), vehicleId (FK), vehicleTypeId (FK)
- flightNumber, transportDate, transportTime, pickupTime
- pickupLocationId (FK), pickupOtherLocation (100% NULL)
- boatTime, boatNumber, vehicleOtherType (100% NULL), vehicleOtherLicensePlate (100% NULL)

#### Passenger Information
- numOfAdult, numOfChild, numOfFOC, numOfBaby, partyNumber, numOfPassenger (100% NULL)

#### Assignment (PII)
- assigneedId, assigneedName

#### Organization
- hotelId, hotelName, organizationId

#### Audit
- createdBy, updatedBy, isDeleted, createdAt, updatedAt

#### Deprecated Fields (100% NULL)
- vip, cancelReason, isPseudo, departureLocation, arrivalLocation, carNumber, taskTemplateId, source, reminder, eta, etd

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: id, code, state, transportType, hotelId) | 0.00% |
| guestId NULL | 1.10% |
| guestName NULL | 1.30% |
| 16 fields 100% NULL (deprecated) |

---

## Core Table: vehicle

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 1,120 |
| **Columns** | 17 |
| **Primary Key** | id (String) |
| **Purpose** | Vehicles for transportation |
| **Status** | Core table |

### Key Columns
- id, licensePlate, name
- typeId (FK to vehicle_type) - 10.18% NULL
- brand (81.25% NULL), color (94.46% NULL), model (93.66% NULL)
- manufactureDate (94.29% NULL), expiredDate (94.29% NULL)
- status: 0 (100% in sample - inactive)
- propertyId, organizationId
- createdAt, updatedAt, createdBy, updatedBy, isDeleted: 0(96.25%), 1(3.75%)

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: id, licensePlate, name) | 0.00% |
| typeId NULL | 10.18% |
| brand/color/model NULL | >93% |

---

## Config Table: vehicle_type

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 491 |
| **Columns** | 9 |
| **Primary Key** | id (String) |
| **Purpose** | Vehicle type catalog with seat configuration |
| **Status** | Config table |

### Key Columns
- id, name, code (55.60% NULL)
- description (89.82% NULL)
- numberOfSeats: 4(19.96%), 7(16.70%), 16(9.17%), 29(6.92%), 45(5.70%)
- propertyId, organizationId
- createdAt, updatedAt

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: id, name, numberOfSeats) | 0.00% |
| code NULL | 55.60% |
| description NULL | 89.82% |

---

## Config Table: route

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 1,103 |
| **Columns** | 18 |
| **Primary Key** | id (String) |
| **Purpose** | Transportation routes with pricing |
| **Status** | Config table |

### Key Columns
- id, code, name
- description (91.57% NULL)
- price: 0 (99.37%), few with actual prices
- distance, unitDistance (91.39% NULL)
- order (94.74% NULL)
- isRouteTrip: 0(98.19%), 1(1.81%)
- transactionCode
- status: 1(56.66%), 0(43.34%)
- propertyId, organizationId
- createdAt, updatedAt, createdBy, updatedBy, isDeleted: 0(91.02%), 1(8.98%)

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: id, name, price, distance) | 0.00% |
| price = 0 | 99.37% |
| description NULL | 91.57% |

---

## Config Table: pickup_location

### Overview
| Attribute | Value |
|-----------|-------|
| **Records** | 360 |
| **Columns** | 16 |
| **Primary Key** | id (String) |
| **Purpose** | Pickup/dropoff locations for transportation |
| **Status** | Config table |

### Key Columns
- id, name
- description (78.61% NULL)
- address, city (67.78% NULL), countryCode: VN(97.50%), PH(2.22%), KH(0.28%)
- stateCode (70.00% NULL) - VN.KG top (14.44%)
- latitude, longitude - 99.4% at same coordinates (TP.HCM area)
- propertyId, organizationId
- createdAt, updatedAt, createdBy, updatedBy, isDeleted: 0(99.17%), 1(0.83%)

### Data Quality

| Metric | Value |
|--------|-------|
| NULL Rate (core fields: id, name, address, lat/long, countryCode) | 0.00% |
| description NULL | 78.61% |
| city NULL | 67.78% |
| stateCode NULL | 70.00% |

---

## Relationship Summary

### Within Database (vp_prod_aux_transportation)

| From Table | To Table | Via Column | Cardinality |
|------------|----------|------------|-------------|
| task | vehicle | vehicleId → id | n:1 |
| task | vehicle_type | vehicleTypeId → id | n:1 |
| task | route | routeId → id | n:1 |
| task | pickup_location | pickupLocationId → id | n:1 |
| vehicle | vehicle_type | typeId → id | n:1 |

### Cross-Database Relationships

| From Table | From Column | To Database | To Table | To Column |
|------------|-------------|-------------|----------|-----------|
| task | guestId | vp_prod_ops_pms_profile | Profile | id |
| task | reservationId | vp_prod_res_booking | Reservation | ID |
| task | hotelId | vp_prod_pms_property | pro_hotel | id |
| vehicle | propertyId | vp_prod_pms_property | pro_hotel | id |
| route | propertyId | vp_prod_pms_property | pro_hotel | id |
| pickup_location | propertyId | vp_prod_pms_property | pro_hotel | id |
| task | organizationId | vp_prod_ops_front_office | Organization | Id |
| vehicle | organizationId | vp_prod_ops_front_office | Organization | Id |
| route | organizationId | vp_prod_ops_front_office | Organization | Id |
| pickup_location | organizationId | vp_prod_ops_front_office | Organization | Id |

---

## SQL Validation Results

| Relationship | Orphans | Match Rate | Status |
|--------------|---------|------------|--------|
| task.vehicleId → vehicle.id | 0 | 100.00% | ✅ VALID |
| task.vehicleTypeId → vehicle_type.id | 42 | 99.99% | ✅ VALID |
| task.routeId → route.id | 0 | 100.00% | ✅ VALID |
| task.pickupLocationId → pickup_location.id | 0 | 100.00% | ✅ VALID |
| vehicle.typeId → vehicle_type.id | 0 | 100.00% | ✅ VALID |

**Overall Referential Integrity: EXCELLENT (99.99%+ match rate)**

---

## Data Quality Summary

| Table | Records | Columns | Core Quality | Overall Grade |
|-------|---------|---------|--------------|---------------|
| task | 744,077 | 66 | EXCELLENT | A |
| vehicle | 1,120 | 17 | EXCELLENT | A |
| vehicle_type | 491 | 9 | EXCELLENT | A |
| route | 1,103 | 18 | EXCELLENT | A |
| pickup_location | 360 | 16 | EXCELLENT | A |

### Referential Integrity Grade: A+
- All within-database relationships validated with SQL
- Match rates: 99.99% - 100%
- Total orphans: 42 out of 744K+ records

### PII Fields Summary
**task:**
- guestId, guestName, guestPhoneNumber, guestNationality
- assigneedId, assigneedName

### Key Observations

**task table:**
- 744K+ transportation tasks
- 87.3% tasks in NEW state (high volume of new bookings)
- 11.3% CANCEL rate
- 88.5% high priority tasks
- 53% arrival, 47% departure (balanced)
- 16 deprecated fields (100% NULL)

**vehicle table:**
- 1,120 vehicles
- 96% active (isDeleted=0)
- 10% without type assignment
- 93%+ missing brand/color/model details

**route table:**
- 1,103 routes
- 99.4% with price = 0 (pricing set elsewhere)
- 56% active routes

**pickup_location table:**
- 360 locations
- 97.5% in Vietnam
- 99.4% concentrated in TP.HCM area

---

*Summary generated by DA3 - Database Analyzer*
*Date: 2026-05-03*
*Database: vp_prod_aux_transportation*
