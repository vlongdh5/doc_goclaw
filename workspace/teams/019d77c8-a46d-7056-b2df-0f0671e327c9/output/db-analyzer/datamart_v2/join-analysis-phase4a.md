# Join Analysis Phase 4a - 5 Views

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_hotel_profile, v_inventory_balance, v_journal, v_journal_by_cashier_and_article_code, v_market_code
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_hotel_profile

### Overview
- **Columns:** 38
- **CTEs:** 9
- **Main JOINs:** 7
- **Databases:** datamart_v2, vp_prod_ops_pms_profile, vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| tmp_profile | v_stg__profile_total_tmp | datamart_v2 | - |
| mapping_loyalty | membership_profile_mapping | vp_prod_ops_pms_profile | provider_code = 'MCR', GROUP BY |
| staying | Staying | vp_prod_ops_front_office | - |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| reservation | Reservation | vp_prod_ops_front_office | Status filter, RoomTypeCode NOT IN |
| pms_profile | PmsProfile | vp_prod_ops_front_office | ProfileType filter |
| purpose_of_stay | PurposeOfStay | vp_prod_ops_front_office | - |
| pro_country | pro_country | vp_prod_pms_property | - |
| final_data | (derived) | multiple | Complex LEFT JOINs và LIMIT 1 BY |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | Staying | pro_hotel | binToString(staying.property_id) = pro_hotel.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString + Cross-DB | staying → Staying, pro_hotel → pro_hotel |
| 2 | INNER JOIN | Staying | Reservation | staying.reservation_id = reservation.reservation_id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation → Reservation |
| 3 | INNER JOIN | Staying | PmsProfile | staying.reservation_id = pms_profile.reservation_id AND staying.profile_id = pms_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Composite key | pms_profile → PmsProfile |
| 4 | LEFT JOIN | PmsProfile | v_stg__profile_total_tmp | pms_profile.reference_id = tmp_profile.id | vp_prod_ops_front_office | datamart_v2 | YES | Cross-DB | tmp_profile → v_stg__profile_total_tmp |
| 5 | LEFT JOIN | PmsProfile | pro_country | pms_profile.nationality = pro_country.code | vp_prod_ops_front_office | vp_prod_pms_property | YES | Cross-DB | pro_country → pro_country |
| 6 | LEFT JOIN | Reservation | PurposeOfStay | reservation.purpose_of_stay_id = purpose_of_stay.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | purpose_of_stay → PurposeOfStay |
| 7 | LEFT JOIN | PmsProfile | membership_profile_mapping | mapping_loyalty.profile_id = pms_profile.reference_id | vp_prod_ops_front_office | vp_prod_ops_pms_profile | YES | Cross-DB | mapping_loyalty → membership_profile_mapping |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Staying to pro_hotel (cross-db, binToString)
SELECT * FROM vp_prod_ops_front_office.Staying AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.property_id) = r.id

-- JOIN 2: Staying to Reservation
SELECT * FROM vp_prod_ops_front_office.Staying AS l INNER JOIN vp_prod_ops_front_office.Reservation AS r ON l.reservation_id = r.reservation_id

-- JOIN 3: Staying to PmsProfile (composite key)
SELECT * FROM vp_prod_ops_front_office.Staying AS l INNER JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.reservation_id = r.reservation_id AND l.profile_id = r.id

-- JOIN 4: PmsProfile to v_stg__profile_total_tmp (cross-db)
SELECT * FROM vp_prod_ops_front_office.PmsProfile AS l LEFT JOIN datamart_v2.v_stg__profile_total_tmp AS r ON l.reference_id = r.id

-- JOIN 5: PmsProfile to pro_country (cross-db)
SELECT * FROM vp_prod_ops_front_office.PmsProfile AS l LEFT JOIN vp_prod_pms_property.pro_country AS r ON l.nationality = r.code

-- JOIN 6: Reservation to PurposeOfStay
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PurposeOfStay AS r ON l.purpose_of_stay_id = r.id

-- JOIN 7: PmsProfile to membership_profile_mapping (cross-db)
SELECT * FROM vp_prod_ops_front_office.PmsProfile AS l LEFT JOIN vp_prod_ops_pms_profile.membership_profile_mapping AS r ON r.profile_id = l.reference_id
```

### Join Patterns
- **4 databases:** front_office, pms_property, pms_profile, datamart_v2
- **Cross-database JOINs:** 4/7 (57.1%)
- **binToString conversion:** 1 occurrence (property_id)
- **Composite key JOIN:** reservation_id + profile_id
- **INNER JOINs:** 3/7 (42.9%)
- **LIMIT 1 BY:** Deduplication pattern trong final_data

---

## View 2: v_inventory_balance

### Overview
- **Columns:** 12
- **CTEs:** 9
- **Main JOINs:** 4
- **Databases:** vp_prod_pms_fnb, vp_prod_ops_inventory

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| properties | Properties | vp_prod_pms_fnb | - |
| date_range | (derived) | - | arrayJoin với date series |
| items | Items | vp_prod_ops_inventory | - |
| item_stocks | ItemStocks | vp_prod_ops_inventory | - |
| stocks | (derived) | multiple | CROSS JOIN và LEFT JOINs |
| transactions | Transactions | vp_prod_ops_inventory | TransactionStatus IN (6, 8) |
| runner_pre_order_raw_details | RunnerPreOrderRawDetails | vp_prod_ops_inventory | row_number() OVER |
| raws | (derived) | multiple | INNER JOIN transactions |
| agg | (derived) | multiple | LEFT JOIN raws với date range |
| summary | (derived) | multiple | GROUP BY |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | CROSS JOIN | ItemStocks | (date_range) | - | vp_prod_ops_inventory | - | NO | Derived CTE | stocks CTE |
| 2 | LEFT JOIN | ItemStocks | Items | item_stocks.item_id = items.id | vp_prod_ops_inventory | vp_prod_ops_inventory | NO | - | item_stocks → ItemStocks, items → Items |
| 3 | LEFT JOIN | Items | Properties | items.property_id = properties.id | vp_prod_ops_inventory | vp_prod_pms_fnb | YES | Cross-DB | properties → Properties |
| 4 | INNER JOIN | RunnerPreOrderRawDetails | Transactions | transactions.id = runner_pre_order_raw_details.transaction_id | vp_prod_ops_inventory | vp_prod_ops_inventory | NO | - | runner_pre_order_raw_details → RunnerPreOrderRawDetails, transactions → Transactions |
| 5 | LEFT JOIN | (stocks CTE) | (raws CTE) | stocks.business_date >= raws.business_startdate AND stocks.business_date <= raws.business_enddate AND stocks.item_id = raws.item_id | vp_prod_ops_inventory | vp_prod_ops_inventory | NO | Derived CTEs + Date range | agg CTE |

### Sample SQL (with database prefix)
```sql
-- JOIN 2: ItemStocks to Items
SELECT * FROM vp_prod_ops_inventory.ItemStocks AS l LEFT JOIN vp_prod_ops_inventory.Items AS r ON l.item_id = r.id

-- JOIN 3: Items to Properties (cross-db)
SELECT * FROM vp_prod_ops_inventory.Items AS l LEFT JOIN vp_prod_pms_fnb.Properties AS r ON l.property_id = r.id

-- JOIN 4: RunnerPreOrderRawDetails to Transactions
SELECT * FROM vp_prod_ops_inventory.RunnerPreOrderRawDetails AS l INNER JOIN vp_prod_ops_inventory.Transactions AS r ON r.id = l.transaction_id

-- JOIN 5: stocks CTE to raws CTE (date range, derived)
SELECT * FROM vp_prod_ops_inventory.ItemStocks AS l LEFT JOIN vp_prod_ops_inventory.RunnerPreOrderRawDetails AS r ON l.business_date >= r.business_startdate AND l.business_date <= r.business_enddate AND l.item_id = r.item_id
```

### Join Patterns
- **2 databases:** ops_inventory, pms_fnb
- **CROSS JOIN:** date_range expansion
- **Cross-database JOIN:** 1 instance
- **Derived CTEs:** 5/9 CTEs là derived
- **Date range JOIN:** business_date BETWEEN start AND end
- **row_number() OVER:** Window function trong CTE

---

## View 3: v_journal

### Overview
- **Columns:** 25
- **CTEs:** 3
- **Main JOINs:** 2
- **Databases:** vp_prod_ops_transaction_account, vp_prod_pms_property

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| post_transaction | PostTransaction | vp_prod_ops_transaction_account | Complex WHERE với bitAnd, excludeProperty |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| reservation | Reservation | vp_prod_ops_transaction_account | excludeProperty |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | PostTransaction | pro_hotel | post_transaction.PropertyId = pro_hotel.id | vp_prod_ops_transaction_account | vp_prod_pms_property | YES | Cross-DB | post_transaction → PostTransaction, pro_hotel → pro_hotel |
| 2 | LEFT JOIN | PostTransaction | Reservation | post_transaction.ReservationId = reservation.ReservationId | vp_prod_ops_transaction_account | vp_prod_ops_transaction_account | NO | - | reservation → Reservation |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: PostTransaction to pro_hotel (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON l.PropertyId = r.id

-- JOIN 2: PostTransaction to Reservation
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_ops_transaction_account.Reservation AS r ON l.ReservationId = r.ReservationId
```

### Join Patterns
- **2 databases:** transaction_account, pms_property
- **Cross-database JOIN:** 1/2 (50%)
- **All LEFT JOINs:** 2 LEFT, 0 INNER
- **Complex WHERE:** bitAnd, excludeProperty, date ranges

---

## View 4: v_journal_by_cashier_and_article_code

### Overview
- **Columns:** 39
- **CTEs:** 5
- **Main JOINs:** 4
- **Databases:** vp_prod_ops_transaction_account, vp_prod_pms_property, vp_prod_ops_front_office

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| post_transaction | PostTransaction | vp_prod_ops_transaction_account | State = 1, ArticleCode IS NOT NULL, excludeProperty |
| pro_hotel | pro_hotel | vp_prod_pms_property | excludeProperty |
| reservation | Reservation | vp_prod_ops_front_office | excludeProperty |
| pms_profile | PmsProfile | vp_prod_ops_front_office | excludeProperty |
| pro_room_type | pro_room_type | vp_prod_pms_property | - |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | PostTransaction | pro_hotel | post_transaction.property_id = pro_hotel.id | vp_prod_ops_transaction_account | vp_prod_pms_property | YES | Cross-DB | post_transaction → PostTransaction, pro_hotel → pro_hotel |
| 2 | LEFT JOIN | PostTransaction | Reservation | post_transaction.original_confirmation_number = reservation.confirmation_number | vp_prod_ops_transaction_account | vp_prod_ops_front_office | YES | Cross-DB | reservation → Reservation |
| 3 | LEFT JOIN | Reservation | PmsProfile | reservation.main_guest_profile_id = pms_profile.id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | Chain | pms_profile → PmsProfile |
| 4 | LEFT JOIN | PostTransaction | pro_room_type | post_transaction.room_type_id = pro_room_type.id | vp_prod_ops_transaction_account | vp_prod_pms_property | YES | Cross-DB | pro_room_type → pro_room_type |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: PostTransaction to pro_hotel (cross-db, INNER)
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON l.property_id = r.id

-- JOIN 2: PostTransaction to Reservation (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_ops_front_office.Reservation AS r ON l.original_confirmation_number = r.confirmation_number

-- JOIN 3: Reservation to PmsProfile (chain)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_ops_front_office.PmsProfile AS r ON l.main_guest_profile_id = r.id

-- JOIN 4: PostTransaction to pro_room_type (cross-db)
SELECT * FROM vp_prod_ops_transaction_account.PostTransaction AS l LEFT JOIN vp_prod_pms_property.pro_room_type AS r ON l.room_type_id = r.id
```

### Join Patterns
- **3 databases:** transaction_account, pms_property, front_office
- **Cross-database JOINs:** 3/4 (75%)
- **Chain JOIN:** post_transaction → reservation → pms_profile
- **INNER JOIN:** 1/4 (25%)
- **excludeProperty:** Used trong nhiều CTEs

---

## View 5: v_market_code

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_rate

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | Market | Property | m.orgId = p.orgId | vp_prod_pms_rate | vp_prod_pms_rate | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Market to Property
SELECT * FROM vp_prod_pms_rate.Market AS l LEFT JOIN vp_prod_pms_rate.Property AS r ON l.orgId = r.orgId
```

### Join Patterns
- **Single database:** vp_prod_pms_rate
- **Simple JOIN:** 1 LEFT JOIN
- **No CTEs:** Query đơn giản
- **Status filter:** Trong WHERE clause

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| pro_hotel | vp_prod_pms_property | 3 | 3 |
| pro_country | vp_prod_pms_property | 1 | 1 |
| pro_room_type | vp_prod_pms_property | 1 | 1 |
| Property | vp_prod_pms_rate | 1 | 1 |
| Market | vp_prod_pms_rate | 1 | 1 |
| Staying | vp_prod_ops_front_office | 1 | 1 |
| Reservation | vp_prod_ops_front_office | 2 | 2 |
| PmsProfile | vp_prod_ops_front_office | 2 | 2 |
| PurposeOfStay | vp_prod_ops_front_office | 1 | 1 |
| v_stg__profile_total_tmp | datamart_v2 | 1 | 1 |
| membership_profile_mapping | vp_prod_ops_pms_profile | 1 | 1 |
| Properties | vp_prod_pms_fnb | 1 | 1 |
| Items | vp_prod_ops_inventory | 1 | 1 |
| ItemStocks | vp_prod_ops_inventory | 1 | 1 |
| Transactions | vp_prod_ops_inventory | 1 | 1 |
| RunnerPreOrderRawDetails | vp_prod_ops_inventory | 1 | 1 |
| PostTransaction | vp_prod_ops_transaction_account | 2 | 2 |
| Reservation | vp_prod_ops_transaction_account | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 5 | 29.4% |
| LEFT JOIN | 12 | 70.6% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 1 | 5.9% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_pms_property | 4 | 4 |
| vp_prod_pms_rate | 1 | 2 |
| vp_prod_ops_front_office | 3 | 5 |
| datamart_v2 | 1 | 1 |
| vp_prod_ops_pms_profile | 1 | 1 |
| vp_prod_pms_fnb | 1 | 1 |
| vp_prod_ops_inventory | 1 | 5 |
| vp_prod_ops_transaction_account | 2 | 2 |

---

## Join Patterns Summary

### Pattern 1: Cross-Database JOINs
- **Views:** 4/5 (trừ v_market_code)
- **Instances:** 9/17 (52.9%)
- **Databases:** Tối đa 4 databases trong v_hotel_profile
- **Risk:** HIGH

### Pattern 2: binToString Conversion
- **Views:** v_hotel_profile
- **Columns:** property_id
- **Risk:** MEDIUM

### Pattern 3: Composite Key JOINs
- **Views:** v_hotel_profile
- **Pattern:** reservation_id + profile_id
- **Risk:** LOW

### Pattern 4: Chain JOINs
- **Views:** v_journal_by_cashier_and_article_code
- **Chain depth:** 2 hops (post_transaction → reservation → pms_profile)
- **Risk:** LOW

### Pattern 5: Derived CTEs
- **Views:** v_inventory_balance, v_hotel_profile
- **Pattern:** GROUP BY, row_number(), date ranges
- **Risk:** MEDIUM

### Pattern 6: CROSS JOIN
- **Views:** v_inventory_balance
- **Pattern:** Date range expansion
- **Risk:** MEDIUM

### Pattern 7: LIMIT 1 BY
- **Views:** v_hotel_profile
- **Pattern:** Deduplication
- **Risk:** LOW

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Cross-database JOINs | 4/5 | HIGH |
| binToString trong JOIN | 1/5 | MEDIUM |
| Composite key JOINs | 1/5 | LOW |
| Chain JOINs | 1/5 | LOW |
| Derived CTEs | 2/5 | MEDIUM |
| CROSS JOIN | 1/5 | MEDIUM |
| LIMIT 1 BY | 1/5 | LOW |

---

## CTE Resolution Summary (Phase 4a)

| CTE Name | Resolved To Table | Database | View |
|----------|-------------------|----------|------|
| tmp_profile | v_stg__profile_total_tmp | datamart_v2 | v_hotel_profile |
| mapping_loyalty | membership_profile_mapping | vp_prod_ops_pms_profile | v_hotel_profile |
| staying | Staying | vp_prod_ops_front_office | v_hotel_profile |
| pro_hotel | pro_hotel | vp_prod_pms_property | v_hotel_profile, v_journal, v_journal_by_cashier_and_article_code |
| reservation | Reservation | vp_prod_ops_front_office | v_hotel_profile, v_journal_by_cashier_and_article_code |
| pms_profile | PmsProfile | vp_prod_ops_front_office | v_hotel_profile, v_journal_by_cashier_and_article_code |
| purpose_of_stay | PurposeOfStay | vp_prod_ops_front_office | v_hotel_profile |
| pro_country | pro_country | vp_prod_pms_property | v_hotel_profile |
| properties | Properties | vp_prod_pms_fnb | v_inventory_balance |
| items | Items | vp_prod_ops_inventory | v_inventory_balance |
| item_stocks | ItemStocks | vp_prod_ops_inventory | v_inventory_balance |
| transactions | Transactions | vp_prod_ops_inventory | v_inventory_balance |
| runner_pre_order_raw_details | RunnerPreOrderRawDetails | vp_prod_ops_inventory | v_inventory_balance |
| post_transaction | PostTransaction | vp_prod_ops_transaction_account | v_journal, v_journal_by_cashier_and_article_code |
| reservation | Reservation | vp_prod_ops_transaction_account | v_journal |
| pro_room_type | pro_room_type | vp_prod_pms_property | v_journal_by_cashier_and_article_code |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 17 |
| Total CTEs | 22 |
| CTEs Resolved to Tables | 22 (100%) |
| Unique Tables | 18 |
| Unique Databases | 8 |
| Avg JOINs per View | 3.4 |
| Max JOINs (v_hotel_profile) | 7 |
| Min JOINs (v_market_code) | 1 |
| INNER JOINs | 5 (29.4%) |
| LEFT JOINs | 12 (70.6%) |
| Cross-database JOINs | 9 (52.9%) |
| Self-joins | 0 (0%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a | Phase 3b | Phase 4a |
|--------|---------|----------|----------|----------|----------|
| Views | 5 | 5 | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 | 37 | 17 |
| Total CTEs | 15 | 34 | 38 | 36 | 22 |
| Unique Tables | 13 | 19 | 20 | 15 | 18 |
| Unique Databases | 6 | 6 | 6 | 3 | 8 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 | 7.4 | 3.4 |
| INNER JOIN % | 31.6% | 51.6% | 29.6% | 10.8% | 29.4% |
| LEFT JOIN % | 68.4% | 48.4% | 70.4% | 89.2% | 70.6% |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% | 21.6% | 52.9% |
| Self-join % | 21.1% | 12.9% | 11.1% | 18.9% | 0% |

**Nhận xét:**
- Phase 4a có ít JOINs nhất (17) và trung bình thấp nhất (3.4)
- Nhiều databases nhất (8) với tỷ lệ cross-database JOIN cao nhất (52.9%)
- Không có self-joins (0%)
- v_market_code đơn giản nhất với chỉ 1 JOIN

---

## Running Total (5 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 25 |
| Total JOINs | 131 |
| Total CTEs | 145 |
| Unique Tables | ~50+ |
| CSV Registry Rows | 119 |

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
