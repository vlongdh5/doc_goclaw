# View: v_stg__group_pickup

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__group_pickup UUID 'cd481824-33db-4b53-a19d-0cea7ff4d2f2'
AS WITH
    calendar AS (SELECT arrayJoin(arrayMap(x -> (toDate('2024-01-01') + toIntervalDay(x)), range(0, dateDiff('day', toDate('2024-01-01'), today() + toIntervalDay(366)) + 1))) AS a_date),
    allotment AS (SELECT ... FROM vp_prod_pms_rate.Allotment INNER JOIN calendar ON calendar.a_date >= fromDate AND calendar.a_date <= toDate),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel),
    pro_room_type AS (SELECT ... FROM vp_prod_pms_property.pro_room_type),
    distribution_channel AS (SELECT ... FROM vp_prod_pms_rate.DistributionChannel),
    allotment_date_limit AS (SELECT ... FROM vp_prod_pms_rate.AllotmentDateLimit),
    allotment_group AS (SELECT ... FROM vp_prod_pms_rate.AllotmentGroup),
    allotment_group_date_limit AS (SELECT ... FROM vp_prod_pms_rate.AllotmentGroupDateLimit),
    market AS (SELECT ... FROM vp_prod_pms_rate.Market),
    source AS (SELECT ... FROM vp_prod_pms_rate.Source),
    allotment_rate_plan AS (SELECT ... FROM vp_prod_pms_rate.AllotmentRatePlan),
    rate_plan AS (SELECT ... FROM vp_prod_pms_rate.RatePlan),
    allotment_detail AS (SELECT ... FROM vp_prod_pms_rate.AllotmentDetail),
    room_type AS (SELECT ... FROM vp_prod_pms_rate.RoomType WHERE isPseudo = 0),
    allotment_group_detail AS (SELECT ... FROM vp_prod_pms_rate.AllotmentGroupDetail),
    property_capacity_detail AS (SELECT ... FROM vp_prod_pms_rate.PropertyCapacityDetail),
    allotment_inventory_record AS (SELECT ... FROM vp_prod_pms_rate.AllotmentInventoryRecord),
    profile AS (SELECT ... FROM vp_prod_ops_pms_profile.Profile),
    block_booking_v2 AS (SELECT ... FROM vp_prod_ops_front_office.BlockBookingV2),
    zone_filter AS (SELECT DISTINCT pro_hotel.code, pro_room_type.type_of_room AS zone FROM pro_hotel INNER JOIN pro_room_type ON pro_hotel.id = pro_room_type.hotel_id),
    ar AS (SELECT allotment_rate_plan.allotment_id, groupConcat(rate_plan.rate_code) FROM allotment_rate_plan INNER JOIN rate_plan ON rate_plan.rate_plan_id = allotment_rate_plan.rate_plan_id GROUP BY 1),
    adt AS (SELECT ... FROM allotment_detail INNER JOIN room_type ON room_type.id = allotment_detail.room_type_id INNER JOIN allotment ON allotment.id = allotment_detail.allotment_id WHERE date <= today()+366 AND is_pseudo=0 GROUP BY 1,2,3),
    rtlm AS (SELECT ... FROM room_type INNER JOIN calendar ON calendar.a_date <= today()+366 WHERE is_pseudo=0 GROUP BY 1,2,3),
    agdt AS (SELECT ... FROM allotment_group INNER JOIN calendar ON calendar.a_date >= from_date AND calendar.a_date <= to_date INNER JOIN room_type ON room_type.property_id = allotment_group.property_id LEFT JOIN allotment_group_detail ON ... GROUP BY 1,2,3,4),
    capa AS (SELECT ... FROM room_type LEFT JOIN property_capacity_detail ON property_capacity_detail.property_id = room_type.property_id WHERE is_pseudo=0 GROUP BY 1,2,3,4),
    zc AS (SELECT DISTINCT uuid_property_id, date, floor((sum_qty * capacity) / 100) AS zone_cap, is_villa FROM capa),
    air AS (SELECT ... FROM allotment_inventory_record INNER JOIN room_type ON allotment_inventory_record.room_type_id = room_type.uuid_id WHERE is_pseudo=0 GROUP BY 1,2,3 HAVING sum(quantity) > 0),
    bb AS (SELECT ... FROM block_booking_v2),
    pms AS (SELECT ... FROM bb LEFT JOIN profile AS ta ON bb.bin_travel_agent = ta.id AND ta.profile_type = 'TravelAgent' LEFT JOIN profile AS co ON bb.bin_company = co.id AND co.profile_type = 'Company')
SELECT ... FROM allotment
INNER JOIN pro_hotel ON allotment.uuid_property_id = pro_hotel.id
INNER JOIN calendar ON calendar.a_date >= allotment.from_date AND calendar.a_date <= multiIf(allotment.allotment_type IN (0,1), allotment.to_date, allotment.to_date - 1)
INNER JOIN zone_filter ON pro_hotel.code = zone_filter.code
LEFT JOIN distribution_channel ON distribution_channel.uuid_id = allotment.uuid_dc_id
LEFT JOIN ar ON ar.allotment_id = allotment.id
LEFT JOIN allotment_date_limit ON allotment_date_limit.allotment_id = allotment.id AND allotment_date_limit.date = calendar.a_date
LEFT JOIN adt ON adt.id = allotment.id AND adt.a_date = calendar.a_date
LEFT JOIN rtlm ON rtlm.uuid_property_id = allotment.uuid_property_id AND rtlm.a_date = calendar.a_date
LEFT JOIN allotment_group ON allotment_group.uuid_id = allotment.uuid_group_id
LEFT JOIN allotment_group_date_limit ON allotment_group_date_limit.allotment_group_id = allotment.uuid_group_id AND allotment_group_date_limit.date = calendar.a_date
LEFT JOIN agdt ON agdt.id = allotment.group_id AND agdt.a_date = calendar.a_date AND agdt.uuid_property_id = allotment.uuid_property_id
LEFT JOIN zc ON zc.date = calendar.a_date AND zc.uuid_property_id = allotment.uuid_property_id
LEFT JOIN air ON air.allotment_id = allotment.uuid_id AND air.date = calendar.a_date
LEFT JOIN market ON market.id = allotment.market
LEFT JOIN source ON source.id = allotment.source
LEFT JOIN pms ON allotment.uuid_id = pms.bb_id AND allotment.allotment_type = 2
WHERE pro_hotel.is_deleted = 0 AND calendar.a_date <= today()+366
GROUP BY 1..27
```

## CTE Analysis

- **CTEs:** 28

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | calendar | Generated (arrayJoin) | — | Date series: 2024-01-01 → today()+366 |
| 2 | allotment | Allotment + calendar | vp_prod_pms_rate | INNER JOIN calendar on date range |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 4 | pro_room_type | pro_room_type | vp_prod_pms_property | |
| 5 | distribution_channel | DistributionChannel | vp_prod_pms_rate | |
| 6 | allotment_date_limit | AllotmentDateLimit | vp_prod_pms_rate | |
| 7 | allotment_group | AllotmentGroup | vp_prod_pms_rate | |
| 8 | allotment_group_date_limit | AllotmentGroupDateLimit | vp_prod_pms_rate | |
| 9 | market | Market | vp_prod_pms_rate | |
| 10 | source | Source | vp_prod_pms_rate | |
| 11 | allotment_rate_plan | AllotmentRatePlan | vp_prod_pms_rate | |
| 12 | rate_plan | RatePlan | vp_prod_pms_rate | |
| 13 | allotment_detail | AllotmentDetail | vp_prod_pms_rate | |
| 14 | room_type | RoomType | vp_prod_pms_rate | Filter: isPseudo = 0 |
| 15 | allotment_group_detail | AllotmentGroupDetail | vp_prod_pms_rate | |
| 16 | property_capacity_detail | PropertyCapacityDetail | vp_prod_pms_rate | |
| 17 | allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate | |
| 18 | profile | Profile | vp_prod_ops_pms_profile | |
| 19 | block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office | |
| 20 | zone_filter | pro_hotel + pro_room_type | — | Derived: INNER JOIN on hotel_id |
| 21 | ar | allotment_rate_plan + rate_plan | — | Derived: INNER JOIN + groupConcat |
| 22 | adt | allotment_detail + room_type + allotment | — | Derived: 2 INNER JOINs + aggregation |
| 23 | rtlm | room_type + calendar | — | Derived: INNER JOIN + aggregation |
| 24 | agdt | allotment_group + calendar + room_type + allotment_group_detail | — | Derived: 2 INNER + 1 LEFT + aggregation |
| 25 | capa | room_type + property_capacity_detail | — | Derived: LEFT JOIN + aggregation |
| 26 | zc | capa (CTE 25) | — | Derived: DISTINCT with capacity calculation |
| 27 | air | allotment_inventory_record + room_type | — | Derived: INNER JOIN + aggregation + HAVING |
| 28 | bb, pms | block_booking_v2 + profile | — | Derived: 2 LEFT JOINs on profile (ta + co) |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| calendar | — | Generated (arrayJoin + dateDiff) |
| allotment, distribution_channel, allotment_date_limit, allotment_group, allotment_group_date_limit, market, source, allotment_rate_plan, rate_plan, allotment_detail, room_type, allotment_group_detail, property_capacity_detail, allotment_inventory_record | vp_prod_pms_rate | 13 tables |
| pro_hotel, pro_room_type | vp_prod_pms_property | 2 tables |
| profile | vp_prod_ops_pms_profile | 1 table |
| block_booking_v2 | vp_prod_ops_front_office | 1 table |

## All JOIN Operations (across CTEs + main query)

### CTE-level JOINs (13)
| # | Source | Target | Type | Condition | Cross-DB | Location |
|---|--------|--------|------|-----------|----------|----------|
| C1 | Allotment | calendar | INNER | calendar.a_date >= fromDate AND calendar.a_date <= toDate | NO | CTE allotment |
| C2 | pro_hotel | pro_room_type | INNER | pro_hotel.id = pro_room_type.hotel_id | NO | CTE zone_filter |
| C3 | allotment_rate_plan | rate_plan | INNER | rate_plan.rate_plan_id = allotment_rate_plan.rate_plan_id | NO | CTE ar |
| C4 | allotment_detail | room_type | INNER | room_type.id = allotment_detail.room_type_id | NO | CTE adt |
| C5 | allotment_detail | allotment | INNER | allotment.id = allotment_detail.allotment_id | NO | CTE adt |
| C6 | room_type | calendar | INNER | calendar.a_date <= today()+366 | NO | CTE rtlm |
| C7 | allotment_group | calendar | INNER | calendar.a_date >= from_date AND calendar.a_date <= to_date | NO | CTE agdt |
| C8 | allotment_group | room_type | INNER | room_type.property_id = allotment_group.property_id | NO | CTE agdt |
| C9 | allotment_group | allotment_group_detail | LEFT | allotment_group_detail.allotment_group_id = id AND room_type_id AND date | NO | CTE agdt |
| C10 | room_type | property_capacity_detail | LEFT | property_capacity_detail.property_id = room_type.property_id | NO | CTE capa |
| C11 | allotment_inventory_record | room_type | INNER | room_type.uuid_id = allotment_inventory_record.room_type_id | NO | CTE air |
| C12 | bb | profile (ta) | LEFT | bb.bin_travel_agent = ta.id AND ta.profile_type = 'TravelAgent' | YES | CTE pms |
| C13 | bb | profile (co) | LEFT | bb.bin_company = co.id AND co.profile_type = 'Company' | YES | CTE pms |

### Main Query JOINs (16)
| # | Source | Target | Type | Condition | Cross-DB |
|---|--------|--------|------|-----------|----------|
| M1 | allotment | pro_hotel | INNER | allotment.uuid_property_id = pro_hotel.id | YES (vp_prod_pms_rate → vp_prod_pms_property) |
| M2 | allotment | calendar | INNER | calendar.a_date >= from_date AND calendar.a_date <= multiIf(to_date, to_date-1) | NO |
| M3 | pro_hotel | zone_filter | INNER | pro_hotel.code = zone_filter.code | NO |
| M4 | allotment | distribution_channel | LEFT | distribution_channel.uuid_id = allotment.uuid_dc_id | NO |
| M5 | allotment | ar | LEFT | ar.allotment_id = allotment.id | NO |
| M6 | allotment | allotment_date_limit | LEFT | allotment_date_limit.allotment_id = id AND date = calendar.a_date | NO |
| M7 | allotment | adt | LEFT | adt.id = id AND adt.a_date = calendar.a_date | NO |
| M8 | allotment | rtlm | LEFT | rtlm.uuid_property_id = uuid_property_id AND rtlm.a_date = calendar.a_date | NO |
| M9 | allotment | allotment_group | LEFT | allotment_group.uuid_id = uuid_group_id | NO |
| M10 | allotment | allotment_group_date_limit | LEFT | allotment_group_date_limit.allotment_group_id = uuid_group_id AND date = calendar.a_date | NO |
| M11 | allotment | agdt | LEFT | agdt.id = group_id AND agdt.a_date = calendar.a_date AND agdt.uuid_property_id = uuid_property_id | NO |
| M12 | allotment | zc | LEFT | zc.date = calendar.a_date AND zc.uuid_property_id = uuid_property_id | NO |
| M13 | allotment | air | LEFT | air.allotment_id = uuid_id AND air.date = calendar.a_date | NO |
| M14 | allotment | market | LEFT | market.id = allotment.market | NO |
| M15 | allotment | source | LEFT | source.id = allotment.source | NO |
| M16 | allotment | pms | LEFT | allotment.uuid_id = pms.bb_id AND allotment.allotment_type = 2 | YES (vp_prod_pms_rate → vp_prod_ops_front_office via BlockBookingV2) |

## Join Patterns

- **Total JOINs:** 29 (13 CTE-level + 16 main query)
- **INNER:** 11
- **LEFT:** 18
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 3 (M1, M12, M13)
- **Max Chain Depth:** 7+ (calendar → allotment → main query → ar/adt/rtl/air/etc.)
- **Date-range JOINs:** C1, M2, C7 (calendar.a_date BETWEEN from_date AND to_date pattern)
- **Composite Key JOINs:** C9 (3-col), M6 (2-col), M7 (2-col), M8 (2-col), M10 (2-col), M11 (3-col), M12 (2-col), M13 (2-col), M16 (2-col)
- **Multi-Database:** 4 databases involved (vp_prod_pms_rate, vp_prod_pms_property, vp_prod_ops_pms_profile, vp_prod_ops_front_office)

## Special Patterns

- **Calendar generation:** arrayJoin(arrayMap(x -> toDate('2024-01-01') + x, range(dateDiff('2024-01-01', today()+366)))) — generates daily calendar from 2024-01-01 to ~1 year forward
- **Date-range expansion:** allotment CTE INNER JOINs calendar to explode each allotment into daily rows (from_date → to_date)
- **multiIf booking_status:** 7-way classification (ALLOTMENT, HARDBLOCK, WAITLIST, INQUIRY, TENTATIVE, DEFINITE, REFUSED, CANCELLED, ACTUAL)
- **multiIf agent_code:** Conditional on allotment_type — distribution_channel for types 0,1; pms.agent_code for type 2
- **Complex allotted calculation:** least() of 6 values with multiIf/coalesce for Hotel vs Villa zones
- **MD5 hashing:** Primary key via lower(hex(MD5(concat(pro_hotel.id, allotment_group.code/allotment.code, calendar.a_date))))
- **GROUP BY 27 columns:** Massive grouping in main query
- **Profile split pattern:** pms CTE LEFT JOINs profile twice (TravelAgent + Company) — same table, different profile types
- **Capacity calculation:** capa CTE computes zone_cap = floor((sum_qty * capacity) / 100)
- **Inventory aggregation:** air CTE aggregates allotment_inventory_record with HAVING quantity > 0
- **Rate plan aggregation:** ar CTE uses groupConcat for multiple rate codes per allotment
- **4-tier allotment hierarchy:** allotment → allotment_group → allotment_detail → allotment_inventory_record

## Validation Queries

```sql
-- M1: allotment INNER JOIN pro_hotel
SELECT a.uuid_propertyId, ph.id FROM vp_prod_pms_rate.Allotment a INNER JOIN vp_prod_pms_property.pro_hotel ph ON a.uuid_propertyId = ph.id LIMIT 100;

-- M2: allotment INNER JOIN calendar (date range) — structural validation
SELECT a.fromDate, a.toDate FROM vp_prod_pms_rate.Allotment a WHERE a.fromDate <= today() + toIntervalDay(366) LIMIT 100;

-- M3: pro_hotel INNER JOIN zone_filter (derived) — validated via underlying JOIN
SELECT ph.code, prt.typeOfRoom FROM vp_prod_pms_property.pro_hotel ph INNER JOIN vp_prod_pms_property.pro_room_type prt ON ph.id = prt.hotelId LIMIT 100;

-- M4: allotment LEFT JOIN distribution_channel
SELECT a.uuid_dcId, dc.uuid_id FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.DistributionChannel dc ON dc.uuid_id = a.uuid_dcId LIMIT 100;

-- M5: allotment LEFT JOIN ar (derived from allotment_rate_plan + rate_plan)
SELECT a.id, arp.allotmentId FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentRatePlan arp ON arp.allotmentId = a.id LIMIT 100;

-- M14: allotment LEFT JOIN market
SELECT a.market, m.id FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.Market m ON m.id = a.market LIMIT 100;

-- M15: allotment LEFT JOIN source
SELECT a.source, s.id FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.Source s ON s.id = a.source LIMIT 100;

-- M16: allotment LEFT JOIN pms (derived from BlockBookingV2 + Profile)
SELECT a.uuid_id, bbv2.Id FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_ops_front_office.BlockBookingV2 bbv2 ON bbv2.Id = a.uuid_id WHERE a.allotmentType = 2 LIMIT 100;

-- C12: bb LEFT JOIN profile (TravelAgent) — cross-DB
SELECT bbv2.TravelAgentId, p.Id FROM vp_prod_ops_front_office.BlockBookingV2 bbv2 LEFT JOIN vp_prod_ops_pms_profile.Profile p ON bbv2.TravelAgentId = p.Id WHERE p.ProfileType = 'TravelAgent' LIMIT 100;

-- C13: bb LEFT JOIN profile (Company) — cross-DB
SELECT bbv2.CompanyId, p.Id FROM vp_prod_ops_front_office.BlockBookingV2 bbv2 LEFT JOIN vp_prod_ops_pms_profile.Profile p ON bbv2.CompanyId = p.Id WHERE p.ProfileType = 'Company' LIMIT 100;
```
