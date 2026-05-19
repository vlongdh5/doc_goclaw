# View: v_cirrus_otb

## DDL

```sql
CREATE VIEW datamart_v2.v_cirrus_otb UUID 'c4d3b477-09e9-471f-a7a3-4fcde0c0f415'
(
    `business_date` Date,
    `resort` Nullable(String),
    `event_type` String,
    `event_id` String,
    `considered_date` Nullable(Date32),
    `allotment_header_id` Nullable(String),
    `room_category` String,
    `room_class` Nullable(String),
    `market_code` Nullable(String),
    `source_code` Nullable(String),
    `rate_code` Nullable(String),
    `region_code` String,
    `group_id` String,
    `resv_type` String,
    `resv_inv_type` Nullable(String),
    `pseudo_room_yn` String,
    `arr_rooms` UInt8,
    `adults` Nullable(Int64),
    `children` Int32,
    `dep_rooms` UInt8,
    `no_rooms` Nullable(Int32),
    `oo_rooms` UInt8,
    `os_room` UInt8,
    `gross_rate` Nullable(Decimal(19, 4)),
    `remaining_block_rooms` Nullable(Int32),
    `pickedup_block_rooms` Nullable(Int32),
    `single_occupancy` Nullable(Int32),
    `multiple_occupancy` Nullable(Int32),
    `arr_persons` Int64,
    `dep_persons` Int64,
    `day_use_rooms` UInt8,
    `day_use_persons` Int64,
    `resv_status` Nullable(String),
    `day_use_yn` String,
    `net_room_revenue` Decimal(38, 2),
    `extra_revenue` Decimal(38, 2),
    `room_revenue` Decimal(38, 2),
    `food_revenue` Decimal(38, 2),
    `other_revenue` Decimal(38, 2),
    `total_revenue` Decimal(38, 2),
    `non_revenue` Decimal(38, 2),
    `room_revenue_tax` Decimal(38, 2),
    `food_revenue_tax` Decimal(38, 2),
    `other_revenue_tax` Decimal(38, 2),
    `total_revenue_tax` Decimal(38, 2),
    `non_revenue_tax` Decimal(38, 2),
    `quantity` UInt8,
    `trunc_begin_date` Nullable(Date32),
    `trunc_end_date` Nullable(Date32),
    `business_date_created` Nullable(DateTime64(3)),
    `sys_date_created` DateTime64(3),
    `sys_date_modified` Nullable(DateTime64(3)),
    `booked_room_category` String,
    `room_type` Nullable(String),
    `rm_type_charge` Nullable(String),
    `gender` Nullable(String),
    `city` Nullable(String),
    `postal_code` Nullable(String),
    `vip` Nullable(String),
    `res_insert_source` Nullable(String),
    `company_id` Nullable(String),
    `agent_id` Nullable(String),
    `source_profile_id` Nullable(String),
    `country` Nullable(String),
    `nationality` Nullable(String),
    `property_id` Nullable(String),
    `organization_id` Nullable(String)
)
AS WITH
    pro_hotel AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_hotel
        WHERE excludeProperty(id) = 1
    ),
    pro_room_type AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_room_type
        WHERE isPseudo = 0
    ),
    pro_room_class AS
    (
        SELECT *
        FROM vp_prod_pms_property.pro_room_class
    ),
    pms_profile AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.PmsProfile
    ),
    reservation AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.Reservation
        WHERE (Status != 'Checkout') AND (excludeProperty(binToString(PropertyId)) = 1)
    ),
    reservation_room_rate AS
    (
        SELECT *
        FROM vp_prod_ops_front_office.ReservationRoomRate
        WHERE (IsDeleted = 0) AND (StayingDate >= today())
    ),
    res_booking AS
    (
        SELECT *
        FROM vp_prod_res_booking.Reservation
        WHERE excludeProperty(PropertyID) = 1
    ),
    post_transaction_forecast AS
    (
        SELECT
            f.OriginalConfirmationNumber AS original_confirmation_number,
            f.BusinessDate AS business_date,
            f.TransactionType AS transaction_type,
            f1.CategoryCode AS parent_category_code,
            f1.TransactionType AS parent_transaction_type,
            coalesce(f.GenerateType, '') AS generate_type,
            f.CategoryCode AS category_code,
            sum(coalesce(f.Amount, 0)) AS amount
        FROM vp_prod_ops_transaction_account.PostTransactionForecast AS f
        LEFT JOIN vp_prod_ops_transaction_account.PostTransactionForecast AS f1 ON f.ParentId = f1.Id
        WHERE 1 AND (f.State = 1) AND (bitAnd(f.IncludeExclude, 1) = 1) AND (f.BusinessDate >= today()) AND (excludeProperty(f.PropertyId) = 1)
        GROUP BY
            1,
            2,
            3,
            4,
            5,
            6,
            7
    ),
    ptf AS
    (
        SELECT
            original_confirmation_number,
            business_date,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type = 'LODGING') AND (generate_type IN ('NET', 'BASE')), coalesce(amount, 0), 0)) AS net_room_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type = 'LODGING') AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS room_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type = 'FOOD_BEVERAGE') AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS food_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type NOT IN ('LODGING', 'FOOD_BEVERAGE')) AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS other_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS total_revenue,
            sum(multiIf((category_code IN ('NONREVENUE', 'PAIDOUT')) AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS non_revenue,
            sum(coalesce(amount, 0)) AS total_amount,
            sum(multiIf((parent_transaction_type = 'LODGING') AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS room_revenue_tax,
            sum(multiIf((parent_transaction_type = 'FOOD_BEVERAGE') AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS food_revenue_tax,
            sum(multiIf((parent_transaction_type NOT IN ('LODGING', 'FOOD_BEVERAGE')) AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS other_revenue_tax,
            sum(multiIf((parent_category_code = 'REVENUE') AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS total_revenue_tax,
            sum(multiIf((parent_category_code IN ('NONREVENUE', 'PAIDOUT')) AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS non_revenue_tax,
            sum(multiIf(generate_type IN ('TAX', 'TAX20', 'TAX30'), coalesce(amount, 0), 0)) AS total_tax,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type != 'LODGING') AND (generate_type IN ('NET', 'BASE')), coalesce(amount, 0), 0)) AS extra_revenue
        FROM post_transaction_forecast
        GROUP BY
            1,
            2
    ),
    type_r AS
    (
        SELECT
            today() AS business_date,
            h.code AS resort,
            'R' AS event_type,
            r.ConfirmationNumber AS event_id,
            rr.StayingDate AS considered_date,
            coalesce(r.BlockBookingCode, '') AS allotment_header_id,
            rr.RoomTypeCode AS room_category,
            rc.code AS room_class,
            r.MarketCode AS market_code,
            br.SourceCode AS source_code,
            rr.EffectiveRatePlanCode AS rate_code,
            '' AS region_code,
            '' AS group_id,
            multiIf(isNull(r.BlockBookingId), 'Individual', 'Block') AS resv_type,
            multiIf(r.Status = 'Canceled', 'C', 'D') AS resv_inv_type,
            'N' AS pseudo_room_yn,
            multiIf(r.ArrivalDate = today(), 1, 0) AS arr_rooms,
            coalesce(rr.NumberOfAdult, 0) AS adults,
            coalesce(rr.NumberOfChild, 0) AS children,
            multiIf(r.DepartureDate = today(), 1, 0) AS dep_rooms,
            1 AS no_rooms,
            0 AS oo_rooms,
            0 AS os_room,
            rr.EffectiveRateAmount AS gross_rate,
            1 AS remaining_block_rooms,
            1 AS pickedup_block_rooms,
            multiIf(rr.NumberOfAdult = 1, 1, 0) AS single_occupancy,
            multiIf(rr.NumberOfAdult = 1, 0, 1) AS multiple_occupancy,
            multiIf(r.ArrivalDate = today(), coalesce(rr.NumberOfAdult, 0) + coalesce(rr.NumberOfChild, 0), 0) AS arr_persons,
            multiIf(r.DepartureDate = today(), coalesce(rr.NumberOfAdult, 0) + coalesce(rr.NumberOfChild, 0), 0) AS dep_persons,
            multiIf(r.IsDayUse = 1, 1, 0) AS day_use_rooms,
            multiIf(r.IsDayUse = 1, coalesce(rr.NumberOfAdult, 0) + coalesce(rr.NumberOfChild, 0), 0) AS day_use_persons,
            r.Status AS resv_status,
            multiIf(r.IsDayUse = 1, 'Y', 'N') AS day_use_yn,
            coalesce(ptf.net_room_revenue, 0) AS net_room_revenue,
            coalesce(ptf.extra_revenue, 0) AS extra_revenue,
            coalesce(ptf.room_revenue, 0) AS room_revenue,
            coalesce(ptf.food_revenue, 0) AS food_revenue,
            coalesce(ptf.other_revenue, 0) AS other_revenue,
            coalesce(ptf.total_revenue, 0) AS total_revenue,
            coalesce(ptf.non_revenue, 0) AS non_revenue,
            coalesce(ptf.room_revenue_tax, 0) AS room_revenue_tax,
            coalesce(ptf.food_revenue_tax, 0) AS food_revenue_tax,
            coalesce(ptf.other_revenue_tax, 0) AS other_revenue_tax,
            coalesce(ptf.total_revenue_tax, 0) AS total_revenue_tax,
            coalesce(ptf.non_revenue_tax, 0) AS non_revenue_tax,
            1 AS quantity,
            r.ArrivalDate AS trunc_begin_date,
            r.DepartureDate AS trunc_end_date,
            r.BizDateCreated AS business_date_created,
            coalesce(r.CreatedAt, r.BookingDate) AS sys_date_created,
            r.ModifiedAt AS sys_date_modified,
            r.OriginalRoomTypeCode AS booked_room_category,
            r.RoomTypeCode AS room_type,
            rr.RoomTypeToCharge AS rm_type_charge,
            pp.Gender AS gender,
            pp.City AS city,
            pp.PostalCode AS postal_code,
            pp.VipLevel AS vip,
            r.SourceCode AS res_insert_source,
            cp.ReferenceId AS company_id,
            ap.ReferenceId AS agent_id,
            binToString(r.SourceProfileId) AS source_profile_id,
            pp.Country AS country,
            pp.Nationality AS nationality,
            binToString(r.PropertyId) AS property_id,
            binToString(r.OrganizationId) AS organization_id
        FROM reservation AS r
        INNER JOIN reservation_room_rate AS rr ON r.ReservationId = rr.ReservationId
        INNER JOIN pro_hotel AS h ON binToString(r.PropertyId) = h.id
        INNER JOIN pro_room_type AS rt ON binToString(r.RoomTypeId) = rt.id
        LEFT JOIN pro_room_class AS rc ON rt.roomClassId = rc.id
        LEFT JOIN pms_profile AS pp ON (pp.ReservationId = r.ReservationId) AND (r.mainGuestProfileId = pp.Id)
        LEFT JOIN pms_profile AS cp ON (cp.ReservationId = r.ReservationId) AND (cp.Id = r.CompanyProfileId)
        LEFT JOIN pms_profile AS ap ON (ap.ReservationId = r.ReservationId) AND (ap.Id = r.TravelAgentProfileId)
        LEFT JOIN res_booking AS br ON r.ConfirmationNumber = br.RoomConfirmationNumber
        LEFT JOIN ptf ON (r.ConfirmationNumber = ptf.original_confirmation_number) AND (rr.StayingDate = ptf.business_date)
    ),
    post_transaction_blocking_forecast AS
    (
        SELECT
            f.ReservationId AS reservation_id,
            f.BusinessDate AS business_date,
            f.TransactionType AS transaction_type,
            f.ConfirmationNumber,
            f1.CategoryCode AS parent_category_code,
            f1.TransactionType AS parent_transaction_type,
            coalesce(f.GenerateType, '') AS generate_type,
            f.CategoryCode AS category_code,
            f.RateCode AS rate_code,
            f.RoomTypeCode AS room_type_code,
            sum(coalesce(f.Amount, 0)) AS amount
        FROM vp_prod_ops_transaction_account.PostTransactionBlockingForecast AS f
        LEFT JOIN vp_prod_ops_transaction_account.PostTransactionBlockingForecast AS f1 ON f.ParentId = f1.Id
        WHERE 1 AND (f.State = 1) AND (bitAnd(f.IncludeExclude, 1) = 1) AND (f.BusinessDate >= today()) AND (excludeProperty(PropertyId) = 1)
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
            10
    ),
    ptbf AS
    (
        SELECT
            reservation_id,
            business_date,
            rate_code,
            room_type_code,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type = 'LODGING') AND (generate_type IN ('NET', 'BASE')), coalesce(amount, 0), 0)) AS net_room_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type = 'LODGING') AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS room_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type = 'FOOD_BEVERAGE') AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS food_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type NOT IN ('LODGING', 'FOOD_BEVERAGE')) AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS other_revenue,
            sum(multiIf((category_code = 'REVENUE') AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS total_revenue,
            sum(multiIf((category_code IN ('NONREVENUE', 'PAIDOUT')) AND (generate_type NOT IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS non_revenue,
            sum(coalesce(amount, 0)) AS total_amount,
            sum(multiIf((parent_transaction_type = 'LODGING') AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS room_revenue_tax,
            sum(multiIf((parent_transaction_type = 'FOOD_BEVERAGE') AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS food_revenue_tax,
            sum(multiIf((parent_transaction_type NOT IN ('LODGING', 'FOOD_BEVERAGE')) AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS other_revenue_tax,
            sum(multiIf((parent_category_code = 'REVENUE') AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS total_revenue_tax,
            sum(multiIf((parent_category_code IN ('NONREVENUE', 'PAIDOUT')) AND (generate_type IN ('TAX', 'TAX20', 'TAX30')), coalesce(amount, 0), 0)) AS non_revenue_tax,
            sum(multiIf(generate_type IN ('TAX', 'TAX20', 'TAX30'), coalesce(amount, 0), 0)) AS total_tax,
            sum(multiIf((category_code = 'REVENUE') AND (transaction_type != 'LODGING') AND (generate_type IN ('NET', 'BASE')), coalesce(amount, 0), 0)) AS extra_revenue
        FROM post_transaction_blocking_forecast
        GROUP BY
            1,
            2,
            3,
            4
    ),
    otb AS
    (
        SELECT *
        FROM vp_prod_pms_rate.ReportOnTheBook
        WHERE 1 AND (date >= today()) AND (bizDate = today()) AND (excludeProperty(propertyId) = 1) AND (roomTypeCode NOT IN ('PM', 'PF'))
    ),
    allotment AS
    (
        SELECT
            a.id AS allotment_id,
            ta.p_id AS profile_id,
            a.market_code AS market_code,
            a.source_code AS source_code,
            a.nationality AS nationality
        FROM
        (
            SELECT
                a.uuid_id AS id,
                a.uuid_dcId AS dc_id,
                a.nationality AS nationality,
                m.code AS market_code,
                s.code AS source_code
            FROM vp_prod_pms_rate.Allotment AS a
            LEFT JOIN vp_prod_pms_rate.Market AS m ON a.market = m.id
            LEFT JOIN vp_prod_pms_rate.Source AS s ON a.source = s.id
            WHERE excludeProperty(a.uuid_propertyId) = 1
        ) AS a
        LEFT JOIN
        (
            SELECT
                binToString_35(ta.DistributionChannelId) AS dc_id,
                first_value(pp.Id) AS p_id
            FROM vp_prod_ptn_ta.TravelAgents AS ta
            INNER JOIN vp_prod_ops_pms_profile.Profile AS pp ON pp.ReferenceId = binToString_35(ta.Id)
            WHERE (ta.Status = 0) AND (pp.State = 'ACTIVE')
            GROUP BY 1
        ) AS ta ON ta.dc_id = a.dc_id
    ),
    block_booking AS
    (
        SELECT
            binToString(bb.Id) AS b_id,
            coalesce(ta.Id, '') AS agent_code,
            coalesce(co.Id, '') AS company_code,
            m.code AS market,
            s.code AS source,
            bb.Nationality AS nationality,
            bb.Country AS country
        FROM vp_prod_ops_front_office.BlockBookingV2 AS bb
        LEFT JOIN vp_prod_ops_pms_profile.Profile AS ta ON (binToString(bb.TravelAgentId) = ta.Id) AND (ta.ProfileType = 'TravelAgent')
        LEFT JOIN vp_prod_ops_pms_profile.Profile AS co ON (binToString(bb.CompanyId) = co.Id) AND (co.ProfileType = 'Company')
        LEFT JOIN vp_prod_pms_rate.Market AS m ON bb.Market = m.id
        LEFT JOIN vp_prod_pms_rate.Source AS s ON bb.Source = s.id
    ),
    type_b AS
    (
        SELECT
            today() AS business_date,
            h.code AS resort,
            'B' AS event_type,
            '' AS event_id,
            otb.date AS considered_date,
            coalesce(otb.allotmentGroupCode, otb.allotmentCode) AS allotment_header_id,
            '' AS room_category,
            rc.code AS room_class,
            coalesce(bb.market, a_p.market_code) AS market_code,
            coalesce(bb.source, a_p.source_code) AS source_code,
            otb.ratePlanCode AS rate_code,
            '' AS region_code,
            '' AS group_id,
            '' AS resv_type,
            multiIf(otb.allotmentType = 0, 'T', otb.allotmentType = 1, 'D', otb.status IN (0, 1), 'T', otb.status IN (2, 3, 6), 'D', otb.status IN (4, 5), 'C', NULL) AS resv_inv_type,
            'N' AS pseudo_room_yn,
            0 AS arr_rooms,
            otb.paxRoom * otb.remainNumber AS adults,
            0 AS children,
            0 AS dep_rooms,
            otb.remainNumber AS no_rooms,
            0 AS oo_rooms,
            0 AS os_room,
            otb.totalAmount AS gross_rate,
            otb.remainNumber AS remaining_block_rooms,
            otb.pickupNumber AS pickedup_block_rooms,
            multiIf(otb.paxRoom = 1, otb.remainNumber, 0) AS single_occupancy,
            multiIf(otb.paxRoom > 1, otb.remainNumber, 0) AS multiple_occupancy,
            0 AS arr_persons,
            0 AS dep_persons,
            0 AS day_use_rooms,
            0 AS day_use_persons,
            multiIf(otb.allotmentType = 0, 'ALLOTMENT', otb.allotmentType = 1, 'ACTUAL', otb.status = 0, 'WAITLIST', otb.status = 1, 'INQUIRY', otb.status = 2, 'TENTATIVE', otb.status = 3, 'DEFINITE', otb.status = 4, 'REFUSED', otb.status = 5, 'CANCELLED', otb.status = 6, 'ACTUAL', NULL) AS resv_status,
            'N' AS day_use_yn,
            coalesce(ptbf.net_room_revenue, 0) AS net_room_revenue,
            coalesce(ptbf.extra_revenue, 0) AS extra_revenue,
            coalesce(ptbf.room_revenue, 0) AS room_revenue,
            coalesce(ptbf.food_revenue, 0) AS food_revenue,
            coalesce(ptbf.other_revenue, 0) AS other_revenue,
            coalesce(ptbf.total_revenue, 0) AS total_revenue,
            coalesce(ptbf.non_revenue, 0) AS non_revenue,
            coalesce(ptbf.room_revenue_tax, 0) AS room_revenue_tax,
            coalesce(ptbf.food_revenue_tax, 0) AS food_revenue_tax,
            coalesce(ptbf.other_revenue_tax, 0) AS other_revenue_tax,
            coalesce(ptbf.total_revenue_tax, 0) AS total_revenue_tax,
            coalesce(ptbf.non_revenue_tax, 0) AS non_revenue_tax,
            0 AS quantity,
            otb.allotmentFromDate AS trunc_begin_date,
            otb.allotmentToDate AS trunc_end_date,
            otb.createdAt AS business_date_created,
            otb.createdAt AS sys_date_created,
            otb.updatedAt AS sys_date_modified,
            '' AS booked_room_category,
            otb.roomTypeCode AS room_type,
            otb.roomTypeCode AS rm_type_charge,
            '' AS gender,
            '' AS city,
            '' AS postal_code,
            '' AS vip,
            coalesce(bb.source, a_p.source_code) AS res_insert_source,
            coalesce(bb.company_code, '') AS company_id,
            multiIf(otb.allotmentType IN (0, 1), coalesce(a_p.profile_id, ''), coalesce(bb.agent_code, '')) AS agent_id,
            '' AS source_profile_id,
            coalesce(bb.country, a_p.nationality) AS country,
            coalesce(bb.nationality, a_p.nationality) AS nationality,
            otb.propertyId AS property_id,
            otb.orgId AS organization_id
        FROM otb
        INNER JOIN pro_hotel AS h ON otb.propertyId = h.id
        INNER JOIN pro_room_type AS rt ON otb.roomTypeId = rt.id
        LEFT JOIN pro_room_class AS rc ON rt.roomClassId = rc.id
        LEFT JOIN ptbf ON (otb.allotmentId = ptbf.reservation_id) AND (otb.date = ptbf.business_date) AND (otb.ratePlanCode = ptbf.rate_code) AND (otb.roomTypeCode = ptbf.room_type_code)
        LEFT JOIN allotment AS a_p ON otb.allotmentId = a_p.allotment_id
        LEFT JOIN block_booking AS bb ON bb.b_id = otb.allotmentId
    ),
    final AS
    (
        SELECT *
        FROM type_r
        UNION ALL
        SELECT *
        FROM type_b
    )
SELECT *
FROM final
```

## Metadata

- **Engine:** View
- **Columns:** 67
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:30
