# View: v_master_data_pms_room

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_room UUID '78da58bd-e5eb-427d-9178-16951958f24c'
(
    `id` String,
    `name` Nullable(String),
    `room_number` Nullable(String),
    `description` Nullable(String),
    `max_occupancy` Nullable(Int32),
    `max_adult` Nullable(Int32),
    `max_child` Nullable(Int32),
    `square_unit` Nullable(Float32),
    `created_at` Nullable(DateTime64(3)),
    `floor` Nullable(String),
    `room_class` Nullable(String),
    `room_type` Nullable(String),
    `block` Nullable(String),
    `hotel_id` Nullable(String)
)
AS SELECT
    pro_room.id AS id,
    pro_room.name AS name,
    pro_room.roomNumber AS room_number,
    pro_room.description AS description,
    pro_room.maxOccupancy AS max_occupancy,
    pro_room.maxAdult AS max_adult,
    pro_room.maxChild AS max_child,
    pro_room.squareUnit AS square_unit,
    pro_room.createdAt AS created_at,
    pro_floor.name AS floor,
    pro_room_class.code AS room_class,
    pro_room_type.code AS room_type,
    pro_block.name AS block,
    pro_room.hotelId AS hotel_id
FROM vp_prod_pms_property.pro_room
LEFT JOIN vp_prod_pms_property.pro_room_class ON pro_room.roomClassId = pro_room_class.id
LEFT JOIN vp_prod_pms_property.pro_room_type ON pro_room.roomTypeId = pro_room_type.id
LEFT JOIN vp_prod_pms_property.pro_floor ON pro_room.floorId = pro_floor.id
LEFT JOIN vp_prod_pms_property.pro_block ON pro_room.blockId = pro_block.id
WHERE (1 = 1) AND (pro_room.isDeleted = 0)
```

## Metadata

- **Engine:** View
- **Columns:** 14
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:39
