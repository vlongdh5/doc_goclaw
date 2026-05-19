# View: v_manager_flash_mvp_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_manager_flash_mvp_detail UUID '0224c949-3d0e-4c91-aad7-048d8e9d44d3'
(
    `property_id` Nullable(String),
    `business_date` Nullable(Date32),
    `room_class` String,
    `room_type` Nullable(String),
    `allotment_code` Nullable(String),
    `resv_name_id` Nullable(String),
    `resv_status` Nullable(String),
    `market_code` Nullable(String),
    `source_code` Nullable(String),
    `rate_code` Nullable(String),
    `agent` Nullable(String),
    `company` Nullable(String),
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `room` String,
    `room_real` String,
    `is_parent` String,
    `has_child` Nullable(String),
    `stay_room_villa` Int64,
    `stay_adults` Int64,
    `stay_children` Int64,
    `id` String
)
AS WITH
    profile AS
    (
        SELECT
            Id AS id,
            AliasName AS alias_name
        FROM vp_prod_ops_pms_profile.Profile
    ),
    raw AS
    (
        SELECT
            property_id,
            business_date,
            room_class,
            room_type,
            allotment_code,
            resv_name_id,
            resv_status,
            market_code,
            source_code,
            rate_code,
            agent_id,
            company_id,
            room,
            multiIf(length(room) = 4, room, substring(room, 1, 4)) AS room_real,
            multiIf(length(room) = 4, 'Y', 'N') AS is_parent,
            sum(room_revenue) AS room_revenue,
            sum(food_revenue) AS food_revenue,
            sum(other_revenue) AS other_revenue,
            sum(total_revenue) AS total_revenue,
            sum(stay_rooms) AS stay_rooms,
            sum(stay_adults) AS stay_adults,
            sum(stay_children) AS stay_children
        FROM datamart.cirrus_reservation_stat
        WHERE (business_date >= getPreviousYear(today())) AND (property_id IN ('6f6180ba-7b34-49a2-bb9a-dd96f446a073'))
        GROUP BY
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            9,
            10,
            11,
            12,
            13,
            14,
            15
    ),
    room_type AS
    (
        SELECT DISTINCT
            room,
            room_type
        FROM
        (
            SELECT
                room,
                room_type,
                row_number() OVER (PARTITION BY room ORDER BY business_date DESC) AS _row_num
            FROM raw
            WHERE 1
        )
        WHERE _row_num = 1
    ),
    room_parent AS
    (
        SELECT DISTINCT
            business_date,
            room,
            is_parent
        FROM raw
        WHERE is_parent = 'Y'
    ),
    room_child AS
    (
        SELECT DISTINCT
            business_date,
            room_real,
            is_parent
        FROM raw
        WHERE is_parent = 'N'
    ),
    room AS
    (
        SELECT DISTINCT
            room_parent.business_date AS business_date,
            room_parent.room AS room,
            room_parent.is_parent AS is_parent,
            multiIf(isNull(room_child.room_real), 'N', 'Y') AS has_child
        FROM room_parent
        LEFT JOIN room_child ON (room_parent.room = room_child.room_real) AND (room_parent.business_date = room_child.business_date)
    ),
    data_agg AS
    (
        SELECT
            raw.property_id AS property_id,
            raw.business_date AS business_date,
            raw.room_class AS room_class,
            raw.room_type AS room_type,
            raw.allotment_code AS allotment_code,
            raw.resv_name_id AS resv_name_id,
            raw.resv_status AS resv_status,
            raw.market_code AS market_code,
            raw.source_code AS source_code,
            raw.rate_code AS rate_code,
            raw.room_revenue AS room_revenue,
            raw.food_revenue AS food_revenue,
            raw.other_revenue AS other_revenue,
            raw.total_revenue AS total_revenue,
            raw.room AS room,
            raw.room_real AS room_real,
            raw.is_parent AS is_parent,
            ta.alias_name AS agent,
            co.alias_name AS company,
            multiIf(raw.is_parent = 'Y', room.has_child, 'N') AS has_child,
            multiIf(raw.is_parent = 'N', 0, raw.stay_rooms) AS stay_room_villa,
            multiIf((raw.is_parent = 'Y') AND (room.has_child = 'Y'), 0, raw.stay_adults) AS stay_adults,
            multiIf((raw.is_parent = 'Y') AND (room.has_child = 'Y'), 0, raw.stay_children) AS stay_children
        FROM raw
        LEFT JOIN room ON (raw.room_real = room.room) AND (raw.business_date = room.business_date)
        LEFT JOIN profile AS ta ON raw.agent_id = ta.id
        LEFT JOIN profile AS co ON raw.company_id = co.id
        WHERE 1 AND ((raw.resv_status != 'Canceled') OR ((((raw.room_revenue + raw.food_revenue) + raw.other_revenue) + raw.total_revenue) != 0))
    )
SELECT
    property_id,
    business_date,
    room_class,
    room_type,
    allotment_code,
    resv_name_id,
    resv_status,
    market_code,
    source_code,
    rate_code,
    agent,
    company,
    room_revenue,
    food_revenue,
    other_revenue,
    total_revenue,
    room,
    room_real,
    is_parent,
    has_child,
    toInt64(stay_room_villa) AS stay_room_villa,
    toInt64(stay_adults) AS stay_adults,
    toInt64(stay_children) AS stay_children,
    lower(hex(MD5(concat(coalesce(toString(business_date), ''), '-', coalesce(toString(property_id), ''), '-', coalesce(toString(resv_name_id), ''))))) AS id
FROM data_agg
```

## Metadata

- **Engine:** View
- **Columns:** 24
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:35
