# View: v_manager_flash_mvp

## DDL

```sql
CREATE VIEW datamart_v2.v_manager_flash_mvp UUID 'be102d28-7e94-410c-b048-b4cb5356625f'
(
    `date` Date,
    `property_id` String,
    `organization_id` String,
    `total_rooms_in_hotel` Int64,
    `rooms_occupied` Int64,
    `total_room_in_hotel_minus_ooo_rooms` Int64,
    `available_rooms` Int64,
    `available_rooms_minus_ooo_rooms` Int64,
    `complimentary_rooms` Int64,
    `house_use_rooms` Int64,
    `rooms_occupied_minus_comp_and_house_use` Int64,
    `rooms_occupied_minus_house_use` Int64,
    `rooms_occupied_minus_comp` Int64,
    `out_of_order_rooms` Int64,
    `out_of_service_rooms` Int64,
    `inhouse_adult` Int64,
    `inhouse_child` Int64,
    `total_inhouse_persons` Int64,
    `invidual_persons_inhouse` Int64,
    `block_persons_inhouse` UInt8,
    `member_persons_inhouse` Int64,
    `vip_persons_inhouse` Int64,
    `invidual_rooms_inhouse` UInt8,
    `individual_rooms_inhouse` Int64,
    `block_rooms_inhouse` UInt8,
    `company_rooms_inhouse` Int64,
    `travel_agent_rooms_inhouse` Int64,
    `percentage_rooms_occupied` UInt8,
    `percentage_rooms_occupied_minus_comp_and_house` UInt8,
    `percentage_rooms_occupied_minus_comp_and_house_and_ooo` UInt8,
    `percentage_rooms_occupied_minus_comp` UInt8,
    `percentage_rooms_occupied_minus_house` UInt8,
    `percentage_rooms_occupied_minus_comp_and_ooo` UInt8,
    `percentage_rooms_occupied_minus_house_and_ooo` UInt8,
    `percentage_rooms_occupied_minus_ooo` UInt8,
    `arrival_rooms` Int64,
    `arrival_persons` UInt64,
    `depature_rooms` Int64,
    `depature_persons` Int64,
    `individual_depature_rooms` Int64,
    `individual_depature_persons` Int64,
    `individual_member_depature_rooms` Int64,
    `individual_member_depature_persons` Int64,
    `member_departure_rooms` Int64,
    `member_departure_persons` Int64,
    `no_show_rooms` Int64,
    `no_show_persons` Int64,
    `cancelled_reservations_for_today` Int64,
    `reservations_made_today` Int64,
    `reservations_cancellations_made_today` Int64,
    `clean_rooms` Int64,
    `dirty_rooms` Int64,
    `arrival_room_for_tomorrow` Int64,
    `arrival_persons_for_tomorrow` Int64,
    `depature_room_for_tomorrow` Int64,
    `depature_persons_for_tomorrow` Int64,
    `room_revenue` Decimal(38, 2),
    `food_and_beverage_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `block_revenue` UInt8,
    `block_room_revenue` UInt8,
    `individual_revenue` Decimal(38, 4),
    `individual_room_revenue` Decimal(38, 4),
    `member_revenue` Decimal(38, 4),
    `member_room_revenue` Decimal(38, 4),
    `total_revenue_per_person` UInt8,
    `payment` Decimal(38, 4),
    `adr` UInt8,
    `adr_minus_comp` UInt8,
    `adr_minus_house` UInt8,
    `adr_minus_comp_and_house` UInt8,
    `average_person_rate` UInt8,
    `average_person_per_block_rooms` UInt8,
    `averge_revenue_per_block_rooms` UInt8,
    `average_room_revenue_per_block_room` UInt8,
    `stay_adult` Int64,
    `stay_child` Int64,
    `stay_infant` Int64,
    `actual_arrival_adult` Int64,
    `actual_arrival_child` Int64,
    `actual_arrival_infant` Int64,
    `actual_arrival_room` Int64,
    `day_use_room` Int64,
    `day_use_person` Int64,
    `Id` String
)
AS WITH
    room1 AS
    (
        SELECT
            RoomNumber AS room_number,
            PropertyId AS property_id,
            IsDeleted AS is_deleted
        FROM vp_prod_ops_front_office.Room
        WHERE 1 AND (binToString(PropertyId) IN ('6f6180ba-7b34-49a2-bb9a-dd96f446a073')) AND (IsDeleted = 0) AND (length(RoomNumber) = 4)
    ),
    date_range AS
    (
        SELECT
            date,
            room1.room_number AS room
        FROM
        (
            SELECT DATE(arrayJoin(arrayMap(x -> (today() - x), range(toUInt64(dateDiff('day', getPreviousYear(today()), today())) + 2)))) AS date
        )
        CROSS JOIN room1
        ORDER BY
            1 ASC,
            2 ASC
    ),
    mf AS
    (
        SELECT
            Date AS date,
            PropertyId AS property_id,
            OrganizationId AS organization_id,
            RoomTypeCode AS room_type_code,
            RoomClassCode AS room_class_code,
            TotalRoomsInHotel AS total_rooms_in_hotel,
            RoomsOccupied AS rooms_occupied,
            TotalRoomInHotelMinusOooRooms AS total_room_in_hotel_minus_ooo_rooms,
            AvailableRooms AS available_rooms,
            AvailableRoomsMinusOooRooms AS available_rooms_minus_ooo_rooms,
            ComplimentaryRooms AS complimentary_rooms,
            HouseUseRooms AS house_use_rooms,
            RoomsOccupiedMinusCompAndHouseUse AS rooms_occupied_minus_comp_and_house_use,
            RoomsOccupiedMinusHouseUse AS rooms_occupied_minus_house_use,
            RoomsOccupiedMinusComp AS rooms_occupied_minus_comp,
            OutOfOrderRooms AS out_of_order_rooms,
            OutOfServiceRooms AS out_of_service_rooms,
            StayAdult AS stay_adults,
            StayChild AS stay_children,
            MemberPersonsInhouse AS member_persons_inhouse,
            VipPersonsInhouse AS vip_persons_inhouse,
            IndividualRoomsInhouse AS individual_rooms_inhouse,
            CompanyRoomsInhouse AS company_rooms_inhouse,
            TravelAgentRoomsInhouse AS travel_agent_rooms_inhouse,
            ArrivalRooms AS arrival_rooms,
            DepatureRooms AS depature_rooms,
            DepaturePersons AS depature_persons,
            IndividualDepatureRooms AS individual_depature_rooms,
            IndividualDepaturePersons AS individual_depature_persons,
            IndividualMemberDepatureRooms AS individual_member_depature_rooms,
            IndividualMemberDepaturePersons AS individual_member_depature_persons,
            MemberDepartureRooms AS member_departure_rooms,
            MemberDeparturePersons AS member_departure_persons,
            NoShowRooms AS no_show_rooms,
            CancelledReservationsForToday AS cancelled_reservations_for_today,
            ReservationsMadeToday AS reservations_made_today,
            ReservationsCancellationsMadeToday AS reservations_cancellations_made_today,
            CleanRooms AS clean_rooms,
            DirtyRooms AS dirty_rooms,
            ArrivalRoomForTomorrow AS arrival_room_for_tomorrow,
            ArrivalPersonsForTomorrow AS arrival_persons_for_tomorrow,
            DepatureRoomForTomorrow AS depature_room_for_tomorrow,
            DepaturePersonsForTomorrow AS depature_persons_for_tomorrow,
            IndividualRevenue AS individual_revenue,
            IndividualRoomRevenue AS individual_room_revenue,
            MemberRevenue AS member_revenue,
            MemberRoomRevenue AS member_room_revenue,
            Payment AS payment,
            StayInfant AS stay_infant,
            ActualArrivalChild AS actual_arrival_child,
            ActualArrivalInfant AS actual_arrival_infant,
            ActualArrivalRoom AS actual_arrival_room,
            DayUseRoom AS day_use_room,
            DayUsePerson AS day_use_person
        FROM vp_prod_ops_front_office.NAFlashManager
        WHERE 1 AND (binToString(PropertyId) IN ('6f6180ba-7b34-49a2-bb9a-dd96f446a073')) AND (Date >= '2024-01-01')
    ),
    raw AS
    (
        SELECT
            business_date,
            property_id AS property_id,
            any(room) AS room,
            resv_status,
            resv_name_id,
            room_type,
            sum(room_revenue) AS room_revenue,
            sum(food_revenue) AS food_revenue,
            sum(other_revenue) AS other_revenue,
            sum(total_revenue) AS total_revenue,
            sum(stay_adults) AS stay_adults,
            sum(stay_children) AS stay_children,
            sum(arr_persons) AS arr_persons,
            sum(dep_persons) AS dep_persons,
            sum(cancelled_persons) AS cancelled_persons,
            sum(no_show_persons) AS no_show_persons,
            sum(stay_persons) AS stay_persons,
            'Y' AS primary_yn,
            multiIf(length(room) = 4, room, substring(room, 1, 4)) AS room_real,
            multiIf(length(room) = 4, 'Y', 'N') AS is_parent
        FROM datamart.cirrus_reservation_stat
        WHERE (business_date >= '2024-01-01') AND (property_id IN ('6f6180ba-7b34-49a2-bb9a-dd96f446a073'))
        GROUP BY
            business_date,
            resv_status,
            property_id,
            resv_name_id,
            room_type
    ),
    room_type_raw1 AS
    (
        SELECT DISTINCT
            business_date,
            room,
            room_type,
            stay_persons
        FROM raw
        WHERE 1 AND (room = room_real)
        ORDER BY
            1 ASC,
            2 ASC
    ),
    room_type_raw AS
    (
        SELECT
            business_date,
            room,
            room_type,
            stay_persons
        FROM
        (
            SELECT
                business_date,
                room,
                room_type,
                stay_persons,
                row_number() OVER (PARTITION BY business_date, room ORDER BY stay_persons DESC) AS _row_num
            FROM room_type_raw1
        )
        WHERE _row_num = 1
    ),
    room_type AS
    (
        SELECT
            date_range.date AS date,
            date_range.room AS room,
            anyLast(room_type_raw.room_type) OVER (PARTITION BY date_range.room ORDER BY date_range.date ASC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS room_type
        FROM date_range
        LEFT JOIN room_type_raw ON (date_range.date = room_type_raw.business_date) AND (date_range.room = room_type_raw.room)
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
            raw.room AS room,
            raw.room_real AS room_real,
            raw.is_parent AS is_parent,
            raw.resv_status AS resv_status,
            raw.business_date AS business_date,
            raw.resv_name_id AS resv_name_id,
            raw.room_revenue AS room_revenue,
            raw.food_revenue AS food_revenue,
            raw.other_revenue AS other_revenue,
            raw.total_revenue AS total_revenue,
            multiIf(raw.is_parent = 'Y', room.has_child, 'N') AS has_child,
            multiIf((raw.is_parent = 'Y') AND (room.has_child = 'Y'), 0, raw.stay_adults) AS stay_adults,
            multiIf((raw.is_parent = 'Y') AND (room.has_child = 'Y'), 0, raw.stay_children) AS stay_children,
            multiIf((raw.is_parent = 'Y') AND (room.has_child = 'Y'), 0, raw.arr_persons) AS arr_persons,
            multiIf((raw.is_parent = 'Y') AND (room.has_child = 'Y'), 0, raw.dep_persons) AS dep_persons,
            multiIf((raw.is_parent = 'Y') AND (room.has_child = 'Y'), 0, raw.cancelled_persons) AS canceled_persons,
            multiIf((raw.is_parent = 'Y') AND (room.has_child = 'Y'), 0, raw.no_show_persons) AS noshow_persons
        FROM raw
        LEFT JOIN room ON (raw.room_real = room.room) AND (raw.business_date = room.business_date)
        ORDER BY 2 ASC
    ),
    summary AS
    (
        SELECT
            business_date,
            room_real,
            coalesce(room_type.room_type, 'VLBK') AS room_type,
            sum(stay_adults) AS stay_adults,
            sum(stay_children) AS stay_children,
            sum(arr_persons) AS arr_persons,
            sum(dep_persons) AS dep_persons,
            sum(canceled_persons) AS canceled_persons,
            sum(noshow_persons) AS noshow_persons,
            sum(room_revenue) AS room_revenue,
            sum(food_revenue) AS food_revenue,
            sum(other_revenue) AS other_revenue,
            sum(total_revenue) AS total_revenue
        FROM data_agg
        LEFT JOIN room_type ON (data_agg.room_real = room_type.room) AND (data_agg.business_date = room_type.date)
        WHERE 1
        GROUP BY
            1,
            2,
            3
        ORDER BY
            1 ASC,
            2 ASC
    ),
    summary_rt AS
    (
        SELECT
            business_date,
            room_type,
            sum(stay_adults) AS stay_adults,
            sum(stay_children) AS stay_children,
            sum(arr_persons) AS arr_persons,
            sum(dep_persons) AS dep_persons,
            sum(canceled_persons) AS canceled_persons,
            sum(noshow_persons) AS noshow_persons,
            sum(room_revenue) AS room_revenue,
            sum(food_revenue) AS food_revenue,
            sum(other_revenue) AS other_revenue,
            sum(total_revenue) AS total_revenue
        FROM summary
        WHERE 1
        GROUP BY
            1,
            2
        ORDER BY
            1 ASC,
            2 ASC
    ),
    mf_agg AS
    (
        SELECT
            mf.date AS date,
            mf.property_id AS property_id,
            mf.organization_id AS organization_id,
            mf.room_type_code AS room_type_code,
            mf.room_class_code AS room_class_code,
            mf.total_rooms_in_hotel AS total_rooms_in_hotel,
            mf.rooms_occupied AS rooms_occupied,
            mf.total_room_in_hotel_minus_ooo_rooms AS total_room_in_hotel_minus_ooo_rooms,
            mf.available_rooms AS available_rooms,
            mf.available_rooms_minus_ooo_rooms AS available_rooms_minus_ooo_rooms,
            mf.complimentary_rooms AS complimentary_rooms,
            mf.house_use_rooms AS house_use_rooms,
            mf.rooms_occupied_minus_comp_and_house_use AS rooms_occupied_minus_comp_and_house_use,
            mf.rooms_occupied_minus_house_use AS rooms_occupied_minus_house_use,
            mf.rooms_occupied_minus_comp AS rooms_occupied_minus_comp,
            mf.out_of_order_rooms AS out_of_order_rooms,
            mf.out_of_service_rooms AS out_of_service_rooms,
            mf.member_persons_inhouse AS member_persons_inhouse,
            mf.vip_persons_inhouse AS vip_persons_inhouse,
            mf.individual_rooms_inhouse AS individual_rooms_inhouse,
            mf.company_rooms_inhouse AS company_rooms_inhouse,
            mf.travel_agent_rooms_inhouse AS travel_agent_rooms_inhouse,
            mf.arrival_rooms AS arrival_rooms,
            mf.depature_rooms AS depature_rooms,
            mf.depature_persons AS depature_persons,
            mf.individual_depature_rooms AS individual_depature_rooms,
            mf.individual_depature_persons AS individual_depature_persons,
            mf.individual_member_depature_rooms AS individual_member_depature_rooms,
            mf.individual_member_depature_persons AS individual_member_depature_persons,
            mf.member_departure_rooms AS member_departure_rooms,
            mf.member_departure_persons AS member_departure_persons,
            mf.no_show_rooms AS no_show_rooms,
            mf.cancelled_reservations_for_today AS cancelled_reservations_for_today,
            mf.reservations_made_today AS reservations_made_today,
            mf.reservations_cancellations_made_today AS reservations_cancellations_made_today,
            mf.clean_rooms AS clean_rooms,
            mf.dirty_rooms AS dirty_rooms,
            mf.arrival_room_for_tomorrow AS arrival_room_for_tomorrow,
            mf.arrival_persons_for_tomorrow AS arrival_persons_for_tomorrow,
            mf.depature_room_for_tomorrow AS depature_room_for_tomorrow,
            mf.depature_persons_for_tomorrow AS depature_persons_for_tomorrow,
            mf.individual_revenue AS individual_revenue,
            mf.individual_room_revenue AS individual_room_revenue,
            mf.member_revenue AS member_revenue,
            mf.member_room_revenue AS member_room_revenue,
            mf.payment AS payment,
            mf.stay_adults AS stay_adults,
            mf.stay_children AS stay_children,
            mf.stay_infant AS stay_infant,
            mf.actual_arrival_child AS actual_arrival_child,
            mf.actual_arrival_infant AS actual_arrival_infant,
            mf.actual_arrival_room AS actual_arrival_room,
            mf.day_use_room AS day_use_room,
            mf.day_use_person AS day_use_person,
            summary_rt.stay_adults AS summary_stay_adults,
            summary_rt.stay_children AS summary_stay_children,
            summary_rt.arr_persons AS arr_persons,
            summary_rt.dep_persons AS dep_persons,
            summary_rt.canceled_persons AS canceled_persons,
            summary_rt.noshow_persons AS noshow_persons,
            summary_rt.room_revenue AS room_revenue,
            summary_rt.food_revenue AS food_revenue,
            summary_rt.other_revenue AS other_revenue,
            summary_rt.total_revenue AS total_revenue
        FROM mf
        LEFT JOIN summary_rt ON (summary_rt.business_date = mf.date) AND (summary_rt.room_type = mf.room_type_code)
        WHERE 1 AND (mf.room_class_code != 'HTL')
    ),
    final AS
    (
        SELECT
            date,
            binToString(property_id) AS property_id,
            binToString(organization_id) AS organization_id,
            sum(multiIf(room_class_code = 'STEN', coalesce(total_rooms_in_hotel, 0), 0)) AS total_rooms_in_hotel,
            sum(multiIf(room_class_code = 'STEN', coalesce(rooms_occupied, 0), 0)) AS rooms_occupied,
            sum(multiIf(room_class_code = 'STEN', coalesce(total_room_in_hotel_minus_ooo_rooms, 0), 0)) AS total_room_in_hotel_minus_ooo_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(available_rooms, 0), 0)) AS available_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(available_rooms_minus_ooo_rooms, 0), 0)) AS available_rooms_minus_ooo_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(complimentary_rooms, 0), 0)) AS complimentary_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(house_use_rooms, 0), 0)) AS house_use_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(rooms_occupied_minus_comp_and_house_use, 0), 0)) AS rooms_occupied_minus_comp_and_house_use,
            sum(multiIf(room_class_code = 'STEN', coalesce(rooms_occupied_minus_house_use, 0), 0)) AS rooms_occupied_minus_house_use,
            sum(multiIf(room_class_code = 'STEN', coalesce(rooms_occupied_minus_comp, 0), 0)) AS rooms_occupied_minus_comp,
            sum(multiIf(room_class_code = 'STEN', coalesce(out_of_order_rooms, 0), 0)) AS out_of_order_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(out_of_service_rooms, 0), 0)) AS out_of_service_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(stay_adults, 0), 0)) AS inhouse_adult,
            sum(multiIf(room_class_code = 'STEN', coalesce(stay_children, 0), 0)) AS inhouse_child,
            sum(multiIf(room_class_code = 'STEN', coalesce(stay_adults + stay_children, 0), 0)) AS total_inhouse_persons,
            sum(multiIf(room_class_code = 'STEN', coalesce(stay_adults + stay_children, 0), 0)) AS invidual_persons_inhouse,
            0 AS block_persons_inhouse,
            sum(multiIf(room_class_code = 'STEN', coalesce(member_persons_inhouse, 0), 0)) AS member_persons_inhouse,
            sum(multiIf(room_class_code = 'STEN', coalesce(vip_persons_inhouse, 0), 0)) AS vip_persons_inhouse,
            0 AS invidual_rooms_inhouse,
            sum(multiIf(room_class_code = 'STEN', coalesce(individual_rooms_inhouse, 0), 0)) AS individual_rooms_inhouse,
            0 AS block_rooms_inhouse,
            sum(multiIf(room_class_code = 'STEN', coalesce(company_rooms_inhouse, 0), 0)) AS company_rooms_inhouse,
            sum(multiIf(room_class_code = 'STEN', coalesce(travel_agent_rooms_inhouse, 0), 0)) AS travel_agent_rooms_inhouse,
            0 AS percentage_rooms_occupied,
            0 AS percentage_rooms_occupied_minus_comp_and_house,
            0 AS percentage_rooms_occupied_minus_comp_and_house_and_ooo,
            0 AS percentage_rooms_occupied_minus_comp,
            0 AS percentage_rooms_occupied_minus_house,
            0 AS percentage_rooms_occupied_minus_comp_and_ooo,
            0 AS percentage_rooms_occupied_minus_house_and_ooo,
            0 AS percentage_rooms_occupied_minus_ooo,
            sum(multiIf(room_class_code = 'STEN', coalesce(arrival_rooms, 0), 0)) AS arrival_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(arr_persons, 0), 0)) AS arrival_persons,
            sum(multiIf(room_class_code = 'STEN', coalesce(depature_rooms, 0), 0)) AS depature_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(depature_persons, 0), 0)) AS depature_persons,
            sum(multiIf(room_class_code = 'STEN', coalesce(individual_depature_rooms, 0), 0)) AS individual_depature_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(individual_depature_persons, 0), 0)) AS individual_depature_persons,
            sum(multiIf(room_class_code = 'STEN', coalesce(individual_member_depature_rooms, 0), 0)) AS individual_member_depature_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(individual_member_depature_persons, 0), 0)) AS individual_member_depature_persons,
            sum(multiIf(room_class_code = 'STEN', coalesce(member_departure_rooms, 0), 0)) AS member_departure_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(member_departure_persons, 0), 0)) AS member_departure_persons,
            sum(multiIf(room_class_code = 'STEN', coalesce(no_show_rooms, 0), 0)) AS no_show_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(noshow_persons, 0), 0)) AS no_show_persons,
            sum(multiIf(room_class_code = 'STEN', coalesce(cancelled_reservations_for_today, 0), 0)) AS cancelled_reservations_for_today,
            sum(multiIf(room_class_code = 'STEN', coalesce(reservations_made_today, 0), 0)) AS reservations_made_today,
            sum(multiIf(room_class_code = 'STEN', coalesce(reservations_cancellations_made_today, 0), 0)) AS reservations_cancellations_made_today,
            sum(multiIf(room_class_code = 'STEN', coalesce(clean_rooms, 0), 0)) AS clean_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(dirty_rooms, 0), 0)) AS dirty_rooms,
            sum(multiIf(room_class_code = 'STEN', coalesce(arrival_room_for_tomorrow, 0), 0)) AS arrival_room_for_tomorrow,
            sum(multiIf(room_class_code = 'STEN', coalesce(arrival_persons_for_tomorrow, 0), 0)) AS arrival_persons_for_tomorrow,
            sum(multiIf(room_class_code = 'STEN', coalesce(depature_room_for_tomorrow, 0), 0)) AS depature_room_for_tomorrow,
            sum(multiIf(room_class_code = 'STEN', coalesce(depature_persons_for_tomorrow, 0), 0)) AS depature_persons_for_tomorrow,
            sum(coalesce(room_revenue, 0)) AS room_revenue,
            sum(coalesce(food_revenue, 0)) AS food_and_beverage_revenue,
            sum(coalesce(other_revenue, 0)) AS other_revenue,
            sum(coalesce(total_revenue, 0)) AS total_revenue,
            0 AS block_revenue,
            0 AS block_room_revenue,
            sum(multiIf(room_class_code = 'STEN', coalesce(individual_revenue, 0), 0)) AS individual_revenue,
            sum(multiIf(room_class_code = 'STEN', coalesce(individual_room_revenue, 0), 0)) AS individual_room_revenue,
            sum(multiIf(room_class_code = 'STEN', coalesce(member_revenue, 0), 0)) AS member_revenue,
            sum(multiIf(room_class_code = 'STEN', coalesce(member_room_revenue, 0), 0)) AS member_room_revenue,
            0 AS total_revenue_per_person,
            sum(coalesce(payment, 0)) AS payment,
            0 AS adr,
            0 AS adr_minus_comp,
            0 AS adr_minus_house,
            0 AS adr_minus_comp_and_house,
            0 AS average_person_rate,
            0 AS average_person_per_block_rooms,
            0 AS averge_revenue_per_block_rooms,
            0 AS average_room_revenue_per_block_room,
            sum(multiIf(room_class_code = 'STEN', coalesce(stay_adults, 0), 0)) AS stay_adult,
            sum(multiIf(room_class_code = 'STEN', coalesce(stay_children, 0), 0)) AS stay_child,
            sum(multiIf(room_class_code = 'STEN', coalesce(stay_infant, 0), 0)) AS stay_infant,
            sum(multiIf(room_class_code = 'STEN', coalesce(arr_persons - actual_arrival_child, 0), 0)) AS actual_arrival_adult,
            sum(multiIf(room_class_code = 'STEN', coalesce(actual_arrival_child, 0), 0)) AS actual_arrival_child_origin,
            sum(multiIf(room_class_code = 'STEN', coalesce(actual_arrival_infant, 0), 0)) AS actual_arrival_infant,
            sum(multiIf(room_class_code = 'STEN', coalesce(actual_arrival_room, 0), 0)) AS actual_arrival_room,
            sum(multiIf(room_class_code = 'STEN', coalesce(day_use_room, 0), 0)) AS day_use_room,
            sum(multiIf(room_class_code = 'STEN', coalesce(day_use_person, 0), 0)) AS day_use_person
        FROM mf_agg
        GROUP BY
            1,
            2,
            3
        ORDER BY
            1 ASC,
            2 ASC
    )
SELECT
    date,
    property_id,
    organization_id,
    total_rooms_in_hotel,
    rooms_occupied,
    total_room_in_hotel_minus_ooo_rooms,
    available_rooms,
    available_rooms_minus_ooo_rooms,
    complimentary_rooms,
    house_use_rooms,
    rooms_occupied_minus_comp_and_house_use,
    rooms_occupied_minus_house_use,
    rooms_occupied_minus_comp,
    out_of_order_rooms,
    out_of_service_rooms,
    inhouse_adult,
    inhouse_child,
    total_inhouse_persons,
    invidual_persons_inhouse,
    block_persons_inhouse,
    member_persons_inhouse,
    vip_persons_inhouse,
    invidual_rooms_inhouse,
    individual_rooms_inhouse,
    block_rooms_inhouse,
    company_rooms_inhouse,
    travel_agent_rooms_inhouse,
    percentage_rooms_occupied,
    percentage_rooms_occupied_minus_comp_and_house,
    percentage_rooms_occupied_minus_comp_and_house_and_ooo,
    percentage_rooms_occupied_minus_comp,
    percentage_rooms_occupied_minus_house,
    percentage_rooms_occupied_minus_comp_and_ooo,
    percentage_rooms_occupied_minus_house_and_ooo,
    percentage_rooms_occupied_minus_ooo,
    arrival_rooms,
    arrival_persons,
    depature_rooms,
    depature_persons,
    individual_depature_rooms,
    individual_depature_persons,
    individual_member_depature_rooms,
    individual_member_depature_persons,
    member_departure_rooms,
    member_departure_persons,
    no_show_rooms,
    no_show_persons,
    cancelled_reservations_for_today,
    reservations_made_today,
    reservations_cancellations_made_today,
    clean_rooms,
    dirty_rooms,
    arrival_room_for_tomorrow,
    arrival_persons_for_tomorrow,
    depature_room_for_tomorrow,
    depature_persons_for_tomorrow,
    room_revenue,
    food_and_beverage_revenue,
    other_revenue,
    total_revenue,
    block_revenue,
    block_room_revenue,
    individual_revenue,
    individual_room_revenue,
    member_revenue,
    member_room_revenue,
    total_revenue_per_person,
    payment,
    adr,
    adr_minus_comp,
    adr_minus_house,
    adr_minus_comp_and_house,
    average_person_rate,
    average_person_per_block_rooms,
    averge_revenue_per_block_rooms,
    average_room_revenue_per_block_room,
    stay_adult,
    stay_child,
    stay_infant,
    actual_arrival_adult,
    actual_arrival_child_origin AS actual_arrival_child,
    actual_arrival_infant,
    actual_arrival_room,
    day_use_room,
    day_use_person,
    lower(hex(MD5(concat(toString(coalesce(date, '')), '-', toString(coalesce(property_id, '')), '-', toString(coalesce(organization_id, '')))))) AS Id
FROM final
```

## Metadata

- **Engine:** View
- **Columns:** 86
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:35
