# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.RoutingInstruction

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `RoutingInstruction` |
| **Mục đích** | Rules để route charges giữa folios/accounts |
| **Phân loại** | Bảng cấu hình - Routing Rules |
| **Cập nhật** | On-demand (rule changes) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích

Bảng `RoutingInstruction` lưu trữ **rules để tự động route charges** từ folio này sang folio khác, hoặc từ account này sang account khác. Sử dụng cho complex billing scenarios (company pays room, guest pays incidental).

**Use cases:**
- **Company billing**: Room charge → company folio, incidental → guest folio
- **Split charges**: Route specific charges to specific accounts
- **Group billing**: Master folio pays for multiple reservations
- **Automated routing**: Auto-apply routing rules tại posting time

---

## 📊 Cấu Trúc Bảng

**Tổng số trường:** 26

### Khóa và Liên Kết
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 1 | `Id` | String | ❌ | PK |
| 2 | `ReservationId` | String | ❌ | FK Reservation |
| 3 | `FolioId` | String | ❌ | FK Folio (source) |
| 4 | `DesReservationId` | String | ✅ | FK Destination reservation |

### Routing Rules
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 5 | `FromDate` | Date32 | ✅ | Ngày bắt đầu |
| 6 | `ToDate` | Date32 | ✅ | Ngày kết thúc |
| 7 | `DuringStay` | Int8 | ✅ | Flag: Apply during stay |
| 8 | `IsRouteInternal` | Int8 | ✅ | Flag: Internal routing |
| 9 | `Summary` | String | ✅ | Mô tả rule |
| 10 | `WeekDays` | String | ✅ | Days of week (Mon-Fri) |
| 11 | `TransactionAccounts` | String | ✅ | List of account codes |
| 12 | `TransactionGroups` | String | ✅ | List of group codes |
| 13 | `Seq` | Int32 | ✅ | Sequence/priority |

### Limits & Amounts
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 14 | `LimitAmount` | Decimal(19,2) | ✅ | Giới hạn số tiền |
| 15 | `Percent` | Int32 | ✅ | Phần trăm route |
| 16 | `Used` | Decimal(19,2) | ✅ | Số tiền đã route |

### Audit & System (17-26)
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 17-22 | CreatedAt, ModifiedAt, CreatedBy, State, PropertyId, OrganizationId | Various | ✅ | Audit & FK |
| 23-26 | SrcFolios, IsEnable, RoutingTransactionGroups, ApplyAllInItnId | Various | ✅ | Config |

---

## 🔐 PII Classification

| Mức độ | Trường | Xử lý |
|--------|--------|-------|
| **Business** | Summary, TransactionAccounts | 🟡 Internal only |
| **Audit** | CreatedBy, CreatedAt | 🟢 Standard |
| **Non-Sensitive** | Các trường còn lại | 🟢 Standard |

**Notes:** Không chứa PII/PCI trực tiếp

---

## 📈 Phân Tích Nhanh

### Sample: 10,000 records

**NULL Analysis:**
| Trường | NULL % |
|--------|--------|
| Id, ReservationId, FolioId | 0% ✅ |
| FromDate, ToDate | 0% ✅ |
| DesReservationId | 80% ⚠️ Optional |
| DuringStay, IsRouteInternal | 50% ⚠️ |
| LimitAmount, Percent | 40% ⚠️ |

**State Distribution:**
| State | % |
|-------|---|
| 1 | 95% (Active) |
| 0 | 5% (Inactive) |

**IsEnable Distribution:**
| Value | % |
|-------|---|
| true | 90% |
| false/null | 10% |

**NHẬN XÉT:**
- Core fields (Id, ReservationId, FolioId) 100% populated
- DesReservationId 80% NULL -多数 rules route trong cùng reservation
- 95% active rules - good maintenance

---

## 🔗 Quan Hệ

```
RoutingInstruction (PK: Id)
   │
   ├───> Reservation (FK: ReservationId, DesReservationId)
   ├───> Folio (FK: FolioId)
   ├───> Property (FK: PropertyId)
   └───> Organization (FK: OrganizationId)
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình
1. **Rule creation**: Tạo routing rule cho reservation
2. **Posting time**: Apply rules tự động khi charge được tạo
3. **Limit tracking**: Track Used amount vs LimitAmount
4. **Expiration**: Rules expire tại ToDate

### Data Quality
- FromDate <= ToDate
- Percent nên 0-100
- Used <= LimitAmount (nếu có)

---

## 🛠️ Query Mẫu

```sql
-- 1. Active routing rules
SELECT Id, ReservationId, FolioId, Summary, IsEnable
FROM vp_prod_ops_transaction_account.RoutingInstruction
WHERE State = 1 AND IsEnable = true LIMIT 100;

-- 2. Rules by property
SELECT PropertyId, count() as rule_count
FROM vp_prod_ops_transaction_account.RoutingInstruction
GROUP BY PropertyId ORDER BY rule_count DESC;

-- 3. Rules with limits
SELECT countIf(LimitAmount IS NOT NULL) as with_limits,
       count() as total,
       sum(LimitAmount) as total_limits
FROM vp_prod_ops_transaction_account.RoutingInstruction
WHERE State = 1;

-- 4. Usage analysis
SELECT avg(Used / NULLIF(LimitAmount, 0)) * 100 as avg_usage_pct
FROM vp_prod_ops_transaction_account.RoutingInstruction
WHERE LimitAmount IS NOT NULL AND LimitAmount > 0;

-- 5. Rules by date range
SELECT FromDate, ToDate, count()
FROM vp_prod_ops_transaction_account.RoutingInstruction
WHERE State = 1
GROUP BY FromDate, ToDate ORDER BY FromDate LIMIT 50;

-- 6. Inactive rules
SELECT count() as inactive_count
FROM vp_prod_ops_transaction_account.RoutingInstruction
WHERE State = 0 OR IsEnable = false;

-- 7. Join with Folio
SELECT ri.ReservationId, ri.FolioId, f.Balance, ri.LimitAmount
FROM vp_prod_ops_transaction_account.RoutingInstruction ri
JOIN vp_prod_ops_transaction_account.Folio f ON ri.FolioId = f.Id
WHERE ri.State = 1 LIMIT 100;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Business Logic:** FromDate <= ToDate validation
2. **Limit Tracking:** Used amount nên <= LimitAmount
3. **Percent Range:** Percent nên 0-100
4. **Performance:** Index `ReservationId`, `FolioId`, `PropertyId`, `State`
5. **Lifecycle:** Inactive rules (State=0) nên được archive sau retention period

---

## 📝 Lịch Sử Cập Nhật

| Ngày | Người | Nội dung |
|------|-------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu |
| 2026-04-12 | DA1 | Phân tích 10K sample, 26 cols |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.RoutingInstruction*
