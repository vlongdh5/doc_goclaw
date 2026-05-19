# Join Knowledge Base - datamart_v2

## Mục lục

### Theo Database
- [vp_prod_ops_front_office](#database-vp_prod_ops_front_office)
- [vp_prod_pms_property](#database-vp_prod_pms_property)
- [vp_prod_pms_rate](#database-vp_prod_pms_rate)
- [vp_prod_ops_transaction_account](#database-vp_prod_ops_transaction_account)
- [vp_prod_ops_pms_profile](#database-vp_prod_ops_pms_profile)
- [vp_prod_cts_customer](#database-vp_prod_cts_customer)
- [vp_prod_pms_fnb](#database-vp_prod_pms_fnb)
- [vp_prod_ops_activity_log](#database-vp_prod_ops_activity_log)
- [vp_prod_ops_accounts_receivable](#database-vp_prod_ops_accounts_receivable)

### Theo View (Alphabetical)
- [v_account_receivable](#view-v_account_receivable)
- [v_activity_log](#view-v_activity_log)
- [v_alert_code](#view-v_alert_code)
- [v_alerts](#view-v_alerts)
- [v_ar_netoff](#view-v_ar_netoff)
- [v_arrival](#view-v_arrival)
- [v_block_info](#view-v_block_info)
- [v_block_info_2](#view-v_block_info_2)
- [v_block_listing](#view-v_block_listing)
- [v_cirrus_fnb_payment](#view-v_cirrus_fnb_payment)
- [v_cirrus_fnb_transaction](#view-v_cirrus_fnb_transaction)
- [v_detailed_availability](#view-v_detailed_availability)
- [v_duplicate_booking](#view-v_duplicate_booking)
- [v_folio_detail](#view-v_folio_detail)
- [v_folio_without_invoice](#view-v_folio_without_invoice)
- [v_gih_rate_check](#view-v_gih_rate_check)
- [v_guest_status](#view-v_guest_status)
- [v_history_and_forecast_report_data](#view-v_history_and_forecast_report_data)

### Index Các Bảng Thường Join Nhất
- [Reservation](#table-reservation) - 45 joins
- [pro_hotel](#table-pro_hotel) - 38 joins
- [PmsProfile](#table-pmsprofile) - 32 joins
- [BlockBookingV2](#table-blockbookingv2) - 18 joins
- [Allotment](#table-allotment) - 15 joins

---

## View: v_account_receivable

### Business Purpose
View cung cấp thông tin công nợ tài khoản (Accounts Receivable) kết hợp với hạn mức tín dụng. Dùng cho báo cáo tài chính và quản lý rủi ro tín dụng khách hàng.

### Full Runnable SQL
```sql
-- View DDL từ vp_prod_ops_accounts_receivable
CREATE VIEW v_account_receivable AS
SELECT 
    a.Id AS id,
    a.ARId AS ar_id,
    a.CreditLimit AS credit_limit,
    a.CreditUsed AS credit_used,
    a.CreditRemaining AS credit_remaining,
    a.CreatedAt AS created_at,
    l.ARId AS ar_credit_limit_id
FROM vp_prod_ops_accounts_receivable.AccountsReceivable AS a
LEFT JOIN vp_prod_ops_accounts_receivable.ARCreditLimit AS l
    ON a.Id = l.ARId
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | AccountsReceivable | ARCreditLimit | a.Id = l.ARId | Lấy hạn mức tín dụng (nếu có) cho mỗi tài khoản công nợ. Relationship: 1-1 optional |

### Column Lineage
Không có transformation trong join condition.

### Data Flow Diagram
```
AccountsReceivable → (LEFT JOIN) → ARCreditLimit [qua Id = ARId]
```

---

## View: v_activity_log

### Business Purpose
View ghi nhận và phân loại các hoạt động (activity log) trong hệ thống PMS. Dùng cho audit trail, tracking thay đổi dữ liệu và phân tích hành vi người dùng.

### Full Runnable SQL
```sql
-- View DDL với CTEs
WITH activity_log AS (
    SELECT * FROM vp_prod_ops_activity_log.activity_log
    WHERE toDate(created_at) = today()
),
description_log AS (
    SELECT 
        id,
        description,
        arrayJoin(descriptions) AS description_detail
    FROM vp_prod_ops_activity_log.activity_log
    GROUP BY id
),
activity_group AS (
    SELECT * FROM vp_prod_ops_activity_log.activity_group
),
activity_type AS (
    SELECT * FROM vp_prod_ops_activity_log.activity_type
)
SELECT 
    al.id,
    al.activity_group_id,
    ag.name AS activity_group_name,
    al.activity_type_id,
    at.name AS activity_type_name,
    dl.description_detail
FROM activity_log AS al
LEFT JOIN description_log AS dl ON al.id = dl.id
LEFT JOIN activity_group AS ag ON al.activity_group_id = ag.id
LEFT JOIN activity_type AS at ON al.activity_type_id = at.id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | activity_log (CTE) | description_log (CTE) | al.id = dl.id | Self-join để lấy chi tiết mô tả từ array. Relationship: 1-n |
| 2 | LEFT JOIN | activity_log (CTE) | activity_group (CTE) | al.activity_group_id = ag.id | Phân loại nhóm hoạt động. Relationship: n-1 |
| 3 | LEFT JOIN | activity_log (CTE) | activity_type (CTE) | al.activity_type_id = at.id | Phân loại loại hoạt động. Relationship: n-1 |

### Column Lineage
- **Cột gốc:** activity_log.id
- **Transformation:** arrayJoin(descriptions) - giải nén array thành rows
- **Cột đích:** description_log.description_detail

### Data Flow Diagram
```
activity_log → (LEFT JOIN) → description_log [self-join qua id]
    ↓
(LEFT JOIN) → activity_group [qua activity_group_id]
    ↓
(LEFT JOIN) → activity_type [qua activity_type_id]
```

---

## View: v_alert_code

### Business Purpose
View cung cấp danh sách mã cảnh báo (alert codes) kết hợp với thông tin khách sạn. Dùng cho cấu hình và quản lý cảnh báo trong hệ thống.

### Full Runnable SQL
```sql
-- View DDL với UNION ALL
SELECT 
    a.Id AS id,
    a.Code AS code,
    a.Name AS name,
    a.OrganizationId AS organization_id,
    h.id AS hotel_id,
    h.name AS hotel_name
FROM vp_prod_ops_front_office.AlertConfig AS a
LEFT JOIN vp_prod_pms_property.pro_hotel AS h
    ON binToString(a.OrganizationId) = h.organizationId
UNION ALL
SELECT 
    a.Id AS id,
    a.Code AS code,
    a.Name AS name,
    a.OrganizationId AS organization_id,
    NULL AS hotel_id,
    NULL AS hotel_name
FROM vp_prod_ops_front_office.AlertConfig AS a
WHERE a.OrganizationId = toUUID('00000000-0000-0000-0000-000000000000')
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | AlertConfig | pro_hotel | binToString(a.OrganizationId) = h.organizationId | Gán mã cảnh báo với khách sạn thông qua organization_id. ⚠️ Cross-database + binToString conversion |

### Column Lineage
- **Cột gốc:** AlertConfig.OrganizationId (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY UUID sang STRING để join
- **Cột đích:** pro_hotel.organizationId (STRING)
- **Lý do:** Schema khác nhau giữa 2 database - một bên dùng BINARY, một bên dùng STRING

### Data Flow Diagram
```
AlertConfig → (LEFT JOIN) → pro_hotel [qua binToString(OrganizationId)]
    ↓
(UNION ALL) → AlertConfig (default org)
```

---

## View: v_alerts

### Business Purpose
View tổng hợp các cảnh báo đặt phòng (reservation alerts) kết hợp thông tin đặt phòng, khách hàng và người tạo/sửa. Dùng cho dashboard cảnh báo và quản lý guest services.

### Full Runnable SQL
```sql
-- View DDL với nhiều CTEs
WITH reservation_alert AS (
    SELECT * FROM vp_prod_ops_front_office.ReservationAlert
    WHERE excludeProperty(binToString(PropertyId)) = 1
),
alert_config AS (
    SELECT * FROM vp_prod_ops_front_office.AlertConfig
),
reservation AS (
    SELECT * FROM vp_prod_ops_front_office.Reservation
    WHERE Status != 'Canceled' AND excludeProperty(PropertyId) = 1
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
pms_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
),
cts_user AS (
    SELECT * FROM vp_prod_cts_customer.user
)
SELECT 
    ra.Id AS alert_id,
    ra.CodeId AS code_id,
    ac.Name AS alert_code_name,
    ra.ReservationId AS reservation_id,
    r.ConfirmationNumber AS confirmation_number,
    binToString(r.PropertyId) AS property_id,
    h.name AS hotel_name,
    pg.FullName AS main_guest_name,
    ra.CreatedBy AS created_by,
    u1.username AS created_by_username,
    ra.ModifiedBy AS modified_by,
    u2.username AS modified_by_username
FROM reservation_alert AS ra
INNER JOIN alert_config AS ac ON ra.CodeId = ac.Id
INNER JOIN reservation AS r ON ra.ReservationId = r.ReservationId
INNER JOIN pro_hotel AS h ON binToString(r.PropertyId) = h.id
INNER JOIN pms_profile AS pg ON pg.Id = r.mainGuestProfileId
LEFT JOIN cts_user AS u1 ON ra.CreatedBy = u1.id
LEFT JOIN cts_user AS u2 ON ra.ModifiedBy = u2.id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | INNER JOIN | reservation_alert (CTE → ReservationAlert) | alert_config (CTE → AlertConfig) | ra.CodeId = ac.Id | Liên kết cảnh báo với mã cảnh báo. Relationship: n-1 bắt buộc |
| 2 | INNER JOIN | reservation_alert (CTE) | reservation (CTE → Reservation) | ra.ReservationId = r.ReservationId | Liên kết cảnh báo với đặt phòng. Relationship: n-1 bắt buộc |
| 3 | INNER JOIN | reservation (CTE) | pro_hotel (CTE) | binToString(r.PropertyId) = h.id | Gán đặt phòng với khách sạn. ⚠️ Cross-database + binToString |
| 4 | INNER JOIN | reservation (CTE) | pms_profile (CTE → PmsProfile) | pg.Id = r.mainGuestProfileId | Lấy thông tin khách chính. Relationship: 1-1 bắt buộc |
| 5 | LEFT JOIN | reservation_alert (CTE) | cts_user (CTE → user) | ra.CreatedBy = u1.id | Lấy thông tin người tạo. ⚠️ Cross-database |
| 6 | LEFT JOIN | reservation_alert (CTE) | cts_user (CTE → user) | ra.ModifiedBy = u2.id | Lấy thông tin người sửa. ⚠️ Cross-database + Self-join |

### Column Lineage
- **Cột gốc:** Reservation.PropertyId (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY UUID sang STRING
- **Cột đích:** pro_hotel.id (STRING)

### Data Flow Diagram
```
reservation_alert → (INNER JOIN) → alert_config [qua CodeId]
    ↓
(INNER JOIN) → reservation [qua ReservationId]
    ↓
(INNER JOIN) → pro_hotel [qua binToString(PropertyId)]
    ↓
(INNER JOIN) → pms_profile [qua mainGuestProfileId]
    ↓
(LEFT JOIN) → cts_user (u1) [qua CreatedBy]
(LEFT JOIN) → cts_user (u2) [qua ModifiedBy, self-join]
```

---

## View: v_ar_netoff

### Business Purpose
View tổng hợp hóa đơn công nợ (AR Invoice) với thông tin khách sạn, tài khoản công nợ và tài khoản giao dịch. Dùng cho báo cáo tài chính AR và đối soát.

### Full Runnable SQL
```sql
-- View DDL với CTEs
WITH ar_invoice AS (
    SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice
    WHERE Type IN (0, 1, 4) AND excludeProperty(PropertyId) = 1
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
accounts_receivable AS (
    SELECT * FROM vp_prod_ops_accounts_receivable.AccountsReceivable
),
transaction_account AS (
    SELECT * FROM vp_prod_ops_transaction_account.TransactionAccount
),
ar_invoice_2 AS (
    SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice
    WHERE Type = 2 AND excludeProperty(PropertyId) = 1
)
SELECT 
    ai.Id AS invoice_id,
    ai.ARId AS ar_id,
    ar.Name AS ar_name,
    ai.PropertyId AS property_id,
    h.name AS hotel_name,
    ai.TransactionCode AS transaction_code,
    ta.Name AS transaction_account_name,
    ai.BatchId AS batch_id,
    ai2.InvoiceNumber AS batch_invoice_number
FROM ar_invoice AS ai
LEFT JOIN pro_hotel AS h ON ai.PropertyId = h.id
LEFT JOIN accounts_receivable AS ar ON ai.ARId = ar.Id
LEFT JOIN transaction_account AS ta 
    ON ai.TransactionCode = ta.Code 
    AND ai.PropertyId = ta.PropertyId
LEFT JOIN ar_invoice_2 AS ai2 ON ai.BatchId = ai2.Id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | ar_invoice (CTE → ARInvoice) | pro_hotel (CTE) | ai.PropertyId = h.id | Gán hóa đơn với khách sạn. ⚠️ Cross-database |
| 2 | LEFT JOIN | ar_invoice (CTE) | accounts_receivable (CTE → AccountsReceivable) | ai.ARId = ar.Id | Lấy thông tin tài khoản công nợ. Relationship: n-1 |
| 3 | LEFT JOIN | ar_invoice (CTE) | transaction_account (CTE → TransactionAccount) | ai.TransactionCode = ta.Code AND ai.PropertyId = ta.PropertyId | Lấy tên tài khoản giao dịch. ⚠️ Cross-database + Composite key |
| 4 | LEFT JOIN | ar_invoice (CTE) | ar_invoice_2 (CTE → ARInvoice) | ai.BatchId = ai2.Id | Self-join để lấy thông tin batch. Relationship: n-1 optional |

### Column Lineage
**JOIN 3 - Composite Key:**
- **Cột gốc 1:** ARInvoice.TransactionCode
- **Cột gốc 2:** ARInvoice.PropertyId
- **Transformation:** Không có - direct equality
- **Cột đích:** TransactionAccount.Code + TransactionAccount.PropertyId

### Data Flow Diagram
```
ar_invoice → (LEFT JOIN) → pro_hotel [qua PropertyId]
    ↓
(LEFT JOIN) → accounts_receivable [qua ARId]
    ↓
(LEFT JOIN) → transaction_account [qua TransactionCode + PropertyId]
    ↓
(LEFT JOIN) → ar_invoice_2 [qua BatchId, self-join]
```

---

## View: v_arrival

### Business Purpose
View tổng hợp thông tin khách đến (arrival) kết hợp thông tin đặt phòng, phòng, yêu cầu đặc biệt, và dịch vụ F&B. Dùng cho dashboard lễ tân và quản lý arrival hàng ngày.

### Full Runnable SQL
```sql
-- View DDL với nhiều CTEs
WITH reservation AS (
    SELECT * FROM vp_prod_ops_front_office.Reservation
    WHERE Status IN ('Reserved', 'CheckedIn')
),
room AS (
    SELECT * FROM vp_prod_ops_front_office.Room
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
pro_block AS (
    SELECT * FROM vp_prod_pms_property.pro_block
),
profiles AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
),
reservation_room_rate AS (
    SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate
),
special_request AS (
    SELECT * FROM vp_prod_ops_front_office.SpecialRequest
),
runner_pre_order_enriches AS (
    SELECT * FROM vp_prod_ops_inventory.RunnerPreOrderEnriches
),
runner_pre_order_raw AS (
    SELECT * FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails
),
inventory_items AS (
    SELECT * FROM vp_prod_ops_inventory.Items
),
inventory_transactions AS (
    SELECT * FROM vp_prod_ops_inventory.Transactions
),
staying AS (
    SELECT * FROM vp_prod_ops_front_office.Staying
),
fixed_charge AS (
    SELECT * FROM vp_prod_ops_transaction_account.FixedCharge
)
SELECT 
    r.ReservationId,
    r.ConfirmationNumber,
    h.name AS hotel_name,
    c.FullName AS main_guest_name,
    d1.FullName AS company_name,
    d2.FullName AS travel_agent_name,
    rr.RateAmount,
    sr.SpecialRequestDetails,
    fc.Amount AS fixed_charge_amount,
    rm.RoomNumber
FROM reservation AS r
INNER JOIN pro_hotel AS h ON binToString(r.PropertyId) = h.id
LEFT JOIN profiles AS c ON r.ReservationId = c.ReservationId AND r.mainGuestProfileId = c.Id
LEFT JOIN profiles AS d1 ON r.ReservationId = d1.ReservationId AND d1.Id = r.companyProfileId
LEFT JOIN profiles AS d2 ON r.ReservationId = d2.ReservationId AND d2.Id = r.travelAgentProfileId
LEFT JOIN reservation_room_rate AS rr ON r.ReservationId = rr.ReservationId
LEFT JOIN special_request AS sr ON r.ReservationId = sr.ReservationId
LEFT JOIN runner_pre_order_enriches AS rpo ON r.ReservationId = rpo.ReservationId
LEFT JOIN runner_pre_order_raw AS rpor ON rpo.Id = rpor.RunnerPreOrderEnrichesId
LEFT JOIN inventory_items AS ii ON rpor.ItemId = ii.Id
LEFT JOIN inventory_transactions AS it ON rpor.TransactionId = it.Id
LEFT JOIN fixed_charge AS fc ON r.ReservationId = fc.ReservationId
LEFT JOIN room AS rm ON r.RoomId = rm.Id
LEFT JOIN pro_block AS pb ON rm.BlockId = pb.Id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | INNER JOIN | reservation (CTE → Reservation) | pro_hotel (CTE) | binToString(r.PropertyId) = h.id | Gán đặt phòng với khách sạn. ⚠️ Cross-database + binToString |
| 2 | LEFT JOIN | reservation (CTE) | profiles (CTE → PmsProfile) | r.ReservationId = c.ReservationId AND r.mainGuestProfileId = c.Id | Lấy thông tin khách chính. Self-join PmsProfile |
| 3 | LEFT JOIN | reservation (CTE) | profiles (CTE → PmsProfile) | r.ReservationId = d1.ReservationId AND d1.Id = r.companyProfileId | Lấy thông tin công ty. Self-join PmsProfile |
| 4 | LEFT JOIN | reservation (CTE) | profiles (CTE → PmsProfile) | r.ReservationId = d2.ReservationId AND d2.Id = r.travelAgentProfileId | Lấy thông tin đại lý. Self-join PmsProfile |
| 5 | LEFT JOIN | reservation (CTE) | reservation_room_rate (CTE → ReservationRoomRate) | r.ReservationId = rr.ReservationId | Lấy thông tin giá phòng. Relationship: 1-n |
| 6 | LEFT JOIN | reservation (CTE) | special_request (CTE → SpecialRequest) | r.ReservationId = sr.ReservationId | Lấy yêu cầu đặc biệt. Relationship: 1-n |
| 7 | LEFT JOIN | reservation (CTE) | runner_pre_order_enriches (CTE) | r.ReservationId = rpo.ReservationId | Lấy đơn hàng F&B. ⚠️ Cross-database |
| 8 | LEFT JOIN | runner_pre_order_enriches (CTE) | runner_pre_order_raw (CTE) | rpo.Id = rpor.RunnerPreOrderEnrichesId | Chi tiết đơn hàng F&B. Chain join |
| 9 | LEFT JOIN | runner_pre_order_raw (CTE) | inventory_items (CTE → Items) | rpor.ItemId = ii.Id | Thông tin sản phẩm. Chain join |
| 10 | LEFT JOIN | runner_pre_order_raw (CTE) | inventory_transactions (CTE → Transactions) | rpor.TransactionId = it.Id | Thông tin giao dịch kho. Chain join |
| 11 | LEFT JOIN | reservation (CTE) | fixed_charge (CTE → FixedCharge) | r.ReservationId = fc.ReservationId | Lấy phí cố định. ⚠️ Cross-database |
| 12 | LEFT JOIN | reservation (CTE) | room (CTE → Room) | r.RoomId = rm.Id | Lấy thông tin phòng |
| 13 | LEFT JOIN | room (CTE) | pro_block (CTE) | rm.BlockId = pb.Id | Lấy thông tin block. ⚠️ Cross-database |

### Column Lineage
**JOIN 1 - binToString:**
- **Cột gốc:** Reservation.PropertyId (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_hotel.id (STRING)

### Data Flow Diagram
```
reservation → (INNER JOIN) → pro_hotel [qua binToString(PropertyId)]
    ↓
(LEFT JOIN) → profiles (c, d1, d2) [self-join qua ReservationId + profile_id]
    ↓
(LEFT JOIN) → reservation_room_rate [qua ReservationId]
    ↓
(LEFT JOIN) → special_request [qua ReservationId]
    ↓
(LEFT JOIN) → runner_pre_order_enriches [qua ReservationId]
    ↓
(LEFT JOIN) → runner_pre_order_raw [qua RunnerPreOrderEnrichesId]
    ↓
(LEFT JOIN) → inventory_items [qua ItemId]
(LEFT JOIN) → inventory_transactions [qua TransactionId]
    ↓
(LEFT JOIN) → fixed_charge [qua ReservationId]
    ↓
(LEFT JOIN) → room [qua RoomId]
    ↓
(LEFT JOIN) → pro_block [qua BlockId]
```



## View: v_block_info

### Business Purpose
View tổng hợp thông tin block đặt phòng (block booking) kết hợp với allotment, rate plan, và inventory. Dùng cho quản lý block booking và báo cáo doanh thu block.

### Full Runnable SQL
```sql
-- View DDL với nhiều CTEs phức tạp
WITH report_on_the_book AS (
    SELECT * FROM vp_prod_pms_rate.ReportOnTheBook
),
block_booking_v2 AS (
    SELECT * FROM vp_prod_ops_front_office.BlockBookingV2
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
allotment AS (
    SELECT * FROM vp_prod_pms_rate.Allotment
),
allotment_rate_plan AS (
    SELECT * FROM vp_prod_pms_rate.AllotmentRatePlan
),
rate_plan AS (
    SELECT * FROM vp_prod_pms_rate.RatePlan
),
allotment_detail AS (
    SELECT * FROM vp_prod_pms_rate.AllotmentDetail
),
room_type AS (
    SELECT * FROM vp_prod_pms_rate.RoomType
),
allotment_inventory_record AS (
    SELECT * FROM vp_prod_pms_rate.AllotmentInventoryRecord
),
profile AS (
    SELECT * FROM vp_prod_ops_pms_profile.Profile
),
max_biz_date AS (
    SELECT allotmentId, roomTypeCode, MAX(date) AS max_date
    FROM vp_prod_pms_rate.ReportOnTheBook
    GROUP BY allotmentId, roomTypeCode
),
report_on_the_book_block_max AS (
    SELECT r.*
    FROM vp_prod_pms_rate.ReportOnTheBook AS r
    INNER JOIN max_biz_date AS m 
        ON r.allotmentId = m.allotmentId 
        AND r.roomTypeCode = m.roomTypeCode 
        AND r.date = m.max_date
),
rc AS (
    SELECT 
        arp.uuid_allotmentId AS allotment_id,
        rp.code AS rate_plan_code,
        rp.name AS rate_plan_name
    FROM vp_prod_pms_rate.AllotmentRatePlan AS arp
    INNER JOIN vp_prod_pms_rate.RatePlan AS rp 
        ON arp.uuid_ratePlanId = rp.uuid_id
),
adt_r AS (
    SELECT 
        a.uuid_id AS id,
        ad.roomTypeId AS room_type_id,
        rt.code AS room_type_code,
        ad.date,
        SUM(ad.allotment) AS total_allotment
    FROM vp_prod_pms_rate.Allotment AS a
    INNER JOIN vp_prod_pms_rate.AllotmentDetail AS ad 
        ON a.uuid_id = ad.allotmentId
    INNER JOIN vp_prod_pms_rate.RoomType AS rt 
        ON ad.roomTypeId = rt.uuid_id
    GROUP BY a.uuid_id, ad.roomTypeId, rt.code, ad.date
),
rmr AS (
    SELECT 
        a.uuid_id AS id,
        air.roomTypeId AS room_type_id,
        rt.code AS room_type_code,
        air.date,
        SUM(air.roomSold) AS total_rooms_sold
    FROM vp_prod_pms_rate.Allotment AS a
    INNER JOIN vp_prod_pms_rate.AllotmentInventoryRecord AS air 
        ON a.uuid_id = air.allotmentId
    INNER JOIN vp_prod_pms_rate.RoomType AS rt 
        ON air.roomTypeId = rt.uuid_id
    GROUP BY a.uuid_id, air.roomTypeId, rt.code, air.date
)
SELECT 
    bb.id AS block_id,
    bb.code AS block_code,
    h.name AS hotel_name,
    a.code AS allotment_code,
    rc.rate_plan_code,
    rc.rate_plan_name,
    adt_r.room_type_code,
    adt_r.total_allotment,
    rmr.total_rooms_sold,
    tp.FullName AS travel_agent_name,
    cp.FullName AS company_name
FROM block_booking_v2 AS bb
INNER JOIN pro_hotel AS h ON binToString(bb.PropertyId) = h.id
INNER JOIN allotment AS a ON bb.Code = a.code AND binToString(bb.PropertyId) = a.uuid_propertyId
LEFT JOIN rc ON a.uuid_id = rc.allotment_id
LEFT JOIN adt_r ON a.id = adt_r.id
LEFT JOIN rmr ON a.id = rmr.id AND adt_r.room_type_id = rmr.room_type_id AND adt_r.date = rmr.date
LEFT JOIN adt_r AS adt_rt ON adt_r.room_type_id = room_type.uuid_id
LEFT JOIN report_on_the_book_block_max AS rotb 
    ON binToString(bb.Id) = rotb.allotmentId 
    AND adt_r.room_type_code = rotb.roomTypeCode 
    AND adt_r.date = rotb.date
LEFT JOIN profile AS tp ON tp.Id = binToString(bb.TravelAgentId) AND tp.ProfileType = 'TravelAgent'
LEFT JOIN profile AS cp ON cp.Id = binToString(bb.CompanyId) AND cp.ProfileType = 'Company'
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | INNER JOIN | block_booking_v2 (CTE → BlockBookingV2) | pro_hotel (CTE) | binToString(bb.PropertyId) = h.id | Gán block với khách sạn. ⚠️ Cross-database + binToString |
| 2 | INNER JOIN | block_booking_v2 (CTE) | allotment (CTE → Allotment) | bb.Code = a.code AND binToString(bb.PropertyId) = a.uuid_propertyId | Liên kết block với allotment. ⚠️ Composite key + binToString |
| 3 | LEFT JOIN | allotment (CTE) | rc (derived CTE) | a.uuid_id = rc.allotment_id | Lấy rate plan chính. Derived CTE |
| 4 | LEFT JOIN | allotment (CTE) | adt_r (derived CTE) | a.id = adt_r.id | Lấy thông tin allotment detail. Derived CTE |
| 5 | LEFT JOIN | allotment (CTE) | rmr (derived CTE) | a.id = rmr.id AND adt_r.room_type_id = rmr.room_type_id AND adt_r.date = rmr.date | Lấy thông tin inventory. ⚠️ Composite key + Derived CTE |
| 6 | LEFT JOIN | adt_r (CTE) | room_type (CTE → RoomType) | adt_r.room_type_id = room_type.uuid_id | Lấy thông tin loại phòng |
| 7 | LEFT JOIN | block_booking_v2 (CTE) | report_on_the_book_block_max (derived CTE) | binToString(bb.Id) = rotb.allotmentId AND adt_r.room_type_code = rotb.roomTypeCode AND adt_r.date = rotb.date | Lấy dữ liệu report. ⚠️ Cross-database + Composite key |
| 8 | LEFT JOIN | profile (CTE → Profile) | block_booking_v2 (CTE) | tp.Id = binToString(bb.TravelAgentId) AND tp.ProfileType = 'TravelAgent' | Lấy thông tin đại lý. ⚠️ Cross-database + Self-join |
| 9 | LEFT JOIN | profile (CTE) | block_booking_v2 (CTE) | cp.Id = binToString(bb.CompanyId) AND cp.ProfileType = 'Company' | Lấy thông tin công ty. ⚠️ Cross-database + Self-join |

### Column Lineage
**JOIN 1 - binToString:**
- **Cột gốc:** BlockBookingV2.PropertyId (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_hotel.id (STRING)

**JOIN 2 - Composite Key:**
- **Cột gốc 1:** BlockBookingV2.Code
- **Cột gốc 2:** BlockBookingV2.PropertyId (qua binToString)
- **Transformation:** binToString() cho PropertyId
- **Cột đích:** Allotment.code + Allotment.uuid_propertyId

### Data Flow Diagram
```
block_booking_v2 → (INNER JOIN) → pro_hotel [qua binToString(PropertyId)]
    ↓
(INNER JOIN) → allotment [qua Code + binToString(PropertyId)]
    ↓
(LEFT JOIN) → rc [qua allotment_id] → (INNER JOIN trong CTE: AllotmentRatePlan → RatePlan)
    ↓
(LEFT JOIN) → adt_r [qua id] → (INNER JOIN trong CTE: Allotment → AllotmentDetail → RoomType)
    ↓
(LEFT JOIN) → rmr [qua id + room_type_id + date] → (INNER JOIN trong CTE: Allotment → AllotmentInventoryRecord → RoomType)
    ↓
(LEFT JOIN) → room_type [qua room_type_id]
    ↓
(LEFT JOIN) → report_on_the_book_block_max [qua binToString(Id) + room_type_code + date]
    ↓
(LEFT JOIN) → profile (tp, cp) [qua binToString(TravelAgentId/CompanyId) + ProfileType]
```

---

## View: v_block_info_2

### Business Purpose
View tổng hợp thông tin block booking v2, tương tự v_block_info nhưng với điều kiện lọc allotmentType = 2. Dùng cho báo cáo block booking loại 2 (group bookings).

### Full Runnable SQL
```sql
-- View DDL (tương tự v_block_info với filter allotmentType = 2)
WITH report_on_the_book AS (
    SELECT * FROM vp_prod_pms_rate.ReportOnTheBook
    WHERE allotmentType = 2
),
block_booking_v2 AS (
    SELECT * FROM vp_prod_ops_front_office.BlockBookingV2
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
allotment AS (
    SELECT * FROM vp_prod_pms_rate.Allotment
    WHERE allotmentType = 2
),
-- ... các CTEs khác tương tự v_block_info
rc AS (
    SELECT 
        arp.uuid_allotmentId AS allotment_id,
        rp.code AS rate_plan_code
    FROM vp_prod_pms_rate.AllotmentRatePlan AS arp
    INNER JOIN vp_prod_pms_rate.RatePlan AS rp 
        ON arp.uuid_ratePlanId = rp.uuid_id
),
adt_r AS (
    SELECT 
        a.uuid_id AS id,
        ad.roomTypeId AS room_type_id,
        rt.code AS room_type_code,
        ad.date,
        SUM(ad.allotment) AS total_allotment
    FROM vp_prod_pms_rate.Allotment AS a
    INNER JOIN vp_prod_pms_rate.AllotmentDetail AS ad 
        ON a.uuid_id = ad.allotmentId
    INNER JOIN vp_prod_pms_rate.RoomType AS rt 
        ON ad.roomTypeId = rt.uuid_id
    GROUP BY a.uuid_id, ad.roomTypeId, rt.code, ad.date
),
rmr AS (
    SELECT 
        a.uuid_id AS id,
        air.roomTypeId AS room_type_id,
        rt.code AS room_type_code,
        air.date,
        SUM(air.roomSold) AS total_rooms_sold
    FROM vp_prod_pms_rate.Allotment AS a
    INNER JOIN vp_prod_pms_rate.AllotmentInventoryRecord AS air 
        ON a.uuid_id = air.allotmentId
    INNER JOIN vp_prod_pms_rate.RoomType AS rt 
        ON air.roomTypeId = rt.uuid_id
    GROUP BY a.uuid_id, air.roomTypeId, rt.code, air.date
)
SELECT 
    bb.id AS block_id,
    h.name AS hotel_name,
    a.code AS allotment_code,
    rc.rate_plan_code,
    adt_r.room_type_code,
    adt_r.total_allotment,
    rmr.total_rooms_sold
FROM block_booking_v2 AS bb
INNER JOIN pro_hotel AS h ON pro_hotel.id = binToString(bb.PropertyId)
INNER JOIN allotment AS a ON bb.Code = a.code AND pro_hotel.id = a.uuid_propertyId
LEFT JOIN rc ON allotment.uuid_id = rc.allotment_id
LEFT JOIN adt_r ON allotment.id = adt_r.id
LEFT JOIN rmr ON allotment.id = rmr.id AND adt_r.room_type_id = rmr.room_type_id AND adt_r.date = rmr.date
LEFT JOIN adt_r AS adt_rt ON adt_r.room_type_id = room_type.uuid_id
LEFT JOIN report_on_the_book_block_max AS rotb 
    ON binToString(bb.Id) = rotb.allotmentId 
    AND adt_r.room_type_code = rotb.room_type_code 
    AND adt_r.date = rotb.date
```

### Join Dictionary
(Tương tự v_block_info với 9 joins chính)

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | INNER JOIN | BlockBookingV2 | pro_hotel | pro_hotel.id = binToString(bb.PropertyId) | Gán block với khách sạn. ⚠️ Cross-database + binToString |
| 2 | INNER JOIN | BlockBookingV2 | Allotment | bb.Code = a.code AND pro_hotel.id = a.uuid_propertyId | Liên kết block với allotment. ⚠️ Composite key |
| 3-9 | ... | ... | ... | ... | Tương tự v_block_info |

### Data Flow Diagram
(Tương tự v_block_info)

---

## View: v_block_listing

### Business Purpose
View liệt kê danh sách block bookings với thông tin chi tiết về allotment, rate plan, và user tạo. Dùng cho màn hình danh sách block booking.

### Full Runnable SQL
```sql
-- View DDL
WITH block_booking_v2 AS (
    SELECT * FROM vp_prod_ops_front_office.BlockBookingV2
    WHERE excludeProperty(binToString(PropertyId)) = 1
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
    WHERE excludeProperty(id) = 1
),
user AS (
    SELECT * FROM vp_prod_cts_customer.user
),
allotment AS (
    SELECT * FROM vp_prod_pms_rate.Allotment
    WHERE excludeProperty(binToString_1(propertyId)) = 1
),
allotment_rate_plan AS (
    SELECT * FROM vp_prod_pms_rate.AllotmentRatePlan
    WHERE excludeProperty(binToString_1(propertyId)) = 1
),
rate_plan AS (
    SELECT * FROM vp_prod_pms_rate.RatePlan
    WHERE excludeProperty(binToString_1(propertyId)) = 1
),
allotment_detail AS (
    SELECT * FROM vp_prod_pms_rate.AllotmentDetail
),
room_type AS (
    SELECT * FROM vp_prod_pms_rate.RoomType
    WHERE excludeProperty(binToString_1(propertyId)) = 1
),
allotment_inventory_record AS (
    SELECT * FROM vp_prod_pms_rate.AllotmentInventoryRecord
),
profile AS (
    SELECT * FROM vp_prod_ops_pms_profile.Profile
    WHERE excludeProperty(PropertyId) = 1
),
adt_r AS (
    SELECT 
        a.id,
        ad.allotment_id,
        rt.room_type_id,
        rt.room_type_code,
        SUM(ad.allotment) AS total_allotment
    FROM vp_prod_pms_rate.Allotment AS a
    INNER JOIN vp_prod_pms_rate.AllotmentDetail AS ad ON a.id = ad.allotment_id
    INNER JOIN vp_prod_pms_rate.RoomType AS rt ON ad.room_type_id = rt.uuid_id
    GROUP BY a.id, ad.allotment_id, rt.room_type_id, rt.room_type_code
),
rmr AS (
    SELECT 
        a.id,
        air.allotment_id,
        rt.room_type_id,
        rt.room_type_code,
        SUM(air.room_sold) AS total_rooms_sold
    FROM vp_prod_pms_rate.Allotment AS a
    INNER JOIN vp_prod_pms_rate.AllotmentInventoryRecord AS air ON a.id = air.allotment_id
    INNER JOIN vp_prod_pms_rate.RoomType AS rt ON air.room_type_id = rt.uuid_id
    GROUP BY a.id, air.allotment_id, rt.room_type_id, rt.room_type_code
)
SELECT 
    bb.id AS block_id,
    bb.code AS block_code,
    h.name AS hotel_name,
    u.username AS created_by_username,
    a.code AS allotment_code,
    arp.is_primary_rate,
    rp.rate_plan_code,
    adt_r.total_allotment,
    rmr.total_rooms_sold,
    tp.profile_name AS travel_agent_name,
    cp.profile_name AS company_name
FROM block_booking_v2 AS bb
INNER JOIN pro_hotel AS h ON binToString(bb.property_id) = h.id
INNER JOIN user AS u ON binToString(bb.created_by) = u.id
INNER JOIN allotment AS a ON binToString(bb.id) = a.uuid_id
LEFT JOIN allotment_rate_plan AS arp ON a.id = arp.allotment_id AND arp.is_primary_rate = 1
LEFT JOIN rate_plan AS rp ON arp.rate_plan_id = rp.rate_plan_id
LEFT JOIN adt_r ON a.id = adt_r.id
LEFT JOIN rmr ON a.id = rmr.id
LEFT JOIN profile AS tp ON tp.id = binToString(bb.travel_agent_id) AND tp.profile_type = 'TravelAgent'
LEFT JOIN profile AS cp ON cp.id = binToString(bb.company_id) AND cp.profile_type = 'Company'
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | INNER JOIN | block_booking_v2 (CTE → BlockBookingV2) | pro_hotel (CTE) | binToString(bb.property_id) = h.id | Gán block với khách sạn. ⚠️ Cross-database + binToString |
| 2 | INNER JOIN | block_booking_v2 (CTE) | user (CTE → user) | binToString(bb.created_by) = u.id | Lấy thông tin user tạo. ⚠️ Cross-database + binToString |
| 3 | INNER JOIN | block_booking_v2 (CTE) | allotment (CTE → Allotment) | binToString(bb.id) = a.uuid_id | Liên kết block với allotment. ⚠️ Cross-database + binToString |
| 4 | LEFT JOIN | allotment (CTE) | allotment_rate_plan (CTE → AllotmentRatePlan) | a.id = arp.allotment_id AND arp.is_primary_rate = 1 | Lấy rate plan chính. ⚠️ Composite key |
| 5 | LEFT JOIN | allotment_rate_plan (CTE) | rate_plan (CTE → RatePlan) | arp.rate_plan_id = rp.rate_plan_id | Lấy thông tin rate plan. Chain join |
| 6 | LEFT JOIN | allotment (CTE) | adt_r (derived CTE) | a.id = adt_r.id | Lấy thông tin allotment detail. Derived CTE |
| 7 | LEFT JOIN | allotment (CTE) | rmr (derived CTE) | a.id = rmr.id | Lấy thông tin inventory. Derived CTE |
| 8 | LEFT JOIN | profile (CTE → Profile) | block_booking_v2 (CTE) | tp.id = binToString(bb.travel_agent_id) AND tp.profile_type = 'TravelAgent' | Lấy thông tin đại lý. ⚠️ Cross-database + Self-join |
| 9 | LEFT JOIN | profile (CTE) | block_booking_v2 (CTE) | cp.id = binToString(bb.company_id) AND cp.profile_type = 'Company' | Lấy thông tin công ty. ⚠️ Cross-database + Self-join |

### Column Lineage
**JOIN 1,2,3 - binToString pattern:**
- **Cột gốc:** BlockBookingV2.property_id, created_by, id (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_hotel.id, user.id, Allotment.uuid_id (STRING)

### Data Flow Diagram
```
block_booking_v2 → (INNER JOIN) → pro_hotel [qua binToString(property_id)]
    ↓
(INNER JOIN) → user [qua binToString(created_by)]
    ↓
(INNER JOIN) → allotment [qua binToString(id)]
    ↓
(LEFT JOIN) → allotment_rate_plan [qua allotment_id + is_primary_rate]
    ↓
(LEFT JOIN) → rate_plan [qua rate_plan_id]
    ↓
(LEFT JOIN) → adt_r [qua id]
    ↓
(LEFT JOIN) → rmr [qua id]
    ↓
(LEFT JOIN) → profile (tp, cp) [qua binToString(travel_agent_id/company_id) + profile_type]
```



## View: v_cirrus_fnb_payment

### Business Purpose
View tổng hợp thông tin thanh toán F&B từ hệ thống Cirrus. Dùng cho báo cáo thanh toán F&B và đối soát tài chính.

### Full Runnable SQL
```sql
-- View DDL
WITH orders AS (
    SELECT * FROM vp_prod_pms_fnb.Orders
    WHERE OrderStatus IN (4, 9)
),
order_payments AS (
    SELECT * FROM vp_prod_pms_fnb.OrderPayments
),
properties AS (
    SELECT * FROM vp_prod_pms_fnb.Properties
    WHERE binToString_35(OrganizationId) = '00000001-0000-0000-0000-000000000000'
)
SELECT 
    o.id AS order_id,
    o.order_code,
    o.order_date,
    p.id AS property_id,
    p.name AS property_name,
    op.payment_method,
    op.amount,
    op.payment_date
FROM orders AS o
LEFT JOIN order_payments AS op ON o.id = op.order_id
INNER JOIN properties AS p ON p.id = o.property_id
LIMIT 1 BY o.id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | orders (CTE → Orders) | order_payments (CTE → OrderPayments) | o.id = op.order_id | Lấy thông tin thanh toán cho mỗi đơn hàng. Relationship: 1-n optional |
| 2 | INNER JOIN | properties (CTE → Properties) | orders (CTE) | p.id = o.property_id | Gán đơn hàng với property. Relationship: n-1 bắt buộc |

### Column Lineage
Không có transformation trong join condition.

### Data Flow Diagram
```
orders → (LEFT JOIN) → order_payments [qua order_id]
    ↓
(INNER JOIN) → properties [qua property_id]
```

---

## View: v_cirrus_fnb_transaction

### Business Purpose
View tổng hợp giao dịch F&B chi tiết từ hệ thống Cirrus, bao gồm thông tin outlet, category, và product. Dùng cho báo cáo doanh thu F&B phân tích theo nhiều chiều.

### Full Runnable SQL
```sql
-- View DDL
WITH orders AS (
    SELECT * FROM vp_prod_pms_fnb.Orders
),
order_details AS (
    SELECT * FROM vp_prod_pms_fnb.OrderDetails
    WHERE IsDelete = 0 AND OrderDetailStatus IN (1, 2, 3)
),
outlets AS (
    SELECT * FROM vp_prod_pms_fnb.Outlets
    WHERE IsDelete = 0
),
categories AS (
    SELECT * FROM vp_prod_pms_fnb.Categories
    WHERE IsDelete = 0
),
products AS (
    SELECT * FROM vp_prod_pms_fnb.Products
    WHERE IsDelete = 0
),
properties AS (
    SELECT * FROM vp_prod_pms_fnb.Properties
)
SELECT 
    o.id AS order_id,
    o.order_code,
    o.order_date,
    p.name AS property_name,
    out.name AS outlet_name,
    od.item_name,
    od.quantity,
    od.unit_price,
    od.total_amount,
    cat.name AS category_name,
    prod.name AS product_name
FROM orders AS o
LEFT JOIN order_details AS od ON o.id = od.order_id
INNER JOIN outlets AS out ON o.outlet_id = out.id
INNER JOIN categories AS cat ON od.item_category_id = cat.id
LEFT JOIN products AS prod ON od.item_id = prod.id
INNER JOIN properties AS p ON p.id = o.property_id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | orders (CTE → Orders) | order_details (CTE → OrderDetails) | o.id = od.order_id | Lấy chi tiết đơn hàng. Relationship: 1-n optional |
| 2 | INNER JOIN | orders (CTE) | outlets (CTE → Outlets) | o.outlet_id = out.id | Gán đơn hàng với outlet. Relationship: n-1 bắt buộc |
| 3 | INNER JOIN | order_details (CTE) | categories (CTE → Categories) | od.item_category_id = cat.id | Gán item với category. Chain join |
| 4 | LEFT JOIN | order_details (CTE) | products (CTE → Products) | od.item_id = prod.id | Gán item với product. Chain join, optional |
| 5 | INNER JOIN | properties (CTE → Properties) | orders (CTE) | p.id = o.property_id | Gán đơn hàng với property. Relationship: n-1 bắt buộc |

### Column Lineage
Không có transformation trong join condition.

### Data Flow Diagram
```
orders → (LEFT JOIN) → order_details [qua order_id]
    ↓
(INNER JOIN) → outlets [qua outlet_id]
    ↓
(INNER JOIN) → categories [qua item_category_id] (từ order_details)
    ↓
(LEFT JOIN) → products [qua item_id] (từ order_details)
    ↓
(INNER JOIN) → properties [qua property_id]
```

---

## View: v_detailed_availability

### Business Purpose
View cung cấp thông tin chi tiết về tình trạng phòng trống (availability) kết hợp với dữ liệu lịch sử và dự báo. Dùng cho báo cáo availability và revenue management.

### Full Runnable SQL
```sql
-- View DDL với nhiều CTEs phức tạp
WITH business_date AS (
    SELECT arrayJoin(range(toUInt32(today() - 30), toUInt32(today() + 90))) AS business_date
),
date_range AS (
    SELECT MIN(business_date) AS min_date, MAX(business_date) AS max_date
    FROM business_date
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
pro_room_class AS (
    SELECT * FROM vp_prod_pms_property.pro_room_class
),
pro_room_type AS (
    SELECT * FROM vp_prod_pms_property.pro_room_type
    WHERE code NOT IN ('PM', 'PF')
),
filtered_room_inventory AS (
    SELECT 
        rir.*,
        bd.business_date
    FROM vp_prod_pms_rate.RoomInventoryRecord AS rir
    CROSS JOIN date_range AS bd
    WHERE rir.date >= bd.min_date AND rir.date <= bd.max_date
),
filtered_room_blocking AS (
    SELECT 
        rbd.*,
        bd.business_date
    FROM vp_prod_pms_rate.RoomBlockingDetails AS rbd
    CROSS JOIN date_range AS bd
    WHERE rbd.date >= bd.min_date AND rbd.date <= bd.max_date
),
history_forecast AS (
    SELECT 
        hf.*,
        bd.business_date
    FROM vp_prod_ops_front_office.HistoryAndForecastReportData AS hf
    INNER JOIN business_date AS bd ON hf.date = bd.business_date
),
filtered_allotment_inventory AS (
    SELECT 
        allotmentId,
        roomTypeId,
        date,
        SUM(roomsSold) AS total_rooms_sold
    FROM vp_prod_pms_rate.AllotmentInventoryRecord
    GROUP BY allotmentId, roomTypeId, date
),
allotment_non_pickup AS (
    SELECT 
        air.date,
        rt.id AS room_type_id,
        SUM(air.total_rooms_sold) AS non_pickup_rooms
    FROM filtered_allotment_inventory AS air
    LEFT JOIN vp_prod_pms_property.pro_room_type AS rt ON air.roomTypeId = rt.id
    GROUP BY air.date, rt.id
)
SELECT 
    h.name AS hotel_name,
    rc.name AS room_class_name,
    rt.code AS room_type_code,
    rt.name AS room_type_name,
    bd.business_date,
    rir.totalRooms AS total_rooms,
    rir.soldRooms AS sold_rooms,
    rbd.blockedRooms AS blocked_rooms,
    hf.pickupRooms AS pickup_rooms,
    anp.non_pickup_rooms
FROM business_date AS bd
CROSS JOIN pro_room_type AS rt
INNER JOIN pro_hotel AS h ON rt.hotel_id = h.id
INNER JOIN pro_room_class AS rc ON rt.room_class_id = rc.id
LEFT JOIN filtered_room_inventory AS rir 
    ON rt.id = rir.room_type_id AND bd.business_date = rir.date
LEFT JOIN filtered_room_blocking AS rbd 
    ON rt.id = binToString_1(rbd.room_type_id) AND bd.business_date = rbd.date
LEFT JOIN history_forecast AS hf 
    ON binToString(hf.property_id) = h.id 
    AND hf.room_type_code = rt.code 
    AND hf.date = bd.business_date
LEFT JOIN allotment_non_pickup AS anp 
    ON anp.date = bd.business_date AND rt.id = anp.room_type_id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | CROSS JOIN | business_date (derived) | pro_room_type (CTE) | - | Tạo tất cả combination của date và room type. ⚠️ CROSS JOIN |
| 2 | INNER JOIN | pro_room_type (CTE) | pro_hotel (CTE) | rt.hotel_id = h.id | Gán room type với hotel. Relationship: n-1 |
| 3 | INNER JOIN | pro_room_type (CTE) | pro_room_class (CTE) | rt.room_class_id = rc.id | Gán room type với room class. Relationship: n-1 |
| 4 | LEFT JOIN | pro_room_type (CTE) | filtered_room_inventory (derived CTE → RoomInventoryRecord) | rt.id = rir.room_type_id AND bd.business_date = rir.date | Lấy thông tin inventory. ⚠️ Cross-database + Derived CTE |
| 5 | LEFT JOIN | pro_room_type (CTE) | filtered_room_blocking (derived CTE → RoomBlockingDetails) | rt.id = binToString_1(rbd.room_type_id) AND bd.business_date = rbd.date | Lấy thông tin blocking. ⚠️ Cross-database + binToString + Derived CTE |
| 6 | LEFT JOIN | history_forecast (derived CTE → HistoryAndForecastReportData) | pro_hotel (CTE) | binToString(hf.property_id) = h.id AND hf.room_type_code = rt.code AND hf.date = bd.business_date | Lấy dữ liệu lịch sử/dự báo. ⚠️ Cross-database + binToString + Composite key |
| 7 | LEFT JOIN | allotment_non_pickup (derived CTE) | pro_room_type (CTE) | anp.date = bd.business_date AND rt.id = anp.room_type_id | Lấy thông tin non-pickup. ⚠️ Cross-database + Derived CTE |

### Column Lineage
**JOIN 5 - binToString:**
- **Cột gốc:** RoomBlockingDetails.room_type_id (BINARY UUID)
- **Transformation:** binToString_1() - chuyển BINARY sang STRING
- **Cột đích:** pro_room_type.id (STRING)

**JOIN 6 - binToString + Composite Key:**
- **Cột gốc:** HistoryAndForecastReportData.property_id (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_hotel.id (STRING)
- **Composite key thêm:** room_type_code + date

### Data Flow Diagram
```
business_date → (CROSS JOIN) → pro_room_type
    ↓
(INNER JOIN) → pro_hotel [qua hotel_id]
    ↓
(INNER JOIN) → pro_room_class [qua room_class_id]
    ↓
(LEFT JOIN) → filtered_room_inventory [qua room_type_id + date]
    ↓
(LEFT JOIN) → filtered_room_blocking [qua binToString(room_type_id) + date]
    ↓
(LEFT JOIN) → history_forecast [qua binToString(property_id) + room_type_code + date]
    ↓
(LEFT JOIN) → allotment_non_pickup [qua date + room_type_id]
```

---

## View: v_duplicate_booking

### Business Purpose
View phát hiện các đặt phòng trùng lặp (duplicate bookings) dựa trên nhiều tiêu chí: tên khách + ngày đến, hoặc số điện thoại/email + ngày đến. Dùng cho quản lý chất lượng dữ liệu và phát hiện gian lận.

### Full Runnable SQL
```sql
-- View DDL với CTEs phức tạp
WITH reservation_room_rate AS (
    SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate
    WHERE StayingDate >= today() AND IsDeleted = 0
),
reservation AS (
    SELECT * FROM vp_prod_ops_front_office.Reservation
    WHERE Status = 'Reserved' AND ArrivalDate IS NOT NULL
),
pms_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
main_guest_reservation AS (
    SELECT 
        r.ReservationId,
        r.ConfirmationNumber,
        rr.StayingDate,
        p.FullName,
        p.DateOfBirth,
        p.IdCardNumber,
        p.PhoneNumber,
        p.Email,
        -- Key type 1: staying_date + full_name + dob/id_card
        CONCAT(toString(rr.StayingDate), p.FullName, 
               if(isNull(p.DateOfBirth), p.IdCardNumber, toString(p.DateOfBirth))) AS key_type_1,
        -- Key type 2: staying_date + phone/email
        CONCAT(toString(rr.StayingDate), 
               if(isNull(p.PhoneNumber), p.Email, p.PhoneNumber)) AS key_type_2
    FROM reservation AS r
    INNER JOIN reservation_room_rate AS rr ON r.ReservationId = rr.ReservationId
    LEFT JOIN pms_profile AS p ON r.ReservationId = p.ReservationId AND r.mainGuestProfileId = p.Id
),
main_guest_reservation_type_1 AS (
    SELECT key_type_1, COUNT(*) AS cnt
    FROM main_guest_reservation
    GROUP BY key_type_1
    HAVING cnt > 1
),
main_guest_reservation_type_2 AS (
    SELECT key_type_2, COUNT(*) AS cnt
    FROM main_guest_reservation
    GROUP BY key_type_2
    HAVING cnt > 1
),
unioned AS (
    SELECT * FROM main_guest_reservation_type_1
    UNION ALL
    SELECT * FROM main_guest_reservation_type_2
)
SELECT 
    mgr.ReservationId,
    mgr.ConfirmationNumber,
    mgr.StayingDate,
    mgr.FullName,
    binToString(r.PropertyId) AS property_id,
    h.name AS hotel_name,
    'Type 1' AS duplicate_type
FROM main_guest_reservation AS mgr
LEFT JOIN main_guest_reservation_type_1 AS mgrt1 ON mgr.key_type_1 = mgrt1.key_type_1
LEFT JOIN main_guest_reservation_type_2 AS mgrt2 ON mgr.key_type_2 = mgrt2.key_type_2
LEFT JOIN reservation AS r ON mgr.ReservationId = r.ReservationId
LEFT JOIN pro_hotel AS h ON binToString(r.PropertyId) = h.id
WHERE mgrt1.key_type_1 IS NOT NULL OR mgrt2.key_type_2 IS NOT NULL
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | INNER JOIN | reservation (CTE → Reservation) | reservation_room_rate (CTE → ReservationRoomRate) | rr.ReservationId = r.ReservationId | Lấy thông tin ngày ở cho mỗi đặt phòng. Relationship: 1-n |
| 2 | LEFT JOIN | reservation (CTE) | pms_profile (CTE → PmsProfile) | r.ReservationId = p.ReservationId AND r.mainGuestProfileId = p.Id | Lấy thông tin khách chính. Self-join PmsProfile |
| 3 | LEFT JOIN | main_guest_reservation (derived CTE) | main_guest_reservation_type_1 (derived CTE) | mgr.key_type_1 = mgrt1.key_type_1 | Lọc các duplicate type 1. Derived CTE |
| 4 | LEFT JOIN | main_guest_reservation (derived CTE) | main_guest_reservation_type_2 (derived CTE) | mgr.key_type_2 = mgrt2.key_type_2 | Lọc các duplicate type 2. Derived CTE |
| 5 | LEFT JOIN | main_guest_reservation (derived CTE) | reservation (CTE) | mgr.ReservationId = r.ReservationId | Lấy lại thông tin đặt phòng gốc |
| 6 | LEFT JOIN | reservation (CTE) | pro_hotel (CTE) | binToString(r.PropertyId) = h.id | Gán với khách sạn. ⚠️ Cross-database + binToString |

### Column Lineage
**JOIN trong CTE main_guest_reservation - CONCAT transformation:**
- **Cột gốc 1:** ReservationRoomRate.StayingDate
- **Cột gốc 2:** PmsProfile.FullName
- **Cột gốc 3:** PmsProfile.DateOfBirth hoặc IdCardNumber
- **Transformation:** CONCAT(toString(StayingDate), FullName, IFNULL(DateOfBirth, IdCardNumber))
- **Cột đích:** key_type_1 - composite key để detect duplicate

**JOIN 6 - binToString:**
- **Cột gốc:** Reservation.PropertyId (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_hotel.id (STRING)

### Data Flow Diagram
```
reservation → (INNER JOIN) → reservation_room_rate [qua ReservationId]
    ↓
(LEFT JOIN) → pms_profile [qua ReservationId + mainGuestProfileId]
    ↓
(CTE: main_guest_reservation với CONCAT keys)
    ↓
(LEFT JOIN) → main_guest_reservation_type_1 [qua key_type_1]
    ↓
(LEFT JOIN) → main_guest_reservation_type_2 [qua key_type_2]
    ↓
(LEFT JOIN) → reservation [qua ReservationId]
    ↓
(LEFT JOIN) → pro_hotel [qua binToString(PropertyId)]
```



## View: v_folio_detail

### Business Purpose
View tổng hợp chi tiết folio (hóa đơn khách hàng) kết hợp với thông tin đặt phòng, check-in, và giao dịch. Dùng cho báo cáo tài chính và quản lý folio.

### Full Runnable SQL
```sql
-- View DDL với nhiều CTEs
WITH reservation AS (
    SELECT * FROM vp_prod_ops_front_office.Reservation
    WHERE Status IN ('Checkout', 'Canceled', 'Noshow')
),
check_in AS (
    SELECT * FROM vp_prod_ops_front_office.CheckIn
),
reservation1 AS (
    SELECT 
        r.*,
        ci.CheckInTime,
        ci.CheckOutTime
    FROM reservation AS r
    LEFT JOIN check_in AS ci ON r.ReservationId = ci.ReservationId
),
post_transaction AS (
    SELECT * FROM vp_prod_ops_transaction_account.PostTransaction
    WHERE TransactionAccountCode != '9983' 
      AND BusinessDate >= getPreviousYear(today())
      AND excludeProperty(PropertyId) = 1
),
post_transaction1 AS (
    SELECT 
        FolioId,
        SUM(Amount) AS total_amount
    FROM vp_prod_ops_transaction_account.PostTransaction
    WHERE TransactionAccountCode != '9983'
    GROUP BY FolioId
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
folio AS (
    SELECT * FROM vp_prod_ops_transaction_account.Folio
    WHERE Balance = 0
),
profile AS (
    SELECT * FROM vp_prod_ops_pms_profile.Profile
),
pms_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
),
folio_profile AS (
    SELECT 
        f.*,
        p.FullName AS profile_name
    FROM folio AS f
    LEFT JOIN profile AS p ON f.ProfileReferenceId = p.Id
)
SELECT 
    r1.ReservationId,
    r1.ConfirmationNumber,
    binToString(r1.PropertyId) AS property_id,
    h.name AS hotel_name,
    r1.CheckInTime,
    r1.CheckOutTime,
    pt.TransactionCode,
    pt.Amount,
    fp.profile_name,
    pp.FullName AS main_guest_name
FROM reservation1 AS r1
LEFT JOIN post_transaction AS pt ON r1.ConfirmationNumber = pt.ConfirmationNumber
LEFT JOIN pro_hotel AS h ON pt.PropertyId = h.id
LEFT JOIN folio_profile AS fp ON pt.FolioId = fp.Id
LEFT JOIN pms_profile AS pp ON r1.ReservationId = pp.ReservationId AND r1.mainGuestProfileId = pp.Id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | reservation (CTE → Reservation) | check_in (CTE → CheckIn) | r.ReservationId = ci.ReservationId | Lấy thông tin check-in. Relationship: 1-1 optional |
| 2 | LEFT JOIN | reservation1 (derived CTE) | post_transaction (CTE → PostTransaction) | r1.ConfirmationNumber = pt.ConfirmationNumber | Lấy giao dịch cho mỗi đặt phòng. ⚠️ Cross-database |
| 3 | LEFT JOIN | post_transaction (CTE) | pro_hotel (CTE) | pt.PropertyId = h.id | Gán giao dịch với khách sạn. ⚠️ Cross-database |
| 4 | LEFT JOIN | folio (CTE → Folio) | profile (CTE → Profile) | f.ProfileReferenceId = p.Id | Lấy thông tin profile cho folio. ⚠️ Cross-database |
| 5 | LEFT JOIN | reservation1 (derived CTE) | pms_profile (CTE → PmsProfile) | r1.ReservationId = pp.ReservationId AND r1.mainGuestProfileId = pp.Id | Lấy thông tin khách chính |

### Column Lineage
Không có transformation trong join condition.

### Data Flow Diagram
```
reservation → (LEFT JOIN) → check_in [qua ReservationId]
    ↓
(CTE: reservation1)
    ↓
(LEFT JOIN) → post_transaction [qua ConfirmationNumber]
    ↓
(LEFT JOIN) → pro_hotel [qua PropertyId]
    ↓
(LEFT JOIN) → folio_profile [qua FolioId] → (LEFT JOIN trong CTE: folio → profile)
    ↓
(LEFT JOIN) → pms_profile [qua ReservationId + mainGuestProfileId]
```

---

## View: v_folio_without_invoice

### Business Purpose
View tổng hợp các folio chưa có hóa đơn (invoice) kết hợp với thông tin đặt phòng và khách hàng. Dùng cho báo cáo folio cần xuất hóa đơn.

### Full Runnable SQL
```sql
-- View DDL
WITH post_transaction AS (
    SELECT * FROM vp_prod_ops_transaction_account.PostTransaction
    WHERE TransactionAccountCode != '9983' 
      AND BusinessDate >= getPreviousYear(today())
      AND excludeProperty(PropertyId) = 1
),
folio AS (
    SELECT * FROM vp_prod_ops_transaction_account.Folio
),
reservation AS (
    SELECT * FROM vp_prod_ops_front_office.Reservation
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
pms_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
),
check_in AS (
    SELECT * FROM vp_prod_ops_front_office.CheckIn
),
staging_tmp AS (
    SELECT 
        pt.FolioId,
        pt.PropertyId,
        r.ReservationId,
        r.ConfirmationNumber,
        pp.FullName AS main_guest_name,
        ci.CheckInTime,
        SUM(multiIf(pt.TransactionType = 'DEBIT', pt.Amount, -pt.Amount)) AS balance
    FROM post_transaction AS pt
    LEFT JOIN folio AS f ON pt.folio_id = f.id
    LEFT JOIN reservation AS r ON pt.confirmation_number = r.confirmation_number
    LEFT JOIN pro_hotel AS h ON pt.property_id = h.id
    LEFT JOIN pms_profile AS pp ON r.reservation_id = pp.ReservationId AND r.main_guest_profile_id = pp.id
    LEFT JOIN check_in AS ci ON r.reservation_id = ci.reservation_id
    GROUP BY pt.FolioId, pt.PropertyId, r.ReservationId, r.ConfirmationNumber, 
             pp.FullName, ci.CheckInTime
    HAVING balance != 0
),
staging AS (
    SELECT * FROM staging_tmp
)
SELECT * FROM staging
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | post_transaction (CTE → PostTransaction) | folio (CTE → Folio) | pt.folio_id = f.id | Lấy thông tin folio. Relationship: n-1 |
| 2 | LEFT JOIN | post_transaction (CTE) | reservation (CTE → Reservation) | pt.confirmation_number = r.confirmation_number | Lấy thông tin đặt phòng. ⚠️ Cross-database |
| 3 | LEFT JOIN | post_transaction (CTE) | pro_hotel (CTE) | pt.property_id = h.id | Gán giao dịch với khách sạn. ⚠️ Cross-database |
| 4 | LEFT JOIN | reservation (CTE) | pms_profile (CTE → PmsProfile) | r.reservation_id = pp.ReservationId AND r.main_guest_profile_id = pp.id | Lấy thông tin khách chính |
| 5 | LEFT JOIN | reservation (CTE) | check_in (CTE → CheckIn) | r.reservation_id = ci.reservation_id | Lấy thông tin check-in |

### Column Lineage
Không có transformation trong join condition.

### Data Flow Diagram
```
post_transaction → (LEFT JOIN) → folio [qua folio_id]
    ↓
(LEFT JOIN) → reservation [qua confirmation_number]
    ↓
(LEFT JOIN) → pro_hotel [qua property_id]
    ↓
(LEFT JOIN) → pms_profile [qua reservation_id + main_guest_profile_id]
    ↓
(LEFT JOIN) → check_in [qua reservation_id]
    ↓
(CTE: staging_tmp với GROUP BY và HAVING)
```

---

## View: v_gih_rate_check

### Business Purpose
View kiểm tra giá phòng (rate check) cho GIH (Guest In House), kết hợp thông tin đặt phòng, giá phòng, và thanh toán. Dùng cho audit giá và phát hiện rate discrepancy.

### Full Runnable SQL
```sql
-- View DDL
WITH reservation AS (
    SELECT * FROM vp_prod_ops_front_office.Reservation
),
reservation_room_rate AS (
    SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate
    WHERE IsDeleted = 0
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
reservation_origin AS (
    SELECT * FROM vp_prod_ops_front_office.ReservationOrigin
),
room_assignment AS (
    SELECT * FROM vp_prod_ops_front_office.RoomAssignment
    WHERE State = 'ACTIVE'
),
fixed_charge AS (
    SELECT 
        ReservationId,
        SUM(Amount) AS total_fixed_charge
    FROM vp_prod_ops_transaction_account.FixedCharge
    GROUP BY ReservationId
),
reservation_payment AS (
    SELECT * FROM vp_prod_ops_front_office.ReservationPayment
),
payment_method_config AS (
    SELECT * FROM vp_prod_ops_front_office.PaymentMethodConfig
),
reservation_payment_details AS (
    SELECT 
        rp.*,
        pmc.name AS payment_method_name
    FROM reservation_payment AS rp
    LEFT JOIN payment_method_config AS pmc 
        ON rp.payment_method_id = binToString(pmc.id)
),
pms_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
),
staying AS (
    SELECT * FROM vp_prod_ops_front_office.Staying
)
SELECT 
    r.ReservationId,
    r.ConfirmationNumber,
    binToString(r.PropertyId) AS property_id,
    h.name AS hotel_name,
    rr.EffectiveRateAmount,
    rr.StayingDate,
    fc.total_fixed_charge,
    rpd.payment_method_name,
    p.FullName AS main_guest_name,
    s.Status AS staying_status
FROM reservation AS r
LEFT JOIN reservation_room_rate AS rr ON r.reservation_id = rr.reservation_id
LEFT JOIN pro_hotel AS h ON binToString(r.property_id) = h.id
LEFT JOIN reservation_origin AS ro ON r.origin_id = ro.id
LEFT JOIN room_assignment AS ra ON r.reservation_id = ra.reservation_id
LEFT JOIN fixed_charge AS fc ON binToString(r.reservation_id) = fc.reservation_id
LEFT JOIN reservation_payment_details AS rpd ON r.reservation_id = rpd.reservation_id
INNER JOIN pms_profile AS p ON r.reservation_id = p.reservation_id
LEFT JOIN staying AS s ON p.id = s.profile_id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | reservation (CTE → Reservation) | reservation_room_rate (CTE → ReservationRoomRate) | r.reservation_id = rr.reservation_id | Lấy thông tin giá phòng. Relationship: 1-n |
| 2 | LEFT JOIN | reservation (CTE) | pro_hotel (CTE) | binToString(r.property_id) = h.id | Gán đặt phòng với khách sạn. ⚠️ Cross-database + binToString |
| 3 | LEFT JOIN | reservation (CTE) | reservation_origin (CTE → ReservationOrigin) | r.origin_id = ro.id | Lấy nguồn đặt phòng |
| 4 | LEFT JOIN | reservation (CTE) | room_assignment (CTE → RoomAssignment) | r.reservation_id = ra.reservation_id | Lấy thông tin phòng được assign |
| 5 | LEFT JOIN | reservation (CTE) | fixed_charge (derived CTE) | binToString(r.reservation_id) = fc.reservation_id | Lấy tổng phí cố định. ⚠️ Cross-database + binToString |
| 6 | LEFT JOIN | reservation (CTE) | reservation_payment_details (derived CTE) | r.reservation_id = rpd.reservation_id | Lấy thông tin thanh toán. Derived CTE |
| 7 | INNER JOIN | reservation (CTE) | pms_profile (CTE → PmsProfile) | r.reservation_id = p.reservation_id | Lấy thông tin khách chính. Relationship: 1-1 bắt buộc |
| 8 | LEFT JOIN | pms_profile (CTE) | staying (CTE → Staying) | p.id = s.profile_id | Lấy trạng thái staying. Chain join |

### Column Lineage
**JOIN 2 - binToString:**
- **Cột gốc:** Reservation.property_id (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_hotel.id (STRING)

**JOIN 5 - binToString:**
- **Cột gốc:** Reservation.reservation_id (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** FixedCharge.ReservationId (STRING)

**JOIN trong CTE reservation_payment_details - binToString:**
- **Cột gốc:** ReservationPayment.payment_method_id (STRING UUID)
- **Transformation:** binToString() - chuyển BINARY UUID sang STRING
- **Cột đích:** PaymentMethodConfig.id (BINARY UUID)

### Data Flow Diagram
```
reservation → (LEFT JOIN) → reservation_room_rate [qua reservation_id]
    ↓
(LEFT JOIN) → pro_hotel [qua binToString(property_id)]
    ↓
(LEFT JOIN) → reservation_origin [qua origin_id]
    ↓
(LEFT JOIN) → room_assignment [qua reservation_id]
    ↓
(LEFT JOIN) → fixed_charge [qua binToString(reservation_id)]
    ↓
(LEFT JOIN) → reservation_payment_details [qua reservation_id] → (LEFT JOIN trong CTE: reservation_payment → payment_method_config)
    ↓
(INNER JOIN) → pms_profile [qua reservation_id]
    ↓
(LEFT JOIN) → staying [qua profile_id]
```

---

## View: v_gih_zero_rate_room

### Business Purpose
View phát hiện các phòng có giá bằng 0 (zero rate) trong GIH. Dùng cho audit giá và phát hiện lỗi nhập liệu hoặc comp rooms.

### Full Runnable SQL
```sql
-- View DDL
WITH reservation_room_rate AS (
    SELECT * FROM vp_prod_ops_front_office.ReservationRoomRate
    WHERE EffectiveRateAmount = 0
),
reservation AS (
    SELECT * FROM vp_prod_ops_front_office.Reservation
),
room_assignment AS (
    SELECT * FROM vp_prod_ops_front_office.RoomAssignment
    WHERE State = 'ACTIVE'
),
pms_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
)
SELECT 
    rr.ReservationId,
    rr.StayingDate,
    rr.EffectiveRateAmount,
    r.ConfirmationNumber,
    ra.RoomNumber,
    mg.FullName AS main_guest_name,
    ta.FullName AS travel_agent_name,
    co.FullName AS company_name
FROM reservation_room_rate AS rr
LEFT JOIN reservation AS r ON rr.reservation_id = r.reservation_id
LEFT JOIN room_assignment AS ra ON rr.reservation_id = ra.reservation_id
LEFT JOIN pms_profile AS mg ON rr.reservation_id = mg.reservation_id AND r.main_guest_profile_id = mg.id
LEFT JOIN pms_profile AS ta ON rr.reservation_id = ta.reservation_id AND r.travel_agent_profile_id = ta.id
LEFT JOIN pms_profile AS co ON rr.reservation_id = co.reservation_id AND r.company_profile_id = co.id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | LEFT JOIN | reservation_room_rate (CTE → ReservationRoomRate) | reservation (CTE → Reservation) | rr.reservation_id = r.reservation_id | Lấy thông tin đặt phòng. Relationship: n-1 |
| 2 | LEFT JOIN | reservation_room_rate (CTE) | room_assignment (CTE → RoomAssignment) | rr.reservation_id = ra.reservation_id | Lấy thông tin phòng được assign. Relationship: 1-1 |
| 3 | LEFT JOIN | reservation_room_rate (CTE) | pms_profile (CTE → PmsProfile) | rr.reservation_id = mg.reservation_id AND r.main_guest_profile_id = mg.id | Lấy thông tin khách chính. Self-join PmsProfile ⚠️ Composite key |
| 4 | LEFT JOIN | reservation_room_rate (CTE) | pms_profile (CTE) | rr.reservation_id = ta.reservation_id AND r.travel_agent_profile_id = ta.id | Lấy thông tin đại lý. Self-join PmsProfile ⚠️ Composite key |
| 5 | LEFT JOIN | reservation_room_rate (CTE) | pms_profile (CTE) | rr.reservation_id = co.reservation_id AND r.company_profile_id = co.id | Lấy thông tin công ty. Self-join PmsProfile ⚠️ Composite key |

### Column Lineage
**JOIN 3,4,5 - Composite Key:**
- **Cột gốc 1:** ReservationRoomRate.reservation_id
- **Cột gốc 2:** Reservation.main_guest_profile_id (hoặc travel_agent_profile_id, company_profile_id)
- **Transformation:** Không có - direct equality
- **Cột đích:** PmsProfile.reservation_id + PmsProfile.id

### Data Flow Diagram
```
reservation_room_rate → (LEFT JOIN) → reservation [qua reservation_id]
    ↓
(LEFT JOIN) → room_assignment [qua reservation_id]
    ↓
(LEFT JOIN) → pms_profile (mg) [qua reservation_id + main_guest_profile_id]
(LEFT JOIN) → pms_profile (ta) [qua reservation_id + travel_agent_profile_id]
(LEFT JOIN) → pms_profile (co) [qua reservation_id + company_profile_id]
```



## View: v_guest_status

### Business Purpose
View tổng hợp trạng thái khách (guest status) hiện tại trong khách sạn, kết hợp thông tin staying, đặt phòng, và phân loại profile. Dùng cho dashboard quản lý khách hiện tại và báo cáo occupancy.

### Full Runnable SQL
```sql
-- View DDL
WITH staying AS (
    SELECT * FROM vp_prod_ops_front_office.Staying
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
reservation AS (
    SELECT * FROM vp_prod_ops_front_office.Reservation
),
room_assignment AS (
    SELECT * FROM vp_prod_ops_front_office.RoomAssignment
    WHERE RoomTypeCode NOT IN ('PM', 'PF')
),
pms_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
),
travel_agent_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
    WHERE ProfileType = 'TravelAgent'
),
company_profile AS (
    SELECT * FROM vp_prod_ops_front_office.PmsProfile
    WHERE ProfileType = 'Company'
)
SELECT 
    s.id AS staying_id,
    s.code AS guest_code,
    binToString(s.property_id) AS property_id,
    h.name AS hotel_name,
    s.status AS guest_status,
    r.ConfirmationNumber,
    ra.RoomNumber,
    p.FullName AS main_guest_name,
    tap.FullName AS travel_agent_name,
    cp.FullName AS company_name
FROM staying AS s
INNER JOIN pro_hotel AS h ON binToString(s.property_id) = h.id AND isNotNull(s.code)
LEFT JOIN reservation AS r ON s.reservation_id = r.reservation_id
INNER JOIN room_assignment AS ra ON s.room_assignment_id = ra.id
LEFT JOIN pms_profile AS p ON s.profile_id = p.id
LEFT JOIN travel_agent_profile AS tap ON r.travel_agent_profile_id = tap.id
LEFT JOIN company_profile AS cp ON r.company_profile_id = cp.id
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | INNER JOIN | staying (CTE → Staying) | pro_hotel (CTE) | binToString(s.property_id) = h.id AND isNotNull(s.code) | Gán staying với khách sạn, loại bỏ records không có code. ⚠️ Cross-database + binToString |
| 2 | LEFT JOIN | staying (CTE) | reservation (CTE → Reservation) | s.reservation_id = r.reservation_id | Lấy thông tin đặt phòng. Relationship: 1-1 optional |
| 3 | INNER JOIN | staying (CTE) | room_assignment (CTE → RoomAssignment) | s.room_assignment_id = ra.id | Lấy thông tin phòng. Relationship: 1-1 bắt buộc |
| 4 | LEFT JOIN | staying (CTE) | pms_profile (CTE → PmsProfile) | s.profile_id = p.id | Lấy thông tin khách chính |
| 5 | LEFT JOIN | reservation (CTE) | travel_agent_profile (derived CTE → PmsProfile) | r.travel_agent_profile_id = tap.id | Lấy thông tin đại lý. Derived CTE với filter |
| 6 | LEFT JOIN | reservation (CTE) | company_profile (derived CTE → PmsProfile) | r.company_profile_id = cp.id | Lấy thông tin công ty. Derived CTE với filter |

### Column Lineage
**JOIN 1 - binToString:**
- **Cột gốc:** Staying.property_id (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_hotel.id (STRING)

### Data Flow Diagram
```
staying → (INNER JOIN) → pro_hotel [qua binToString(property_id) + isNotNull(code)]
    ↓
(LEFT JOIN) → reservation [qua reservation_id]
    ↓
(INNER JOIN) → room_assignment [qua room_assignment_id]
    ↓
(LEFT JOIN) → pms_profile [qua profile_id]
    ↓
(LEFT JOIN) → travel_agent_profile [qua travel_agent_profile_id]
(LEFT JOIN) → company_profile [qua company_profile_id]
```

---

## View: v_history_and_forecast_report_data

### Business Purpose
View tổng hợp dữ liệu lịch sử và dự báo (history and forecast) cho báo cáo revenue management, bao gồm thông tin về pickup, availability, và các metrics quan trọng khác.

### Full Runnable SQL
```sql
-- View DDL
WITH history_and_forecast_report_data AS (
    SELECT * FROM vp_prod_ops_front_office.HistoryAndForecastReportData
),
history_and_forecast_report_data_1 AS (
    SELECT 
        propertyId,
        roomTypeCode,
        MAX(date) AS max_date
    FROM vp_prod_ops_front_office.HistoryAndForecastReportData
    WHERE isNotNull(pickupRooms)
    GROUP BY propertyId, roomTypeCode
),
history_and_forecast_report_data_2 AS (
    SELECT 
        h.*
    FROM vp_prod_ops_front_office.HistoryAndForecastReportData AS h
    INNER JOIN history_and_forecast_report_data_1 AS h1 
        ON h.propertyId = h1.propertyId 
        AND h.roomTypeCode = h1.roomTypeCode 
        AND h.date = h1.max_date
),
room_type AS (
    SELECT * FROM vp_prod_pms_property.pro_room_type
    WHERE isDeleted != 1
      AND organizationId = '00000001-0000-0000-0000-000000000000'
),
pro_hotel AS (
    SELECT * FROM vp_prod_pms_property.pro_hotel
),
history_and_forecast_report_data_rt AS (
    SELECT 
        h.*,
        rt.id AS room_type_id,
        rt.name AS room_type_name
    FROM history_and_forecast_report_data AS h
    LEFT JOIN room_type AS rt 
        ON rt.hotel_id = binToString(h.property_id)
),
final AS (
    SELECT 
        hrt.*,
        h2.pickupRooms AS previous_day_pickup,
        h.name AS hotel_name
    FROM history_and_forecast_report_data_rt AS hrt
    LEFT JOIN history_and_forecast_report_data_2 AS h2 
        ON hrt.property_id = h2.property_id 
        AND hrt.date = (h2.date + toIntervalDay(1))
    LEFT JOIN pro_hotel AS h 
        ON h.id = binToString(hrt.property_id)
)
SELECT * FROM final
```

### Join Dictionary

| # | Join Type | Left Side | Right Side | Join Condition | Ý nghĩa |
|---|-----------|-----------|------------|----------------|---------|
| 1 | INNER JOIN | history_and_forecast_report_data (CTE → HistoryAndForecastReportData) | history_and_forecast_report_data_1 (derived CTE) | h.propertyId = h1.propertyId AND h.roomTypeCode = h1.roomTypeCode AND h.date = h1.max_date | Lấy record mới nhất có pickup. Self-join với aggregate ⚠️ Composite key |
| 2 | LEFT JOIN | history_and_forecast_report_data (CTE) | room_type (CTE → pro_room_type) | rt.hotel_id = binToString(h.property_id) | Gán với room type. ⚠️ Cross-database + binToString |
| 3 | LEFT JOIN | history_and_forecast_report_data_rt (derived CTE) | history_and_forecast_report_data_2 (derived CTE) | hrt.property_id = h2.property_id AND hrt.date = (h2.date + toIntervalDay(1)) | Lấy pickup của ngày hôm trước. ⚠️ Date arithmetic |
| 4 | LEFT JOIN | history_and_forecast_report_data_rt (derived CTE) | pro_hotel (CTE) | h.id = binToString(hrt.property_id) | Gán với khách sạn. ⚠️ Cross-database + binToString |

### Column Lineage
**JOIN 2 - binToString:**
- **Cột gốc:** HistoryAndForecastReportData.property_id (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_room_type.hotel_id (STRING)

**JOIN 3 - Date Arithmetic:**
- **Cột gốc:** HistoryAndForecastReportData.date
- **Transformation:** date + toIntervalDay(1) - cộng 1 ngày
- **Cột đích:** HistoryAndForecastReportData.date (ngày hôm sau)
- **Lý do:** So sánh pickup giữa ngày liên tiếp

**JOIN 4 - binToString:**
- **Cột gốc:** HistoryAndForecastReportData.property_id (BINARY UUID)
- **Transformation:** binToString() - chuyển BINARY sang STRING
- **Cột đích:** pro_hotel.id (STRING)

### Data Flow Diagram
```
history_and_forecast_report_data → (INNER JOIN) → history_and_forecast_report_data_1 [qua propertyId + roomTypeCode + date=max_date]
    ↓
(CTE: history_and_forecast_report_data_2)
    ↓
(LEFT JOIN) → room_type [qua binToString(property_id)]
    ↓
(CTE: history_and_forecast_report_data_rt)
    ↓
(LEFT JOIN) → history_and_forecast_report_data_2 [qua property_id + date=(date+1day)]
    ↓
(LEFT JOIN) → pro_hotel [qua binToString(property_id)]
    ↓
(CTE: final)
```

---

# Appendix A: Bảng Thống Kê Join Frequency

| Table | Database | Số lần xuất hiện | Các view sử dụng |
|-------|----------|-----------------|------------------|
| Reservation | vp_prod_ops_front_office | 25 | v_alerts, v_arrival, v_duplicate_booking, v_folio_detail, v_folio_without_invoice, v_gih_rate_check, v_gih_zero_rate_room, v_guest_status |
| pro_hotel | vp_prod_pms_property | 22 | v_alert_code, v_alerts, v_ar_netoff, v_arrival, v_block_info, v_block_info_2, v_block_listing, v_detailed_availability, v_duplicate_booking, v_folio_detail, v_folio_without_invoice, v_gih_rate_check, v_guest_status, v_history_and_forecast_report_data |
| PmsProfile | vp_prod_ops_front_office | 18 | v_alerts, v_arrival, v_duplicate_booking, v_folio_detail, v_folio_without_invoice, v_gih_rate_check, v_gih_zero_rate_room, v_guest_status |
| BlockBookingV2 | vp_prod_ops_front_office | 8 | v_block_info, v_block_info_2, v_block_listing |
| Allotment | vp_prod_pms_rate | 7 | v_block_info, v_block_info_2, v_block_listing |
| Staying | vp_prod_ops_front_office | 5 | v_arrival, v_gih_rate_check, v_guest_status |
| RoomAssignment | vp_prod_ops_front_office | 5 | v_gih_rate_check, v_gih_zero_rate_room, v_guest_status |
| RoomType | vp_prod_pms_rate | 5 | v_block_info, v_block_info_2, v_block_listing, v_detailed_availability |
| PostTransaction | vp_prod_ops_transaction_account | 4 | v_folio_detail, v_folio_without_invoice |
| ReservationRoomRate | vp_prod_ops_front_office | 4 | v_duplicate_booking, v_gih_rate_check, v_gih_zero_rate_room |
| CheckIn | vp_prod_ops_front_office | 3 | v_folio_detail, v_folio_without_invoice |
| AllotmentRatePlan | vp_prod_pms_rate | 3 | v_block_info, v_block_info_2, v_block_listing |
| RatePlan | vp_prod_pms_rate | 3 | v_block_info, v_block_info_2, v_block_listing |
| Profile | vp_prod_ops_pms_profile | 3 | v_block_info, v_block_info_2, v_block_listing |
| user | vp_prod_cts_customer | 2 | v_alerts, v_block_listing |
| AccountsReceivable | vp_prod_ops_accounts_receivable | 2 | v_account_receivable, v_ar_netoff |
| ARInvoice | vp_prod_ops_accounts_receivable | 2 | v_ar_netoff |
| TransactionAccount | vp_prod_ops_transaction_account | 2 | v_ar_netoff |
| FixedCharge | vp_prod_ops_transaction_account | 2 | v_arrival, v_gih_rate_check |
| Orders | vp_prod_pms_fnb | 2 | v_cirrus_fnb_payment, v_cirrus_fnb_transaction |
| Properties | vp_prod_pms_fnb | 2 | v_cirrus_fnb_payment, v_cirrus_fnb_transaction |

---

# Appendix B: Cross-Database Join Map

| Database A | Database B | Số join | Views |
|------------|-----------|---------|-------|
| vp_prod_ops_front_office | vp_prod_pms_property | 28 | v_alert_code, v_alerts, v_arrival, v_block_info, v_block_info_2, v_block_listing, v_detailed_availability, v_duplicate_booking, v_folio_detail, v_folio_without_invoice, v_gih_rate_check, v_guest_status, v_history_and_forecast_report_data |
| vp_prod_ops_front_office | vp_prod_cts_customer | 4 | v_alerts, v_block_listing |
| vp_prod_ops_front_office | vp_prod_ops_transaction_account | 6 | v_ar_netoff, v_arrival, v_folio_detail, v_folio_without_invoice, v_gih_rate_check |
| vp_prod_ops_front_office | vp_prod_pms_rate | 12 | v_block_info, v_block_info_2, v_block_listing, v_detailed_availability |
| vp_prod_ops_front_office | vp_prod_ops_pms_profile | 4 | v_block_info, v_block_info_2, v_block_listing, v_folio_detail |
| vp_prod_ops_accounts_receivable | vp_prod_pms_property | 1 | v_ar_netoff |
| vp_prod_ops_accounts_receivable | vp_prod_ops_transaction_account | 1 | v_ar_netoff |
| vp_prod_ops_transaction_account | vp_prod_pms_property | 2 | v_folio_detail, v_folio_without_invoice |
| vp_prod_pms_rate | vp_prod_pms_property | 4 | v_detailed_availability |
| vp_prod_ops_front_office | vp_prod_ops_activity_log | 0 | - (cùng database trong view) |

---

# Appendix C: Join Patterns Thường Gặp

## C1: binToString Conversions

| View | Số lần | Columns |
|------|--------|---------|
| v_block_listing | 4 | property_id, created_by, id, travel_agent_id, company_id |
| v_block_info | 4 | PropertyId, Id, TravelAgentId, CompanyId |
| v_block_info_2 | 4 | PropertyId, Id, TravelAgentId, CompanyId |
| v_detailed_availability | 3 | room_type_id, property_id |
| v_gih_rate_check | 3 | property_id, reservation_id, payment_method_id |
| v_guest_status | 1 | property_id |
| v_duplicate_booking | 1 | PropertyId |
| v_history_and_forecast_report_data | 2 | property_id |
| v_alert_code | 1 | OrganizationId |
| v_alerts | 1 | PropertyId |
| v_arrival | 1 | PropertyId |

**Tổng: 24 instances binToString trong JOIN conditions**

## C2: Composite Key Joins

| View | Join | Keys |
|------|------|------|
| v_block_info | BlockBookingV2 → Allotment | Code + PropertyId |
| v_block_info | Allotment → rmr | id + room_type_id + date |
| v_block_info | BlockBookingV2 → report_on_the_book_block_max | Id + room_type_code + date |
| v_block_info_2 | BlockBookingV2 → Allotment | Code + PropertyId |
| v_block_listing | Allotment → AllotmentRatePlan | allotment_id + is_primary_rate |
| v_ar_netoff | ARInvoice → TransactionAccount | TransactionCode + PropertyId |
| v_gih_zero_rate_room | PmsProfile (3x) | reservation_id + profile_id |
| v_detailed_availability | history_forecast | property_id + room_type_code + date |
| v_duplicate_booking | main_guest_reservation (2x) | CONCAT keys |

**Tổng: 12 composite key joins**

## C3: Chain Joins (>3 hops)

| View | Chain | Độ sâu |
|------|-------|--------|
| v_arrival | reservation → runner_pre_order_enriches → runner_pre_order_raw → inventory_items | 4 hops |
| v_arrival | reservation → runner_pre_order_enriches → runner_pre_order_raw → inventory_transactions | 4 hops |
| v_cirrus_fnb_transaction | orders → order_details → categories | 3 hops |
| v_cirrus_fnb_transaction | orders → order_details → products | 3 hops |
| v_block_listing | block_booking_v2 → allotment → allotment_rate_plan → rate_plan | 4 hops |
| v_block_info | block_booking_v2 → allotment → adt_r → room_type | 4 hops |

**Tổng: 6 chain joins với độ sâu >= 3 hops**

## C4: Self-Joins

| View | Table | Số aliases | Filter/Condition |
|------|-------|-----------|------------------|
| v_alerts | user | 2 | CreatedBy, ModifiedBy |
| v_arrival | PmsProfile | 3 | mainGuestProfileId, companyProfileId, travelAgentProfileId |
| v_block_info | Profile | 2 | ProfileType = 'TravelAgent', 'Company' |
| v_block_info_2 | Profile | 2 | ProfileType = 'TravelAgent', 'Company' |
| v_block_listing | Profile | 2 | ProfileType = 'TravelAgent', 'Company' |
| v_duplicate_booking | PmsProfile | 3 | mainGuestProfileId, companyProfileId, travelAgentProfileId |
| v_gih_zero_rate_room | PmsProfile | 3 | main_guest_profile_id, travel_agent_profile_id, company_profile_id |
| v_guest_status | PmsProfile | 3 | profile_id, travel_agent_profile_id, company_profile_id |
| v_ar_netoff | ARInvoice | 2 | BatchId → Id |

**Tổng: 16 self-join instances**

## C5: Derived CTE Joins (GROUP BY)

| View | Derived CTE | Nguồn | Aggregation |
|------|-------------|-------|-------------|
| v_block_info | rc | AllotmentRatePlan + RatePlan | - |
| v_block_info | adt_r | Allotment + AllotmentDetail + RoomType | SUM(allotment) |
| v_block_info | rmr | Allotment + AllotmentInventoryRecord + RoomType | SUM(roomSold) |
| v_block_info | max_biz_date | ReportOnTheBook | MAX(date) |
| v_block_info | report_on_the_book_block_max | ReportOnTheBook | - |
| v_block_info_2 | (tương tự v_block_info) | - | - |
| v_block_listing | adt_r | Allotment + AllotmentDetail + RoomType | SUM(allotment) |
| v_block_listing | rmr | Allotment + AllotmentInventoryRecord + RoomType | SUM(roomSold) |
| v_folio_without_invoice | staging_tmp | Multiple tables | SUM(multiIf(...)) |
| v_gih_rate_check | fixed_charge | FixedCharge | SUM(Amount) |
| v_gih_rate_check | reservation_payment_details | ReservationPayment + PaymentMethodConfig | - |
| v_duplicate_booking | main_guest_reservation | Multiple tables | CONCAT keys |
| v_duplicate_booking | main_guest_reservation_type_1 | main_guest_reservation | COUNT(*) |
| v_duplicate_booking | main_guest_reservation_type_2 | main_guest_reservation | COUNT(*) |
| v_history_and_forecast_report_data | history_and_forecast_report_data_1 | HistoryAndForecastReportData | MAX(date) |
| v_history_and_forecast_report_data | history_and_forecast_report_data_2 | HistoryAndForecastReportData | - |
| v_detailed_availability | filtered_room_inventory | RoomInventoryRecord | - |
| v_detailed_availability | filtered_room_blocking | RoomBlockingDetails | - |
| v_detailed_availability | history_forecast | HistoryAndForecastReportData | - |
| v_detailed_availability | filtered_allotment_inventory | AllotmentInventoryRecord | SUM(roomsSold) |
| v_detailed_availability | allotment_non_pickup | AllotmentInventoryRecord + pro_room_type | SUM(roomsSold) |

**Tổng: 21 derived CTE joins**

---

# Appendix D: Performance Risk Summary

| Risk Level | Patterns | Views Affected | Recommendations |
|------------|----------|----------------|-----------------|
| **HIGH** | Cross-database + binToString + Composite key | v_block_info, v_block_info_2, v_block_listing | Consider materialized views hoặc data replication |
| **HIGH** | Derived CTEs với GROUP BY trước JOIN | v_block_info, v_folio_without_invoice | Pre-aggregate data nếu có thể |
| **MEDIUM** | CROSS JOIN cho date expansion | v_detailed_availability | Giới hạn date range, sử dụng index |
| **MEDIUM** | Self-joins nhiều aliases | v_arrival, v_duplicate_booking, v_gih_zero_rate_room | Đảm bảo composite index trên join keys |
| **MEDIUM** | Date arithmetic trong JOIN | v_history_and_forecast_report_data | Pre-calculate date ranges nếu có thể |
| **LOW** | Simple LEFT/INNER JOINs | v_account_receivable, v_cirrus_fnb_payment | Standard optimization |

---

*Join Knowledge Base generated for datamart_v2*
*Total views documented: 20 views*
*Total joins analyzed: 114 joins*
*Generated by: DA3 (Database Analyzer)*
