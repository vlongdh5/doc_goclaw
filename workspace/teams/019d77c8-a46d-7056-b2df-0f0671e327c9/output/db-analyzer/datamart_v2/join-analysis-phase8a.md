# Join Analysis Phase 8a - 5 Views (Room & Guest Views)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_resv_forecast, v_return_guest, v_room, v_room_back_to_back, v_room_feature
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_resv_forecast

### Overview
- **Columns:** 25
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** datamart_v2, vp_prod_pms_property

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | subquery_otb | pro_hotel | otb.property_id = h.id | datamart_v2 | vp_prod_pms_property | YES | - | No CTE |

### Sample SQL
```sql
SELECT * FROM datamart_v2.cirrus_otb_today AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON l.property_id = r.id
```

---

## View 2: v_return_guest

### Overview
- **Columns:** 15
- **CTEs:** 8
- **Main JOINs:** 6
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### Key CTEs
| CTE | Purpose |
|-----|---------|
| res | Base reservation data |
| room_type | Room type filter |
| reservation | Join res + room_type |
| special_request | Special requests |
| pms_profile | Profile data |
| return_guest | Return guest filter |
| return_info | History aggregation |
| return | Final return guest data |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | Reservation | pro_room_type | binToString(res.room_type_id) = room_type.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | CTE: reservation | Yes |
| 2 | LEFT JOIN | return_guest | pms_profile | pms_profile.reference_id = return_guest.reference_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: return_info | Yes |
| 3 | LEFT JOIN | pms_profile | reservation | reservation.reservation_id = pms_profile.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: return_info | Yes |
| 4 | LEFT JOIN | reservation | special_request | reservation.reservation_id = special_request.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: return_info | Yes |
| 5 | LEFT JOIN | reservation | pms_profile | reservation.reservation_id = pms_profile.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: return | Yes |
| 6 | INNER JOIN | pms_profile | return_info | pms_profile.reference_id = return_info.reference_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: return | Yes |

---

## View 3: v_room

### Overview
- **Columns:** 14
- **CTEs:** 0
- **Main JOINs:** 4
- **Databases:** vp_prod_pms_property

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | pro_room | pro_room_class | pro_room.roomClassId = pro_room_class.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |
| 2 | LEFT JOIN | pro_room | pro_room_type | pro_room.roomTypeId = pro_room_type.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |
| 3 | LEFT JOIN | pro_room | pro_floor | pro_room.floorId = pro_floor.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |
| 4 | LEFT JOIN | pro_room | pro_block | pro_room.blockId = pro_block.id | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |

---

## View 4: v_room_back_to_back

### Overview
- **Columns:** 10
- **CTEs:** 6
- **Main JOINs:** 4
- **Databases:** vp_prod_ops_front_office

### Key CTEs
| CTE | Purpose |
|-----|---------|
| reservation | Base reservation |
| room | Room filter |
| room_assignment | Room assignments |
| room_assignment_agg | Window functions |
| filter_b2b | Back-to-back filter |
| final | Final data |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | RoomAssignment | Room | room_assignment.room_id = room.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: room_assignment_agg | Yes |
| 2 | LEFT JOIN | filter_b2b | reservation | filter_b2b.reservation_id = r1.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: final | Yes |
| 3 | LEFT JOIN | filter_b2b | reservation | filter_b2b.next_reservation_id = r2.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE: final | Yes |

---

## View 5: v_room_feature

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_property

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | pro_code | pro_hotel | c.organizationId = p.organizationId | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 16 |
| Total CTEs | 14 |
| Unique Tables | 15 |
| Unique Databases | 3 |

---

## Running Total (13 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 65 |
| Total JOINs | 278+ |
| Total CTEs | 271+ |
| Unique Tables | ~130+ |

---

*Analysis generated by view-join-analytis skill v16*
