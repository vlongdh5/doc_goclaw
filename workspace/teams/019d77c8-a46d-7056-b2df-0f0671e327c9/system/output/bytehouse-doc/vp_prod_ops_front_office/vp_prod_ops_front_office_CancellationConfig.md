# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.CancellationConfig

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `CancellationConfig` |
| **Mục đích** | Cấu hình chính sách hủy phòng và phí hủy |
| **Phân loại** | Bảng cấu hình (Configuration/Revenue) |
| **Cập nhật** | Manual (Revenue Manager) |
| **Số bản ghi** | 1,124 |
| **Số cột** | 12 |
| **Tỷ lệ NULL** | 17.3% |

---

## 🎯 Mục Đích Bảng

Bảng `CancellationConfig` định nghĩa các chính sách hủy phòng: free cancellation, partial penalty, non-refundable, và các quy tắc về phí hủy theo thời gian.

---

## 📊 Cấu Trúc Bảng Thực Tế

| STT | Trường | Kiểu Dữ Liệu | Nullable | Mô Tả |
|-----|--------|-------------|----------|-------|
| 1 | `Id` | FixedString(16) | ❌ | ID duy nhất của chính sách (PK) |
| 2 | `Code` | String | ❌ | Mã chính sách (126 giá trị duy nhất) |
| 3 | `Description` | String | ❌ | Mô tả chi tiết (181 giá trị duy nhất) |
| 4 | `IsSystemDefault` | Nullable(Int8) | ✅ | Cờ hệ thống mặc định (100% = 0) |
| 5 | `CreatedAt` | DateTime64(3) | ❌ | Thời gian tạo bản ghi |
| 6 | `CreatedBy` | FixedString(16) | ❌ | ID user tạo (28 user) |
| 7 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | Thời gian sửa cuối (7.9% NULL) |
| 8 | `ModifiedBy` | Nullable(FixedString(16)) | ✅ | ID user sửa cuối (93.9% NULL) |
| 9 | `PropertyId` | Nullable(FixedString(16)) | ✅ | ID khách sạn (26 property, 7.4% NULL) |
| 10 | `OrganizationId` | Nullable(FixedString(16)) | ✅ | ID tổ chức (98.5% NULL) |
| 11 | `Seq` | Int32 | ❌ | Thứ tự hiển thị (18 giá trị duy nhất) |
| 12 | `IsDeleted` | Int8 | ❌ | Cờ xóa logic (0: active, 1: deleted) |

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê tổng quan
- **Tổng số bản ghi**: 1,124
- **Bản ghi active** (IsDeleted=0): 1,010 (89.9%)
- **Bản ghi đã xóa** (IsDeleted=1): 114 (10.1%)
- **System default**: 0 bản ghi (100% IsSystemDefault = 0)
- **Số Code duy nhất**: 126
- **Số Description duy nhất**: 181
- **Số Property**: 26

### Chất lượng dữ liệu
| Trường | % NULL | Đánh giá |
|--------|--------|----------|
| Id, Code, Description | 0% | ✅ Tốt |
| CreatedAt, CreatedBy | 0% | ✅ Tốt |
| Seq, IsDeleted | 0% | ✅ Tốt |
| IsSystemDefault | 0% | ✅ Tốt (100% = 0) |
| ModifiedAt | 7.9% | ✅ Tốt |
| PropertyId | 7.4% | ✅ Tốt |
| ModifiedBy | 93.9% | ❌ Hầu như không có |
| OrganizationId | 98.5% | ❌ Hầu như không có |

### Phân bố Seq (thứ tự hiển thị)
- 18 giá trị duy nhất cho thấy có ~18 nhóm chính sách được sắp xếp theo thứ tự

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `CreatedBy`, `ModifiedBy` | ID người dùng | Internal use only |
| **Business** | `Code`, `Description` | Logic nghiệp vụ | Internal use only |
| **Business** | `PropertyId` | Định danh property | Access control |
| **Revenue** | Chính sách hủy | Ảnh hưởng doanh thu | Confidential |

---

## 💡 Giá Trị Điển Hình

### IsSystemDefault
| Giá trị | Số lượng | Tỷ lệ | Ý nghĩa |
|---------|----------|-------|---------|
| 0 | 1,124 | 100% | Không có system default |

### IsDeleted
| Giá trị | Số lượng | Tỷ lệ | Ý nghĩa |
|---------|----------|-------|---------|
| 0 | 1,010 | 89.9% | Active |
| 1 | 114 | 10.1% | Deleted |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
CancellationConfig (1) ──< Reservation (N)
   │
   └── Id (PK)

CancellationConfig (1) ──< RatePlan (N)
   │
   └── Id (FK)

User (1) ──< CancellationConfig (N) [CreatedBy/ModifiedBy]
   │
   └── FixedString(16) = User.Id

Property (1) ──< CancellationConfig (N) [PropertyId]
   │
   └── FixedString(16) = Property.Id
```

---

## 🛠️ Query Mẫu

### 1. Danh sách chính sách đang active

```sql
SELECT 
    Id,
    Code,
    Description,
    Seq
FROM vp_prod_ops_front_office.CancellationConfig
WHERE IsDeleted = 0
ORDER BY Seq;
```

### 2. Đếm theo Property

```sql
SELECT 
    PropertyId,
    count() as total_policies,
    sumIf(1, IsDeleted = 0) as active_policies
FROM vp_prod_ops_front_office.CancellationConfig
WHERE PropertyId IS NOT NULL
GROUP BY PropertyId
ORDER BY total_policies DESC;
```

### 3. Chính sách được tạo nhiều nhất theo user

```sql
SELECT 
    CreatedBy,
    count() as policies_created
FROM vp_prod_ops_front_office.CancellationConfig
GROUP BY CreatedBy
ORDER BY policies_created DESC
LIMIT 10;
```

### 4. Thống kê theo tháng tạo

```sql
SELECT 
    toStartOfMonth(CreatedAt) as month,
    count() as policies_created,
    sumIf(1, IsDeleted = 0) as active_policies
FROM vp_prod_ops_front_office.CancellationConfig
GROUP BY month
ORDER BY month DESC
LIMIT 12;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Revenue Impact**: Chính sách hủy ảnh hưởng trực tiếp đến doanh thu và cancellation rate
2. **Multi-tenancy**: Hỗ trợ Property-level config (26 property)
3. **Soft Delete**: Sử dụng IsDeleted flag
4. **Audit Trail**: Có CreatedAt/CreatedBy và ModifiedAt/ModifiedBy
5. **Data Quality**: ModifiedBy và OrganizationId có tỷ lệ NULL rất cao (>93%)
6. **No System Default**: 100% là custom config, không có system default
7. **Performance**: Index trường `PropertyId`, `IsDeleted`, `Seq`

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production data (1,124 records analyzed)*
