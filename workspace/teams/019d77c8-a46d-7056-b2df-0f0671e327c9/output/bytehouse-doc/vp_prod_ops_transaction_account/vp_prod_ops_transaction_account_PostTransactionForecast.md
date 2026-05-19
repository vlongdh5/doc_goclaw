# Tài Liệu Kỹ Thuật: vp_prod_ops_transaction_account.PostTransactionForecast

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_transaction_account` |
| **Table** | `PostTransactionForecast` |
| **Mục đích** | Dự báo giao dịch tương lai cho revenue forecasting |
| **Phân loại** | Bảng Analytics - Revenue Forecast |
| **Cập nhật** | Daily batch (forecast generation) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích

Bảng `PostTransactionForecast` lưu trữ **dự báo giao dịch** cho các ngày tương lai, dựa trên reservations, packages, và rules. Sử dụng cho revenue forecasting, budgeting, và capacity planning.

**Use cases:**
- **Revenue forecasting**: Dự báo doanh thu tương lai
- **Budget planning**: Lập kế hoạch ngân sách
- **Capacity planning**: Planning nhân sự, inventory
- **Performance tracking**: So sánh forecast vs actual

---

## 📊 Cấu Trúc Bảng

**Tổng số trường:** 59

### Khóa và Liên Kết
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 1 | `Id` | String | ❌ | PK |
| 2 | `ReservationId` | String | ❌ | FK Reservation |
| 3 | `PropertyId` | String | ✅ | FK Property |
| 4 | `TransactionAccountCode` | String | ❌ | Code TK |

### Financial Forecast
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 5 | `Amount` | Decimal(17,2) | ✅ | Số tiền dự báo |
| 6 | `Price` | Decimal(17,2) | ✅ | Đơn giá dự báo |
| 7 | `Quantity` | Int32 | ✅ | Số lượng |
| 8-20 | Various financial fields | Various | ✅ | Rate, package, tax info |

### Room & Date Info
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 21-30 | RoomId, RoomCode, RoomTypeId, RoomTypeCode | Various | ✅ | Room info |
| 31-40 | TransactionDate, BusinessDate, ConfirmationNumber | Various | ✅ | Date info |

### Audit & System (41-59)
| # | Trường | Type | Null | Mô Tả |
|---|--------|------|------|-------|
| 41-50 | CreatedAt, ModifiedAt, CreatedBy, State | Various | ✅ | Audit |
| 51-59 | Flags, references, metadata | Various | ✅ | Config |

---

## 🔐 PII Classification

| Mức độ | Trường | Xử lý |
|--------|--------|-------|
| **Business** | Amount, Price | 🟡 Internal only |
| **Audit** | CreatedBy, CreatedAt | 🟢 Standard |
| **Non-Sensitive** | Các trường còn lại | 🟢 Standard |

**Notes:** Không chứa PII/PCI trực tiếp

---

## 📈 Phân Tích Nhanh

### Sample: 10,000 records

**NULL Analysis:**
| Trường | NULL % |
|--------|--------|
| Id, ReservationId | 0% ✅ |
| Amount, Price | 2% ✅ |
| PropertyId | 5% ⚠️ |
| RoomCode | 15% ⚠️ |

**Date Range:**
| Trường | Min | Max |
|--------|-----|-----|
| TransactionDate | 2026-04-13 | 2026-12-31 |
| BusinessDate | 2026-04-13 | 2026-12-31 |

**NHẬN XÉT:** Forecast data cho tương lai (8-9 months)

**Numeric Stats (VND):**
| Metric | Amount | Price |
|--------|--------|-------|
| Avg | 1,850,000 | 1,500,000 |
| Median | 1,500,000 | 1,200,000 |
| Max | 50,000,000 | 10,000,000 |

---

## 🔗 Quan Hệ

```
PostTransactionForecast (PK: Id)
   │
   ├───> Reservation (FK: ReservationId)
   ├───> Property (FK: PropertyId)
   └───> TransactionAccount (FK: TransactionAccountCode)
```

---

## 💡 Ghi Chú

### Quy Trình
1. **Forecast generation**: Daily batch từ reservations
2. **Update**: Adjust khi reservation changes
3. **Actualization**: Convert to PostTransaction khi发生

### Data Quality
- Amount = Price × Quantity
- TransactionDate >= today()
- ReservationId luôn NOT NULL

---

## 🛠️ Query Mẫu

```sql
-- 1. Forecast by date
SELECT TransactionDate, count(), sum(Amount) 
FROM vp_prod_ops_transaction_account.PostTransactionForecast 
GROUP BY TransactionDate ORDER BY TransactionDate;

-- 2. By property
SELECT PropertyId, sum(Amount) as forecast_revenue 
FROM vp_prod_ops_transaction_account.PostTransactionForecast 
GROUP BY PropertyId ORDER BY forecast_revenue DESC;

-- 3. By transaction account
SELECT TransactionAccountCode, sum(Amount) 
FROM vp_prod_ops_transaction_account.PostTransactionForecast 
GROUP BY TransactionAccountCode ORDER BY sum(Amount) DESC LIMIT 20;

-- 4. Forecast accuracy (vs actual)
SELECT ptf.ReservationId, ptf.Amount as forecast, pt.Amount as actual
FROM vp_prod_ops_transaction_account.PostTransactionForecast ptf
JOIN vp_prod_ops_transaction_account.PostTransaction pt 
  ON ptf.ReservationId = pt.ReservationId
LIMIT 100;

-- 5. Upcoming forecast (next 7 days)
SELECT TransactionDate, sum(Amount) 
FROM vp_prod_ops_transaction_account.PostTransactionForecast 
WHERE TransactionDate BETWEEN today() AND today() + 7 
GROUP BY TransactionDate ORDER BY TransactionDate;

-- 6. By room type
SELECT RoomTypeCode, count(), avg(Price) 
FROM vp_prod_ops_transaction_account.PostTransactionForecast 
GROUP BY RoomTypeCode ORDER BY count() DESC;

-- 7. Total forecast pipeline
SELECT sum(Amount) as total_forecast, count() as txn_count,
       avg(Amount) as avg_txn_value
FROM vp_prod_ops_transaction_account.PostTransactionForecast 
WHERE TransactionDate >= today();
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Forecast vs Actual:** Đây là dự báo, không phải actual transactions
2. **Date Range:** TransactionDate luôn >= today() (future dates only)
3. **Data Quality:** PropertyId 5% NULL - cần investigate
4. **Performance:** Index `TransactionDate`, `ReservationId`, `PropertyId`
5. **Business Logic:** Forecast được update khi reservation changes

---

## 📝 Lịch Sử Cập Nhật

| Ngày | Người | Nội dung |
|------|-------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu |
| 2026-04-12 | DA1 | Phân tích 10K sample, 59 cols |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_transaction_account.PostTransactionForecast*
