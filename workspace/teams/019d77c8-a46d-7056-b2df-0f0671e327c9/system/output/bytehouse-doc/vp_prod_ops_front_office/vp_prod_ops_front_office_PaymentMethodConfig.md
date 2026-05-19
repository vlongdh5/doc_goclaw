# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.PaymentMethodConfig

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `PaymentMethodConfig` |
| **Mục đích** | Cấu hình các phương thức thanh toán |
| **Phân loại** | Bảng cấu hình (Configuration/Finance) |
| **Cập nhật** | Manual (Finance Manager) |
| **Số bản ghi** | 191 |
| **Số cột** | 12 |
| **Tỷ lệ NULL** | 22.56% |

---

## 🎯 Mục Đích Bảng

Bảng `PaymentMethodConfig` định nghĩa các phương thức thanh toán được chấp nhận trong PMS: cash, credit card, debit card, bank transfer, e-wallet, corporate account, v.v.

---

## 📊 Cấu Trúc Bảng Thực Tế

| STT | Trường | Kiểu Dữ Liệu | Nullable | Mô Tả |
|-----|--------|-------------|----------|-------|
| 1 | `Id` | FixedString(16) | ❌ | ID duy nhất của phương thức (PK) |
| 2 | `Code` | String | ❌ | Mã phương thức (20 giá trị duy nhất) |
| 3 | `Type` | String | ❌ | Loại thanh toán (13 giá trị duy nhất) |
| 4 | `Description` | String | ❌ | Mô tả chi tiết (30 giá trị duy nhất) |
| 5 | `Seq` | Int32 | ❌ | Thứ tự hiển thị (13 giá trị duy nhất) |
| 6 | `CreatedAt` | DateTime64(3) | ❌ | Thời gian tạo bản ghi |
| 7 | `CreatedBy` | FixedString(16) | ❌ | ID user tạo (16 user, 6.3% NULL) |
| 8 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối (36.6% NULL) |
| 9 | `ModifiedBy` | Nullable(FixedString(16)) | ✅ | ID user sửa cuối (96.3% NULL) |
| 10 | `PropertyId` | Nullable(FixedString(16)) | ✅ | ID khách sạn (14 property, 39.8% NULL) |
| 11 | `OrganizationId` | Nullable(FixedString(16)) | ✅ | ID tổ chức (2 values, 91.6% NULL) |
| 12 | `IsDeleted` | Nullable(Int8) | ✅ | Cờ xóa logic (0: active, 1: deleted) |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê tổng quan
- **Tổng số bản ghi**: 191
- **Bản ghi active** (IsDeleted=0): 141 (73.8%)
- **Bản ghi đã xóa** (IsDeleted=1): 50 (26.2%)
- **Số Code duy nhất**: 20
- **Số Type duy nhất**: 13
- **Số Property**: 14

### Chất lượng dữ liệu
| Trường | % NULL | Đánh giá |
|--------|--------|----------|
| Id, Code, Type, Description | 0% | ✅ Tốt |
| Seq, CreatedAt | 0% | ✅ Tốt |
| CreatedBy | 6.3% | ✅ Tốt |
| IsDeleted | 0% | ✅ Tốt |
| ModifiedAt | 36.6% | ⚠️ Trung bình |
| PropertyId | 39.8% | ⚠️ Trung bình |
| OrganizationId | 91.6% | ❌ Hầu như không có |
| ModifiedBy | 96.3% | ❌ Hầu như không có |

### Phân bố Type (Top 5)
| Type | Số lượng | Tỷ lệ |
|------|----------|-------|
| CA | 19 | ~10% |
| OTH | 18 | ~9% |
| MC | 18 | ~9% |
| ATM | 17 | ~9% |
| VISA | 17 | ~9% |

### Phân bố Seq
| Giá trị | Số lượng | Ý nghĩa |
|---------|----------|---------|
| 0 | 155 | Default seq |
| 3,4,6,10,12 | 3 each | Custom seq |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `CreatedBy`, `ModifiedBy` | ID người dùng | Internal use only |
| **Business** | `Code`, `Type`, `Description` | Logic nghiệp vụ | Internal use only |
| **Finance** | Payment methods | Thông tin tài chính | Confidential |
| **Business** | `PropertyId` | Định danh property | Access control |

---

## 💡 Giá Trị Điển Hình

### Type Codes (Dự kiến mapping)
| Code | Ý nghĩa dự kiến |
|------|----------------|
| VISA | Visa Credit Card |
| MC | Mastercard |
| CA | Cash |
| ATM | ATM/Debit Card |
| OTH | Other |

### IsDeleted
| Giá trị | Số lượng | Tỷ lệ | Ý nghĩa |
|---------|----------|-------|---------|
| 0 | 141 | 73.8% | Active |
| 1 | 50 | 26.2% | Deleted |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
PaymentMethodConfig (1) ──< Payment (N)
   │
   └── Id (PK)

PaymentMethodConfig (1) ──< PaymentLog (N)
   │
   └── Id (FK)

User (1) ──< PaymentMethodConfig (N) [CreatedBy/ModifiedBy]
   │
   └── FixedString(16) = User.Id

Property (1) ──< PaymentMethodConfig (N) [PropertyId]
   │
   └── FixedString(16) = Property.Id
```

---

## 🛠️ Query Mẫu

### 1. Danh sách phương thức đang active

```sql
SELECT 
    Id,
    Code,
    Type,
    Description,
    Seq
FROM vp_prod_ops_front_office.PaymentMethodConfig
WHERE IsDeleted = 0 OR IsDeleted IS NULL
ORDER BY Seq;
```

### 2. Đếm theo Type

```sql
SELECT 
    Type,
    count() as total_methods,
    sumIf(1, IsDeleted = 0) as active_methods
FROM vp_prod_ops_front_office.PaymentMethodConfig
GROUP BY Type
ORDER BY total_methods DESC;
```

### 3. Đếm theo Property

```sql
SELECT 
    PropertyId,
    count() as methods_count,
    sumIf(1, IsDeleted = 0) as active_methods
FROM vp_prod_ops_front_office.PaymentMethodConfig
WHERE PropertyId IS NOT NULL
GROUP BY PropertyId
ORDER BY methods_count DESC;
```

### 4. Thống kê theo thời gian tạo

```sql
SELECT 
    toStartOfMonth(CreatedAt) as month,
    count() as methods_created
FROM vp_prod_ops_front_office.PaymentMethodConfig
GROUP BY month
ORDER BY month DESC
LIMIT 12;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **PCI DSS Compliance**: Bảng này chỉ lưu config, không lưu thông tin thẻ
2. **Multi-tenancy**: Hỗ trợ Property-level config (14 property)
3. **Soft Delete**: Sử dụng IsDeleted flag (Nullable)
4. **Audit Trail**: Có CreatedAt/CreatedBy và ModifiedAt/ModifiedBy
5. **Data Quality**: ModifiedBy, OrganizationId có tỷ lệ NULL rất cao (>90%)
6. **PropertyId NULL 39.8%**: Có thể là global config hoặc data quality issue
7. **Performance**: Index trường `PropertyId`, `IsDeleted`, `Seq`, `Type`

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production data (191 records analyzed)*
