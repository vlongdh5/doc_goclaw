# View: v_birthday

## DDL

```sql
CREATE VIEW datamart_v2.v_birthday UUID 'ab374b27-7b5f-4c4d-8fc3-fab4c9e6a11a'
(
    `id` Nullable(String),
    `arrival_date` Date,
    `departure_date` Date,
    `room_type_code` String,
    `resv_status` String,
    `guest_name` String,
    `guest_status` Nullable(String),
    `code` Nullable(String),
    `vip_code` Nullable(String),
    `country` Nullable(String),
    `dob` Nullable(Date32),
    `day` Nullable(UInt8),
    `month` Nullable(UInt8),
    `ta_com_name` Nullable(String),
    `room_number` Nullable(String),
    `profile_type` Nullable(String),
    `confirmation_number` String,
    `property_id` Nullable(String),
    `organization_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok')
)
AS WITH
    reservation AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.Reservation
        WHERE excludeProperty(binToString(PropertyId)) = 1
    ),
    pro_hotel AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_hotel
    ),
    pms_profile AS
    (
        SELECT
            *,
            trimBoth(concat(coalesce(LastName, ''), ' ', coalesce(FirstName, ''))) AS full_name
        FROM vp_prod_ops_front_office.PmsProfile
        WHERE excludeProperty(PropertyId) = 1
    ),
    staying AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.Staying
    ),
    company AS
    (
        SELECT *
        FROM pms_profile
        WHERE ProfileType = 'Company'
    ),
    travel_agent AS
    (
        SELECT *
        FROM pms_profile
        WHERE ProfileType = 'TravelAgent'
    )
SELECT
    hex(staying.Id) AS id,
    reservation.ArrivalDate AS arrival_date,
    reservation.DepartureDate AS departure_date,
    reservation.RoomTypeCode AS room_type_code,
    reservation.Status AS resv_status,
    pms_profile.full_name AS guest_name,
    staying.Status AS guest_status,
    pro_hotel.code AS code,
    pms_profile.VipCode AS vip_code,
    pms_profile.Country AS country,
    pms_profile.Dob AS dob,
    toDayOfMonth(pms_profile.Dob) AS day,
    toMonth(pms_profile.Dob) AS month,
    multiIf(isNull(reservation.TravelAgentProfileId) AND isNotNull(reservation.CompanyProfileId), company.full_name, isNotNull(reservation.TravelAgentProfileId) AND isNull(reservation.CompanyProfileId), travel_agent.full_name, isNotNull(reservation.TravelAgentProfileId) AND isNotNull(reservation.CompanyProfileId), concat(company.full_name, '/', travel_agent.full_name), NULL) AS ta_com_name,
    reservation.AssignedRoomNumber AS room_number,
    pms_profile.ProfileType AS profile_type,
    reservation.ConfirmationNumber AS confirmation_number,
    pro_hotel.id AS property_id,
    pro_hotel.organizationId AS organization_id,
    now('Asia/Bangkok') AS processing_time
FROM reservation
LEFT JOIN pro_hotel ON binToString(reservation.PropertyId) = pro_hotel.id
LEFT JOIN pms_profile ON reservation.ReservationId = pms_profile.ReservationId
LEFT JOIN staying ON staying.ProfileId = pms_profile.Id
LEFT JOIN company ON (reservation.ReservationId = company.ReservationId) AND (company.Id = reservation.CompanyProfileId)
LEFT JOIN travel_agent ON (reservation.ReservationId = travel_agent.ReservationId) AND (travel_agent.Id = reservation.TravelAgentProfileId)
WHERE ((reservation.Status NOT IN ('Canceled', 'Noshow')) AND (reservation.RoomTypeCode NOT IN ('PM', 'PF'))) AND (pms_profile.ProfileType IN ('MainGuest', 'AccompanyGuest')) AND isNotNull(pms_profile.Dob)
```

## Metadata

- **Engine:** View
- **Columns:** 20
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:29
