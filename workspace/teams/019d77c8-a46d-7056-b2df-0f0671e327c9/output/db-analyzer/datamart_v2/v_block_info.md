# View: v_block_info

## DDL

```sql
CREATE VIEW datamart_v2.v_block_info UUID '65862b34-2c6a-4792-8308-f7a7a3c986f9'
AS WITH
    report_on_the_book AS (SELECT ... FROM vp_prod_pms_rate.ReportOnTheBook),
    block_booking_v2 AS (SELECT ... FROM vp_prod_ops_front_office.BlockBookingV2),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel),
    allotment AS (SELECT ... FROM vp_prod_pms_rate.Allotment),
    allotment_rate_plan AS (SELECT ... FROM vp_prod_pms_rate.AllotmentRatePlan),
    rate_plan AS (SELECT ... FROM vp_prod_pms_rate.RatePlan),
    allotment_detail AS (SELECT ... FROM vp_prod_pms_rate.AllotmentDetail),
    room_type AS (SELECT ... FROM vp_prod_pms_rate.RoomType),
    allotment_inventory_record AS (SELECT ... FROM vp_prod_pms_rate.AllotmentInventoryRecord),
    profile AS (SELECT ... FROM vp_prod_ops_pms_profile.Profile),
    max_biz_date AS (SELECT ... FROM report_on_the_book WHERE allotment_type = 2 GROUP BY ...),
    report_on_the_book_block_max AS (SELECT ... FROM report_on_the_book INNER JOIN max_biz_date ...),
    rc AS (SELECT ... FROM allotment_rate_plan INNER JOIN rate_plan ... WHERE is_primary_rate = 1),
    adt_r AS (SELECT ... FROM allotment INNER JOIN allotment_detail ... INNER JOIN room_type ... WHERE allotment_type = 2 GROUP BY ...),
    rmr AS (SELECT ... FROM allotment INNER JOIN allotment_inventory_record ... INNER JOIN room_type ... WHERE allotment_type = 2 GROUP BY ...)
SELECT ...
FROM block_booking_v2
INNER JOIN pro_hotel ON binToString(block_booking_v2.property_id) = pro_hotel.id
INNER JOIN allotment ON binToString(block_booking_v2.id) = allotment.uuid_id
LEFT JOIN rc ON allotment.id = rc.allotment_id
LEFT JOIN adt_r ON allotment.id = adt_r.id
LEFT JOIN rmr ON (allotment.id = rmr.id) AND (adt_r.room_type_code = rmr.room_type_code) AND (adt_r.date = rmr.date)
LEFT JOIN report_on_the_book_block_max ON (binToString(block_booking_v2.id) = report_on_the_book_block_max.allotment_id) AND (adt_r.room_type_code = report_on_the_book_block_max.room_type_code) AND (adt_r.date = report_on_the_book_block_max.date)
LEFT JOIN profile AS tp ON (tp.profile_type = 'TravelAgent') AND (tp.id = binToString(block_booking_v2.travel_agent_id))
LEFT JOIN profile AS cp ON (cp.profile_type = 'Company') AND (cp.id = binToString(block_booking_v2.company_id))
```

## CTE Analysis

- **CTEs:** 15

| # | CTE Name | Source | Base Table | Database | Notes |
|---|----------|--------|-----------|----------|-------|
| 1 | report_on_the_book | `vp_prod_pms_rate.ReportOnTheBook` | ReportOnTheBook | vp_prod_pms_rate | |
| 2 | block_booking_v2 | `vp_prod_ops_front_office.BlockBookingV2` | BlockBookingV2 | vp_prod_ops_front_office | |
| 3 | pro_hotel | `vp_prod_pms_property.pro_hotel` | pro_hotel | vp_prod_pms_property | |
| 4 | allotment | `vp_prod_pms_rate.Allotment` | Allotment | vp_prod_pms_rate | |
| 5 | allotment_rate_plan | `vp_prod_pms_rate.AllotmentRatePlan` | AllotmentRatePlan | vp_prod_pms_rate | |
| 6 | rate_plan | `vp_prod_pms_rate.RatePlan` | RatePlan | vp_prod_pms_rate | |
| 7 | allotment_detail | `vp_prod_pms_rate.AllotmentDetail` | AllotmentDetail | vp_prod_pms_rate | |
| 8 | room_type | `vp_prod_pms_rate.RoomType` | RoomType | vp_prod_pms_rate | |
| 9 | allotment_inventory_record | `vp_prod_pms_rate.AllotmentInventoryRecord` | AllotmentInventoryRecord | vp_prod_pms_rate | |
| 10 | profile | `vp_prod_ops_pms_profile.Profile` | Profile | vp_prod_ops_pms_profile | Computed: full_name via getFullName() |
| 11 | max_biz_date | report_on_the_book CTE | ReportOnTheBook | vp_prod_pms_rate | Aggregated: max(biz_date) GROUP BY |
| 12 | report_on_the_book_block_max | report_on_the_book + max_biz_date | ReportOnTheBook | vp_prod_pms_rate | INNER JOIN on CTE, computed rates |
| 13 | rc | allotment_rate_plan + rate_plan | AllotmentRatePlan, RatePlan | vp_prod_pms_rate | INNER JOIN, filter is_primary_rate=1 |
| 14 | adt_r | allotment + allotment_detail + room_type | Allotment, AllotmentDetail, RoomType | vp_prod_pms_rate | Aggregated: sum(maxNumOfRoom), sum(originalMaxNumOfRoom), filter allotment_type=2 |
| 15 | rmr | allotment + allotment_inventory_record + room_type | Allotment, AllotmentInventoryRecord, RoomType | vp_prod_pms_rate | Aggregated: sum(quantity), filter allotment_type=2 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| block_booking_v2 | vp_prod_ops_front_office | BlockBookingV2 |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| allotment | vp_prod_pms_rate | Allotment |
| rc (allotment_rate_plan + rate_plan) | vp_prod_pms_rate | AllotmentRatePlan, RatePlan |
| adt_r (allotment + allotment_detail + room_type) | vp_prod_pms_rate | Allotment, AllotmentDetail, RoomType |
| rmr (allotment + allotment_inventory_record + room_type) | vp_prod_pms_rate | Allotment, AllotmentInventoryRecord, RoomType |
| report_on_the_book_block_max | vp_prod_pms_rate | ReportOnTheBook |
| profile (tp, cp) | vp_prod_ops_pms_profile | Profile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | BlockBookingV2 | pro_hotel | INNER | binToString(block_booking_v2.property_id) = pro_hotel.id | YES |
| 2 | BlockBookingV2 | Allotment | INNER | binToString(block_booking_v2.id) = allotment.uuid_id | YES |
| 3 | Allotment | rc (CTE) | LEFT | allotment.id = rc.allotment_id | NO |
| 4 | Allotment | adt_r (CTE) | LEFT | allotment.id = adt_r.id | NO |
| 5 | Allotment + adt_r | rmr (CTE) | LEFT | allotment.id = rmr.id AND adt_r.room_type_code = rmr.room_type_code AND adt_r.date = rmr.date | NO |
| 6 | BlockBookingV2 + adt_r | report_on_the_book_block_max (CTE) | LEFT | binToString(block_booking_v2.id) = report_on_the_book_block_max.allotment_id AND adt_r.room_type_code = report_on_the_book_block_max.room_type_code AND adt_r.date = report_on_the_book_block_max.date | YES |
| 7 | BlockBookingV2 | Profile (tp - TravelAgent) | LEFT | tp.profile_type = 'TravelAgent' AND tp.id = binToString(block_booking_v2.travel_agent_id) | YES |
| 8 | BlockBookingV2 | Profile (cp - Company) | LEFT | cp.profile_type = 'Company' AND cp.id = binToString(block_booking_v2.company_id) | YES |

## Join Patterns

- **Total Main Query JOINs:** 8
- **INNER:** 2
- **LEFT:** 6
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 4 (JOINs 1, 2, 6, 7, 8)
- **Max Chain Depth:** 3 (BlockBookingV2 → allotment → adt_r/rmr)

## Special Patterns

- **Composite Key JOINs:** JOINs 5, 6 sử dụng 3-column conditions
- **binToString():** 4 JOINs sử dụng binToString() (JOINs 1, 2, 6, 7, 8)
- **Aggregated CTEs:** adt_r, rmr, report_on_the_book_block_max, rc, max_biz_date — tất cả đều là aggregated/derived CTEs
- **Self-JOIN (multi-alias):** profile CTE được dùng 2 lần (tp cho TravelAgent, cp cho Company)
- **Multi-Database:** 4 databases involved: vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_pms_rate, vp_prod_ops_pms_profile
- **Star + Chain Hybrid:**
  - Star: BlockBookingV2 JOIN pro_hotel, allotment, profile(tp), profile(cp)
  - Chain: BlockBookingV2 → allotment → adt_r/rmr

## Column Mapping

| View Column | Source Expression |
|-------------|------------------|
| id | binToString(block_booking_v2.id) |
| property | pro_hotel.code |
| block_code | block_booking_v2.code |
| block_name | block_booking_v2.name |
| rate_code | rc.rate_code |
| agent_name | tp.full_name |
| agent_code | tp.profile_no |
| company_name | coalesce(cp.full_name, '') |
| company_code | cp.profile_no |
| start_date | block_booking_v2.from_date |
| end_date | block_booking_v2.to_date |
| market | block_booking_v2.market_code |
| source | block_booking_v2.source_code |
| block_status | block_booking_v2.status |
| allotment_date | toDate(adt_r.date) |
| room_type | adt_r.room_type_code |
| original | coalesce(adt_r.original_room, 0) |
| current | multiIf(...) — coalesce(adt_r.room, 0) |
| pickup | multiIf(...) — coalesce(rmr.pickup_room, 0) |
| available | multiIf(...) — adt_r.room - rmr.pickup_room |
| rate1 | coalesce(report_on_the_book_block_max.rate1, 0) |
| rate2-4 | multiIf(...) — complex rate calculations |
| room_revenue | coalesce(report_on_the_book_block_max.room_rate_amount, 0) |
| total_revenue | coalesce(report_on_the_book_block_max.total_amount, 0) |
| property_id | pro_hotel.id |
| organization_id | pro_hotel.organization_id |
| processing_time | now('Asia/Bangkok') |

## Validation Queries

```sql
-- JOIN 1: BlockBookingV2 INNER JOIN pro_hotel
SELECT bb.Id, h.id FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_property.pro_hotel h ON h.id = binToString(bb.PropertyId) LIMIT 100;

-- JOIN 2: BlockBookingV2 INNER JOIN Allotment
SELECT bb.Id, a.uuid_id FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_rate.Allotment a ON binToString(bb.Id) = a.uuid_id LIMIT 100;

-- JOIN 3: Allotment LEFT JOIN rc (via allotment_rate_plan + rate_plan)
SELECT a.id, arp.allotmentId FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentRatePlan arp ON a.id = arp.allotmentId LEFT JOIN vp_prod_pms_rate.RatePlan rp ON arp.uuid_ratePlanId = rp.uuid_ratePlanId WHERE arp.isPrimaryRate = 1 LIMIT 100;

-- JOIN 4: Allotment LEFT JOIN adt_r (via allotment_detail + room_type)
SELECT a.id, ad.allotmentId FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId LEFT JOIN vp_prod_pms_rate.RoomType rt ON ad.roomTypeId = rt.id AND rt.isPseudo = 0 WHERE a.allotmentType = 2 LIMIT 100;

-- JOIN 5: Allotment + adt_r LEFT JOIN rmr (3-column composite key)
SELECT a.uuid_id, ad.uuid_roomTypeId, ad.date, air.allotmentId, air.roomTypeId, air.date FROM vp_prod_pms_rate.Allotment a INNER JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId INNER JOIN vp_prod_pms_rate.RoomType rt ON ad.roomTypeId = rt.id AND rt.isPseudo = 0 LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord air ON a.uuid_id = air.allotmentId AND ad.uuid_roomTypeId = air.roomTypeId AND ad.date = air.date WHERE a.allotmentType = 2 LIMIT 100;

-- JOIN 6: BlockBookingV2 + adt_r LEFT JOIN ReportOnTheBook (3-column composite key)
SELECT binToString(bb.Id) AS bb_id, ad.uuid_roomTypeId, ad.date, rotb.allotmentId, rotb.roomTypeCode, rotb.date FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_rate.Allotment a ON binToString(bb.Id) = a.uuid_id INNER JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId LEFT JOIN vp_prod_pms_rate.ReportOnTheBook rotb ON binToString(bb.Id) = rotb.allotmentId AND ad.uuid_roomTypeId = rotb.roomTypeId AND ad.date = rotb.date WHERE a.allotmentType = 2 LIMIT 100;

-- JOIN 7: BlockBookingV2 LEFT JOIN Profile (TravelAgent)
SELECT bb.TravelAgentId, p.Id FROM vp_prod_ops_front_office.BlockBookingV2 bb LEFT JOIN vp_prod_ops_pms_profile.Profile p ON p.ProfileType = 'TravelAgent' AND p.Id = binToString(bb.TravelAgentId) LIMIT 100;

-- JOIN 8: BlockBookingV2 LEFT JOIN Profile (Company)
SELECT bb.CompanyId, p.Id FROM vp_prod_ops_front_office.BlockBookingV2 bb LEFT JOIN vp_prod_ops_pms_profile.Profile p ON p.ProfileType = 'Company' AND p.Id = binToString(bb.CompanyId) LIMIT 100;
```
