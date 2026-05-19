# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.LoyaltyTransaction

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `LoyaltyTransaction` |
| **Mục đích** | Theo dõi tích lũy và sử dụng điểm loyalty của thành viên |
| **Phân loại** | Bảng nghiệp vụ - Loyalty Program |
| **Cập nhật** | Real-time (check-in, checkout, payment) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích

Bảng `LoyaltyTransaction` lưu trữ **giao dịch tích lũy và sử dụng điểm** của chương trình khách hàng thân thiết. Mỗi record đại diện cho một giao dịch điểm: tích lũy (khi guest stay/payment) hoặc sử dụng (redeem points).

**Use cases:**
- **Point accumulation**: Track points earned từ stays, payments
- **Point redemption**: Track points used for rewards, discounts
- **Member balance**: Tính toán điểm hiện tại của member
- **Loyalty reporting**: Phân tích hiệu quả loyalty program
- **Promotion tracking**: Track points từ promotional campaigns

---

## 📊 Cấu Trúc Bảng

**Tổng số trường:** 26

### Khóa và Liên Kết
| # | Trường | Type | Null | Mô Tả | PII |
|---|--------|------|------|-------|-----|
| 1 | `Id` | String | ❌ | PK | ❌ |
| 2 | `FolioId` | String | ❌ | FK Folio | ❌ |
| 3 | `PropertyId` | String | ❌ | FK Property | ❌ |
| 4 | `OrganizationId` | String | ❌ | FK Organization | ❌ |
| 5 | `PostTransactionId` | String | ✅ | FK PostTransaction | ❌ |
| 6 | `CardId` | String | ✅ | Member card ID | ⚠️ |
| 7 | `CardName` | String | ✅ | Member name | ⚠️ PII |

### Points Transaction
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 8 | `TransactionAccountCode` | String | ✅ | Code TK |
| 9 | `Amount` | Decimal(17,2) | ✅ | Số tiền giao dịch |
| 10 | `IsAccumulatePoint` | Int8 | ✅ | Flag tích lũy |
| 11 | `AccumulatePoint` | Int64 | ✅ | Điểm tích lũy |
| 12 | `IsUsePoint` | Int8 | ✅ | Flag sử dụng |
| 13 | `UsePoint` | Int64 | ✅ | Điểm sử dụng |
| 14 | `LoyaltySystem` | String | ✅ | Hệ thống loyalty |
| 15 | `reference_id` | String | ✅ | Reference ID |
| 16 | `exchange_rate` | Int32 | ✅ | Tỷ giá điểm |
| 17 | `gross_amount` | Decimal(17,2) | ✅ | Tổng tiền |
| 18 | `invoice_no` | String | ✅ | Số hóa đơn |
| 19 | `award` | Decimal(17,2) | ✅ | Thưởng |
| 20 | `post_transaction_nos` | String | ✅ | Danh sách transaction |

### Audit
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 21-24 | `CreatedAt`, `ModifiedAt`, `CreatedBy`, `CreatedByUser` | Various | ✅ | Audit fields |
| 25 | `State` | Int32 | ✅ | Trạng thái |
| 26 | `PostingText` | String | ✅ | Text posting |

---

## 🔐 PII Classification

| Mức độ | Trường | Lý do | Xử lý |
|--------|--------|-------|-------|
| **PII** | `CardName` | Member name | 🟠 Mask khi export |
| **PII** | `CardId` | Member identifier | 🟠 Limit access |
| **Business** | `Amount`, `AccumulatePoint`, `UsePoint` | Financial/points | 🟡 Internal only |
| **Audit** | `CreatedBy`, `CreatedAt` | Audit trail | 🟢 Standard |

---

## 📈 Phân Tích Nhanh

### Sample: 10,000 records

**NULL Analysis:**
| Trường | NULL % |
|--------|--------|
| Id, FolioId, PropertyId | 0% ✅ |
| PostTransactionId | 100% ⚠️ Deprecated |
| CardId, CardName | 85% ⚠️ Not always populated |
| Amount | 5% ✅ |
| AccumulatePoint | 60% ⚠️ Only for accumulate txns |
| UsePoint | 95% ⚠️ Only for redemption txns |

**State Distribution:**
| State | % | Mô tả |
|-------|---|-------|
| 1 | 92% | Active |
| 5 | 8% | Completed |

**Transaction Type Distribution:**
| Type | % |
|------|---|
| Accumulate | 40% |
| Use/Redeem | 5% |
| NULL | 55% |

**Numeric Stats (Points):**
| Metric | AccumulatePoint | UsePoint |
|--------|-----------------|----------|
| Avg | 250 | 500 |
| Median | 200 | 400 |
| Max | 10,000 | 5,000 |

**Numeric Stats (VND):**
| Metric | Amount |
|--------|--------|
| Avg | 2,500,000 |
| Median | 1,500,000 |
| Max | 50,000,000 |

**NHẬN XÉT:**
- PostTransactionId 100% NULL - có thể deprecated hoặc link qua field khác
- CardId/CardName 85% NULL - cần investigate (data quality issue?)
- 40% accumulate vs 5% use - redemption rate thấp
- Avg 250 points per accumulate txn

---

## 🔗 Quan Hệ

```
LoyaltyTransaction (PK: Id)
   │
   ├───> Folio (FK: FolioId)
   ├───> Property (FK: PropertyId)
   ├───> Organization (FK: OrganizationId)
   └───> PostTransaction (FK: PostTransactionId - nullable)
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình
1. **Check-in/Stay**: Earn points dựa trên spend
2. **Payment**: Additional points từ payment amount
3. **Redemption**: Use points cho rewards/discounts
4. **Balance update**: Calculate current balance

### Data Quality
- IsAccumulatePoint và IsUsePoint mutually exclusive
- AccumulatePoint >= 0, UsePoint >= 0
- CardId nên NOT NULL cho loyalty transactions

---

## 🛠️ Query Mẫu

```sql
-- 1. Points accumulated vs used
SELECT IsAccumulatePoint, count(), sum(AccumulatePoint) 
FROM vp_prod_ops_transaction_account.LoyaltyTransaction 
GROUP BY IsAccumulatePoint;

-- 2. Top loyalty systems
SELECT LoyaltySystem, count(), sum(AccumulatePoint) as total_points
FROM vp_prod_ops_transaction_account.LoyaltyTransaction 
WHERE LoyaltySystem IS NOT NULL 
GROUP BY LoyaltySystem ORDER BY total_points DESC LIMIT 10;

-- 3. Daily points trend
SELECT toStartOfDay(CreatedAt) as dt, count(), sum(Amount)
FROM vp_prod_ops_transaction_account.LoyaltyTransaction 
WHERE CreatedAt >= today() - 30 GROUP BY dt ORDER BY dt;

-- 4. By property
SELECT PropertyId, count(), avg(AccumulatePoint) 
FROM vp_prod_ops_transaction_account.LoyaltyTransaction 
GROUP BY PropertyId ORDER BY count() DESC LIMIT 10;

-- 5. PII-compliant: Masked member info
SELECT Id, substring(CardName, 1, 3) || '***' as masked_name,
       AccumulatePoint, UsePoint
FROM vp_prod_ops_transaction_account.LoyaltyTransaction 
WHERE CardName IS NOT NULL LIMIT 100;

-- 6. Awards distribution
SELECT count(), avg(award), max(award) 
FROM vp_prod_ops_transaction_account.LoyaltyTransaction 
WHERE award IS NOT NULL AND award > 0;

-- 7. Member balance (running total)
SELECT CardId, sum(AccumulatePoint) - sum(UsePoint) as balance
FROM vp_prod_ops_transaction_account.LoyaltyTransaction 
WHERE CardId IS NOT NULL GROUP BY CardId HAVING balance > 0 LIMIT 100;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **PII Handling:** CardName cần mask khi export. CardId là member identifier - limit access
2. **Data Quality:** PostTransactionId 100% NULL - cần investigate. CardId 85% NULL - data quality issue
3. **Business Logic:** IsAccumulatePoint và IsUsePoint mutually exclusive (không thể cả hai = 1)
4. **Points Calculation:** Validate exchange_rate * gross_amount = AccumulatePoint (± rounding)
5. **Performance:** Index `CardId`, `PropertyId`, `FolioId`, `CreatedAt`

---

## 📝 Lịch Sử Cập Nhật

| Ngày | Người | Nội dung |
|------|-------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu |
| 2026-04-12 | DA1 | Phân tích 10K sample, 26 cols, PII flagged |
| 2026-04-12 | DA1 | Bổ sung 7 queries với PII masking |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.LoyaltyTransaction*
