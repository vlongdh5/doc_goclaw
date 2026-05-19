# View: v_report_rrm

## DDL

```sql
CREATE VIEW datamart_v2.v_report_rrm UUID 'b112cb05-92ed-401f-a8ca-19d45c818e29'
AS WITH
    market_segment AS (SELECT ... FROM datamart_v2.market_segment),
    nationality AS (SELECT ... FROM datamart_v2.nationality_mapping),
    pro_room_class AS (SELECT ... FROM vp_prod_pms_property.pro_room_class WHERE isDeleted=0 AND status=1),
    room_type AS (SELECT ... FROM vp_prod_pms_property.pro_room_type WHERE isDeleted=0),
    pro_room_type AS (SELECT ... FROM room_type WHERE is_deleted=0 AND status=1),
    room_class AS (SELECT ... FROM pro_room_type LEFT JOIN pro_room_class ON pro_room_type.room_class_id = pro_room_class.id),
    reservation_stat AS (SELECT ... FROM datamart.cirrus_reservation_stat GROUP BY ...),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation),
    res_booking AS (SELECT ... FROM vp_prod_res_booking.Reservation),
    res_booking_room_rate AS (SELECT ... FROM vp_prod_res_booking.ReservationRoomRate),
    allotment AS (SELECT ... FROM vp_prod_pms_rate.Allotment),
    booking_info AS (SELECT ... FROM res_booking LEFT JOIN res_booking_room_rate ON res_booking.id = res_booking_room_rate.reservation_id LEFT JOIN allotment ON res_booking_room_rate.allotment_id = allotment.id),
    booking_info_2 AS (SELECT DISTINCT ... FROM booking_info WHERE _row_num = 1),
    property AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE isDeleted=0),
    profile_pms AS (SELECT ... FROM vp_prod_ops_pms_profile.Profile),
    profile_ta AS (SELECT ... FROM profile_pms WHERE profile_type='TravelAgent'),
    profile_com AS (SELECT ... FROM profile_pms WHERE profile_type='Company'),
    actual AS (SELECT ... FROM reservation_stat LEFT JOIN profile_ta ... LEFT JOIN profile_com ... LEFT JOIN booking_info ... LEFT JOIN booking_info_2 ...),
    otb_r AS (SELECT ... FROM datamart_v2.v_stg__rrm_otb_r_v2),
    otb_b AS (SELECT ... FROM datamart_v2.v_stg__rrm_otb_b_v2),
    otb AS (SELECT ... FROM otb_r LEFT JOIN room_type ... INNER JOIN property ... UNION ALL SELECT ... FROM otb_b),
    unioned AS (SELECT *, 'OTB' AS type FROM otb UNION ALL SELECT *, 'Actual' AS type FROM actual),
    rate_plan AS (SELECT ... FROM vp_prod_pms_rate.RatePlan),
    promotion AS (SELECT ... FROM vp_prod_pms_rate.Promotion),
    sub_promotion AS (SELECT ... FROM promotion),
    rate_promo AS (SELECT ... FROM rate_plan LEFT JOIN promotion ON rate_plan.promotion_id = promotion.id LEFT JOIN sub_promotion ON rate_plan.sub_promotion_id = sub_promotion.id)
SELECT DISTINCT ...
FROM unioned
LEFT JOIN market_segment ON unioned.market_code = market_segment.market_code
LEFT JOIN nationality ON (unioned.nationality = nationality.nation_code) AND (unioned.organization_id = nationality.org_id)
LEFT JOIN rate_promo ON (unioned.rate_code = rate_promo.rate_code) AND (unioned.property_id = rate_promo.property_id)
LEFT JOIN reservation ON unioned.booking = reservation.confirmation_number
LEFT JOIN room_class ON (unioned.room_type_code = room_class.room_type_code) AND (unioned.property_id = room_class.property_id)
```

## CTE Analysis

- **CTEs:** 26 (nhiều nhất từ trước đến nay)

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| reservation_stat | datamart | cirrus_reservation_stat |
| reservation | vp_prod_ops_front_office | Reservation |
| res_booking | vp_prod_res_booking | Reservation |
| res_booking_room_rate | vp_prod_res_booking | ReservationRoomRate |
| allotment | vp_prod_pms_rate | Allotment |
| property | vp_prod_pms_property | pro_hotel |
| profile_pms, profile_ta, profile_com | vp_prod_ops_pms_profile | Profile |
| rate_plan, promotion, sub_promotion | vp_prod_pms_rate | RatePlan, Promotion |
| market_segment | datamart_v2 | market_segment |
| nationality | datamart_v2 | nationality_mapping |
| pro_room_class, room_type | vp_prod_pms_property | pro_room_class, pro_room_type |
| otb_r, otb_b | datamart_v2 | v_stg__rrm_otb_r_v2, v_stg__rrm_otb_b_v2 |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | unioned | market_segment | LEFT | unioned.market_code = market_segment.market_code | YES |
| 2 | unioned | nationality | LEFT | unioned.nationality = nationality.nation_code AND unioned.organization_id = nationality.org_id | YES |
| 3 | unioned | rate_promo | LEFT | unioned.rate_code = rate_promo.rate_code AND unioned.property_id = rate_promo.property_id | YES |
| 4 | unioned | reservation | LEFT | unioned.booking = reservation.confirmation_number | YES |
| 5 | unioned | room_class | LEFT | unioned.room_type_code = room_class.room_type_code AND unioned.property_id = room_class.property_id | YES |

## Internal CTE JOINs (not counted in main query)

| CTE | Join Type | Condition |
|-----|-----------|-----------|
| room_class | LEFT | pro_room_type.room_class_id = pro_room_class.id |
| booking_info | LEFT (x2) | res_booking.id = res_booking_room_rate.reservation_id; res_booking_room_rate.allotment_id = allotment.id |
| actual | LEFT (x4) | reservation_stat.agent_id = profile_ta.id; reservation_stat.company_id = profile_com.id; booking_info.confirmation_number = reservation_stat.booking; booking_info_2.confirmation_number = reservation_stat.booking |
| otb | LEFT + INNER | otb_r LEFT JOIN room_type; otb_r INNER JOIN property |
| rate_promo | LEFT (x2) | rate_plan.promotion_id = promotion.id; rate_plan.sub_promotion_id = sub_promotion.id |

## Join Patterns

- **Total Main Query JOINs:** 5
- **INNER:** 0
- **LEFT:** 5
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 5
- **Max Chain Depth:** 4+ (unioned → rate_promo → rate_plan → promotion/sub_promotion)

## Special Patterns

- **UNION ALL:** unioned = otb UNION ALL actual; otb = otb_r UNION ALL otb_b
- **Composite Key JOINs:** JOINs 2, 3, 5 (2-col each)
- **Multi-Database:** 6+ databases involved (datamart, datamart_v2, vp_prod_ops_front_office, vp_prod_res_booking, vp_prod_pms_rate, vp_prod_pms_property, vp_prod_ops_pms_profile)
- **All LEFT JOINs:** Không có INNER JOINs trong main query
- **Star pattern:** unioned → {market_segment, nationality, rate_promo, reservation, room_class}
- **Row-number dedup:** booking_info_2 sử dụng row_number() OVER (PARTITION BY confirmation_number)
- **Derived CTEs:** profile_ta, profile_com derived từ profile_pms; pro_room_type derived từ room_type

## Validation Queries

```sql
-- JOIN 1: unioned LEFT JOIN market_segment
SELECT crs.market_code, ms.market_code FROM datamart.cirrus_reservation_stat crs LEFT JOIN datamart_v2.market_segment ms ON crs.market_code = ms.market_code LIMIT 100;

-- JOIN 2: unioned LEFT JOIN nationality (composite)
SELECT crs.nationality, crs.organization_id, nm.nation_code, nm.org_id FROM datamart.cirrus_reservation_stat crs LEFT JOIN datamart_v2.nationality_mapping nm ON crs.nationality = nm.nation_code AND crs.organization_id = nm.org_id LIMIT 100;

-- JOIN 3: unioned LEFT JOIN rate_promo (via RatePlan + Promotion)
SELECT rp.rateCode, rp.propertyId, p.id FROM vp_prod_pms_rate.RatePlan rp LEFT JOIN vp_prod_pms_rate.Promotion p ON binToString_1(rp.promotionId) = p.id LIMIT 100;

-- JOIN 4: unioned LEFT JOIN reservation
SELECT crs.resv_name_id, r.ConfirmationNumber FROM datamart.cirrus_reservation_stat crs LEFT JOIN vp_prod_ops_front_office.Reservation r ON crs.resv_name_id = r.ConfirmationNumber WHERE isNotNull(r.ConfirmationNumber) LIMIT 100;

-- JOIN 5: unioned LEFT JOIN room_class (via pro_room_type + pro_room_class)
SELECT rt.code, rt.hotelId, rc.id FROM vp_prod_pms_property.pro_room_type rt LEFT JOIN vp_prod_pms_property.pro_room_class rc ON rt.roomClassId = rc.id WHERE rt.isDeleted = 0 AND rc.isDeleted = 0 AND rc.status = 1 LIMIT 100;
```
