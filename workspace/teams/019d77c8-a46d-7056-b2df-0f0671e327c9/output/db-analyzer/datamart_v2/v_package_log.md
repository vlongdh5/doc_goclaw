# View: v_package_log

## DDL

```sql
CREATE VIEW datamart_v2.v_package_log UUID '6e6057e1-df12-4c8a-ac1c-3dc0e9007692'
AS WITH
    package_update_log AS (SELECT ... FROM vp_prod_ops_front_office.reservation_package_update_log WHERE excludeProperty(binToString(property_id)) = 1),
    log_info AS (SELECT DISTINCT ... FROM package_update_log),
    log_description AS (SELECT id, 'added_packages' AS type, added_packages AS description FROM package_update_log WHERE added_packages != '' UNION ALL SELECT id, 'modified_packages', modified_packages FROM package_update_log WHERE modified_packages != '' UNION ALL SELECT id, 'deleted_packages', deleted_packages FROM package_update_log WHERE deleted_packages != ''),
    check_in AS (SELECT ReservationId, ActualCheckInDate, ActualCheckoutDate FROM vp_prod_ops_front_office.CheckIn WHERE excludeProperty(binToString(PropertyId)) = 1)
SELECT ...
FROM log_description
LEFT JOIN log_info ON log_description.id = log_info.id
LEFT JOIN check_in ON log_info.reservation_id = check_in.reservation_id
```

## CTE Analysis

- **CTEs:** 4

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | package_update_log | reservation_package_update_log | vp_prod_ops_front_office | Filter: excludeProperty(binToString(property_id)) = 1 |
| 2 | log_info | package_update_log (derived) | - | DISTINCT select, removes package columns |
| 3 | log_description | package_update_log (derived) | - | UNION ALL of 3 selects (added/modified/deleted packages) |
| 4 | check_in | CheckIn | vp_prod_ops_front_office | Filter: excludeProperty(binToString(PropertyId)) = 1 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| package_update_log | vp_prod_ops_front_office | reservation_package_update_log |
| check_in | vp_prod_ops_front_office | CheckIn |

## Main Query JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | log_description | log_info | LEFT | log_description.id = log_info.id | NO |
| 2 | log_info | check_in | LEFT | log_info.reservation_id = check_in.reservation_id | NO |

## Join Patterns

- **Total Main Query JOINs:** 2
- **INNER:** 0
- **LEFT:** 2
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 0
- **Max Chain Depth:** 2 (log_description → log_info → check_in)

## Special Patterns

- **UNION ALL CTE:** log_description combines 3 types of package changes (added, modified, deleted)
- **Derived CTEs:** log_info and log_description both derived from same base table (package_update_log)
- **Computed Columns:** id (binToString), log_time_utc, log_date (toDate), log_time (subtractHours 1hr), checkin_at/checkout_at (subtractHours 1hr), property_id/organization_id (binToString)
- **Single Database:** vp_prod_ops_front_office
- **Filter:** excludeProperty(binToString(property_id)) = 1 on base CTEs

## Validation Queries

```sql
-- JOIN 1: log_description LEFT JOIN log_info (both derived from same base table)
SELECT pul.id AS ld_id, li.id AS li_id FROM vp_prod_ops_front_office.reservation_package_update_log pul LEFT JOIN (SELECT DISTINCT id FROM vp_prod_ops_front_office.reservation_package_update_log WHERE excludeProperty(binToString(property_id)) = 1) li ON pul.id = li.id WHERE pul.added_packages != '' AND excludeProperty(binToString(pul.property_id)) = 1 LIMIT 100;

-- JOIN 2: log_info LEFT JOIN check_in
SELECT pul.reservation_id, ci.ReservationId FROM vp_prod_ops_front_office.reservation_package_update_log pul LEFT JOIN vp_prod_ops_front_office.CheckIn ci ON pul.reservation_id = ci.ReservationId WHERE excludeProperty(binToString(pul.property_id)) = 1 AND excludeProperty(binToString(ci.PropertyId)) = 1 LIMIT 100;
```
