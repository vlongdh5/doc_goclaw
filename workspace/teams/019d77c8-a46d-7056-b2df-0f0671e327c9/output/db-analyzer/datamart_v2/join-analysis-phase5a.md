# Join Analysis Phase 5a - 5 Views (Master Data PMS)

## Database: datamart_v2
## Analysis Date: 2026-05-02
## Views Analyzed: v_master_data_pms_account_receivable, v_master_data_pms_alert_code, v_master_data_pms_bed, v_master_data_pms_cancellation_reason, v_master_data_pms_market_code
## Skill Version: view-join-analytis v16 (CTE resolution + sample_sql with database prefix)

---

## View 1: v_master_data_pms_account_receivable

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
- **Single database:** vp_prod_ops_accounts_receivable
- **Simple LEFT JOIN:** 1 JOIN
- **No CTEs:** Query đơn giản
- **coalesce:** CreditLimit với default 0

---

## View 2: v_master_data_pms_alert_code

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
- **UNION ALL pattern:** 2 SELECT statements
- **Cross-database JOIN:** front_office JOIN pms_property
- **binToString conversion:** OrganizationId
- **Branch 1:** Có JOIN với pro_hotel
- **Branch 2:** Không có JOIN, dùng PropertyId trực tiếp

---

## View 3: v_master_data_pms_bed

### Overview
- **Columns:** 6
- **CTEs:** 0
- **Main JOINs:** 1
- **Databases:** vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | pro_code | pro_hotel | c.organizationId = p.organizationId | vp_prod_pms_property | vp_prod_pms_property | NO | - | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_property.pro_code AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON l.organizationId = r.organizationId
```

### Join Patterns
- **Single database:** vp_prod_pms_property
- **Simple LEFT JOIN:** 1 JOIN
- **Filter:** type = 'bed'

---

## View 4: v_master_data_pms_cancellation_reason

### Overview
- **Columns:** 3
- **CTEs:** 0
- **Main JOINs:** 1 (trong UNION ALL)
- **Databases:** vp_prod_ops_front_office, vp_prod_pms_property

### CTEs (Common Table Expressions)
None

### JOIN Analysis
| # | Join Type | Left Table (Real) | Right Table (Real) | Join Condition | Left DB | Right DB | Cross-DB | Pattern | CTE Resolved |
|---|-----------|-------------------|--------------------|----------------|---------|----------|----------|---------|--------------|
| 1 | LEFT JOIN | CancellationConfig | pro_hotel | binToString(c.OrganizationId) = h.organizationId | vp_prod_ops_front_office | vp_prod_pms_property | YES | binToString | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_ops_front_office.CancellationConfig AS l LEFT JOIN vp_prod_pms_property.pro_hotel AS r ON binToString(l.OrganizationId) = r.organizationId
```

### Join Patterns
- **UNION ALL pattern:** 2 SELECT statements
- **Cross-database JOIN:** front_office JOIN pms_property
- **binToString conversion:** OrganizationId
- **Branch 1:** Không có JOIN, dùng PropertyId trực tiếp
- **Branch 2:** Có JOIN với pro_hotel

---

## View 5: v_master_data_pms_market_code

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
| 1 | LEFT JOIN | Market | Property | m.orgId = binToString_1(p.orgId) | vp_prod_pms_rate | vp_prod_pms_rate | NO | binToString_1 | No CTE |

### Sample SQL (with database prefix)
```sql
SELECT * FROM vp_prod_pms_rate.Market AS l LEFT JOIN vp_prod_pms_rate.Property AS r ON l.orgId = binToString_1(r.orgId)
```

### Join Patterns
- **Single database:** vp_prod_pms_rate
- **Simple LEFT JOIN:** 1 JOIN
- **binToString_1 conversion:** orgId

---

## Cross-View Analysis

### Tables Used Across All Views
| Table | Database | Views | Count |
|-------|----------|-------|-------|
| AccountsReceivable | vp_prod_ops_accounts_receivable | 1 | 1 |
| ARCreditLimit | vp_prod_ops_accounts_receivable | 1 | 1 |
| AlertConfig | vp_prod_ops_front_office | 1 | 1 |
| CancellationConfig | vp_prod_ops_front_office | 1 | 1 |
| pro_code | vp_prod_pms_property | 1 | 1 |
| pro_hotel | vp_prod_pms_property | 3 | 3 |
| Market | vp_prod_pms_rate | 1 | 1 |
| Property | vp_prod_pms_rate | 1 | 1 |

### Join Type Distribution
| Join Type | Count | Percentage |
|-----------|-------|------------|
| INNER JOIN | 0 | 0% |
| LEFT JOIN | 5 | 100% |
| RIGHT JOIN | 0 | 0% |
| CROSS JOIN | 0 | 0% |

### Databases Involved
| Database | Views | Tables |
|----------|-------|--------|
| vp_prod_ops_accounts_receivable | 1 | 2 |
| vp_prod_ops_front_office | 2 | 2 |
| vp_prod_pms_property | 3 | 2 |
| vp_prod_pms_rate | 1 | 2 |

---

## Join Patterns Summary

### Pattern 1: Single Database
- **Views:** 3/5 (v_master_data_pms_account_receivable, v_master_data_pms_bed, v_master_data_pms_market_code)
- **Risk:** Thấp

### Pattern 2: Cross-Database JOINs
- **Views:** 2/5 (v_master_data_pms_alert_code, v_master_data_pms_cancellation_reason)
- **Databases:** front_office ↔ pms_property
- **Risk:** Trung bình

### Pattern 3: UNION ALL Pattern
- **Views:** 2/5 (v_master_data_pms_alert_code, v_master_data_pms_cancellation_reason)
- **Pattern:** 2 SELECT statements - một có JOIN, một không
- **Risk:** Thấp

### Pattern 4: binToString Conversion
- **Views:** 3/5 (v_master_data_pms_alert_code, v_master_data_pms_cancellation_reason, v_master_data_pms_market_code)
- **Columns:** OrganizationId, orgId
- **Risk:** Trung bình

### Pattern 5: No CTEs
- **Views:** Tất cả 5 views
- **Pattern:** Simple direct queries
- **Risk:** Thấp (positive)

### Pattern 6: All LEFT JOINs
- **Views:** Tất cả 5 views
- **Pattern:** 100% LEFT JOINs
- **Risk:** Thấp

---

## Performance Risk Factors

| Risk Factor | Views Affected | Severity |
|-------------|----------------|----------|
| Cross-database JOINs | 2/5 | MEDIUM |
| binToString trong JOIN | 3/5 | MEDIUM |
| UNION ALL | 2/5 | LOW |
| **No CTEs** | 5/5 | **LOW (positive)** |
| **All LEFT JOINs** | 5/5 | **LOW (positive)** |

---

## Summary Statistics

| Metric | Value |
|--------|-------|
| Total Views Analyzed | 5 |
| Total JOIN Operations | 5 |
| Total CTEs | 0 |
| CTEs Resolved to Tables | 0 |
| Unique Tables | 8 |
| Unique Databases | 4 |
| Avg JOINs per View | 1.0 |
| Max JOINs | 1 |
| Min JOINs | 1 |
| INNER JOINs | 0 (0%) |
| LEFT JOINs | 5 (100%) |
| Cross-database JOINs | 2 (40%) |
| Self-joins | 0 (0%) |

---

## Comparison with Previous Phases

| Metric | Phase 1 | Phase 2b | Phase 3a | Phase 3b | Phase 4a | Phase 4b | Phase 5a |
|--------|---------|----------|----------|----------|----------|----------|----------|
| Views | 5 | 5 | 5 | 5 | 5 | 5 | 5 |
| Total JOINs | 19 | 31 | 27 | 37 | 17 | 13 | **5** |
| Total CTEs | 15 | 34 | 38 | 36 | 22 | 0 | **0** |
| Unique Tables | 13 | 19 | 20 | 15 | 18 | 11 | 8 |
| Unique Databases | 6 | 6 | 6 | 3 | 8 | 1 | 4 |
| Avg JOINs/View | 3.8 | 6.2 | 5.4 | 7.4 | 3.4 | 2.6 | **1.0** |
| INNER JOIN % | 31.6% | 51.6% | 29.6% | 10.8% | 29.4% | 0% | **0%** |
| LEFT JOIN % | 68.4% | 48.4% | 70.4% | 89.2% | 70.6% | 100% | **100%** |
| Cross-DB JOIN % | 36.8% | 48.4% | 44.4% | 21.6% | 52.9% | 0% | **40%** |
| Self-join % | 21.1% | 12.9% | 11.1% | 18.9% | 0% | 38.5% | **0%** |

**Nhận xét Phase 5a:**
- **Ít JOINs nhất:** Chỉ 5 JOINs (trung bình 1.0/view)
- **0 CTEs:** Tất cả là simple queries
- **100% LEFT JOINs:** Không có INNER JOIN
- **40% Cross-database JOINs:** 2/5 views
- **UNION ALL pattern:** 2 views
- **Master data PMS:** Các bảng lookup đơn giản

---

## Running Total (7 Phases)

| Metric | Total |
|--------|-------|
| Views Analyzed | 35 |
| Total JOINs | 149 |
| Total CTEs | 145 |
| Unique Tables | ~60+ |
| CSV Registry Rows | 137 |

**Phase 5a đóng góp:**
- 5 JOINs (3.4% của tổng)
- 0 CTEs (0% của tổng)
- 8 tables (14% unique)
- 4 databases

---

*Analysis generated by view-join-analytis skill v16 (CTE resolution + sample_sql with full database prefix)*
