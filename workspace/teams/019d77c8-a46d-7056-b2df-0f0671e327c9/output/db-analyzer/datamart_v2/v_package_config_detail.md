# View: v_package_config_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_package_config_detail UUID 'e7f781f0-0ae7-4c99-b6a0-b1e035449b80'
AS WITH
    package_detail AS (SELECT id, packageId, startDate, endDate, priceAdult, priceChild FROM vp_prod_pms_rate.PackageDetail),
    package AS (SELECT id, propertyId, code, name, transactionCodeId, transactionCode, description, packageType, calculationRule, postingRhythm, uuid_orgId, uuid_propertyId, isBreakfast, isLunch, isDinner FROM vp_prod_pms_rate.Package),
    property AS (SELECT id, code FROM vp_prod_pms_rate.Property)
SELECT
    property.code AS property_code,
    package.code AS package_code,
    package.name AS package_name,
    binToString_1(package.transaction_code_id) AS trx_id,
    ...
FROM package
LEFT JOIN package_detail ON package_detail.package_id = package.id
LEFT JOIN property ON package.property_id = property.id
```

## CTE Analysis

- **CTEs:** 3

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | package_detail | PackageDetail | vp_prod_pms_rate | |
| 2 | package | Package | vp_prod_pms_rate | |
| 3 | property | Property | vp_prod_pms_rate | |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| package_detail | vp_prod_pms_rate | PackageDetail |
| package | vp_prod_pms_rate | Package |
| property | vp_prod_pms_rate | Property |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | package | package_detail | LEFT | package_detail.package_id = package.id | NO |
| 2 | package | property | LEFT | package.property_id = property.id | NO |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 0
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0 (all same database: vp_prod_pms_rate)
- **Max Chain Depth:** 1 (package → {package_detail, property})
- **Multi-Database:** 1 database only

## Special Patterns

- **Single database:** All 3 tables in vp_prod_pms_rate
- **Star pattern:** package → {package_detail, property}
- **binToString_1():** Used on transaction_code_id in SELECT (custom function variant)
- **Simple view:** No complex CTE chains, no UNIONs, no window functions
- **Meal flags:** is_breakfast, is_lunch, is_dinner carried through from package CTE
- **Price columns:** price_adult, price_child from package_detail CTE

## Validation Queries

```sql
-- JOIN 1: package LEFT JOIN package_detail
SELECT p.id, pd.packageId FROM vp_prod_pms_rate.Package p LEFT JOIN vp_prod_pms_rate.PackageDetail pd ON pd.packageId = p.id LIMIT 100;

-- JOIN 2: package LEFT JOIN property
SELECT p.propertyId, pr.id FROM vp_prod_pms_rate.Package p LEFT JOIN vp_prod_pms_rate.Property pr ON p.propertyId = pr.id LIMIT 100;
```
