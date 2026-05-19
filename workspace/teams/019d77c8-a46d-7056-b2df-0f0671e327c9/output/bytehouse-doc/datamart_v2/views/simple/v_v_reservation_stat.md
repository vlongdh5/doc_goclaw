# View: v_v_reservation_stat

## DDL

```sql
CREATE VIEW datamart_v2.v_v_reservation_stat UUID '7b0c83d6-23e2-4271-af27-6a8b1c6a5e8a'
(
    `business_date` Nullable(Date),
    `resv_name_id` Nullable(String),
    `resort` Nullable(String),
    `market_code` Nullable(String),
    `market_description` String,
    `room_revenue` Decimal(38, 2),
    `property_id` String,
    `organization_id` Nullable(String),
    `stay_rooms` UInt64,
    `stay_persons` UInt64,
    `stay_children` UInt64,
    `stay_adults` UInt64,
    `total_rooms` Nullable(Int32),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    cirrus_reservation_stat AS
    (
        SELECT
            business_date,
            resort,
            market_code,
            room_revenue,
            room_type,
            stay_rooms,
            stay_persons,
            stay_children,
            stay_adults,
            property_id,
            organization_id,
            resv_name_id
        FROM datamart.cirrus_reservation_stat
    ),
    pro_hotel AS
    (
        SELECT
            id,
            organizationId AS organization_id,
            numberOfRooms AS number_of_rooms
        FROM vp_prod_pms_property.pro_hotel
    ),
    market AS
    (
        SELECT
            code,
            orgId AS org_id,
            description
        FROM vp_prod_pms_rate.Market
    )
SELECT
    toDate(cirrus_reservation_stat.business_date) AS business_date,
    cirrus_reservation_stat.resv_name_id AS resv_name_id,
    any(cirrus_reservation_stat.resort) AS resort,
    any(cirrus_reservation_stat.market_code) AS market_code,
    any(coalesce(market.description, '')) AS market_description,
    sum(cirrus_reservation_stat.room_revenue) AS room_revenue,
    any(pro_hotel.id) AS property_id,
    any(pro_hotel.organization_id) AS organization_id,
    sum(multiIf(cirrus_reservation_stat.room_type IN ('PM', 'PF'), 0, cirrus_reservation_stat.stay_rooms)) AS stay_rooms,
    sum(multiIf(cirrus_reservation_stat.room_type IN ('PM', 'PF'), 0, cirrus_reservation_stat.stay_persons)) AS stay_persons,
    sum(cirrus_reservation_stat.stay_children) AS stay_children,
    sum(cirrus_reservation_stat.stay_adults) AS stay_adults,
    any(pro_hotel.number_of_rooms) AS total_rooms,
    any(now('Asia/Bangkok')) AS processing_time
FROM cirrus_reservation_stat
INNER JOIN pro_hotel ON cirrus_reservation_stat.property_id = pro_hotel.id
LEFT JOIN market ON (cirrus_reservation_stat.market_code = market.code) AND (cirrus_reservation_stat.organization_id = market.org_id)
GROUP BY
    cirrus_reservation_stat.business_date,
    cirrus_reservation_stat.resv_name_id
```

## Metadata

- **Engine:** View
- **Columns:** 14
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:50
