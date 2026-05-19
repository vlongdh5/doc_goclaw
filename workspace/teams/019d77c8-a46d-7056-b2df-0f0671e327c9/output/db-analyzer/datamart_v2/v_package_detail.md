# View: v_package_detail

## DDL

```sql
CREATE VIEW datamart_v2.v_package_detail UUID 'dc761003-bcb3-4b46-ae25-46a22730a1bf'
AS WITH
    automation_posting_activity AS (SELECT ... FROM vp_prod_ops_transaction_account.AutomationPostingActivity WHERE State IN (1, 5) AND excludeProperty(PropertyId) = 1),
    pro_hotel AS (SELECT ... FROM vp_prod_pms_property.pro_hotel WHERE excludeProperty(id) = 1),
    reservation AS (SELECT ... FROM vp_prod_ops_front_office.Reservation WHERE excludeProperty(binToString(PropertyId)) = 1),
    pms_profile AS (SELECT ... FROM vp_prod_ops_front_office.PmsProfile WHERE excludeProperty(binToString(PropertyId)) = 1),
    package_detail AS (
        SELECT ..., row_number() OVER (...) AS row_num
        FROM automation_posting_activity
        INNER JOIN pro_hotel ON automation_posting_activity.property_id = pro_hotel.id
        INNER JOIN reservation ON automation_posting_activity.reservation_id = binToString(reservation.reservation_id) AND automation_posting_activity.property_id = binToString(reservation.property_id) AND reservation.status NOT IN ('Canceled')
        LEFT JOIN pms_profile ON reservation.reservation_id = pms_profile.reservation_id AND reservation.main_guest_profile_id = pms_profile.id
    )
SELECT * FROM package_detail WHERE row_num = 1
```

## CTE Analysis

- **CTEs:** 5 (4 base + 1 derived)

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | automation_posting_activity | AutomationPostingActivity | vp_prod_ops_transaction_account | Filter: State IN (1, 5), excludeProperty |
| 2 | pro_hotel | pro_hotel | vp_prod_pms_property | Filter: excludeProperty |
| 3 | reservation | Reservation | vp_prod_ops_front_office | Filter: excludeProperty |
| 4 | pms_profile | PmsProfile | vp_prod_ops_front_office | Filter: excludeProperty; Computed: full_name (getFullName) |
| 5 | package_detail | Derived (from CTEs 1-4) | Multiple | 3 JOINs, window function row_number(), final filter row_num=1 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| automation_posting_activity | vp_prod_ops_transaction_account | AutomationPostingActivity |
| pro_hotel | vp_prod_pms_property | pro_hotel |
| reservation | vp_prod_ops_front_office | Reservation |
| pms_profile | vp_prod_ops_front_office | PmsProfile |

## package_detail CTE JOIN Operations

| # | Source Table | Target Table | Join Type | Condition | Cross-DB |
|---|-------------|-------------|-----------|-----------|----------|
| 1 | automation_posting_activity | pro_hotel | INNER | automation_posting_activity.property_id = pro_hotel.id | YES |
| 2 | automation_posting_activity | reservation | INNER | automation_posting_activity.reservation_id = binToString(reservation.reservation_id) AND automation_posting_activity.property_id = binToString(reservation.property_id) AND reservation.status NOT IN ('Canceled') | YES |
| 3 | reservation | pms_profile | LEFT | reservation.reservation_id = pms_profile.reservation_id AND reservation.main_guest_profile_id = pms_profile.id | NO |

## Join Patterns

- **Total JOINs:** 3 (all within package_detail CTE)
- **INNER:** 2
- **LEFT:** 1
- **RIGHT:** 0
- **CROSS:** 0
- **Cross-DB JOINs:** 2 (JOINs 1, 2)
- **Max Chain Depth:** 2 (automation_posting_activity → reservation → pms_profile; automation_posting_activity → pro_hotel)

## Special Patterns

- **binToString():** 2 conditions in JOIN 2 use binToString()
- **Composite Key JOINs:** JOIN 2 (3-column: reservation_id, property_id, status), JOIN 3 (2-column: reservation_id, main_guest_profile_id)
- **Window Function:** row_number() OVER (PARTITION BY execute_date, reservation_id, package_in_rate_code, transaction_account_code ORDER BY created_at DESC)
- **Derived CTE:** package_detail contains all JOINs, final SELECT filters row_num = 1
- **Computed Columns:** multiIf for rate_amount, coalesce for breakfast/lunch/dinner, getFullName for full_name
- **Multi-Database:** 3 databases (vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_ops_front_office)
- **Filter:** State IN (1, 5), status NOT IN ('Canceled'), excludeProperty() on multiple CTEs

## Validation Queries

```sql
-- JOIN 1: automation_posting_activity INNER JOIN pro_hotel
SELECT apa.PropertyId, h.id FROM vp_prod_ops_transaction_account.AutomationPostingActivity apa INNER JOIN vp_prod_pms_property.pro_hotel h ON apa.PropertyId = h.id WHERE apa.State IN (1, 5) AND excludeProperty(apa.PropertyId) = 1 LIMIT 100;

-- JOIN 2: automation_posting_activity INNER JOIN reservation (3-col composite key)
SELECT apa.ReservationId, r.ReservationId, apa.PropertyId, r.PropertyId FROM vp_prod_ops_transaction_account.AutomationPostingActivity apa INNER JOIN vp_prod_ops_front_office.Reservation r ON apa.ReservationId = binToString(r.ReservationId) AND apa.PropertyId = binToString(r.PropertyId) WHERE apa.State IN (1, 5) AND r.Status NOT IN ('Canceled') LIMIT 100;

-- JOIN 3: reservation LEFT JOIN pms_profile (2-col composite key)
SELECT r.ReservationId, r.mainGuestProfileId, p.ReservationId, p.Id FROM vp_prod_ops_front_office.Reservation r LEFT JOIN vp_prod_ops_front_office.PmsProfile p ON r.ReservationId = p.ReservationId AND r.mainGuestProfileId = p.Id WHERE excludeProperty(binToString(r.PropertyId)) = 1 LIMIT 100;
```
