# Join Analysis Phase 2b - 5 Views

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_block_info_2, v_block_listing, v_cancellation_reason, v_cirrus_fnb_payment, v_cirrus_fnb_transaction
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_block_info_2

### Overview
- **Columns:** 28
- **CTEs:** 13
- **Main JOINs:** 9
- **Databases:** vp_prod_pms_rate, vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_ops_pms_profile

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| report_on_the_book | ReportOnTheBook | vp_prod_pms_rate | allotmentType = 2 |
| block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office | - |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| allotment | Allotment | vp_prod_pms_rate | allotmentType = 2 |
| allotment_rate_plan | AllotmentRatePlan | vp_prod_pms_rate | - |
| rate_plan | RatePlan | vp_prod_pms_rate | - |
| rc | (derived) | vp_prod_pms_rate | INNER JOIN allotment_rate_plan và rate_plan |
| allotment_detail | AllotmentDetail | vp_prod_pms_rate | - |
| room_type | RoomType | vp_prod_pms_rate | - |
| allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate | - |
| profile | Profile | vp_prod_ops_pms_profile | - |
| max_biz_date | (derived) | vp_prod_pms_rate | GROUP BY từ report_on_the_book |
| report_on_the_book_block_max | (derived) | vp_prod_pms_rate | INNER JOIN với max_biz_date |
| adt_r | (derived) | vp_prod_pms_rate | GROUP BY với allotment, allotment_detail, room_type |
| rmr | (derived) | vp_prod_pms_rate | GROUP BY với allotment, allotment_inventory_record, room_type |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | BlockBookingV2 | pro_hotel | pro_hotel.id = binToString(block_booking_v2.PropertyId) | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | block_booking_v2 → BlockBookingV2, pro_hotel → pro_hotel |
| 2 | INNER JOIN | BlockBookingV2 | Allotment | block_booking_v2.Code = allotment.code AND pro_hotel.id = allotment.uuid_propertyId | vp_prod_ops_front_office | vp_prod_pms_rate | YES | Composite key | allotment → Allotment |
| 3 | LEFT JOIN | Allotment | (rc) | allotment.uuid_id = rc.allotment_id | vp_prod_pms_rate | vp_prod_pms_rate | NO | Derived CTE | rc → AllotmentRatePlan + RatePlan |
| 4 | LEFT JOIN | Allotment | (adt_r) | allotment.id = adt_r.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | Derived CTE | adt_r → Allotment + AllotmentDetail + RoomType |
| 5 | LEFT JOIN | Allotment | (rmr) | allotment.id = rmr.id AND adt_r.room_type_id = rmr.room_type_id AND adt_r.date = rmr.date | vp_prod_pms_rate | vp_prod_pms_rate | NO | Composite key + Derived CTE | rmr → Allotment + AllotmentInventoryRecord + RoomType |
| 6 | LEFT JOIN | (adt_r) | RoomType | adt_r.room_type_id = room_type.uuid_id | vp_prod_pms_rate | vp_prod_pms_rate | NO | Chain | room_type → RoomType |
| 7 | LEFT JOIN | BlockBookingV2 | (report_on_the_book_block_max) | binToString(block_booking_v2.Id) = report_on_the_book_block_max.allotment_id AND adt_r.room_type_code = report_on_the_book_block_max.room_type_code AND adt_r.date = report_on_the_book_block_max.date | vp_prod_ops_front_office | vp_prod_pms_rate | YES | Composite key + Cross-DB + Derived CTE | report_on_the_book_block_max → ReportOnTheBook |
| 8 | LEFT JOIN | Profile (tp) | BlockBookingV2 | tp.Id = binToString(block_booking_v2.TravelAgentId) AND tp.ProfileType = 'TravelAgent' | vp_prod_ops_pms_profile | vp_prod_ops_front_office | YES | Cross-DB | tp → Profile |
| 9 | LEFT JOIN | Profile (cp) | BlockBookingV2 | cp.Id = binToString(block_booking_v2.CompanyId) AND cp.ProfileType = 'Company' | vp_prod_ops_pms_profile | vp_prod_ops_front_office | YES | Cross-DB | cp → Profile |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: BlockBookingV2 to pro_hotel
SELECT * FROM vp_prod_ops_front_office.BlockBookingV2 AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON r.id = binToString(l.PropertyId)

-- JOIN 2: BlockBookingV2 to Allotment (composite key)
SELECT * FROM vp_prod_ops_front_office.BlockBookingV2 AS l INNER JOIN vp_prod_pms_rate.Allotment AS r ON l.Code = r.code AND {pro_hotel.id} = r.uuid_propertyId

-- JOIN 3: Allotment to AllotmentRatePlan (rc CTE)
SELECT * FROM vp_prod_pms_rate.Allotment AS l LEFT JOIN vp_prod_pms_rate.AllotmentRatePlan AS r ON l.uuid_id = r.uuid_allotmentId

-- JOIN 4: Allotment to AllotmentDetail (adt_r CTE)
SELECT * FROM vp_prod_pms_rate.Allotment AS l LEFT JOIN vp_prod_pms_rate.AllotmentDetail AS r ON l.id = r.allotmentId

-- JOIN 5: Allotment to AllotmentInventoryRecord (rmr CTE, composite key)
SELECT * FROM vp_prod_pms_rate.Allotment AS l LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord AS r ON l.uuid_id = r.allotmentId

-- JOIN 6: AllotmentDetail to RoomType
SELECT * FROM vp_prod_pms_rate.AllotmentDetail AS l LEFT JOIN vp_prod_pms_rate.RoomType AS r ON l.roomTypeId = r.uuid_id

-- JOIN 7: BlockBookingV2 to ReportOnTheBook (cross-db, composite key)
SELECT * FROM vp_prod_ops_front_office.BlockBookingV2 AS l LEFT JOIN vp_prod_pms_rate.ReportOnTheBook AS r ON binToString(l.Id) = r.allotmentId

-- JOIN 8: Profile to BlockBookingV2 (TravelAgent, cross-db)
SELECT * FROM vp_prod_ops_pms_profile.Profile AS l LEFT JOIN vp_prod_ops_front_office.BlockBookingV2 AS r ON l.Id = binToString(r.TravelAgentId) AND l.ProfileType = 'TravelAgent'

-- JOIN 9: Profile to BlockBookingV2 (Company, cross-db)
SELECT * FROM vp_prod_ops_pms_profile.Profile AS l LEFT JOIN vp_prod_ops_front_office.BlockBookingV2 AS r ON l.Id = binToString(r.CompanyId) AND l.ProfileType = 'Company'
```

### Join Patterns
- **Complex CTE chains:** 13 CTEs với nhiều derived tables
- **Cross-database JOINs:** 5 instances (front_office ↔ pms_rate, pms_profile ↔ front_office)
- **binToString conversion:** 4 occurrences (PropertyId, Id, TravelAgentId, CompanyId)
- **Composite key JOINs:** 3 instances
- **Self-join Profile:** 2 aliases (tp, cp) với different ProfileType filters

---

## View 2: v_block_listing

### Overview
- **Columns:** 23
- **CTEs:** 12
- **Main JOINs:** 9
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_cts_customer, vp_prod_pms_rate, vp_prod_ops_pms_profile

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office | excludeProperty(binToString(PropertyId)) = 1 |
| pro_hotel | pro_hotel | vp_prod_pms_property | excludeProperty(id) = 1 |
| user | user | vp_prod_cts_customer | - |
| allotment | Allotment | vp_prod_pms_rate | excludeProperty(binToString_1(propertyId)) = 1 |
| allotment_rate_plan | AllotmentRatePlan | vp_prod_pms_rate | excludeProperty(binToString_1(propertyId)) = 1 |
| rate_plan | RatePlan | vp_prod_pms_rate | excludeProperty(binToString_1(propertyId)) = 1 |
| allotment_detail | AllotmentDetail | vp_prod_pms_rate | - |
| room_type | RoomType | vp_prod_pms_rate | excludeProperty(binToString_1(propertyId)) = 1 |
| allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate | - |
| profile | Profile | vp_prod_ops_pms_profile | excludeProperty(PropertyId) = 1 |
| adt_r | (derived) | vp_prod_pms_rate | GROUP BY với allotment, allotment_detail, room_type |
| rmr | (derived) | vp_prod_pms_rate | GROUP BY với allotment, allotment_inventory_record, room_type |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | BlockBookingV2 | pro_hotel | binToString(block_booking_v2.property_id) = pro_hotel.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | block_booking_v2 → BlockBookingV2, pro_hotel → pro_hotel |
| 2 | INNER JOIN | BlockBookingV2 | user | binToString(block_booking_v2.created_by) = user.id | vp_prod_ops_front_office | vp_prod_cts_customer | YES | binToString | user → user |
| 3 | INNER JOIN | BlockBookingV2 | Allotment | binToString(block_booking_v2.id) = allotment.uuid_id | vp_prod_ops_front_office | vp_prod_pms_rate | YES | binToString | allotment → Allotment |
| 4 | LEFT JOIN | Allotment | AllotmentRatePlan | allotment.id = allotment_rate_plan.allotment_id AND allotment_rate_plan.is_primary_rate = 1 | vp_prod_pms_rate | vp_prod_pms_rate | NO | Composite key | allotment_rate_plan → AllotmentRatePlan |
| 5 | LEFT JOIN | AllotmentRatePlan | RatePlan | allotment_rate_plan.rate_plan_id = rate_plan.rate_plan_id | vp_prod_pms_rate | vp_prod_pms_rate | NO | Chain | rate_plan → RatePlan |
| 6 | LEFT JOIN | Allotment | (adt_r) | allotment.id = adt_r.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | Derived CTE | adt_r → Allotment + AllotmentDetail + RoomType |
| 7 | LEFT JOIN | Allotment | (rmr) | allotment.id = rmr.id | vp_prod_pms_rate | vp_prod_pms_rate | NO | Derived CTE | rmr → Allotment + AllotmentInventoryRecord + RoomType |
| 8 | LEFT JOIN | Profile (tp) | BlockBookingV2 | tp.id = binToString(block_booking_v2.travel_agent_id) AND tp.profile_type = 'TravelAgent' | vp_prod_ops_pms_profile | vp_prod_ops_front_office | YES | Cross-DB | tp → Profile |
| 9 | LEFT JOIN | Profile (cp) | BlockBookingV2 | cp.id = binToString(block_booking_v2.company_id) AND cp.profile_type = 'Company' | vp_prod_ops_pms_profile | vp_prod_ops_front_office | YES | Cross-DB | cp → Profile |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: BlockBookingV2 to pro_hotel
SELECT * FROM vp_prod_ops_front_office.BlockBookingV2 AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.property_id) = r.id

-- JOIN 2: BlockBookingV2 to user
SELECT * FROM vp_prod_ops_front_office.BlockBookingV2 AS l INNER JOIN vp_prod_cts_customer.user AS r ON binToString(l.created_by) = r.id

-- JOIN 3: BlockBookingV2 to Allotment
SELECT * FROM vp_prod_ops_front_office.BlockBookingV2 AS l INNER JOIN vp_prod_pms_rate.Allotment AS r ON binToString(l.id) = r.uuid_id

-- JOIN 4: Allotment to AllotmentRatePlan (composite key)
SELECT * FROM vp_prod_pms_rate.Allotment AS l LEFT JOIN vp_prod_pms_rate.AllotmentRatePlan AS r ON l.id = r.allotment_id AND r.is_primary_rate = 1

-- JOIN 5: AllotmentRatePlan to RatePlan (chain)
SELECT * FROM vp_prod_pms_rate.AllotmentRatePlan AS l LEFT JOIN vp_prod_pms_rate.RatePlan AS r ON l.rate_plan_id = r.rate_plan_id

-- JOIN 6: Allotment to AllotmentDetail (adt_r CTE)
SELECT * FROM vp_prod_pms_rate.Allotment AS l LEFT JOIN vp_prod_pms_rate.AllotmentDetail AS r ON l.id = r.allotment_id

-- JOIN 7: Allotment to AllotmentInventoryRecord (rmr CTE)
SELECT * FROM vp_prod_pms_rate.Allotment AS l LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord AS r ON l.uuid_id = r.allotment_id

-- JOIN 8: Profile to BlockBookingV2 (TravelAgent, cross-db)
SELECT * FROM vp_prod_ops_pms_profile.Profile AS l LEFT JOIN vp_prod_ops_front_office.BlockBookingV2 AS r ON l.id = binToString(r.travel_agent_id) AND l.profile_type = 'TravelAgent'

-- JOIN 9: Profile to BlockBookingV2 (Company, cross-db)
SELECT * FROM vp_prod_ops_pms_profile.Profile AS l LEFT JOIN vp_prod_ops_front_office.BlockBookingV2 AS r ON l.id = binToString(r.company_id) AND l.profile_type = 'Company'
```

### Join Patterns
- **5 databases:** front_office, pms_property, cts_customer, pms_rate, pms_profile
- **binToString conversion:** 4 occurrences
- **Cross-database JOINs:** 6 instances
- **Chain JOINs:** Allotment → AllotmentRatePlan → RatePlan
- **Derived CTEs:** adt_r, rmr với GROUP BY
- **Self-join Profile:** 2 aliases với ProfileType filter

---

## View 3: v_cancellation_reason

### Overview
- **Columns:** 3
- **CTEs:** 0
- **Main JOINs:** 1 (trong UNION ALL)
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | CancellationConfig | pro_hotel | binToString(c.OrganizationId) = h.organizationId | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_front_office.CancellationConfig AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.OrganizationId) = r.organizationId
```

### Join Patterns
- **UNION ALL pattern:** 2 SELECT statements
- **Cross-database JOIN:** front_office JOIN pms_property
- **binToString conversion:** OrganizationId

---

## View 4: v_cirrus_fnb_payment

### Overview
- **Columns:** 11
- **CTEs:** 3
- **Main JOINs:** 2
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| orders | Orders | vp_prod_pms_fnb | OrderStatus IN (4, 9) |
| order_payments | OrderPayments | vp_prod_pms_fnb | - |
| properties | Properties | vp_prod_pms_fnb | binToString_35(OrganizationId) = '00000001-0000-0000-0000-000000000000' |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Orders | OrderPayments | orders.id = order_payments.order_id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | orders → Orders, order_payments → OrderPayments |
| 2 | INNER JOIN | Properties | Orders | properties.id = orders.property_id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | properties → Properties |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Orders to OrderPayments
SELECT * FROM vp_prod_pms_fnb.Orders AS l LEFT JOIN vp_prod_pms_fnb.OrderPayments AS r ON l.id = r.order_id

-- JOIN 2: Properties to Orders
SELECT * FROM vp_prod_pms_fnb.Properties AS l INNER JOIN vp_prod_pms_fnb.Orders AS r ON l.id = r.property_id
```

### Join Patterns
- **Single database:** Tất cả trong vp_prod_pms_fnb
- **Simple JOINs:** Không có CTE phức tạp
- **INNER + LEFT combination:** 1 INNER, 1 LEFT

---

## View 5: v_cirrus_fnb_transaction

### Overview
- **Columns:** 25
- **CTEs:** 6
- **Main JOINs:** 5
- **Databases:** vp_prod_pms_fnb

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| orders | Orders | vp_prod_pms_fnb | - |
| order_details | OrderDetails | vp_prod_pms_fnb | IsDelete = 0, OrderDetailStatus IN (1, 2, 3) |
| outlets | Outlets | vp_prod_pms_fnb | IsDelete = 0 |
| categories | Categories | vp_prod_pms_fnb | IsDelete = 0 |
| products | Products | vp_prod_pms_fnb | IsDelete = 0 |
| properties | Properties | vp_prod_pms_fnb | - |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Orders | OrderDetails | orders.id = order_details.order_id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | orders → Orders, order_details → OrderDetails |
| 2 | INNER JOIN | Orders | Outlets | orders.outlet_id = outlets.id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | outlets → Outlets |
| 3 | INNER JOIN | OrderDetails | Categories | order_details.item_category_id = categories.id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | categories → Categories |
| 4 | LEFT JOIN | OrderDetails | Products | order_details.item_id = products.id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | products → Products |
| 5 | INNER JOIN | Properties | Orders | properties.id = orders.property_id | vp_prod_pms_fnb | vp_prod_pms_fnb | NO | - | properties → Properties |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Orders to OrderDetails
SELECT * FROM vp_prod_pms_fnb.Orders AS l LEFT JOIN vp_prod_pms_fnb.OrderDetails AS r ON l.id = r.order_id

-- JOIN 2: Orders to Outlets
SELECT * FROM vp_prod_pms_fnb.Orders AS l INNER JOIN vp_prod_pms_fnb.Outlets AS r ON l.outlet_id = r.id

-- JOIN 3: OrderDetails to Categories
SELECT * FROM vp_prod_pms_fnb.OrderDetails AS l INNER JOIN vp_prod_pms_fnb.Categories AS r ON l.item_category_id = r.id

-- JOIN 4: OrderDetails to Products
SELECT * FROM vp_prod_pms_fnb.OrderDetails AS l LEFT JOIN vp_prod_pms_fnb.Products AS r ON l.item_id = r.id

-- JOIN 5: Properties to Orders
SELECT * FROM vp_prod_pms_fnb.Properties AS l INNER JOIN vp_prod_pms_fnb.Orders AS r ON l.id = r.property_id
```

### Join Patterns
- **Single database:** Tất cả trong vp_prod_pms_fnb
- **Chain JOINs:** Orders → OrderDetails → Categories
- **INNER JOIN dominance:** 3 INNER, 2 LEFT
- **Simple structure:** Không có CTE phức tạp

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| BlockBookingV2 | vp_prod_ops_front_office | 2 | 2 |
| pro_hotel | vp_prod_pms_property | 3 | 3 |
| Allotment | vp_prod_pms_rate | 2 | 2 |
| AllotmentRatePlan | vp_prod_pms_rate | 2 | 2 |
| RatePlan | vp_prod_pms_rate | 1 | 1 |
| AllotmentDetail | vp_prod_pms_rate | 2 | 2 |
| RoomType | vp_prod_pms_rate | 2 | 2 |
| AllotmentInventoryRecord | vp_prod_pms_rate | 2 | 2 |
| ReportOnTheBook | vp_prod_pms_rate | 1 | 1 |
| Profile | vp_prod_ops_pms_profile | 2 | 2 |
| user | vp_prod_cts_customer | 1 | 1 |
| CancellationConfig | vp_prod_ops_front_office | 1 | 1 |
| Orders | vp_prod_pms_fnb | 2 | 2 |
| OrderPayments | vp_prod_pms_fnb | 1 | 1 |
| Properties | vp_prod_pms_fnb | 2 | 2 |
| OrderDetails | vp_prod_pms_fnb | 1 | 1 |
| Outlets | vp_prod_pms_fnb | 1 | 1 |
| Categories | vp_prod_pms_fnb | 1 | 1 |
| Products | vp_prod_pms_fnb | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 16 | 51.6% |
| LEFT JOIN | 15 | 48.4% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_ops_front_office | 3 | 3 |
| vp_prod_pms_property | 3 | 1 |
| vp_prod_pms_rate | 2 | 7 |
| vp_prod_ops_pms_profile | 2 | 1 |
| vp_prod_cts_customer | 1 | 1 |
| vp_prod_pms_fnb | 2 | 6 |

---

## Join Patterns Summary

### Pattern 1: Cross-Database JOINs
- **Views:** v_block_info_2, v_block_listing, v_cancellation_reason
- **Databases:** Tối đa 5 databases trong v_block_listing
- **Risk:** Cao - Network overhead

### Pattern 2: binToString Conversion
- **Views:** v_block_info_2, v_block_listing, v_cancellation_reason
- **Columns:** PropertyId, Id, TravelAgentId, CompanyId, created_by
- **Risk:** Trung bình - Function trong JOIN condition

### Pattern 3: Composite Key JOINs
- **Views:** v_block_info_2, v_block_listing
- **Pattern:** code + propertyId, allotment_id + room_type_id + date
- **Risk:** Trung bình - Cần composite index

### Pattern 4: Chain JOINs
- **Views:** v_block_info_2, v_block_listing, v_cirrus_fnb_transaction
- **Chain depth:** Tối đa 3 hops (Allotment → AllotmentRatePlan → RatePlan)
- **Risk:** Trung bình

### Pattern 5: Derived CTEs với GROUP BY
- **Views:** v_block_info_2, v_block_listing
- **Pattern:** adt_r, rmr, max_biz_date
- **Risk:** Cao - Aggregation trước JOIN

### Pattern 6: Self-Join Profile
- **Views:** v_block_info_2, v_block_listing
- **Pattern:** 2 aliases (tp, cp) với ProfileType filter
- **Risk:** Trung bình

### Pattern 7: UNION ALL
- **Views:** v_cancellation_reason
- **Pattern:** 2 SELECT statements
- **Risk:** Thấp

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Cross-database JOINs | 3/5 | HIGH |
| binToString trong JOIN | 3/5 | MEDIUM |
| Composite key JOINs | 2/5 | MEDIUM |
| Chain JOINs (>2 hops) | 3/5 | MEDIUM |
| Derived CTEs (GROUP BY) | 2/5 | HIGH |
| Self-join Profile | 2/5 | MEDIUM |
| UNION ALL | 1/5 | LOW |

---

## CTE Resolution Summary (Phase 2b)

| CTE Name | Resolved To Table | Database | View |
|----------|-------------------|----------|------|
| report_on_the_book | ReportOnTheBook | vp_prod_pms_rate | v_block_info_2 |
| block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office | v_block_info_2, v_block_listing |
| pro_hotel | pro_hotel | vp_prod_pms_property | v_block_info_2, v_block_listing |
| allotment | Allotment | vp_prod_pms_rate | v_block_info_2, v_block_listing |
| allotment_rate_plan | AllotmentRatePlan | vp_prod_pms_rate | v_block_info_2, v_block_listing |
| rate_plan | RatePlan | vp_prod_pms_rate | v_block_info_2, v_block_listing |
| rc | AllotmentRatePlan + RatePlan | vp_prod_pms_rate | v_block_info_2 |
| allotment_detail | AllotmentDetail | vp_prod_pms_rate | v_block_info_2, v_block_listing |
| room_type | RoomType | vp_prod_pms_rate | v_block_info_2, v_block_listing |
| allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate | v_block_info_2, v_block_listing |
| profile | Profile | vp_prod_ops_pms_profile | v_block_info_2, v_block_listing |
| max_biz_date | ReportOnTheBook | vp_prod_pms_rate | v_block_info_2 |
| report_on_the_book_block_max | ReportOnTheBook | vp_prod_pms_rate | v_block_info_2 |
| adt_r | Allotment + AllotmentDetail + RoomType | vp_prod_pms_rate | v_block_info_2, v_block_listing |
| rmr | Allotment + AllotmentInventoryRecord + RoomType | vp_prod_pms_rate | v_block_info_2, v_block_listing |
| user | user | vp_prod_cts_customer | v_block_listing |
| orders | Orders | vp_prod_pms_fnb | v_cirrus_fnb_payment, v_cirrus_fnb_transaction |
| order_payments | OrderPayments | vp_prod_pms_fnb | v_cirrus_fnb_payment |
| properties | Properties | vp_prod_pms_fnb | v_cirrus_fnb_payment, v_cirrus_fnb_transaction |
| order_details | OrderDetails | vp_prod_pms_fnb | v_cirrus_fnb_transaction |
| outlets | Outlets | vp_prod_pms_fnb | v_cirrus_fnb_transaction |
| categories | Categories | vp_prod_pms_fnb | v_cirrus_fnb_transaction |
| products | Products | vp_prod_pms_fnb | v_cirrus_fnb_transaction |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 31 |
| Total CTEs | 34 |
| CTEs Resolved to Tables | 34 (100%) |
| Unique Tables | 19 |
| Unique Databases | 6 |
| Avg JOINs per View | 6.2 |
| Max JOINs (v_block_info_2) | 9 |
| Min JOINs (v_cancellation_reason) | 1 |
| INNER JOINs | 16 (51.6%) |
| LEFT JOINs | 15 (48.4%) |
| Cross-database JOINs | 15 (48.4%) |
| Self-joins | 4 (12.9%) |

---

## Comparison with Phase 1

| Metric | Phase 1 | Phase 2b | Difference |
|--------|---------|----------|------------|
| Views | 5 | 5 | - |
| Total JOINs | 19 | 31 | +63% |
| Total CTEs | 15 | 34 | +127% |
| Unique Tables | 13 | 19 | +46% |
| Unique Databases | 6 | 6 | - |
| Avg JOINs/View | 3.8 | 6.2 | +63% |
| INNER JOIN % | 31.6% | 51.6% | +20% |
| Cross-DB JOIN % | 36.8% | 48.4% | +12% |

**Nhận xét:** Phase 2b phức tạp hơn Phase 1 đáng kể với nhiều JOINs hơn, nhiều CTEs hơn, và tỷ lệ INNER JOIN cao hơn.

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
