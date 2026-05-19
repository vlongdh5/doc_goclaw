# View: v_cirrus_fnb_payment

## DDL

```sql
CREATE VIEW datamart_v2.v_cirrus_fnb_payment UUID 'e3251c3a-fd5e-4cfc-aa06-d5a62f19fc55'
(
    `property_id` String,
    `property_code` Nullable(String),
    `business_date` Nullable(Date),
    `order_id` String,
    `order_payment_id` Nullable(String),
    `payment_method` Nullable(Int32),
    `payment_method_name` Nullable(String),
    `deposit` Nullable(Decimal(21, 3)),
    `change_amount` Nullable(Decimal(21, 3)),
    `tip` Nullable(Decimal(21, 3)),
    `payment` Nullable(Decimal(38, 3))
)
AS WITH
    orders AS
    (
        SELECT
            Id AS id,
            PropertyId AS property_id,
            BusinessDate AS business_date,
            OrderStatus AS order_status
        FROM vp_prod_pms_fnb.Orders
        WHERE OrderStatus IN (4, 9)
    ),
    order_payments AS
    (
        SELECT
            Id AS id,
            OrderId AS order_id,
            PaymentMethod AS payment_method,
            multiIf(PaymentMethod = 1, 'Cash', PaymentMethod = 2, 'CreditCard', PaymentMethod = 3, 'RoomCharge', PaymentMethod = 4, 'PostOffline', PaymentMethod = 5, 'ENT', PaymentMethod = 6, 'VNPay', PaymentMethod = 7, 'OC', PaymentMethod = 8, 'Voucher', PaymentMethod = 9, 'VinId', PaymentMethod = 10, 'SmartCard', PaymentMethod = 11, 'VinID Pay', PaymentMethod = 12, 'B2B', PaymentMethod = 13, 'Prepaid', PaymentMethod = 14, 'VoucherCombo', PaymentMethod = 15, 'BankTransfer', PaymentMethod = 16, 'QRPay', PaymentMethod = 17, 'SmartCardVoucher', PaymentMethod = 18, 'Deposit', PaymentMethod = 19, 'StaticQR', PaymentMethod = 20, 'AllInclusive', PaymentMethod = 21, 'CityLedger', PaymentMethod = 22, 'VinClub', NULL) AS payment_method_name,
            Deposit AS deposit,
            ChangeAmount AS change_amount,
            Tip AS tip,
            (Deposit + ChangeAmount) - Tip AS payment
        FROM vp_prod_pms_fnb.OrderPayments
    ),
    properties AS
    (
        SELECT
            Id AS id,
            Code AS code,
            OrganizationId AS organization_id
        FROM vp_prod_pms_fnb.Properties
        WHERE binToString_35(OrganizationId) = '00000001-0000-0000-0000-000000000000'
    )
SELECT
    binToString_35(properties.id) AS property_id,
    properties.code AS property_code,
    toDate(orders.business_date) AS business_date,
    binToString_35(orders.id) AS order_id,
    binToString_35(order_payments.id) AS order_payment_id,
    order_payments.payment_method AS payment_method,
    order_payments.payment_method_name AS payment_method_name,
    order_payments.deposit AS deposit,
    order_payments.change_amount AS change_amount,
    order_payments.tip AS tip,
    order_payments.payment AS payment
FROM orders
LEFT JOIN order_payments ON orders.id = order_payments.order_id
INNER JOIN properties ON properties.id = orders.property_id
```

## Metadata

- **Engine:** View
- **Columns:** 11
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:30
