# View: v_reservation_master_data

## DDL

```sql
CREATE VIEW datamart_v2.v_reservation_master_data UUID '455a1976-588c-43a0-a94c-d850d4ba5bba'
(
    `reservation_id` String,
    `profile_id` Nullable(String),
    `organization` Nullable(String),
    `property` Nullable(String),
    `booking_id` String,
    `party_id` String,
    `ref_number` Nullable(String),
    `group_code` Nullable(String),
    `creation_date` DateTime64(3, 'Asia/Bangkok'),
    `number_of_rooms` UInt8,
    `room` Nullable(String),
    `room_type` String,
    `room_type_to_charge` String,
    `zone` Nullable(String),
    `purpose_of_stay` Nullable(String),
    `adults` Int32,
    `children` Int32,
    `rate_code` String,
    `rate_amount` Nullable(Decimal(19, 4)),
    `market` Nullable(String),
    `status` String,
    `guest_name` String,
    `country` Nullable(String),
    `nationality` Nullable(String),
    `guest_phone` Nullable(String),
    `guest_email` Nullable(String),
    `vip` Nullable(String),
    `agent` String,
    `company` String,
    `booker` String,
    `booker_email` Nullable(String),
    `booker_phone` Nullable(String),
    `balance` Nullable(Decimal(19, 5)),
    `check_in` Nullable(Date),
    `check_out` Nullable(Date),
    `bookable_package` Nullable(String),
    `ta_rec_loc` Nullable(String),
    `staying_date` Date,
    `confirmation_number` Nullable(String),
    `agent_alias` Nullable(String),
    `company_alias` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `created_by_name` Nullable(String),
    `comment` Nullable(String),
    `internal_comment` Nullable(String),
    `allotment_id` Nullable(String),
    `allotment_name` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `special_request` Nullable(String),
    `promotion_code` Nullable(String),
    `fix_charge` Nullable(Decimal(38, 2)),
    `package_bookable` Nullable(Decimal(38, 2)),
    `total_amount` Nullable(Decimal(38, 4))
)
AS WITH
    reservation AS
    (
        SELECT
            Id,
            PropertyId,
            ReservationId,
            ConfirmationNumber,
            ItineraryNumber,
            RefNumber,
            BlockBookingCode,
            BookingDate,
            AssignedRoomNumber,
            numberOfAdult,
            numberOfChild,
            MarketCode,
            Status,
            mainGuestProfileId,
            TravelAgentProfileId,
            CompanyProfileId,
            BookerProfileId,
            Balance,
            ArrivalDate,
            DepartureDate,
            TaRecLoc,
            SrcConfirmationNumber,
            CreatedByName,
            Comment,
            internalComment,
            promotionCode,
            PurposeOfStayId
        FROM vp_prod_ops_front_office.Reservation
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    reservation_room_rate AS
    (
        SELECT
            ReservationId,
            PropertyId,
            StayingDate,
            RoomTypeCode,
            RoomTypeToCharge,
            EffectiveRatePlanCode,
            EffectiveRateAmount,
            Packages,
            IsDeleted
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE ((IsDeleted = 0) AND (excludeProperty(binToString(PropertyId)) = 1)) AND ((StayingDate >= getPreviousYear(today())) OR ((binToString(PropertyId) IN ('5ef5c725-d49d-4413-a9ce-3f5966906972', 'bb871f8a-9159-a65b-a2cd-f39a19030afa', 'f89849e9-0a10-17c0-16e7-7abaa8f06808')) AND (StayingDate >= getPreviousYear('2025-01-01'))))
    ),
    reservation_room_rate_team_3 AS
    (
        SELECT
            ReservationID,
            StayDate,
            AllotmentId
        FROM vp_prod_res_booking.ReservationRoomRate
    ),
    profile_guest AS
    (
        SELECT
            Id,
            ReferenceId,
            LastName,
            FirstName,
            CountryCode,
            Country,
            Nationality,
            Phone,
            Email,
            VipCode
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE excludeProperty(PropertyId) = 1
    ),
    profile AS
    (
        SELECT
            Id,
            PropertyId,
            LastName,
            FirstName,
            CountryCode,
            NationalityCode,
            PhoneNumber,
            Email
        FROM vp_prod_ops_pms_profile.Profile
        WHERE excludeProperty(PropertyId) = 1
    ),
    profile_agent_company AS
    (
        SELECT
            id,
            reservation_id,
            last_name,
            first_name,
            alias_name
        FROM datamart_v2.v_stg__profile_alias
    ),
    profile_booker AS
    (
        SELECT
            Id,
            LastName,
            FirstName,
            Email,
            Phone
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE excludeProperty(PropertyId) = 1
    ),
    check_in AS
    (
        SELECT
            ReservationId,
            PropertyId,
            ActualCheckInDate,
            ActualCheckoutDate
        FROM vp_prod_ops_front_office.CheckIn
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    pro_room_type AS
    (
        SELECT
            code,
            hotelId,
            roomClassId,
            isDeleted
        FROM vp_prod_pms_property.pro_room_type
    ),
    pro_room_class AS
    (
        SELECT
            id,
            hotelId,
            code
        FROM vp_prod_pms_property.pro_room_class
    ),
    purpose_of_stay AS
    (
        SELECT
            Id,
            Code
        FROM vp_prod_ops_front_office.PurposeOfStay
    ),
    pro_hotel AS
    (
        SELECT
            id,
            code,
            organizationId
        FROM vp_prod_pms_property.pro_hotel
        WHERE excludeProperty(id) = 1
    ),
    cts_organization AS
    (
        SELECT
            id,
            name
        FROM vp_prod_cts_customer.cts_organization
    ),
    allotment AS
    (
        SELECT
            id,
            propertyId,
            name
        FROM vp_prod_pms_rate.Allotment
        WHERE excludeProperty(binToString_1(propertyId)) = 1
    ),
    special_request AS
    (
        SELECT
            ReservationId,
            groupConcatDistinct(Name) AS special_request
        FROM vp_prod_ops_front_office.SpecialRequest
        GROUP BY 1
    ),
    automation_posting AS
    (
        SELECT
            ReservationId,
            PropertyId,
            ExecuteDate,
            Type,
            Price,
            Quantity,
            PackageType,
            State
        FROM vp_prod_ops_transaction_account.AutomationPostingActivity
        WHERE excludeProperty(PropertyId) = 1
    ),
    add_amount AS
    (
        SELECT
            ReservationId,
            ExecuteDate,
            sum(multiIf(Type = 'FIXED_CHARGE', Price * Quantity, 0)) AS fix_charge,
            sum(multiIf(PackageType = 'BOOKABLE', Price, 0)) AS package_bookable,
            sum(multiIf(PackageType = 'EXCLUDE', Price, 0)) AS package_exclude
        FROM automation_posting
        WHERE (1 AND (State = 1)) AND (Price != 0)
        GROUP BY
            1,
            2
    ),
    final_table AS
    (
        SELECT
            binToString(reservation.Id) AS reservation_id,
            profile.Id AS profile_id,
            cts_organization.name AS organization,
            pro_hotel.code AS property,
            reservation.ConfirmationNumber AS booking_id,
            reservation.ItineraryNumber AS party_id,
            reservation.RefNumber AS ref_number,
            reservation.BlockBookingCode AS group_code,
            toTimezone(reservation.BookingDate, 'Asia/Bangkok') AS creation_date,
            1 AS number_of_rooms,
            reservation.AssignedRoomNumber AS room,
            reservation_room_rate.RoomTypeCode AS room_type,
            reservation_room_rate.RoomTypeToCharge AS room_type_to_charge,
            pro_room_class.code AS zone,
            purpose_of_stay.Code AS purpose_of_stay,
            coalesce(reservation.numberOfAdult, 0) AS adults,
            coalesce(reservation.numberOfChild, 0) AS children,
            reservation_room_rate.EffectiveRatePlanCode AS rate_code,
            reservation_room_rate.EffectiveRateAmount AS rate_amount,
            reservation.MarketCode AS market,
            reservation.Status AS status,
            multiIf(isNotNull(profile_guest.ReferenceId) AND isNotNull(profile.Id), concat(coalesce(profile.LastName, ''), ' ', coalesce(profile.FirstName, '')), concat(coalesce(profile_guest.LastName, ''), ' ', coalesce(profile_guest.FirstName, ''))) AS guest_name,
            multiIf(isNotNull(profile_guest.ReferenceId) AND isNotNull(profile.CountryCode), profile.CountryCode, isNotNull(profile_guest.CountryCode), profile_guest.CountryCode, profile_guest.Country) AS country,
            multiIf(isNotNull(profile_guest.ReferenceId) AND isNotNull(profile.NationalityCode), profile.NationalityCode, profile_guest.Nationality) AS nationality,
            multiIf(isNotNull(profile_guest.ReferenceId), profile.PhoneNumber, profile_guest.Phone) AS guest_phone,
            multiIf(isNotNull(profile_guest.ReferenceId), profile.Email, profile_guest.Email) AS guest_email,
            profile_guest.VipCode AS vip,
            concat(coalesce(profile_agent.last_name, ''), ' ', coalesce(profile_agent.first_name, '')) AS agent,
            concat(coalesce(profile_company.last_name, ''), ' ', coalesce(profile_company.first_name, '')) AS company,
            concat(coalesce(profile_booker.LastName, ''), ' ', coalesce(profile_booker.FirstName, '')) AS booker,
            profile_booker.Email AS booker_email,
            profile_booker.Phone AS booker_phone,
            reservation.Balance AS balance,
            multiIf(reservation.Status IN ('Inhouse', 'Checkout'), toDate(check_in.ActualCheckInDate), toDate(reservation.ArrivalDate)) AS check_in,
            multiIf(reservation.Status = 'Checkout', DATE(check_in.ActualCheckoutDate), DATE(reservation.DepartureDate)) AS check_out,
            reservation_room_rate.Packages AS bookable_package,
            reservation.TaRecLoc AS ta_rec_loc,
            toDate(reservation_room_rate.StayingDate) AS staying_date,
            reservation.SrcConfirmationNumber AS confirmation_number,
            profile_agent.alias_name AS agent_alias,
            profile_company.alias_name AS company_alias,
            pro_hotel.id AS property_id,
            pro_hotel.organizationId AS organization_id,
            reservation.CreatedByName AS created_by_name,
            substring(reservation.Comment, 1, 30000) AS comment,
            substring(reservation.internalComment, 1, 30000) AS internal_comment,
            reservation_room_rate_team_3.AllotmentId AS allotment_id,
            allotment.name AS allotment_name,
            now('Asia/Bangkok') AS processing_time,
            special_request.special_request AS special_request,
            reservation.promotionCode AS promotion_code,
            add_amount.fix_charge AS fix_charge,
            add_amount.package_bookable AS package_bookable,
            (reservation_room_rate.EffectiveRateAmount + add_amount.fix_charge) + add_amount.package_bookable AS total_amount
        FROM reservation
        INNER JOIN reservation_room_rate ON reservation.ReservationId = reservation_room_rate.ReservationId
        LEFT JOIN profile_guest ON reservation.mainGuestProfileId = profile_guest.Id
        LEFT JOIN profile ON profile_guest.ReferenceId = profile.Id
        LEFT JOIN profile_agent_company AS profile_agent ON (binToString(reservation.TravelAgentProfileId) = profile_agent.id) AND (binToString(reservation.ReservationId) = profile_agent.reservation_id)
        LEFT JOIN profile_agent_company AS profile_company ON (binToString(reservation.CompanyProfileId) = profile_company.id) AND (binToString(reservation.ReservationId) = profile_company.reservation_id)
        LEFT JOIN profile_booker ON reservation.BookerProfileId = profile_booker.Id
        LEFT JOIN check_in ON reservation.ReservationId = check_in.ReservationId
        LEFT JOIN pro_room_type ON ((reservation_room_rate.RoomTypeCode = pro_room_type.code) AND (binToString(reservation.PropertyId) = pro_room_type.hotelId)) AND (pro_room_type.isDeleted = 0)
        LEFT JOIN pro_room_class ON (pro_room_type.roomClassId = pro_room_class.id) AND (binToString(reservation.PropertyId) = pro_room_class.hotelId)
        LEFT JOIN purpose_of_stay ON reservation.PurposeOfStayId = purpose_of_stay.Id
        LEFT JOIN pro_hotel ON binToString(reservation.PropertyId) = pro_hotel.id
        LEFT JOIN cts_organization ON pro_hotel.organizationId = cts_organization.id
        LEFT JOIN reservation_room_rate_team_3 ON (binToString(reservation.ReservationId) = binToString_35(reservation_room_rate_team_3.ReservationID)) AND (DATE(reservation_room_rate_team_3.StayDate) = reservation_room_rate.StayingDate)
        LEFT JOIN allotment ON reservation_room_rate_team_3.AllotmentId = binToString_1(allotment.id)
        LEFT JOIN special_request ON reservation.ReservationId = special_request.ReservationId
        LEFT JOIN add_amount ON (binToString(reservation.ReservationId) = add_amount.ReservationId) AND (reservation_room_rate.StayingDate = add_amount.ExecuteDate)
    )
SELECT *
FROM final_table
WHERE isNotNull(staying_date)
LIMIT 1 BY
    reservation_id,
    staying_date
```

## Metadata

- **Engine:** View
- **Columns:** 54
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:45
