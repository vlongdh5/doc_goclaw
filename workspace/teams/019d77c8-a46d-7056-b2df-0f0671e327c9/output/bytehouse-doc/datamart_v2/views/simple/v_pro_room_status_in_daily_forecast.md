# View: v_pro_room_status_in_daily_forecast

## DDL

```sql
CREATE VIEW datamart_v2.v_pro_room_status_in_daily_forecast UUID '87c13f75-94e7-4df3-803e-55cafa7f2145'
(
    `organizationId` Nullable(String),
    `propertyId` Nullable(String),
    `roomClassId` Nullable(String),
    `roomclasscode` Nullable(String),
    `room_total` UInt64,
    `room_OOO` UInt64,
    `room_OOS` UInt64,
    `room_dirty` UInt64,
    `room_clean` UInt64,
    `room_pickup` UInt64,
    `room_inspected` UInt64
)
AS SELECT
    prs.organizationId AS organizationId,
    prs.propertyId AS propertyId,
    prs.roomClassId AS roomClassId,
    prc.code AS roomclasscode,
    countDistinct(prs.id) AS room_total,
    countDistinct(multiIf(roomStatus = 'OUT_OF_ORDER', prs.id, NULL)) AS room_OOO,
    countDistinct(multiIf(roomStatus = 'OUT_OF_SERVICE', prs.id, NULL)) AS room_OOS,
    countDistinct(multiIf(roomStatus = 'DIRTY', prs.id, NULL)) AS room_dirty,
    countDistinct(multiIf(roomStatus = 'CLEAN', prs.id, NULL)) AS room_clean,
    countDistinct(multiIf(roomStatus = 'PICK_UP', prs.id, NULL)) AS room_pickup,
    countDistinct(multiIf(roomStatus = 'INSPECTED', prs.id, NULL)) AS room_inspected
FROM vp_prod_pms_room_management.pro_room_status AS prs
LEFT JOIN vp_prod_pms_property.pro_room_class AS prc ON (prs.propertyId = prc.hotelId) AND (prs.roomClassId = prc.id) AND (prs.isPseudo = 0) AND (prs.isDeleted = 0) AND (prc.isDeleted = 0)
WHERE (prs.isPseudo = 0) AND (prs.isDeleted = 0) AND isNotNull(prs.roomClassId) AND (excludeProperty(prs.propertyId) = 1)
GROUP BY
    1,
    2,
    3,
    4
```

## Metadata

- **Engine:** View
- **Columns:** 11
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:44
