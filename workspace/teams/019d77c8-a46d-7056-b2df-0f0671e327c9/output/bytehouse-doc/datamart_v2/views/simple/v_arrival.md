# View: v_arrival

## DDL

```sql
CREATE VIEW datamart_v2.v_arrival UUID '6e2cec11-94f5-44a2-b870-4d800929a621'
(
    `id` Nullable(String),
    `confirmation_number` String,
    `itinerary_number` String,
    `arrival_date` Date,
    `departure_date` Date,
    `actual_check_in_date` Nullable(DateTime64(6)),
    `actual_check_out_date` Nullable(DateTime64(6)),
    `adults` Int32,
    `child` Int32,
    `inf` Int32,
    `noroom` UInt8,
    `inventory_name` Nullable(String),
    `inventory_qty` Int32,
    `inventory_start_date` Nullable(DateTime64(6)),
    `inventory_end_date` Nullable(DateTime64(6)),
    `special_request` Nullable(String),
    `comment` Nullable(String),
    `area` Nullable(String),
    `room_type_code` String,
    `resv_status` String,
    `guest_name` String,
    `guest_status` Nullable(String),
    `rate_code` Nullable(String),
    `rate_amount` Nullable(Decimal(19, 4)),
    `block_code` Nullable(String),
    `code` Nullable(String),
    `vip_code` Nullable(String),
    `ta_com_name` Nullable(String),
    `room_number` Nullable(String),
    `profile_type` Nullable(String),
    `staying_date` Nullable(Date),
    `eta` Nullable(String),
    `etd` Nullable(String),
    `src_confirmation_number` Nullable(String),
    `health_declaration_code` Nullable(String),
    `fix_charge_amount` Nullable(Decimal(38, 2)),
    `property_id` String,
    `organization_id` Nullable(String),
    `room_status` String,
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.Reservation
        WHERE (Status NOT IN ('Canceled', 'Noshow')) AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    room AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.Room
        WHERE IsDeleted = 0
    ),
    pro_hotel AS
    (
        SELECT
            id AS bin_hotel_id,
            code,
            id,
            organizationId
        FROM vp_prod_pms_property.pro_hotel
    ),
    pro_block AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_block
    ),
    profiles AS
    (
        SELECT
            *,
            trimBoth(concat(coalesce(LastName, ''), ' ', coalesce(FirstName, ''))) AS full_name
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    reservation_room_rate AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE IsDeleted = 0
    ),
    special_request AS
    (
        SELECT
            ReservationId,
            groupConcatDistinct(Name) AS spec
        FROM vp_prod_ops_front_office.SpecialRequest
        GROUP BY 1
    ),
    runner_pre_order_enriches AS
    (
        SELECT *
        FROM vp_prod_ops_inventory.RunnerPreOrderEnriches
    ),
    runner_pre_order_raw AS
    (
        SELECT *
        FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails
    ),
    inventory_items AS
    (
        SELECT *
        FROM vp_prod_ops_inventory.Items
    ),
    inventory_transactions AS
    (
        SELECT *
        FROM vp_prod_ops_inventory.Transactions
        WHERE TransactionStatus = 8
    ),
    staying AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.Staying
    ),
    fixed_charge AS
    (
        SELECT
            ReservationId,
            sum(coalesce(Price * Quantity, 0)) AS fix_charge_amount
        FROM vp_prod_ops_transaction_account.FixedCharge
        WHERE State = 1
        GROUP BY 1
    )
SELECT
    hex(reservation_room_rate.Id) AS id,
    reservation.ConfirmationNumber AS confirmation_number,
    reservation.ItineraryNumber AS itinerary_number,
    reservation.ArrivalDate AS arrival_date,
    reservation.DepartureDate AS departure_date,
    timestamp(concat(DATE(staying.CheckinAt), ' ', toString(TIME(toDateTime(staying.CheckinAt, 'Asia/Bangkok'))))) AS actual_check_in_date,
    timestamp(concat(DATE(staying.CheckoutAt), ' ', toString(TIME(toDateTime(staying.CheckoutAt, 'Asia/Bangkok'))))) AS actual_check_out_date,
    multiIf(c.ProfileType = 'MainGuest', coalesce(reservation.numberOfAdult, 0), 0) AS adults,
    multiIf(c.ProfileType = 'MainGuest', coalesce(reservation.numberOfChild, 0), 0) AS child,
    multiIf(c.ProfileType = 'MainGuest', coalesce(reservation.numberOfInfant, 0), 0) AS inf,
    multiIf(c.ProfileType = 'MainGuest', 1, 0) AS noroom,
    multiIf(c.ProfileType = 'MainGuest', inventory_items.Name, NULL) AS inventory_name,
    multiIf(c.ProfileType = 'MainGuest', coalesce(runner_pre_order_raw.Quantity, 0), 0) AS inventory_qty,
    multiIf(c.ProfileType = 'MainGuest', runner_pre_order_raw.StartDate, NULL) AS inventory_start_date,
    multiIf(c.ProfileType = 'MainGuest', runner_pre_order_raw.EndDate, NULL) AS inventory_end_date,
    multiIf(c.ProfileType = 'MainGuest', special_request.spec, NULL) AS special_request,
    multiIf(c.ProfileType = 'MainGuest', reservation.Comment, NULL) AS comment,
    pro_block.name AS area,
    reservation.RoomTypeCode AS room_type_code,
    reservation.Status AS resv_status,
    c.full_name AS guest_name,
    staying.Status AS guest_status,
    reservation.RateCode AS rate_code,
    reservation_room_rate.EffectiveRateAmount AS rate_amount,
    reservation.BlockBookingCode AS block_code,
    pro_hotel.code AS code,
    c.VipCode AS vip_code,
    multiIf(isNull(reservation.TravelAgentProfileId) AND isNotNull(reservation.CompanyProfileId), d1.full_name, isNotNull(reservation.TravelAgentProfileId) AND isNull(reservation.CompanyProfileId), d2.full_name, isNotNull(reservation.TravelAgentProfileId) AND isNotNull(reservation.CompanyProfileId), concat(coalesce(d1.full_name, ''), '/', coalesce(d2.full_name, '')), NULL) AS ta_com_name,
    reservation.AssignedRoomNumber AS room_number,
    c.ProfileType AS profile_type,
    reservation_room_rate.StayingDate AS staying_date,
    reservation.Eta AS eta,
    reservation.Etd AS etd,
    reservation.SrcConfirmationNumber AS src_confirmation_number,
    staying.HealthDeclarationCode AS health_declaration_code,
    fixed_charge.fix_charge_amount AS fix_charge_amount,
    pro_hotel.id AS property_id,
    pro_hotel.organizationId AS organization_id,
    room.ReserveStatus AS room_status,
    now('Asia/Bangkok') AS processing_time
FROM reservation
INNER JOIN pro_hotel ON binToString(reservation.PropertyId) = pro_hotel.bin_hotel_id
LEFT JOIN profiles AS c ON reservation.ReservationId = c.ReservationId
LEFT JOIN staying ON staying.ProfileId = c.Id
LEFT JOIN profiles AS d1 ON (reservation.ReservationId = d1.ReservationId) AND (d1.Id = reservation.CompanyProfileId)
LEFT JOIN profiles AS d2 ON (reservation.ReservationId = d2.ReservationId) AND (d2.Id = reservation.TravelAgentProfileId)
LEFT JOIN reservation_room_rate ON reservation_room_rate.ReservationId = reservation.ReservationId
LEFT JOIN special_request ON reservation.ReservationId = special_request.ReservationId
LEFT JOIN runner_pre_order_enriches ON reservation.ConfirmationNumber = runner_pre_order_enriches.ReservationCode
LEFT JOIN runner_pre_order_raw ON runner_pre_order_enriches.TransactionId = runner_pre_order_raw.TransactionId
LEFT JOIN inventory_items ON runner_pre_order_raw.ItemId = inventory_items.Id
LEFT JOIN inventory_transactions ON runner_pre_order_raw.TransactionId = inventory_transactions.Id
LEFT JOIN fixed_charge ON fixed_charge.ReservationId = binToString(reservation.ReservationId)
LEFT JOIN room ON reservation.AssignedRoomId = room.Id
LEFT JOIN pro_block ON binToString(room.BlockId) = pro_block.id
WHERE ((room.IsPsuedo = 0) OR isNull(room.IsPsuedo)) AND (c.ProfileType IN ('MainGuest', 'AccompanyGuest'))
```

## Metadata

- **Engine:** View
- **Columns:** 40
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:29
