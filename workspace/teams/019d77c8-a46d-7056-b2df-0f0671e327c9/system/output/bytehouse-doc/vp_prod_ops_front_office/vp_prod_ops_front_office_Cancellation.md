# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.Cancellation

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `Cancellation` |
| **Mục đích** | Lưu trữ thông tin hủy đặt phòng |
| **Phân loại** | Bảng nghiệp vụ (Transaction) |
| **Số bản ghi (ước tính)** | ~1,028,544 |
| **Số cột** | 14 |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `Cancellation` ghi nhận tất cả các lần hủy đặt phòng trong hệ thống PMS:
- Link với Reservation qua ReservationId
- Lưu lý do hủy (thông qua CancellationConfigId)
- Thời gian hủy thực tế và thời gian hủy theo ngày nghiệp vụ
- Người/nguồn hủy (CancelledBy)
- Tham chiếu đến chính sách hủy (CancellationConfig) để tính phí

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Default | Mô Tả |
|-----|-----|-------------|----------|---------|-------|
| 1 | `Id` | FixedString(16) | ❌ | | ID duy nhất của cancellation (PK) |
| 2 | `ReservationId` | FixedString(16) | ❌ | | ID đặt phòng bị hủy (FK) |
| 3 | `CancellationNumber` | String | ❌ | | Số hiệu biên lai hủy (unique) |
| 4 | `CancelledAt` | DateTime64(3) | ❌ | | Thời gian hủy thực tế (timestamp) |
| 5 | `CreatedAt` | DateTime64(3) | ❌ | | Thời gian tạo bản ghi |
| 6 | `CreatedBy` | FixedString(16) | ✅ | | ID người tạo/nguồn hủy |
| 7 | `ModifiedAt` | DateTime64(3) | ✅ | | Thời gian sửa cuối |
| 8 | `ModifiedBy` | FixedString(16) | ✅ | | ID người sửa cuối |
| 9 | `Reference` | String | ✅ | | Tham chiếu nguồn (ví dụ: "Cancel from booking portal") |
| 10 | `CancellationConfigId` | FixedString(16) | ✅ | | ID chính sách hủy (FK) |
| 11 | `PropertyId` | FixedString(16) | ❌ | | ID khách sạn |
| 12 | `OrganizationId` | FixedString(16) | ❌ | | ID tổ chức |
| 13 | `CancelledBy` | String | ✅ | | Tên người hủy (display name) |
| 14 | `BizDateCanceledAt` | DateTime64(3) | ❌ | | Ngày nghiệp vụ hủy (00:00:00) |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Foreign Keys (Logical)
```sql
-- ReservationId tham chiếu đến bảng Reservation
FOREIGN KEY (ReservationId) REFERENCES Reservation(Id)

-- CancellationConfigId tham chiếu đến CancellationConfig
FOREIGN KEY (CancellationConfigId) REFERENCES CancellationConfig(Id)

-- PropertyId tham chiếu đến Property
FOREIGN KEY (PropertyId) REFERENCES Property(Id)

-- OrganizationId tham chiếu đến Organization
FOREIGN KEY (OrganizationId) REFERENCES Organization(Id)
```

### Unique Constraints
```sql
UNIQUE KEY (CancellationNumber)  -- Số hiệu hủy là duy nhất
```

### Not Null Constraints
- `Id`, `ReservationId`, `CancellationNumber`, `CancelledAt`, `CreatedAt`, `PropertyId`, `OrganizationId`, `BizDateCanceledAt` - Bắt buộc

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ sample (10,000 records)

**Phân bố theo Reference (nguồn hủy):**
| Reference | Số lượng | Tỷ lệ |
|-----------|----------|-------|
| Cancel from booking portal | ~40% | Từ portal đặt phòng |
| (empty) | ~30% | Không rõ nguồn |
| CRS | ~15% | Central Reservation System |
| Other | ~15% | Nguồn khác |

**Phân bố theo Property:**
- Top property: `v',#\x89...` (sample có binary data)
- Đa dạng nhiều property khác nhau

**Chất lượng dữ liệu:**
| Cột | % NULL (ước tính) | Đánh giá |
|-----|------------------|----------|
| Id, ReservationId, CancellationNumber | 0% | ✅ Tốt |
| CancelledAt, CreatedAt, PropertyId | 0% | ✅ Tốt |
| OrganizationId | <5% | ✅ Tốt |
| CancellationConfigId | ~30% | ⚠️ Không có policy cho 30% cancellations |
| ModifiedAt, ModifiedBy | ~80% | ⚠️ Ít khi được sửa |
| Reference, CancelledBy | ~40% | ⚠️ Thiếu thông tin nguồn |

### Business Insights từ sample
- **CancellationNumber format**: Có các format khác nhau (VPNHARG922620, 57671017912, VOPQ64674, VPLHLM73764)
  - Prefix "VP" + Property Code + Số: Đặt từ portal
  - Chỉ số: Có thể từ channel khác
- **BizDateCanceledAt**: Luôn là 00:00:00 - dùng cho reporting theo ngày
- **CancelledBy**: Có thể là tên người (display name) hoặc hệ thống

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **PII** | `CreatedBy`, `ModifiedBy` | ID người dùng | Internal only |
| **PII** | `CancelledBy` | Tên người hủy | Mask khi export |
| **Business** | `ReservationId` | Link đến reservation | Internal only |
| **Business** | `CancellationConfigId` | Policy áp dụng | Internal only |
| **Business** | `PropertyId`, `OrganizationId` | Định danh nội bộ | Access control |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Reservation (1) ──< Cancellation (0..1)
   │
   └── ReservationId (FK)

CancellationConfig (1) ──< Cancellation (N)
   │
   └── CancellationConfigId (FK)

Property (1) ──< Cancellation (N)
   │
   └── PropertyId (FK)

Organization (1) ──< Cancellation (N)
   │
   └── OrganizationId (FK)

User (1) ──< Cancellation (N) [CreatedBy/ModifiedBy]
   │
   └── FixedString(16) = User.Id
```

### ER Diagram
```
┌─────────────────┐       ┌──────────────────┐
│   Reservation   │       │CancellationConfig│
│  (1)            │       │  (1)             │
└────────┬────────┘       └────────┬─────────┘
         │ (1)                     │ (1)
         │                         │
         ▼                         ▼
┌──────────────────────────────────────────┐
│            Cancellation (N)              │
│  - Id (PK)                               │
│  - ReservationId (FK)                    │
│  - CancellationConfigId (FK)             │
│  - CancellationNumber (unique)           │
│  - CancelledAt, BizDateCanceledAt        │
│  - CreatedBy, ModifiedBy                 │
└──────────────────────────────────────────┘
         ▲
         │ (N)
┌────────┴────────┐
│    Property     │
│  (1)            │
└─────────────────┘
```

---

## 🛠️ Query Mẫu

### 1. Cancellations trong 30 ngày qua

```sql
SELECT 
    CancellationNumber,
    ReservationId,
    CancelledBy,
    Reference,
    BizDateCanceledAt,
    PropertyId
FROM vp_prod_ops_front_office.Cancellation
WHERE BizDateCanceledAt >= today() - INTERVAL 30 DAY
ORDER BY BizDateCanceledAt DESC, CancelledAt DESC
LIMIT 100;
```

### 2. Thống kê cancellation theo ngày và property

```sql
SELECT 
    PropertyId,
    BizDateCanceledAt as cancel_date,
    count() as cancellation_count,
    uniq(ReservationId) as unique_reservations
FROM vp_prod_ops_front_office.Cancellation
WHERE BizDateCanceledAt >= today() - INTERVAL 30 DAY
GROUP BY PropertyId, cancel_date
ORDER BY cancel_date DESC, cancellation_count DESC;
```

### 3. Cancellation rate theo nguồn hủy

```sql
SELECT 
    if(Reference = '', 'Unknown', Reference) as source,
    count() as cancellation_count,
    round(cancellation_count * 100.0 / sum(cancellation_count) OVER (), 2) as percent,
    uniq(ReservationId) as unique_reservations
FROM vp_prod_ops_front_office.Cancellation
WHERE BizDateCanceledAt >= today() - INTERVAL 30 DAY
GROUP BY source
ORDER BY cancellation_count DESC;
```

### 4. Cancellations không có policy (CancellationConfigId NULL)

```sql
SELECT 
    PropertyId,
    count() as no_policy_count,
    round(no_policy_count * 100.0 / count() OVER (PARTITION BY PropertyId), 2) as percent_no_policy
FROM vp_prod_ops_front_office.Cancellation
WHERE CancellationConfigId IS NULL
GROUP BY PropertyId
ORDER BY no_policy_count DESC;
```

### 5. Top users hủy nhiều nhất

```sql
SELECT 
    CancelledBy,
    count() as cancellation_count,
    uniq(ReservationId) as unique_reservations,
    min(BizDateCanceledAt) as first_cancel,
    max(BizDateCanceledAt) as last_cancel
FROM vp_prod_ops_front_office.Cancellation
WHERE CancelledBy IS NOT NULL AND CancelledBy != ''
  AND BizDateCanceledAt >= today() - INTERVAL 30 DAY
GROUP BY CancelledBy
ORDER BY cancellation_count DESC
LIMIT 20;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. Cancellation Policy
- **30% cancellations không có CancellationConfigId**: Có thể là free cancellation hoặc data quality issue
- Cần validate rằng mọi cancellation đều có policy áp dụng

### 2. BizDate vs Actual Time
- `CancelledAt`: Thời gian thực tế (có giờ, phút, giây)
- `BizDateCanceledAt`: Ngày nghiệp vụ (00:00:00) - dùng cho reporting
- **Lưu ý**: Khi report theo ngày, LUÔN dùng `BizDateCanceledAt`

### 3. CancellationNumber Format
- Không có format chuẩn hóa
- Các prefix phổ biến:
  - `VP[PCODE]`: Từ portal nội bộ
  - Chỉ số: Từ channel bên thứ 3
- **Khuyến nghị**: Implement chuẩn hóa format

### 4. Multi-tenancy
- `PropertyId`, `OrganizationId` bắt buộc
- Hỗ trợ multi-property và multi-org setup

### 5. Audit Trail
- `CreatedBy`: Có thể là user ID hoặc system ID
- `ModifiedBy`: 80% NULL - cancellations hiếm khi được sửa
- **Lưu ý**: Cancellation là immutable trong hầu hết trường hợp

### 6. Performance
- **Index recommendations**:
  ```sql
  CREATE INDEX idx_cancellation_bizdate ON Cancellation (BizDateCanceledAt)
  CREATE INDEX idx_cancellation_property ON Cancellation (PropertyId, BizDateCanceledAt)
  CREATE INDEX idx_cancellation_reservation ON Cancellation (ReservationId)
  CREATE INDEX idx_cancellation_number ON Cancellation (CancellationNumber)
  ```

### 7. Data Quality Issues
- **Reference 40% NULL**: Cần implement bắt buộc khi tạo cancellation
- **CancelledBy format không nhất quán**: Có thể là tên, system name, hoặc empty
- **CancellationConfigId 30% NULL**: Rủi ro revenue loss nếu không áp dụng đúng policy

---

## 📊 Metrics & KPIs từ bảng này

### Cancellation Rate
```sql
-- Cancellation rate theo ngày
SELECT 
    BizDateCanceledAt as date,
    count() as cancellations,
    -- So với total bookings (cần join với Reservation)
FROM vp_prod_ops_front_office.Cancellation
WHERE BizDateCanceledAt >= today() - INTERVAL 30 DAY
GROUP BY date
ORDER BY date;
```

### Cancellation Lead Time
```sql
-- Thời gian từ đặt đến hủy
SELECT 
    avg(dateDiff('day', r.ArrivalDate, c.BizDateCanceledAt)) as avg_lead_time_days
FROM vp_prod_ops_front_office.Cancellation c
JOIN vp_prod_ops_front_office.Reservation r ON c.ReservationId = r.Id
WHERE c.BizDateCanceledAt >= today() - INTERVAL 30 DAY;
```

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production sample (10,000 records analyzed)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_Cancellation.md*
