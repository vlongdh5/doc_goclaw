# Join Analysis Phase 2 - 10 Views

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_arrival, v_bed, v_birthday, v_block_by_cutoff_date, v_block_info, v_block_info_2, v_block_listing, v_cancellation_reason, v_cirrus_fnb_payment, v_cirrus_fnb_transaction
## Skill Version: view-join-analytis v16

---

## View 1: v_arrival

### Overview
- **Columns:** 40
- **CTEs:** 13
- **Main JOINs:** 14
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_inventory, vp_prod_ops_transaction_account

### CTEs
| CTE Name | Source Table | Database |
|----------|--------------|----------|
| reservation | Reservation | vp_prod_ops_front_office |
| room | Room | vp_prod_ops_front_office |
| pro_hotel | pro_hotel | vp_prod_pms_property |
| pro_block | pro_block | vp_prod_pms_property |
| profiles | PmsProfile | vp_prod_ops_front_office |
| reservation_room_rate | ReservationRoomRate | vp_prod_ops_front_office |
| special_request | SpecialRequest | vp_prod_ops_front_office |
| runner_pre_order_enriches | RunnerPreOrderEnriches | vp_prod_ops_inventory |
| runner_pre_order_raw | RunnerPreOrderRawDetails | vp_prod_ops_inventory |
| inventory_items | Items | vp_prod_ops_inventory |
| inventory_transactions | Transactions | vp_prod_ops_inventory |
| staying | Staying | vp_prod_ops_front_office |
| fixed_charge | FixedCharge | vp_prod_ops_transaction_account |

### JOIN Analysis
| # | Type | Left Table | Right Table | Left DB | Right DB | Cross-DB | Self-Join |
|---|------|------------|-------------|---------|----------|----------|-----------|
| 1 | INNER | Reservation | pro_hotel | front_office | pms_property | YES | NO |
| 2 | LEFT | Reservation | PmsProfile | front_office | front_office | NO | YES |
| 3 | LEFT | PmsProfile | Staying | front_office | front_office | NO | NO |
| 4 | LEFT | Reservation | PmsProfile | front_office | front_office | NO | YES |
| 5 | LEFT | Reservation | PmsProfile | front_office | front_office | NO | YES |
| 6 | LEFT | Reservation | ReservationRoomRate | front_office | front_office | NO | NO |
| 7 | LEFT | Reservation | SpecialRequest | front_office | front_office | NO | NO |
| 8 | LEFT | Reservation | RunnerPreOrderEnriches | front_office | inventory | YES | NO |
| 9 | LEFT | RunnerPreOrderEnriches | RunnerPreOrderRawDetails | inventory | inventory | NO | NO |
| 10 | LEFT | RunnerPreOrderRawDetails | Items | inventory | inventory | NO | NO |
| 11 | LEFT | RunnerPreOrderRawDetails | Transactions | inventory | inventory | NO | NO |
| 12 | LEFT | Reservation | FixedCharge | front_office | transaction_account | YES | NO |
| 13 | LEFT | Reservation | Room | front_office | front_office | NO | NO |
| 14 | LEFT | Room | pro_block | front_office | pms_property | YES | NO |

### Patterns
- Self-join PmsProfile: 3 aliases (c, d1, d2)
- binToString: 3 occurrences
- Chain JOIN: 4-hop chain (reservation → runner_pre_order_enriches → runner_pre_order_raw → items/transactions)

---

## View 2: v_bed

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_property

### JOIN Analysis
| # | Type | Left Table | Right Table | Left DB | Right DB | Cross-DB |
|---|------|------------|-------------|---------|----------|----------|
| 1 | LEFT | pro_code | pro_hotel | pms_property | pms_property | NO |

### Patterns
- Simple 2-table join trong cùng database
- No CTEs

---

## View 3: v_birthday

### Overview
- **Columns:** 20
- **CTEs:** 6
- **Main JOINs:** 6
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs
| CTE Name | Source Table | Database |
|----------|--------------|----------|
| reservation | Reservation | vp_prod_ops_front_office |
| pro_hotel | pro_hotel | vp_prod_pms_property |
| pms_profile | PmsProfile | vp_prod_ops_front_office |
| staying | Staying | vp_prod_ops_front_office |
| company | PmsProfile | vp_prod_ops_front_office |
| travel_agent | PmsProfile | vp_prod_ops_front_office |

### JOIN Analysis
| # | Type | Left Table | Right Table | Left DB | Right DB | Cross-DB | Self-Join |
|---|------|------------|-------------|---------|----------|----------|-----------|
| 1 | LEFT | Reservation | pro_hotel | front_office | pms_property | YES | NO |
| 2 | LEFT | Reservation | PmsProfile | front_office | front_office | NO | NO |
| 3 | LEFT | PmsProfile | Staying | front_office | front_office | NO | NO |
| 4 | LEFT | Reservation | PmsProfile | front_office | front_office | NO | YES |
| 5 | LEFT | Reservation | PmsProfile | front_office | front_office | NO | YES |

### Patterns
- Self-join PmsProfile: company và travel_agent từ cùng bảng
- binToString: 1 occurrence

---

## View 4: v_block_by_cutoff_date

### Overview
- **Columns:** 17
- **CTEs:** 8
- **Main JOINs:** 7
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_pms_rate

### CTEs
| CTE Name | Source Table | Database |
|----------|--------------|----------|
| block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office |
| pro_hotel | pro_hotel | vp_prod_pms_property |
| allotment | Allotment | vp_prod_pms_rate |
| allotment_detail | AllotmentDetail | vp_prod_pms_rate |
| room_type | RoomType | vp_prod_pms_rate |
| allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate |
| adt_r | (derived) | vp_prod_pms_rate |
| rmr | (derived) | vp_prod_pms_rate |

### JOIN Analysis (Main Query)
| # | Type | Left Table | Right Table | Left DB | Right DB | Cross-DB |
|---|------|------------|-------------|---------|----------|----------|
| 1 | INNER | BlockBookingV2 | pro_hotel | front_office | pms_property | YES |
| 2 | INNER | BlockBookingV2 | Allotment | front_office | pms_rate | YES |
| 3 | INNER | Allotment | adt_r | pms_rate | pms_rate | NO |
| 4 | LEFT | Allotment | rmr | pms_rate | pms_rate | NO |
| 5 | INNER | adt_r | RoomType | pms_rate | pms_rate | NO |

### JOIN trong CTEs
| # | Type | Left Table | Right Table |
|---|------|------------|-------------|
| 6 | INNER | Allotment | AllotmentDetail |
| 7 | INNER | AllotmentDetail | RoomType |
| 8 | INNER | Allotment | AllotmentInventoryRecord |
| 9 | INNER | AllotmentInventoryRecord | RoomType |

### Patterns
- 3 databases: front_office, pms_property, pms_rate
- Complex aggregation CTEs (adt_r, rmr)
- Composite key JOINs trong CTEs

---

## View 5: v_block_info

### Overview
- **Columns:** 29
- **CTEs:** 16
- **Main JOINs:** 9
- **Databases:** vp_prod_pms_rate, vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile

### CTEs
| CTE Name | Source Table | Database |
|----------|--------------|----------|
| report_on_the_book | ReportOnTheBook | vp_prod_pms_rate |
| block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office |
| pro_hotel | pro_hotel | vp_prod_pms_property |
| allotment | Allotment | vp_prod_pms_rate |
| allotment_rate_plan | AllotmentRatePlan | vp_prod_pms_rate |
| rate_plan | RatePlan | vp_prod_pms_rate |
| allotment_detail | AllotmentDetail | vp_prod_pms_rate |
| room_type | RoomType | vp_prod_pms_rate |
| allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate |
| profile | Profile | vp_prod_ops_pms_profile |
| max_biz_date | (derived) | vp_prod_pms_rate |
| report_on_the_book_block_max | (derived) | vp_prod_pms_rate |
| rc | (derived) | vp_prod_pms_rate |
| adt_r | (derived) | vp_prod_pms_rate |
| rmr | (derived) | vp_prod_pms_rate |

### JOIN Analysis (Main Query)
| # | Type | Left Table | Right Table | Left DB | Right DB | Cross-DB | Self-Join |
|---|------|------------|-------------|---------|----------|----------|-----------|
| 1 | INNER | BlockBookingV2 | pro_hotel | front_office | pms_property | YES | NO |
| 2 | INNER | BlockBookingV2 | Allotment | front_office | pms_rate | YES | NO |
| 3 | LEFT | Allotment | rc | pms_rate | pms_rate | NO | NO |
| 4 | LEFT | Allotment | adt_r | pms_rate | pms_rate | NO | NO |
| 5 | LEFT | Allotment | rmr | pms_rate | pms_rate | NO | NO |
| 6 | LEFT | adt_r | RoomType | pms_rate | pms_rate | NO | NO |
| 7 | LEFT | adt_r | report_on_the_book_block_max | pms_rate | pms_rate | NO | NO |
| 8 | LEFT | BlockBookingV2 | Profile | front_office | pms_profile | YES | YES |
| 9 | LEFT | BlockBookingV2 | Profile | front_office | pms_profile | YES | YES |

### JOIN trong CTEs (chính)
| # | Type | Left Table | Right Table |
|---|------|------------|-------------|
| 10 | INNER | AllotmentRatePlan | RatePlan |
| 11 | INNER | Allotment | AllotmentDetail |
| 12 | INNER | AllotmentDetail | RoomType |
| 13 | INNER | Allotment | AllotmentInventoryRecord |
| 14 | INNER | AllotmentInventoryRecord | RoomType |
| 15 | INNER | report_on_the_book | max_biz_date |

### Patterns
- Self-join Profile: 2 aliases (tp, cp)
- 4 databases: pms_rate, front_office, pms_property, pms_profile
- Complex derived CTEs với aggregation
- binToString: 4 occurrences

---
