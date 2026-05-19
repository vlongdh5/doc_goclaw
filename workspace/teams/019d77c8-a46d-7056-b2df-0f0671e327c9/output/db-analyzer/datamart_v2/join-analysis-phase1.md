# Join Analysis Phase 1 - 5 Simple Views

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_account_receivable, v_activity_log, v_alert_code, v_alerts, v_ar_netoff
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_account_receivable

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_ops_accounts_receivable

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | AccountsReceivable | ARCreditLimit | a.Id = l.ARId | vp_prod_ops_accounts_receivable | vp_prod_ops_accounts_receivable | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_accounts_receivable.AccountsReceivable AS l LEFT JOIN vp_prod_ops_accounts_receivable.ARCreditLimit AS r ON l.Id = r.ARId
```

### Join Patterns
- **Simple 2-table join:** Direct LEFT JOIN giữa 2 bảng trong cùng database
- **No CTEs:** Query đơn giản, không có CTE nào

---

## View 2: v_activity_log

### Overview
- **Columns:** 22
- **CTEs:** 4
- **Main JOINs:** 3
- **Databases:** vp_prod_ops_activity_log

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| activity_log | activity_log | vp_prod_ops_activity_log | toDate(created_at) = today() |
| description_log | activity_log (ARRAY JOIN) | vp_prod_ops_activity_log | GROUP BY id |
| activity_group | activity_group | vp_prod_ops_activity_log | - |
| activity_type | activity_type | vp_prod_ops_activity_log | - |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | activity_log | activity_log | activity_log.id = description_log.id | vp_prod_ops_activity_log | vp_prod_ops_activity_log | NO | Self-join | description_log → activity_log |
| 2 | LEFT JOIN | activity_log | activity_group | activity_log.activity_group_id = activity_group.id | vp_prod_ops_activity_log | vp_prod_ops_activity_log | NO | - | activity_group → activity_group |
| 3 | LEFT JOIN | activity_log | activity_type | activity_log.activity_type_id = activity_type.id | vp_prod_ops_activity_log | vp_prod_ops_activity_log | NO | - | activity_type → activity_type |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: Self-join activity_log (description_log resolved to activity_log)
SELECT * FROM vp_prod_ops_activity_log.activity_log AS l LEFT JOIN vp_prod_ops_activity_log.activity_log AS r ON l.id = r.id

-- JOIN 2: activity_log to activity_group
SELECT * FROM vp_prod_ops_activity_log.activity_log AS l LEFT JOIN vp_prod_ops_activity_log.activity_group AS r ON l.activity_group_id = r.id

-- JOIN 3: activity_log to activity_type
SELECT * FROM vp_prod_ops_activity_log.activity_log AS l LEFT JOIN vp_prod_ops_activity_log.activity_type AS r ON l.activity_type_id = r.id
```

### Join Patterns
- **Self-join activity_log:** CTE description_log thực chất là derived từ activity_log (ARRAY JOIN subquery)
- **Single database:** Tất cả tables trong vp_prod_ops_activity_log
- **Derived CTE:** description_log là kết quả của ARRAY JOIN và GROUP BY trên activity_log

---

## View 3: v_alert_code

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1 (trong UNION ALL)
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | AlertConfig | pro_hotel | binToString(a.OrganizationId) = h.organizationId | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_front_office.AlertConfig AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.OrganizationId) = r.organizationId
```

### Join Patterns
- **UNION ALL pattern:** 2 SELECT statements kết hợp
- **Cross-database JOIN:** front_office JOIN pms_property
- **binToString conversion:** Trong JOIN condition
- **Conditional property_id:** Một branch có JOIN, một branch không

---

## View 4: v_alerts

### Overview
- **Columns:** 18
- **CTEs:** 6
- **Main JOINs:** 6
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property, vp_prod_cts_customer

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| reservation_alert | ReservationAlert | vp_prod_ops_front_office | excludeProperty(binToString(PropertyId)) = 1 |
| alert_config | AlertConfig | vp_prod_ops_front_office | - |
| reservation | Reservation | vp_prod_ops_front_office | Status != 'Canceled', excludeProperty(PropertyId) = 1 |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| pms_profile | PmsProfile | vp_prod_ops_front_office | - |
| cts_user | user | vp_prod_cts_customer | - |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | INNER JOIN | ReservationAlert | AlertConfig | reservation_alert.CodeId = alert_config.Id | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation_alert → ReservationAlert, alert_config → AlertConfig |
| 2 | INNER JOIN | ReservationAlert | Reservation | reservation_alert.ReservationId = reservation.ReservationId | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | reservation → Reservation |
| 3 | INNER JOIN | Reservation | pro_hotel | binToString(reservation.PropertyId) = pro_hotel.id | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | pro_hotel → pro_hotel |
| 4 | INNER JOIN | Reservation | PmsProfile | pms_profile.Id = reservation.mainGuestProfileId | vp_prod_ops_front_office | vp_prod_ops_front_office | NO | - | pms_profile → PmsProfile |
| 5 | LEFT JOIN | ReservationAlert | user | reservation_alert.CreatedBy = u1.id | vp_prod_ops_front_office | vp_prod_cts_customer | YES | - | cts_user → user |
| 6 | LEFT JOIN | ReservationAlert | user | reservation_alert.ModifiedBy = u2.id | vp_prod_ops_front_office | vp_prod_cts_customer | YES | Self-join | cts_user → user |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: ReservationAlert to AlertConfig
SELECT * FROM vp_prod_ops_front_office.ReservationAlert AS l INNER JOIN vp_prod_ops_front_office.AlertConfig AS r ON l.CodeId = r.Id

-- JOIN 2: ReservationAlert to Reservation
SELECT * FROM vp_prod_ops_front_office.ReservationAlert AS l INNER JOIN vp_prod_ops_front_office.Reservation AS r ON l.ReservationId = r.ReservationId

-- JOIN 3: Reservation to pro_hotel (chain join)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l INNER JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.PropertyId) = r.id

-- JOIN 4: Reservation to PmsProfile (chain join)
SELECT * FROM vp_prod_ops_front_office.Reservation AS l INNER JOIN vp_prod_ops_front_office.PmsProfile AS r ON r.Id = l.mainGuestProfileId

-- JOIN 5: ReservationAlert to user (CreatedBy)
SELECT * FROM vp_prod_ops_front_office.ReservationAlert AS l LEFT JOIN vp_prod_cts_customer.user AS r ON l.CreatedBy = r.id

-- JOIN 6: ReservationAlert to user (ModifiedBy) - Self-join
SELECT * FROM vp_prod_ops_front_office.ReservationAlert AS l LEFT JOIN vp_prod_cts_customer.user AS r ON l.ModifiedBy = r.id
```

### Join Patterns
- **Self-join cts_user:** 2 aliases (u1, u2) cùng trỏ đến user table
- **3 databases:** front_office, pms_property, cts_customer
- **binToString conversion:** PropertyId trong JOIN với pro_hotel
- **INNER JOIN dominance:** 4 INNER, 2 LEFT

---

## View 5: v_ar_netoff

### Overview
- **Columns:** 25
- **CTEs:** 5
- **Main JOINs:** 4
- **Databases:** vp_prod_ops_accounts_receivable, vp_prod_pms_property, vp_prod_ops_transaction_account

### CTEs (Common Table Expressions)
| CTE Name | Source Table | Database | Filter Conditions |
|----------|--------------|----------|-------------------|
| ar_invoice | ARInvoice | vp_prod_ops_accounts_receivable | Type IN (0, 1, 4), excludeProperty(PropertyId) = 1 |
| pro_hotel | pro_hotel | vp_prod_pms_property | - |
| accounts_receivable | AccountsReceivable | vp_prod_ops_accounts_receivable | - |
| transaction_account | TransactionAccount | vp_prod_ops_transaction_account | - |
| ar_invoice_2 | ARInvoice | vp_prod_ops_accounts_receivable | Type = 2, excludeProperty(PropertyId) = 1 |

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | ARInvoice | pro_hotel | ar_invoice.PropertyId = pro_hotel.id | vp_prod_ops_accounts_receivable | vp_prod_pms_property | YES | - | ar_invoice → ARInvoice, pro_hotel → pro_hotel |
| 2 | LEFT JOIN | ARInvoice | AccountsReceivable | ar_invoice.ARId = accounts_receivable.Id | vp_prod_ops_accounts_receivable | vp_prod_ops_accounts_receivable | NO | - | accounts_receivable → AccountsReceivable |
| 3 | LEFT JOIN | ARInvoice | TransactionAccount | ar_invoice.TransactionCode = transaction_account.Code AND ar_invoice.PropertyId = transaction_account.PropertyId | vp_prod_ops_accounts_receivable | vp_prod_ops_transaction_account | YES | Composite key | transaction_account → TransactionAccount |
| 4 | LEFT JOIN | ARInvoice | ARInvoice | ar_invoice.BatchId = ar_invoice_2.Id | vp_prod_ops_accounts_receivable | vp_prod_ops_accounts_receivable | NO | Self-join | ar_invoice_2 → ARInvoice |

### Sample SQL (with database prefix)
```sql
-- JOIN 1: ARInvoice to pro_hotel
SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON l.PropertyId = r.id

-- JOIN 2: ARInvoice to AccountsReceivable
SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice AS l LEFT JOIN vp_prod_ops_accounts_receivable.AccountsReceivable AS r ON l.ARId = r.Id

-- JOIN 3: ARInvoice to TransactionAccount (composite key)
SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice AS l LEFT JOIN vp_prod_ops_transaction_account.TransactionAccount AS r ON l.TransactionCode = r.Code AND l.PropertyId = r.PropertyId

-- JOIN 4: ARInvoice to ARInvoice (self-join)
SELECT * FROM vp_prod_ops_accounts_receivable.ARInvoice AS l LEFT JOIN vp_prod_ops_accounts_receivable.ARInvoice AS r ON l.BatchId = r.Id
```

### Join Patterns
- **Self-join ARInvoice:** ar_invoice và ar_invoice_2 cùng trỏ đến ARInvoice (different filter conditions)
- **3 databases:** accounts_receivable, pms_property, transaction_account
- **Composite key JOIN:** TransactionCode + PropertyId
- **CTE filter variation:** ar_invoice (Type 0,1,4) vs ar_invoice_2 (Type 2)

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| AccountsReceivable | vp_prod_ops_accounts_receivable | 2 | 2 |
| ARCreditLimit | vp_prod_ops_accounts_receivable | 1 | 1 |
| ARInvoice | vp_prod_ops_accounts_receivable | 1 | 1 |
| activity_log | vp_prod_ops_activity_log | 1 | 1 |
| activity_group | vp_prod_ops_activity_log | 1 | 1 |
| activity_type | vp_prod_ops_activity_log | 1 | 1 |
| AlertConfig | vp_prod_ops_front_office | 2 | 2 |
| pro_hotel | vp_prod_pms_property | 3 | 3 |
| ReservationAlert | vp_prod_ops_front_office | 1 | 1 |
| Reservation | vp_prod_ops_front_office | 1 | 1 |
| PmsProfile | vp_prod_ops_front_office | 1 | 1 |
| user | vp_prod_cts_customer | 1 | 1 |
| TransactionAccount | vp_prod_ops_transaction_account | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 6 | 31.6% |
| LEFT JOIN | 13 | 68.4% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_ops_accounts_receivable | 2 | 3 |
| vp_prod_ops_activity_log | 1 | 3 |
| vp_prod_ops_front_office | 3 | 5 |
| vp_prod_pms_property | 3 | 1 |
| vp_prod_cts_customer | 1 | 1 |
| vp_prod_ops_transaction_account | 1 | 1 |

---

## Join Patterns Summary

### Pattern 1: Self-Join (CTE Resolution)
- **Views:** v_activity_log, v_alerts, v_ar_netoff
- **Tables:** activity_log, user, ARInvoice
- **Purpose:** Lấy thông tin bổ sung từ cùng table với điều kiện khác
- **CTE Resolution:** description_log → activity_log, cts_user → user, ar_invoice_2 → ARInvoice

### Pattern 2: Cross-Database JOINs
- **Views:** v_alert_code, v_alerts, v_ar_netoff
- **Databases:** Tối đa 3 databases trong v_alerts và v_ar_netoff
- **Risk:** Trung bình - Network overhead

### Pattern 3: binToString Conversion
- **Views:** v_alert_code, v_alerts
- **Columns:** OrganizationId, PropertyId
- **Risk:** Trung bình - Function trong JOIN condition

### Pattern 4: Composite Key JOIN
- **Views:** v_ar_netoff
- **Pattern:** TransactionCode + PropertyId
- **Risk:** Trung bình - Cần composite index

### Pattern 5: UNION ALL
- **Views:** v_alert_code
- **Pattern:** 2 SELECT statements với logic khác nhau
- **Risk:** Thấp - Nhưng cần chú ý performance

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Self-joins | 3/5 | MEDIUM |
| Cross-database JOINs | 3/5 | MEDIUM |
| binToString trong JOIN | 2/5 | MEDIUM |
| Composite key JOINs | 1/5 | LOW |
| UNION ALL | 1/5 | LOW |
| Derived CTE (ARRAY JOIN) | 1/5 | MEDIUM |

---

## CTE Resolution Summary

| CTE Name | Resolved To Table | Database | View |
|----------|-------------------|----------|------|
| description_log | activity_log | vp_prod_ops_activity_log | v_activity_log |
| activity_group | activity_group | vp_prod_ops_activity_log | v_activity_log |
| activity_type | activity_type | vp_prod_ops_activity_log | v_activity_log |
| reservation_alert | ReservationAlert | vp_prod_ops_front_office | v_alerts |
| alert_config | AlertConfig | vp_prod_ops_front_office | v_alerts |
| reservation | Reservation | vp_prod_ops_front_office | v_alerts |
| pro_hotel | pro_hotel | vp_prod_pms_property | v_alerts, v_ar_netoff |
| pms_profile | PmsProfile | vp_prod_ops_front_office | v_alerts |
| cts_user | user | vp_prod_cts_customer | v_alerts |
| ar_invoice | ARInvoice | vp_prod_ops_accounts_receivable | v_ar_netoff |
| accounts_receivable | AccountsReceivable | vp_prod_ops_accounts_receivable | v_ar_netoff |
| transaction_account | TransactionAccount | vp_prod_ops_transaction_account | v_ar_netoff |
| ar_invoice_2 | ARInvoice | vp_prod_ops_accounts_receivable | v_ar_netoff |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 19 |
| Total CTEs | 15 |
| CTEs Resolved to Tables | 15 (100%) |
| Unique Tables | 13 |
| Unique Databases | 6 |
| Avg JOINs per View | 3.8 |
| Max JOINs (v_alerts) | 6 |
| Min JOINs (v_account_receivable) | 1 |
| INNER JOINs | 6 (31.6%) |
| LEFT JOINs | 13 (68.4%) |
| Cross-database JOINs | 7 (36.8%) |
| Self-joins | 4 (21.1%) |

---

## Sample SQL Generation Notes (v16)

Mỗi JOIN trong CSV registry được tái hiện bằng câu SQL đơn giản với:
- **Bảng thật** (đã resolve từ CTE)
- **Database prefix đầy đủ** cho cả 2 bảng: `<database>.<table>`
- **Alias ngắn gọn** (l, r)
- **Join condition nguyên bản** (thay alias CTE bằng alias mới l/r)

**Format chuẩn v16:**
```sql
SELECT * FROM <left_database>.<left_table> AS l <join_type> <right_database>.<right_table> AS r ON <join_condition>
```

**Ví dụ đúng:**
```sql
SELECT * FROM vp_prod_ops_front_office.Reservation AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.PropertyId) = r.id
```

**Ví dụ trong file CSV:**
- Mỗi dòng có 1 sample_sql tương ứng với 1 JOIN
- Database prefix luôn đầy đủ, kể cả khi left_db = right_db

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
