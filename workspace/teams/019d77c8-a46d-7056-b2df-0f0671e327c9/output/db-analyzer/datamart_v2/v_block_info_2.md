# View: v_block_info_2

## DDL

```sql
CREATE VIEW datamart_v2.v_block_info_2 UUID 'f932c0b8-8411-4961-a9ac-9c509a413a5f'
AS WITH
    report_on_the_book AS (SELECT * FROM vp_prod_pms_rate.ReportOnTheBook WHERE allotmentType = 2),
    block_booking_v2 AS (SELECT * FROM vp_prod_ops_front_office.BlockBookingV2),
    pro_hotel AS (SELECT * FROM vp_prod_pms_property.pro_hotel),
    allotment AS (SELECT * FROM vp_prod_pms_rate.Allotment WHERE allotmentType = 2),
    allotment_rate_plan AS (SELECT * FROM vp_prod_pms_rate.AllotmentRatePlan),
    rate_plan AS (SELECT * FROM vp_prod_pms_rate.RatePlan),
    rc AS (SELECT allotment_rate_plan.uuid_allotmentId AS allotment_id, rate_plan.rateCode AS rate_code FROM allotment_rate_plan INNER JOIN rate_plan ON allotment_rate_plan.uuid_ratePlanId = rate_plan.uuid_ratePlanId WHERE allotment_rate_plan.isPrimaryRate = 1),
    allotment_detail AS (SELECT * FROM vp_prod_pms_rate.AllotmentDetail),
    room_type AS (SELECT * FROM vp_prod_pms_rate.RoomType),
    allotment_inventory_record AS (SELECT * FROM vp_prod_pms_rate.AllotmentInventoryRecord),
    profile AS (SELECT *, trimBoth(concat(coalesce(LastName, ''), ' ', coalesce(FirstName, ''))) AS full_name FROM vp_prod_ops_pms_profile.Profile),
    max_biz_date AS (SELECT allotmentId, date, max(bizDate) AS max_biz_date FROM report_on_the_book GROUP BY 1, 2),
    report_on_the_book_block_max AS (SELECT ... FROM report_on_the_book INNER JOIN max_biz_date ...),
    adt_r AS (SELECT ... FROM allotment INNER JOIN allotment_detail ... INNER JOIN room_type ... GROUP BY ...),
    rmr AS (SELECT ... FROM allotment INNER JOIN allotment_inventory_record ... INNER JOIN room_type ... GROUP BY ...)
SELECT DISTINCT ...
FROM block_booking_v2
INNER JOIN pro_hotel ON pro_hotel.id = binToString(block_booking_v2.PropertyId)
INNER JOIN allotment ON (block_booking_v2.Code = allotment.code) AND (pro_hotel.id = allotment.uuid_propertyId)
LEFT JOIN rc ON allotment.uuid_id = rc.allotment_id
LEFT JOIN adt_r ON allotment.id = adt_r.id
LEFT JOIN rmr ON (allotment.id = rmr.id) AND (adt_r.room_type_id = rmr.room_type_id) AND (adt_r.date = rmr.date)
LEFT JOIN room_type ON adt_r.room_type_id = room_type.uuid_id
LEFT JOIN report_on_the_book_block_max ON (binToString(block_booking_v2.Id) = report_on_the_book_block_max.allotment_id) AND (adt_r.room_type_code = report_on_the_book_block_max.room_type_code) AND (adt_r.date = report_on_the_book_block_max.date)
LEFT JOIN profile AS tp ON (tp.ProfileType = 'TravelAgent') AND (tp.Id = binToString(block_booking_v2.TravelAgentId))
LEFT JOIN profile AS cp ON (cp.ProfileType = 'Company') AND (cp.Id = binToString(block_booking_v2.CompanyId))
```

## CTE Analysis

- **CTEs:** 15 (trong đó 5 là aggregated/derived CTEs: rc, max_biz_date, report_on_the_book_block_max, adt_r, rmr)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | report_on_the_book | ReportOnTheBook | vp_prod_pms_rate | Filter: allotmentType=2 |
| 2 | block_booking_v2 | BlockBookingV2 | vp_prod_ops_front_office | |
| 3 | pro_hotel | pro_hotel | vp_prod_pms_property | |
| 4 | allotment | Allotment | vp_prod_pms_rate | Filter: allotmentType=2 |
| 5 | allotment_rate_plan | AllotmentRatePlan | vp_prod_pms_rate | |
| 6 | rate_plan | RatePlan | vp_prod_pms_rate | |
| 7 | rc | AllotmentRatePlan + RatePlan | vp_prod_pms_rate | INNER JOIN, filter isPrimaryRate=1 |
| 8 | allotment_detail | AllotmentDetail | vp_prod_pms_rate | |
| 9 | room_type | RoomType | vp_prod_pms_rate | |
| 10 | allotment_inventory_record | AllotmentInventoryRecord | vp_prod_pms_rate | |
| 11 | profile | Profile | vp_prod_ops_pms_profile | Computed: full_name |
| 12 | max_biz_date | report_on_the_book CTE | vp_prod_pms_rate | Aggregated: max(bizDate) GROUP BY |
| 13 | report_on_the_book_block_max | report_on_the_book + max_biz_date | vp_prod_pms_rate | INNER JOIN on CTE |
| 14 | adt_r | allotment + allotment_detail + room_type | vp_prod_pms_rate | Aggregated: sum(maxNumOfRoom), sum(originalMaxNumOfRoom) |
| 15 | rmr | allotment + allotment_inventory_record + room_type | vp_prod_pms_rate | Aggregated: sum(quantity) |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| block_booking_v2 | vp_prod_ops_front_office | BlockBookingV2 |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| allotment | vp_prod_pms_rate | Allotment |
| rc | vp_prod_pms_rate | AllotmentRatePlan, RatePlan |
| adt_r | vp_prod_pms_rate | Allotment, AllotmentDetail, RoomType |
| rmr | vp_prod_pms_rate | Allotment, AllotmentInventoryRecord, RoomType |
| room_type | vp_prod_pms_rate | RoomType |
| report_on_the_book_block_max | vp_prod_pms_rate | ReportOnTheBook |
| profile (tp, cp) | vp_prod_ops_pms_profile | Profile |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | BlockBookingV2 | pro_hotel | INNER | pro_hotel.id = binToString(block_booking_v2.PropertyId) | YES |
| 2 | BlockBookingV2 + pro_hotel | Allotment | INNER | block_booking_v2.Code = allotment.code AND pro_hotel.id = allotment.uuid_propertyId | YES |
| 3 | Allotment | rc (CTE) | LEFT | allotment.uuid_id = rc.allotment_id | NO |
| 4 | Allotment | adt_r (CTE) | LEFT | allotment.id = adt_r.id | NO |
| 5 | Allotment + adt_r | rmr (CTE) | LEFT | allotment.id = rmr.id AND adt_r.room_type_id = rmr.room_type_id AND adt_r.date = rmr.date | NO |
| 6 | adt_r (CTE) | RoomType | LEFT | adt_r.room_type_id = room_type.uuid_id | NO |
| 7 | BlockBookingV2 + adt_r | report_on_the_book_block_max (CTE) | LEFT | binToString(block_booking_v2.Id) = report_on_the_book_block_max.allotment_id AND adt_r.room_type_code = report_on_the_book_block_max.room_type_code AND adt_r.date = report_on_the_book_block_max.date | YES |
| 8 | BlockBookingV2 | Profile (tp - TravelAgent) | LEFT | tp.ProfileType = 'TravelAgent' AND tp.Id = binToString(block_booking_v2.TravelAgentId) | YES |
| 9 | BlockBookingV2 | Profile (cp - Company) | LEFT | cp.ProfileType = 'Company' AND cp.Id = binToString(block_booking_v2.CompanyId) | YES |

## Join Patterns

- **Total Main Query JOINs:** 9
- **INNER:** 2
- **LEFT:** 7
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 4 (JOINs 1, 2, 7, 8, 9)
- **Max Chain Depth:** 3 (BlockBookingV2 → allotment → adt_r/rmr)

## Special Patterns

- **Composite Key JOINs:** JOINs 2 (2-col), 5 (3-col), 7 (3-col)
- **binToString():** 3 JOINs sử dụng binToString() (JOINs 1, 7, 8, 9)
- **Aggregated CTEs:** adt_r, rmr, rc, report_on_the_book_block_max, max_biz_date
- **Self-JOIN (multi-alias):** profile CTE dùng 2 lần (tp, cp)
- **SELECT DISTINCT:** View sử dụng SELECT DISTINCT
- **Multi-Database:** 4 databases involved
- **Star + Chain Hybrid:** BlockBookingV2 → pro_hotel, allotment, profile(tp), profile(cp); allotment → adt_r, rmr, rc

## Validation Queries

```sql
-- JOIN 1: BlockBookingV2 INNER JOIN pro_hotel
SELECT bb.Id, h.id FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_property.pro_hotel h ON h.id = binToString(bb.PropertyId) LIMIT 100;

-- JOIN 2: BlockBookingV2 + pro_hotel INNER JOIN Allotment (composite key)
SELECT bb.Code, a.uuid_propertyId FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_property.pro_hotel h ON h.id = binToString(bb.PropertyId) INNER JOIN vp_prod_pms_rate.Allotment a ON bb.Code = a.code AND h.id = a.uuid_propertyId LIMIT 100;

-- JOIN 3: Allotment LEFT JOIN rc (CTE)
SELECT a.uuid_id, arp.uuid_allotmentId FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentRatePlan arp ON a.uuid_id = arp.uuid_allotmentId LEFT JOIN vp_prod_pms_rate.RatePlan rp ON arp.uuid_ratePlanId = rp.uuid_ratePlanId WHERE arp.isPrimaryRate = 1 LIMIT 100;

-- JOIN 4: Allotment LEFT JOIN adt_r (via allotment_detail + room_type)
SELECT a.id, ad.allotmentId FROM vp_prod_pms_rate.Allotment a LEFT JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId LEFT JOIN vp_prod_pms_rate.RoomType rt ON ad.roomTypeId = rt.id AND rt.isPseudo = 0 WHERE a.allotmentType = 2 LIMIT 100;

-- JOIN 5: Allotment + adt_r LEFT JOIN rmr (3-column composite key)
SELECT a.id, ad.uuid_roomTypeId, ad.date, air.roomTypeId, air.date FROM vp_prod_pms_rate.Allotment a INNER JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId INNER JOIN vp_prod_pms_rate.RoomType rt ON ad.roomTypeId = rt.id AND rt.isPseudo = 0 LEFT JOIN vp_prod_pms_rate.AllotmentInventoryRecord air ON a.id = air.allotmentId AND ad.uuid_roomTypeId = air.roomTypeId AND ad.date = air.date WHERE a.allotmentType = 2 LIMIT 100;

-- JOIN 6: adt_r LEFT JOIN RoomType
SELECT ad.uuid_roomTypeId, rt.uuid_id FROM vp_prod_pms_rate.AllotmentDetail ad LEFT JOIN vp_prod_pms_rate.RoomType rt ON ad.uuid_roomTypeId = rt.uuid_id LIMIT 100;

-- JOIN 7: BlockBookingV2 + adt_r LEFT JOIN ReportOnTheBook (3-column composite key)
SELECT binToString(bb.Id) AS bb_id, ad.uuid_roomTypeId, ad.date, rotb.allotmentId, rotb.roomTypeCode, rotb.date FROM vp_prod_ops_front_office.BlockBookingV2 bb INNER JOIN vp_prod_pms_rate.Allotment a ON bb.Code = a.code INNER JOIN vp_prod_pms_rate.AllotmentDetail ad ON a.id = ad.allotmentId LEFT JOIN vp_prod_pms_rate.ReportOnTheBook rotb ON binToString(bb.Id) = rotb.allotmentId AND ad.uuid_roomTypeId = rotb.roomTypeCode AND ad.date = rotb.date WHERE a.allotmentType = 2 LIMIT 100;

-- JOIN 8: BlockBookingV2 LEFT JOIN Profile (TravelAgent)
SELECT bb.TravelAgentId, p.Id FROM vp_prod_ops_front_office.BlockBookingV2 bb LEFT JOIN vp_prod_ops_pms_profile.Profile p ON p.ProfileType = 'TravelAgent' AND p.Id = binToString(bb.TravelAgentId) LIMIT 100;

-- JOIN 9: BlockBookingV2 LEFT JOIN Profile (Company)
SELECT bb.CompanyId, p.Id FROM vp_prod_ops_front_office.BlockBookingV2 bb LEFT JOIN vp_prod_ops_pms_profile.Profile p ON p.ProfileType = 'Company' AND p.Id = binToString(bb.CompanyId) LIMIT 100;
```
