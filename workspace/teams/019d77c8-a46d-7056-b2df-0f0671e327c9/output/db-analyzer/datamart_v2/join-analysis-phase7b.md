# Join Analysis Phase 7b - 5 Views (Final Phase)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_rate_header, v_report_rrm, v_reservation_creation_tracking, v_reservation_master_data, v_reservation_statistics
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_rate_header

### Overview
- **Columns:** 19
- **CTEs:** 0
- **Main JOINs:** 8
- **Databases:** vp_prod_pms_rate

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | RatePlan | Market | RP.uuid_marketId = M.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |
| 2 | LEFT JOIN | RatePlan | Source | RP.uuid_sourceId = S.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |
| 3 | LEFT JOIN | RatePlan | CancelPolicy | RP.cancelPolicyId = CP.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |
| 4 | LEFT JOIN | RatePlan | RatePlan | RP.parentId = PRP.ratePlanId | vp_prod_pms_rate | vp_prod_pms_rate | NO | Self-join | No CTE |
| 5 | LEFT JOIN | RatePlan | RatePlanRoomTypeAssignment | RP.ratePlanId = RPRTA.ratePlanId | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |
| 6 | LEFT JOIN | RatePlanRoomTypeAssignment | RoomType | RPRTA.roomTypeId = RT.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |
| 7 | LEFT JOIN | RatePlan | subquery_pkg | RP.ratePlanId = pkg.ratePlanId | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |
| 8 | LEFT JOIN | RatePlan | Property | RP.propertyId = P.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |

### Sample SQL
```sql
SELECT * FROM vp_prod_pms_rate.RatePlan AS l LEFT JOIN vp_prod_pms_rate.Market AS r ON l.uuid_marketId = r.id
SELECT * FROM vp_prod_pms_rate.RatePlan AS l LEFT JOIN vp_prod_pms_rate.RatePlan AS r ON l.parentId = r.ratePlanId
```

---

## View 2: v_report_rrm

### Overview
- **Columns:** 28
- **CTEs:** 25+
- **Main JOINs:** 10+
- **Databases:** datamart_v2, vp_prod_pms_property, vp_prod_ops_front_office, vp_prod_res_booking, vp_prod_pms_rate, vp_prod_ops_pms_profile, datamart

### Key CTEs
| CTE | Purpose |
|-----|---------|
| market_segment | Lookup from datamart_v2.market_segment |
| nationality | Lookup from datamart_v2.nationality_mapping |
| pro_room_class | Room class data |
| room_type/pro_room_type | Room type data |
| room_class | Join room_type + pro_room_class |
| reservation_stat | Base data from datamart.cirrus_reservation_stat |
| reservation | Reservation lookup |
| res_booking/res_booking_room_rate | Booking engine data |
| allotment | Allotment codes |
| booking_info/booking_info_2 | Joined booking info |
| property | Property lookup |
| profile_pms/profile_ta/profile_com | Profile data |
| actual | Final actual data |
| otb_r/otb_b/otb | OTB data from staging views |
| unioned | UNION ALL actual + otb |
| rate_plan/promotion/sub_promotion/rate_promo | Rate promotion data |

---

## View 3: v_reservation_creation_tracking

### Overview
- **Columns:** 53
- **CTEs:** 12
- **Main JOINs:** 14
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile, vp_prod_res_booking, vp_prod_pms_rate, vp_prod_ops_transaction_account

### Key CTEs
| CTE | Purpose |
|-----|---------|
| reservation | Base reservation data |
| pro_hotel | Property lookup |
| pms_profile | Profile data |
| profile | Reference profile |
| block_booking | Block booking data |
| fo_reservation_room_rate | Front office room rates |
| booking_reservation_room_rate | Booking engine room rates |
| pms_rate_allotment | Allotment data |
| purpose_of_stay | Purpose of stay lookup |
| booking_reservation | Booking reservation data |
| automation_posting_activity | Posting activity |
| room_type | Room type lookup |
| final | Final joined data |

---

## View 4: v_reservation_master_data

### Overview
- **Columns:** 54
- **CTEs:** 16
- **Main JOINs:** 15
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile, vp_prod_res_booking, vp_prod_pms_rate, vp_prod_cts_customer, vp_prod_ops_transaction_account

### Key CTEs
| CTE | Purpose |
|-----|---------|
| reservation | Base reservation |
| reservation_room_rate | Room rates |
| reservation_room_rate_team_3 | Booking engine rates |
| profile_guest | Guest profiles |
| profile | Reference profiles |
| profile_agent_company | Agent/company from datamart_v2 |
| profile_booker | Booker profiles |
| check_in | Check-in data |
| pro_room_type/pro_room_class | Room data |
| purpose_of_stay | Purpose lookup |
| pro_hotel | Property data |
| cts_organization | Organization data |
| allotment | Allotment data |
| special_request | Special requests |
| automation_posting/add_amount | Posting calculations |
| final_table | Final joined data |

---

## View 5: v_reservation_statistics

### Overview
- **Columns:** 22
- **CTEs:** 5
- **Main JOINs:** 4
- **Databases:** datamart, vp_prod_pms_property, vp_prod_pms_room_management, vp_prod_ops_front_office

### Key CTEs
| CTE | Purpose |
|-----|---------|
| cirrus_reservation_stat | Base aggregated data |
| pro_hotel | Property lookup |
| pro_room_type | Room type data |
| reservation | Reservation lookup |
| hotel_room_type | Join hotel + room types |
| final | Final aggregated data |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 51 |
| Total CTEs | 58+ |
| Unique Tables | 35+ |
| Unique Databases | 8 |

---

## Running Total (12 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 60 |
| Total JOINs | 262 |
| Total CTEs | 257+ |
| Unique Tables | ~120+ |

---

*Analysis generated by view-join-analytis skill v16*
*All 60 views in datamart_v2 analyzed successfully*
