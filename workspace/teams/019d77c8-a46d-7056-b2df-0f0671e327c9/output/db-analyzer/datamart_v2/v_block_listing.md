# View: v_block_listing

## DDL

```sql
CREATE VIEW datamart_v2.v_block_listing UUID '8fe40abc-6f8e-48dc-86ad-0eb6e4572f48'
AS WITH
    block_booking_v2 AS (SELECT ... FROM vp_prod_ops_front_office.BlockBookingV2 WHERE excludeProperty(binToString(PropertyId)) = 1),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1),
    user AS (SELECT id, getFullName(lastname, firstname) AS full_name FROM vp_prod_cts_customer.user),
    allotment AS (SELECT ... FROM vp_prod_pms_rate.Allotment WHERE excludeProperty(binToString_1(propertyId)) = 1),
    allotment_rate_plan AS (SELECT ... FROM vp_prod_pms_rate.AllotmentRatePlan WHERE excludeProperty(binToString_1(propertyId)) = 1),
    rate_plan AS (SELECT ... FROM vp_prod_pms_rate.RatePlan WHERE excludeProperty(binToString_1(propertyId)) = 1),
    allotment_detail AS (SELECT ... FROM vp_prod_pms_rate.AllotmentDetail),
    room_type AS (SELECT ... FROM vp_prod_pms_rate.RoomType WHERE excludeProperty(binToString_1(propertyId)) = 1),
    allotment_inventory_record AS (SELECT ... FROM vp_prod_pms_rate.AllotmentInventoryRecord),
    profile AS (SELECT ... FROM vp_prod_ops_pms_profile.Profile WHERE excludeProperty(PropertyId) = 1),
    adt_r AS (SELECT allotment.id, sum(allotment_detail.max_num_of_room) AS room FROM allotment INNER JOIN allotment_detail ... INNER JOIN room_type ... WHERE allotment.allotment_type = 2 GROUP BY allotment.id),
    rmr AS (SELECT allotment.id, sum(allotment_inventory_record.quantity) AS pickup_room FROM allotment INNER JOIN allotment_inventory_record ... INNER JOIN room_type ... WHERE allotment.allotment_type = 2 GROUP BY allotment.id)
SELECT ...
FROM block_booking_v2
INNER JOIN pro_hotel ON binToString(block_booking_v2.property_id) = pro_hotel.id
INNER JOIN user ON binToString(block_booking_v2.created_by) = user.id
INNER JOIN allotment ON binToString(block_booking_v2.id) = allotment.uuid_id
LEFT JOIN allotment_rate_plan ON (allotment.id = allotment_rate_plan.allotment_id) AND (allotment_rate_plan.is_primary_rate = 1)
LEFT JOIN rate_plan ON allotment_rate_plan.rate_plan_id = rate_plan.rate_plan_id
LEFT JOIN adt_r ON allotment.id = adt_r.id
LEFT JOIN rmr ON allotment.id = rmr.id
LEFT JOIN profile AS tp ON (tp.profile_type = 'TravelAgent') AND (tp.id = binToString(block_booking_v2.travel_agent_id))
LEFT JOIN profile AS cp ON (cp.profile_type = 'Company') AND (cp.id = binToString(block_booking_v2.company_id))
```

## CTE Analysis

- **CTEs:** 12 (trong đó 2 là aggregated CTEs: adt_r, rmr)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty(id) = 1 |
| 3 | user | user | vp_prod_cts_customer | Computed: getFullName(lastname, firstname) |
| 4 | allotment | Allotment | vp_prod_pms_rate | Filter: excludeProperty(binToString_1(propertyId)) = 1 |
| 5 | allotment_rate_plan | AllotmentRatePlan | vp_prod_pms_rate | Filter: excludeProperty(binToString_1(propertyId)) = 1 |
| 6 | rate_plan | RatePlan | vp_prod_pms_rate | Filter: excludeProperty(binToString_1(propertyId)) = 1 |
| 7 | allotment_detail | AllotmentDetail | vp_prod_pms_rate | |
| 8 | room_type | RoomType | vp_prod_pms_rate | Filter: excludeProperty(binToString_1(propertyId)) = 1 |
| 9 | allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate | |
| 10 | profile | Profile | vp_prod_ops_pms_profile | Filter: excludeProperty(PropertyId) = 1 |
| 11 | adt_r | allotment + allotment_detail + room_type | vp_prod_pms_rate | Aggregated: sum(max_num_of_room) GROUP BY id |
| 12 | rmr | allotment + allotment_inventory_record + room_type | vp_prod_pms_rate | Aggregated: sum(quantity) GROUP BY id |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| block_booking_v2 | vp_prod_ops_front_office | BlockBookingV2 |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| user | vp_prod_cts_customer | user |
| allotment | vp_prod_pms_rate | Allotment |
| allotment_rate_plan | vp_prod_pms_rate | AllotmentRatePlan |
| rate_plan | vp_prod_pms_rate | RatePlan |
| adt_r | vp_prod_pms_rate | Allotment, AllotmentDetail, RoomType |
| rmr | vp_prod_pms_rate | Allotment, AllotmentInventoryRecord, RoomType |
| profile (tp, cp) | vp_prod_ops_pms_profile | Profile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | block_booking_v2 | pro_hotel | INNER | binToString(block_booking_v2.property_id) = pro_hotel.id | YES |
| 2 | block_booking_v2 | user | INNER | binToString(block_booking_v2.created_by) = user.id | YES |
| 3 | block_booking_v2 | allotment | INNER | binToString(block_booking_v2.id) = allotment.uuid_id | YES |
| 4 | allotment | allotment_rate_plan | LEFT | allotment.id = allotment_rate_plan.allotment_id AND allotment_rate_plan.is_primary_rate = 1 | NO |
| 5 | allotment_rate_plan | rate_plan | LEFT | allotment_rate_plan.rate_plan_id = rate_plan.rate_plan_id | NO |
| 6 | allotment | adt_r (CTE) | LEFT | allotment.id = adt_r.id | NO |
| 7 | allotment | rmr (CTE) | LEFT | allotment.id = rmr.id | NO |
| 8 | block_booking_v2 | profile (tp - TravelAgent) | LEFT | tp.profile_type = 'TravelAgent' AND tp.id = binToString(block_booking_v2.travel_agent_id) | YES |
| 9 | block_booking_v2 | profile (cp - Company) | LEFT | cp.profile_type = 'Company' AND cp.id = binToString(block_booking_v2.company_id) | YES |

## Join Patterns

- **Total Main Query JOINs:** 9
- **INNER:** 3
- **LEFT:** 6
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 4 (JOINs 1, 2, 3, 8, 9)
- **Max Chain Depth:** 3 (block_booking_v2 → allotment → adt_r/rmr)

## Special Patterns

- **Aggregated CTEs:** adt_r (sum max_num_of_room), rmr (sum quantity)
- **binToString():** 4 JOINs sử dụng binToString() (JOINs 1, 2, 3, 8, 9)
- **excludeProperty():** Nhiều CTEs có filter excludeProperty()
- **getFullName():** CTE user sử dụng getFullName(lastname, firstname)
- **Self-JOIN (multi-alias):** profile CTE dùng 2 lần (tp, cp)
- **Multi-Database:** 5 databases involved (vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_cts_customer, vp_prod_pms_rate, vp_prod_ops_pms_profile)
- **Chain + Star Hybrid:** block_booking_v2 → pro_hotel, user, allotment, profile(tp), profile(cp); allotment → adt_r, rmr, allotment_rate_plan → rate_plan

## Validation Queries

```sql
-- JOIN 1: block_booking_v2 INNER JOIN pro_hotel
SELECT bb.PropertyId, h.id FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_property.pro_hotel h ON binToString(bb.PropertyId) = h.id LIMIT 100;

-- JOIN 2: block_booking_v2 INNER JOIN user
SELECT bb.CreatedBy, u.id FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_cts_customer.user u ON binToString(bb.CreatedBy) = u.id LIMIT 100;

-- JOIN 3: block_booking_v2 INNER JOIN allotment
SELECT bb.Id, a.uuid_id FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_rate.Allotment a ON binToString(bb.Id) = a.uuid_id LIMIT 100;

-- JOIN 4: allotment LEFT JOIN allotment_rate_plan
SELECT a.id, arp.allotmentId FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentRatePlan arp ON a.id = arp.allotment_id AND arp.is_primary_rate = 1 LIMIT 100;

-- JOIN 5: allotment_rate_plan LEFT JOIN rate_plan
SELECT arp.ratePlanId, rp.ratePlanId FROM vp_prod_pms_rate.AllotmentRatePlan arp LEFT JOIN vp_prod_pms_rate.RatePlan rp ON arp.ratePlanId = rp.ratePlanId LIMIT 100;

-- JOIN 6: allotment LEFT JOIN adt_r (via allotment_detail + room_type)
SELECT a.id, ad.allotmentId FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotment_id LEFT JOIN vp_prod_pms_rate.RoomType rt ON ad.room_type_id = rt.id AND rt.is_pseudo = 0 WHERE a.allotment_type = 2 LIMIT 100;

-- JOIN 7: allotment LEFT JOIN rmr (via allotment_inventory_record + room_type)
SELECT a.uuid_id, air.allotment_id FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord air ON a.uuid_id = air.allotment_id LEFT JOIN vp_prod_pms_rate.RoomType rt ON air.room_type_id = rt.uuid_id AND rt.is_pseudo = 0 WHERE a.allotment_type = 2 LIMIT 100;

-- JOIN 8: block_booking_v2 LEFT JOIN profile (TravelAgent)
SELECT bb.TravelAgentId, p.Id FROM vp_prod_ops_front_office.BlockBookingV2 bb LEFT JOIN vp_prod_ops_pms_profile.Profile p ON p.ProfileType = 'TravelAgent' AND p.Id = binToString(bb.TravelAgentId) LIMIT 100;

-- JOIN 9: block_booking_v2 LEFT JOIN profile (Company)
SELECT bb.CompanyId, p.Id FROM vp_prod_ops_front_office.BlockBookingV2 bb LEFT JOIN vp_prod_ops_pms_profile.Profile p ON p.ProfileType = 'Company' AND p.Id = binToString(bb.CompanyId) LIMIT 100;
```
