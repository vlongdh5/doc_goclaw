# View: v_stg__mvp_fb_order

## DDL

```sql
CREATE VIEW datamart_v2.v_stg__mvp_fb_order UUID 'b070a2ec-ca04-4173-8c91-0487caa3c7ab'
AS WITH
    orders_raw AS (SELECT Id, OutletId, Code, Cover, PropertyId, BusinessDate, RoomNumber, PaymentDate, OrderStatus, Organization FROM vp_prod_pms_fnb.Orders WHERE OrderStatus IN (4,7) AND BusinessDate BETWEEN today()-35 AND today() AND Organization = 'melia-vinpearl'),
    order_payment AS (SELECT OrderId, PaymentMethod, IsDelete, Organization FROM vp_prod_pms_fnb.OrderPayments WHERE PaymentMethod NOT IN (5,7) AND IsDelete = 0 AND Organization = 'melia-vinpearl'),
    orders AS (SELECT ... FROM orders_raw INNER JOIN order_payment ON orders_raw.id = order_payment.order_id),
    outlets AS (SELECT Id, Name FROM vp_prod_pms_fnb.Outlets),
    periods AS (SELECT OutletId, Name, StartTime, EndTime, IsDelete, Organization, multiIf(EndTime > StartTime, 0, 1) AS add_date FROM vp_prod_pms_fnb.Periods WHERE IsDelete = 0 AND Organization = 'melia-vinpearl'),
    date_range AS (SELECT arrayJoin(arrayMap(x -> (today()-35 + x), range(35))) AS date),
    periods_with_date AS (SELECT outlet_id, name, CAST(concat(date, ' ', concat(start_time, ':00')), 'datetime') AS st, multiIf(add_date=1, CAST(concat(date+1, ' ', concat(end_time, ':59')), 'datetime'), ...) AS et FROM date_range, periods),
    periods_max_time AS (SELECT outlet_id, max(start_time) FROM periods WHERE is_delete=0 GROUP BY 1),
    periods_max AS (SELECT periods.outlet_id, periods.name FROM periods INNER JOIN periods_max_time ON periods.outlet_id = periods_max_time.outlet_id AND periods.start_time = periods_max_time.start_time),
    outlet_period AS (SELECT orders.property_id, orders.outlet_id, orders.code, orders.business_date, periods_with_date.name FROM orders CROSS JOIN periods_with_date WHERE orders.outlet_id = periods_with_date.outlet_id AND orders.business_datetime >= periods_with_date.st AND orders.business_datetime <= periods_with_date.et),
    order_agg AS (SELECT binToString_35(orders.property_id), ..., coalesce(outlet_period.name, periods_max.name) AS period, ... FROM orders LEFT JOIN outlet_period ON orders.code = outlet_period.code AND orders.property_id = outlet_period.property_id LEFT JOIN periods_max ON orders.outlet_id = periods_max.outlet_id LEFT JOIN outlets AS o ON orders.outlet_id = o.id ORDER BY 1,2,4)
SELECT property_id, business_date, outlet_name, check_no, cover, ticket, is_inhouse, multiIf(lower(period) LIKE '%din%' OR '%late%' OR '%sup%', 'Dinner', '%lun%', 'Lunch', '%break%' OR '%bkf%', 'Breakfast', '%all%', 'Other', 'Other') AS period FROM order_agg LIMIT 1 BY check_no
```

## CTE Analysis

- **CTEs:** 11

| # | CTE Name | Base Table(s) | Database | Notes |
|---|----------|--------------|----------|-------|
| 1 | orders_raw | Orders | vp_prod_pms_fnb | Filter: OrderStatus IN (4,7), BusinessDate BETWEEN today()-35 AND today(), Organization='melia-vinpearl' |
| 2 | order_payment | OrderPayments | vp_prod_pms_fnb | Filter: PaymentMethod NOT IN (5,7), IsDelete=0, Organization='melia-vinpearl' |
| 3 | orders | orders_raw + order_payment | — | Derived: INNER JOIN on id = order_id; computed business_datetime |
| 4 | outlets | Outlets | vp_prod_pms_fnb | |
| 5 | periods | Periods | vp_prod_pms_fnb | Filter: IsDelete=0, Organization='melia-vinpearl'; computed add_date |
| 6 | date_range | Generated (arrayJoin) | — | Date series: today()-35 → today() (35 days) |
| 7 | periods_with_date | date_range + periods | — | Derived: CROSS JOIN; computed st (start datetime), et (end datetime) |
| 8 | periods_max_time | periods (CTE 5) | — | Derived: GROUP BY outlet_id, max(start_time) |
| 9 | periods_max | periods + periods_max_time | — | Derived: INNER JOIN on outlet_id + start_time |
| 10 | outlet_period | orders + periods_with_date | — | Derived: CROSS JOIN + WHERE filter on outlet_id + datetime range |
| 11 | order_agg | orders + outlet_period + periods_max + outlets | — | Derived: 3 LEFT JOINs; computed period via coalesce; binToString_35 |

## Base Tables

| Alias (CTE) | Database | Table |
|-------------|----------|-------|
| orders_raw | vp_prod_pms_fnb | Orders |
| order_payment | vp_prod_pms_fnb | OrderPayments |
| outlets | vp_prod_pms_fnb | Outlets |
| periods | vp_prod_pms_fnb | Periods |
| date_range | — | Generated (arrayJoin + range) |

## All JOIN Operations (across CTEs + main query)

### CTE-level JOINs (5)
| # | Source | Target | Type | Condition | Cross-DB | Location |
|---|--------|--------|------|-----------|----------|----------|
| C1 | orders_raw | order_payment | INNER | orders_raw.id = order_payment.order_id | NO | CTE orders |
| C2 | date_range | periods | CROSS | (implicit comma join) | NO | CTE periods_with_date |
| C3 | periods | periods_max_time | INNER | periods.outlet_id = periods_max_time.outlet_id AND periods.start_time = periods_max_time.start_time | NO | CTE periods_max |
| C4 | orders | periods_with_date | CROSS | (explicit CROSS JOIN + WHERE filter) | NO | CTE outlet_period |
| C5 | orders_raw | order_payment | INNER | orders_raw.id = order_payment.order_id | NO | CTE orders |

### order_agg CTE JOINs (3)
| # | Source | Target | Type | Condition | Cross-DB |
|---|--------|--------|------|-----------|----------|
| M1 | orders | outlet_period | LEFT | orders.code = outlet_period.code AND orders.property_id = outlet_period.property_id | NO |
| M2 | orders | periods_max | LEFT | orders.outlet_id = periods_max.outlet_id | NO |
| M3 | orders | outlets | LEFT | orders.outlet_id = outlets.id | NO |

## Join Patterns

- **Total JOINs:** 8 (5 CTE-level + 3 in order_agg)
- **INNER:** 3
- **LEFT:** 3
- **CROSS:** 2
- **RIGHT:** 0
- **Cross-DB JOINs:** 0 (all same database: vp_prod_pms_fnb, except generated calendar)
- **Max Chain Depth:** 5 (orders_raw → orders → outlet_period → order_agg → final SELECT)
- **Composite Key JOINs:** M1 (2-col: code + property_id), C3 (2-col: outlet_id + start_time), C4 (3-col: outlet_id + datetime range)
- **Multi-Database:** 1 database + generated date_range

## Special Patterns

- **Date-range period matching:** outlet_period CTE uses CROSS JOIN periods_with_date + WHERE filter on outlet_id AND business_datetime BETWEEN st AND et — matches each order to its meal period (Breakfast/Lunch/Dinner)
- **Period name fallback:** coalesce(outlet_period.name, periods_max.name) — if period matching fails, uses max start_time period
- **Period classification (final SELECT):** multiIf with LIKE patterns — '%din%'/'%late%'/'%sup%' → Dinner, '%lun%' → Lunch, '%break%'/'%bkf%' → Breakfast, '%all%' → Other
- **Date-range generation:** date_range CTE uses arrayJoin(arrayMap(x -> (today()-35 + x), range(35))) — 35 days back from today
- **Datetime reconstruction:** orders CTE constructs business_datetime by combining business_date (date) with payment_date (time, adjusted +7 hours for timezone)
- **add_date flag:** multiIf(EndTime > StartTime, 0, 1) — handles overnight periods (e.g., 22:00 → 02:00 next day)
- **binToString_35():** Custom function variant on property_id
- **is_inhouse detection:** multiIf(room_number = '' OR 'UNKNOWN' OR NULL, 0, 1)
- **Organization filter:** All CTEs filter Organization = 'melia-vinpearl' — single property scope
- **LIMIT 1 BY check_no:** Deduplication on check number
- **Static values:** ticket = 1 (hardcoded)
- **F&B domain:** Food & Beverage order processing — covers, tickets, meal periods, in-house guests

## Validation Queries

```sql
-- C1: orders_raw INNER JOIN order_payment
SELECT o.Id, op.OrderId FROM vp_prod_pms_fnb.Orders o INNER JOIN vp_prod_pms_fnb.OrderPayments op ON o.Id = op.OrderId WHERE o.OrderStatus IN (4,7) AND o.BusinessDate BETWEEN (today()-35) AND today() AND o.Organization = 'melia-vinpearl' AND op.PaymentMethod NOT IN (5,7) AND op.IsDelete = 0 AND op.Organization = 'melia-vinpearl' LIMIT 100;

-- C3: periods INNER JOIN periods_max_time
SELECT p.outlet_id, p.start_time, pmt.outlet_id, pmt.start_time FROM vp_prod_pms_fnb.Periods p INNER JOIN (SELECT outlet_id, max(start_time) AS start_time FROM vp_prod_pms_fnb.Periods WHERE IsDelete = 0 GROUP BY 1) pmt ON p.outlet_id = pmt.outlet_id AND p.start_time = pmt.start_time WHERE p.IsDelete = 0 AND p.Organization = 'melia-vinpearl' LIMIT 100;

-- M1: orders LEFT JOIN outlet_period (derived) — validated via underlying tables
-- orders = orders_raw INNER JOIN order_payment; outlet_period = orders CROSS JOIN periods_with_date (filtered)
-- Structural: orders.code = outlet_period.code AND orders.property_id = outlet_period.property_id
SELECT o.code, o.PropertyId, p.outlet_id FROM vp_prod_pms_fnb.Orders o LEFT JOIN vp_prod_pms_fnb.Periods p ON o.OutletId = p.OutletId WHERE o.OrderStatus IN (4,7) AND o.Organization = 'melia-vinpearl' AND p.IsDelete = 0 AND p.Organization = 'melia-vinpearl' LIMIT 100;

-- M2: orders LEFT JOIN periods_max (derived) — validated via periods
SELECT o.OutletId, p.outlet_id FROM vp_prod_pms_fnb.Orders o LEFT JOIN vp_prod_pms_fnb.Periods p ON o.OutletId = p.OutletId WHERE o.OrderStatus IN (4,7) AND o.Organization = 'melia-vinpearl' AND p.IsDelete = 0 AND p.Organization = 'melia-vinpearl' LIMIT 100;

-- M3: orders LEFT JOIN outlets
SELECT o.OutletId, ol.Id FROM vp_prod_pms_fnb.Orders o LEFT JOIN vp_prod_pms_fnb.Outlets ol ON o.OutletId = ol.Id WHERE o.OrderStatus IN (4,7) AND o.BusinessDate BETWEEN (today()-35) AND today() AND o.Organization = 'melia-vinpearl' LIMIT 100;
```
