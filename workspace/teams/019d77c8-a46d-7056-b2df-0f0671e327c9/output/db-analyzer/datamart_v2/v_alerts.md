# Join Analysis: v_alerts

## Overview

| Metric | Value |
|--------|-------|
| **View name** | `datamart_v2.v_alerts` |
| **UUID** | `c821d457-55eb-4f80-8aa3-a555974e2ee1` |
| **Total columns** | 18 |
| **Total CTEs** | 6 |
| **Total JOINs** | 6 |
| **Base tables** | 6 |
| **Databases involved** | 3 |

### Databases

| # | Database | Tables | Role |
|---|----------|--------|------|
| 1 | `vp_prod_ops_front_office` | ReservationAlert, AlertConfig, Reservation, PmsProfile | Primary — alert & reservation data |
| 2 | `vp_prod_pms_property` | pro_hotel | Property lookup |
| 3 | `vp_prod_cts_customer` | user | User lookup (created_by, modified_by) |

---

## CTEs

| # | CTE Name | Source Table | Database | Filter |
|---|----------|-------------|----------|--------|
| 1 | `reservation_alert` | ReservationAlert | vp_prod_ops_front_office | `excludeProperty(binToString(PropertyId)) = 1` |
| 2 | `alert_config` | AlertConfig | vp_prod_ops_front_office | None |
| 3 | `reservation` | Reservation | vp_prod_ops_front_office | `Status != 'Canceled'` AND `excludeProperty(binToString(PropertyId)) = 1` |
| 4 | `pro_hotel` | pro_hotel | vp_prod_pms_property | None |
| 5 | `pms_profile` | PmsProfile | vp_prod_ops_front_office | None |
| 6 | `cts_user` | user | vp_prod_cts_customer | None |

---

## CTE Tracing (Base Table Resolution)

| # | CTE Name | Base Database | Base Table | Trace Depth | Notes |
|---|----------|--------------|-----------|-------------|-------|
| 1 | reservation_alert | vp_prod_ops_front_office | ReservationAlert | 1 | Direct table access |
| 2 | alert_config | vp_prod_ops_front_office | AlertConfig | 1 | Direct table access |
| 3 | reservation | vp_prod_ops_front_office | Reservation | 1 | Direct table access |
| 4 | pro_hotel | vp_prod_pms_property | pro_hotel | 1 | Direct table access, cross-DB |
| 5 | pms_profile | vp_prod_ops_front_office | PmsProfile | 1 | Direct table access |
| 6 | cts_user | vp_prod_cts_customer | user | 1 | Direct table access, cross-DB |

**Summary:** All 6 CTEs are direct table references (trace depth = 1). No nested CTEs.

---

## JOIN Analysis

| # | Join Type | Left Source | Right Source | Join Condition | Cross-DB | Pattern |
|---|-----------|------------|-------------|---------------|----------|---------|
| 1 | INNER JOIN | reservation_alert | alert_config | `reservation_alert.CodeId = alert_config.Id` | NO | Standard FK |
| 2 | INNER JOIN | reservation_alert | reservation | `reservation_alert.ReservationId = reservation.ReservationId` | NO | Standard FK |
| 3 | INNER JOIN | reservation | pro_hotel | `binToString(reservation.PropertyId) = pro_hotel.id` | YES | binToString conversion |
| 4 | INNER JOIN | reservation | pms_profile | `pms_profile.Id = reservation.mainGuestProfileId` | NO | Standard FK |
| 5 | LEFT JOIN | reservation_alert | cts_user (u1) | `reservation_alert.CreatedBy = u1.id` | YES | Cross-DB user lookup |
| 6 | LEFT JOIN | reservation_alert | cts_user (u2) | `reservation_alert.ModifiedBy = u2.id` | YES | Cross-DB user lookup |

---

## Join Patterns

### 1. Cross-Database JOINs (3)

| # | Pattern | Left DB | Right DB | Join Condition |
|---|---------|---------|----------|---------------|
| 1 | reservation → pro_hotel | vp_prod_ops_front_office | vp_prod_pms_property | `binToString(reservation.PropertyId) = pro_hotel.id` |
| 2 | reservation_alert → cts_user (u1) | vp_prod_ops_front_office | vp_prod_cts_customer | `reservation_alert.CreatedBy = u1.id` |
| 3 | reservation_alert → cts_user (u2) | vp_prod_ops_front_office | vp_prod_cts_customer | `reservation_alert.ModifiedBy = u2.id` |

### 2. binToString Conversion (1)

| # | Source Column | Target Column | Join Condition |
|---|--------------|--------------|---------------|
| 1 | reservation.PropertyId (binary) | pro_hotel.id (string) | `binToString(reservation.PropertyId) = pro_hotel.id` |

### 3. Chain JOIN (1)

```
reservation_alert
  ├──INNER──→ alert_config (CodeId → Id)
  ├──INNER──→ reservation (ReservationId → ReservationId)
  │             ├──INNER──→ pro_hotel (binToString(PropertyId) → id) [CROSS-DB]
  │             └──INNER──→ pms_profile (mainGuestProfileId → Id)
  ├──LEFT──→ cts_user u1 (CreatedBy → id) [CROSS-DB]
  └──LEFT──→ cts_user u2 (ModifiedBy → id) [CROSS-DB]
```

**Max chain depth:** 3 (reservation_alert → reservation → pro_hotel)

### 4. Multiple Joins to Same Table (1)

| Table | Alias | Join Type | Join Condition | Purpose |
|-------|-------|-----------|---------------|---------|
| cts_user | u1 | LEFT JOIN | reservation_alert.CreatedBy = u1.id | created_by name |
| cts_user | u2 | LEFT JOIN | reservation_alert.ModifiedBy = u2.id | modified_by name |

### 5. Standard FK JOINs (3)

| # | Source Table | FK Column | Target Table | Target Column |
|---|-------------|-----------|-------------|--------------|
| 1 | reservation_alert | CodeId | alert_config | Id |
| 2 | reservation_alert | ReservationId | reservation | ReservationId |
| 3 | reservation | mainGuestProfileId | pms_profile | Id |

---

## Column Mapping (CTE → Output)

| Output Column | Source CTE | Source Column | Transformation |
|--------------|-----------|--------------|---------------|
| id | reservation_alert | Id | `hex()` |
| conf_no | reservation | ConfirmationNumber | Direct |
| room_no | reservation | AssignedRoomNumber | Direct |
| name | pms_profile | LastName, FirstName | `trimBoth(concat(coalesce(...)))` |
| arr_date | reservation | ArrivalDate | Direct |
| dep_date | reservation | DepartureDate | Direct |
| room_type | reservation | RoomTypeCode | Direct |
| alert_area | reservation_alert | Area | Direct |
| alert_code | alert_config | Code | Direct |
| alert_description | reservation_alert | Description | Direct |
| property | pro_hotel | code | Direct |
| created_at | reservation_alert | CreatedAt | Direct |
| created_by | cts_user (u1) | lastname, firstname | `trimBoth(concat(coalesce(...)))` |
| modified_at | reservation_alert | ModifiedAt | Direct |
| modified_by | cts_user (u2) | lastname, firstname | `trimBoth(concat(coalesce(...)))` |
| property_id | reservation | PropertyId | `binToString()` |
| organization_id | reservation | OrganizationId | `binToString()` |
| processing_time | — | — | `now('Asia/Bangkok')` |

---

## Summary

| Category | Count | Details |
|----------|-------|---------|
| **Total CTEs** | 6 | All direct table references |
| **Total JOINs** | 6 | 4 INNER, 2 LEFT |
| **Cross-DB JOINs** | 3 | pro_hotel (1), cts_user (2) |
| **binToString JOINs** | 1 | reservation.PropertyId → pro_hotel.id |
| **Chain JOINs** | 1 | Max depth 3 |
| **Self-joins** | 0 | — |
| **Composite key JOINs** | 0 | — |
| **Date-based JOINs** | 0 | — |
| **String concatenation JOINs** | 0 | — |

### Data Flow

```
ReservationAlert (vp_prod_ops_front_office)
  + AlertConfig (vp_prod_ops_front_office)
  + Reservation (vp_prod_ops_front_office)
    + pro_hotel (vp_prod_pms_property) [CROSS-DB + binToString]
    + PmsProfile (vp_prod_ops_front_office)
  + cts_user (vp_prod_cts_customer) [CROSS-DB] ×2

→ v_alerts (18 columns)
```

### Key Observations

1. **Cross-database architecture**: View joins 3 databases — front_office (primary), pms_property (property lookup), cts_customer (user lookup)
2. **binToString conversion**: PropertyId in Reservation is binary, converted to string for joining with pro_hotel.id
3. **excludeProperty filter**: Both reservation_alert and reservation CTEs filter by `excludeProperty(binToString(PropertyId)) = 1`
4. **Reservation status filter**: Only non-canceled reservations included
5. **Dual user lookup**: cts_user joined twice (CreatedBy, ModifiedBy) for audit trail
6. **Name formatting**: Both guest name and user names use `trimBoth(concat(coalesce(lastname, ''), ' ', coalesce(firstname, '')))` pattern

---

*Analysis generated by DA3 - Database Analyzer*
*Date: 2026-05-05*
*Skill: view-join-analytis v29*
