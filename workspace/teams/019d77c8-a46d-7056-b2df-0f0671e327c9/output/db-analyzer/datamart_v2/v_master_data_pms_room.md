# View: v_master_data_pms_room

## DDL

```sql
CREATE VIEW datamart_v2.v_master_data_pms_room UUID '78da58bd-e5eb-427d-9178-16951958f24c'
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

## CTE Analysis

- **CTEs:** 0

## Base Tables

| Alias | Database | Table |
|-------|----------|-------|
| pro_room | vp_prod_pms_property | pro_room |
| pro_room_class | vp_prod_pms_property | pro_room_class |
| pro_room_type | vp_prod_pms_property | pro_room_type |
| pro_floor | vp_prod_pms_property | pro_floor |
| pro_block | vp_prod_pms_property | pro_block |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | pro_room | pro_room_class | LEFT | pro_room.roomClassId = pro_room_class.id | NO |
| 2 | pro_room | pro_room_type | LEFT | pro_room.roomTypeId = pro_room_type.id | NO |
| 3 | pro_room | pro_floor | LEFT | pro_room.floorId = pro_floor.id | NO |
| 4 | pro_room | pro_block | LEFT | pro_room.blockId = pro_block.id | NO |

## Join Patterns

- **Total Main Query JOINs:** 4
- **INNER:** 0
- **LEFT:** 4
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 1

## Special Patterns

- **Simple view:** Không CTEs, 4 LEFT JOINs
- **Star pattern:** pro_room → {pro_room_class, pro_room_type, pro_floor, pro_block}
- **Filter:** pro_room.isDeleted = 0
- **Same database:** Tất cả tables cùng vp_prod_pms_property

## Validation Queries

```sql
-- JOIN 1: pro_room LEFT JOIN pro_room_class
SELECT pro_room.roomClassId, pro_room_class.id FROM vp_prod_pms_property.pro_room LEFT JOIN vp_prod_pms_property.pro_room_class ON pro_room.roomClassId = pro_room_class.id WHERE pro_room.isDeleted = 0 LIMIT 100;

-- JOIN 2: pro_room LEFT JOIN pro_room_type
SELECT pro_room.roomTypeId, pro_room_type.id FROM vp_prod_pms_property.pro_room LEFT JOIN vp_prod_pms_property.pro_room_type ON pro_room.roomTypeId = pro_room_type.id WHERE pro_room.isDeleted = 0 LIMIT 100;

-- JOIN 3: pro_room LEFT JOIN pro_floor
SELECT pro_room.floorId, pro_floor.id FROM vp_prod_pms_property.pro_room LEFT JOIN vp_prod_pms_property.pro_floor ON pro_room.floorId = pro_floor.id WHERE pro_room.isDeleted = 0 LIMIT 100;

-- JOIN 4: pro_room LEFT JOIN pro_block
SELECT pro_room.blockId, pro_block.id FROM vp_prod_pms_property.pro_room LEFT JOIN vp_prod_pms_property.pro_block ON pro_room.blockId = pro_block.id WHERE pro_room.isDeleted = 0 LIMIT 100;
```
