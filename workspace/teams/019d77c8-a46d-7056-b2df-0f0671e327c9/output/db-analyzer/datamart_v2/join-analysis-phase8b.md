# Join Analysis Phase 8b - 5 Views (Final Phase)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_room_move_reason, v_room_production, v_routing, v_source_code, v_special_request
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_room_move_reason

### Overview
- **Columns:** 3
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | MoveRoomReason | pro_hotel | binToString(c.OrganizationId) = h.organizationId | vp_prod_ops_front_office | vp_prod_pms_property | YES | UNION ALL | No CTE |

### Sample SQL
```sql
SELECT * FROM vp_prod_ops_front_office.MoveRoomReason AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.OrganizationId) = r.organizationId
```

---

## View 2: v_room_production

### Overview
- **Columns:** 51
- **CTEs:** 9
- **Main JOINs:** 10
- **Databases:** vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_ops_front_office, vp_prod_pms_room_management

### Key CTEs
| CTE | Purpose |
|-----|---------|
| post_transaction_base | Base transaction data |
| post_transaction | Self-join with parent |
| pro_hotel | Property lookup |
| reservation | Reservation data |
| reservation_snapshot | Guest counts |
| pms_profile | Profile info |
| folio | Folio data |
| pro_room | Room data |
| pro_room_type | Room type lookup |

### JOIN Analysis Summary
- 10 JOINs với nhiều LEFT JOINs
- Self-join trong post_transaction CTE
- Cross-database JOINs

### Sample SQL
```sql
-- Self-join trong CTE
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_ops_transaction_account.PostTransaction AS r ON l.parent_id = r.id
```

---

## View 3: v_routing

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 0
- **Databases:** vp_prod_ops_transaction_account

### Notes
- Không có JOINs
- Sử dụng ARRAY JOIN và GROUP BY

---

## View 4: v_source_code

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_rate

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Source | Property | s.orgId = p.orgId | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |

### Sample SQL
```sql
SELECT * FROM vp_prod_pms_rate.Source AS l LEFT JOIN vp_prod_pms_rate.Property AS r ON l.orgId = r.orgId
```

---

## View 5: v_special_request

### Overview
- **Columns:** 18
- **CTEs:** 6
- **Main JOINs:** 5
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### Key CTEs
| CTE | Purpose |
|-----|---------|
| special_request | Special request data |
| reservation | Reservation data |
| mg_profile | Main guest profile |
| ta_profile | Travel agent profile |
| company_profile | Company profile |
| pro_hotel | Property lookup |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | SpecialRequest | Reservation | special_request.reservation_id = reservation.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE | Yes |
| 2 | INNER JOIN | SpecialRequest | pro_hotel | binToString(reservation.property_id) = pro_hotel.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | CTE | Yes |
| 3 | INNER JOIN | SpecialRequest | PmsProfile | mg_profile.id = reservation.main_guest_profile_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE | Yes |
| 4 | LEFT JOIN | PmsProfile | ta_profile | ta_profile.id = reservation.travel_agent_profile_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE | Yes |
| 5 | LEFT JOIN | PmsProfile | company_profile | company_profile.id = reservation.company_profile_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | CTE | Yes |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 17 |
| Total CTEs | 15 |
| Unique Tables | 18 |
| Unique Databases | 5 |

---

## Running Total (14 Phases - FINAL)

| Metric | Total |
|--------|-------|
| Views Analyzed | 70 |
| Total JOINs | 295+ |
| Total CTEs | 286+ |
| Unique Tables | ~145+ |
| CSV Registry Rows | 208 |

---

## 🎉 PROJECT COMPLETED - ALL 70 VIEWS ANALYZED

### Final Statistics

| Metric | Value |
|--------|-------|
| **Total Views Analyzed** | **70** |
| **Total JOIN Operations** | **295+** |
| **Total CTEs** | **286+** |
| **Unique Tables** | **~145+** |
| **Unique Databases** | **~15** |
| **CSV Registry Rows** | **208** |

### Output Files (14 reports)
- join-analysis-phase1.md through join-analysis-phase8b.md
- join-registry.csv (208 rows)

**All 70 views in datamart_v2 analyzed successfully using view-join-analytis v16!**

---

*Analysis generated by view-join-analytis skill v16*
