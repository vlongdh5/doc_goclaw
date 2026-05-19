# View: v_room_back_to_back

## DDL

```sql
CREATE VIEW datamart_v2.v_room_back_to_back UUID '6cce5da2-ab37-41be-836c-afed372e82a2'
(
    `id` String,
    `property_id` String,
    `organization_id` String,
    `room_type_code` Nullable(String),
    `room_number` Nullable(String),
    `biz_date` Date,
    `description_input` Nullable(String),
    `description_output` Nullable(String),
    `description` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation AS
    (
        SELECT
            ReservationId AS reservation_id,
            ConfirmationNumber AS confirmation_number,
            ArrivalDate AS arrival_date,
            DepartureDate AS departure_date,
            Status AS status
        FROM vp_prod_ops_front_office.Reservation
        WHERE Status NOT LIKE 'Canceled'
    ),
    room AS
    (
        SELECT
            Id AS id,
            IsPsuedo AS is_psuedo,
            IsDeleted AS is_deleted
        FROM vp_prod_ops_front_office.Room
        WHERE (IsPsuedo = 0) AND (IsDeleted = 0)
    ),
    room_assignment AS
    (
        SELECT
            Id AS id,
            RoomId AS room_id,
            RoomTypeCode AS room_type_code,
            RoomNumber AS room_number,
            State AS state,
            ReservationId AS reservation_id,
            FromDate AS from_date,
            ToDate AS to_date,
            PropertyId AS property_id,
            OrganizationId AS organization_id
        FROM vp_prod_ops_front_office.RoomAssignment
        WHERE State IN ('ACTIVE', 'CHECKOUT')
    ),
    room_assignment_agg AS
    (
        SELECT
            room_assignment.id AS id,
            room_assignment.room_type_code AS room_type_code,
            room_assignment.room_number AS room_number,
            room_assignment.state AS state,
            room_assignment.reservation_id AS reservation_id,
            room_assignment.from_date AS from_date,
            room_assignment.to_date AS to_date,
            addDays(room_assignment.to_date, 1) AS biz_date,
            leadInFrame(room_assignment.from_date) OVER (PARTITION BY room_assignment.room_id ORDER BY room_assignment.from_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS next_from_date,
            leadInFrame(room_assignment.reservation_id) OVER (PARTITION BY room_assignment.room_id ORDER BY room_assignment.from_date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS next_reservation_id,
            room_assignment.property_id AS property_id,
            room_assignment.organization_id AS organization_id
        FROM room_assignment
        INNER JOIN room ON room_assignment.room_id = room.id
    ),
    filter_b2b AS
    (
        SELECT
            room_assignment_agg.id AS id,
            room_assignment_agg.room_type_code AS room_type_code,
            room_assignment_agg.room_number AS room_number,
            room_assignment_agg.state AS state,
            room_assignment_agg.reservation_id AS reservation_id,
            room_assignment_agg.from_date AS from_date,
            room_assignment_agg.to_date AS to_date,
            room_assignment_agg.biz_date AS biz_date,
            room_assignment_agg.next_from_date AS next_from_date,
            room_assignment_agg.next_reservation_id AS next_reservation_id,
            room_assignment_agg.property_id AS property_id,
            room_assignment_agg.organization_id AS organization_id
        FROM room_assignment_agg
        WHERE 1 AND (biz_date = next_from_date)
    ),
    final AS
    (
        SELECT
            filter_b2b.id AS id,
            filter_b2b.room_type_code AS room_type_code,
            filter_b2b.room_number AS room_number,
            filter_b2b.state AS state,
            filter_b2b.reservation_id AS reservation_id,
            filter_b2b.from_date AS from_date,
            filter_b2b.to_date AS to_date,
            filter_b2b.biz_date AS biz_date,
            filter_b2b.next_from_date AS next_from_date,
            filter_b2b.next_reservation_id AS next_reservation_id,
            filter_b2b.property_id AS property_id,
            filter_b2b.organization_id AS organization_id,
            concat('In: ', r2.confirmation_number, '- ', r2.arrival_date, ' - ', r2.departure_date, ' - ', r2.status) AS description_input,
            concat('Out: ', r1.confirmation_number, '- ', r1.arrival_date, ' - ', r1.departure_date, ' - ', r1.status) AS description_output,
            concat(concat('In: ', r2.confirmation_number, '- ', r2.arrival_date, ' - ', r2.departure_date, ' - ', r2.status), '\n', concat('Out: ', r1.confirmation_number, '- ', r1.arrival_date, ' - ', r1.departure_date, ' - ', r1.status)) AS description
        FROM filter_b2b
        LEFT JOIN reservation AS r1 ON filter_b2b.reservation_id = r1.reservation_id
        LEFT JOIN reservation AS r2 ON filter_b2b.next_reservation_id = r2.reservation_id
    )
SELECT
    binToString(final.id) AS id,
    binToString(final.property_id) AS property_id,
    binToString(final.organization_id) AS organization_id,
    final.room_type_code AS room_type_code,
    final.room_number AS room_number,
    toDate(final.biz_date) AS biz_date,
    final.description_input AS description_input,
    final.description_output AS description_output,
    final.description AS description,
    now('Asia/Bangkok') AS processing_time
FROM final
```

## Metadata

- **Engine:** View
- **Columns:** 10
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:46
