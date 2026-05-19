# View: v_package_config_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_package_config_detail UUID 'e7f781f0-0ae7-4c99-b6a0-b1e035449b80'
(
    `property_code` Nullable(String),
    `package_code` Nullable(String),
    `package_name` Nullable(String),
    `trx_id` Nullable(String),
    `trx_code` Nullable(String),
    `description` Nullable(String),
    `start_date` Nullable(Date32),
    `end_date` Nullable(Date32),
    `package_type` Nullable(String),
    `calculation_rule` Nullable(String),
    `posting_rhythm` Nullable(String),
    `price_adult` Nullable(Decimal(19, 4)),
    `price_child` Nullable(Decimal(19, 4)),
    `organization_id` Nullable(String),
    `property_id` Nullable(String),
    `processing_time` DateTime('Asia/Bangkok'),
    `is_breakfast` Nullable(Int8),
    `is_lunch` Nullable(Int8),
    `is_dinner` Nullable(Int8)
)
AS WITH
    package_detail AS
    (
        SELECT
            id,
            packageId AS package_id,
            startDate AS start_date,
            endDate AS end_date,
            priceAdult AS price_adult,
            priceChild AS price_child
        FROM vp_prod_pms_rate.PackageDetail
    ),
    package AS
    (
        SELECT
            id,
            propertyId AS property_id,
            code,
            name,
            transactionCodeId AS transaction_code_id,
            transactionCode AS transaction_code,
            description,
            packageType AS package_type,
            calculationRule AS calculation_rule,
            postingRhythm AS posting_rhythm,
            uuid_orgId AS uuid_org_id,
            uuid_propertyId AS uuid_property_id,
            isBreakfast AS is_breakfast,
            isLunch AS is_lunch,
            isDinner AS is_dinner
        FROM vp_prod_pms_rate.Package
    ),
    property AS
    (
        SELECT
            id,
            code
        FROM vp_prod_pms_rate.Property
    )
SELECT
    property.code AS property_code,
    package.code AS package_code,
    package.name AS package_name,
    binToString_1(package.transaction_code_id) AS trx_id,
    package.transaction_code AS trx_code,
    package.description AS description,
    package_detail.start_date AS start_date,
    package_detail.end_date AS end_date,
    package.package_type AS package_type,
    package.calculation_rule AS calculation_rule,
    package.posting_rhythm AS posting_rhythm,
    package_detail.price_adult AS price_adult,
    package_detail.price_child AS price_child,
    package.uuid_org_id AS organization_id,
    package.uuid_property_id AS property_id,
    now('Asia/Bangkok') AS processing_time,
    package.is_breakfast AS is_breakfast,
    package.is_lunch AS is_lunch,
    package.is_dinner AS is_dinner
FROM package
LEFT JOIN package_detail ON package_detail.package_id = package.id
LEFT JOIN property ON package.property_id = property.id
```

## Metadata

- **Engine:** View
- **Columns:** 19
- **Created:** 1970-01-01 00:00:00
- **Extracted:** 2026-04-19 13:04:43
