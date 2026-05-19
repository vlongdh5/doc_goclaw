# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.Staying

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `Staying` |
| **Mục đích** | Lưu trữ thông tin lưu trú thực tế của khách tại khách sạn |
| **Phân loại** | Bảng nghiệp vụ Front Office (PMS) |
| **Cập nhật** | Real-time/Near real-time |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `Staying` ghi nhận thông tin **lưu trú thực tế** (actual stay) của khách, khác với bảng Reservation (đặt phòng). Đây là bảng quan trọng cho:

- **Check-in/Check-out tracking**: Theo dõi trạng thái lưu trú hiện tại
- **Room occupancy**: Tính toán tỷ lệ lấp đầy phòng thực tế
- **Guest history**: Lịch sử lưu trú để phân tích hành vi khách
- **Revenue recognition**: Doanh thu ghi nhận khi khách đã check-in
- **Operational reporting**: Báo cáo vận hành hàng ngày

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 41  
**Tổng số bản ghi:** 12,026,409

| # | Trường | Kiểu Dữ Liệu | Null | Key | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-----|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | PK | ID duy nhất của bản ghi lưu trú | ❌ |
| 2 | `Code` | Nullable(String) | ✅ | | Mã lưu trú (ví dụ: VPLNTR5877835-1) | ❌ |
| 3 | `Seq` | Nullable(Int32) | ✅ | | Số thứ tự của stay trong reservation | ❌ |
| 4 | `Status` | String | ❌ | | Trạng thái lưu trú hiện tại | ❌ |
| 5 | `PrevStatus` | Nullable(String) | ✅ | | Trạng thái trước đó | ❌ |
| 6 | `PlanArrivalDate` | Date | ❌ | | Ngày đến dự kiến | ❌ |
| 7 | `PlanDepartureDate` | Date | ❌ | | Ngày đi dự kiến | ❌ |
| 8 | `CheckinAt` | Nullable(DateTime64(3)) | ✅ | | Thời điểm check-in thực tế | ❌ |
| 9 | `CheckoutAt` | Nullable(DateTime64(3)) | ✅ | | Thời điểm check-out thực tế | ❌ |
| 10 | `OriginFromDate` | Date | ❌ | | Ngày gốc từ (ban đầu) | ❌ |
| 11 | `OriginToDate` | Date | ❌ | | Ngày gốc đến (ban đầu) | ❌ |
| 12 | `Eta` | Nullable(String) | ✅ | | Giờ đến dự kiến (Estimated Time of Arrival) | ❌ |
| 13 | `Etd` | Nullable(String) | ✅ | | Giờ đi dự kiến (Estimated Time of Departure) | ❌ |
| 14 | `CreatedAt` | DateTime64(3) | ❌ | | Thời gian tạo bản ghi | ❌ |
| 15 | `CreatedBy` | FixedString(16) | ❌ | | ID người/nhóm tạo bản ghi | ❌ |
| 16 | `ModifiedAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian sửa cuối | ❌ |
| 17 | `ModifiedBy` | Nullable(FixedString(16)) | ✅ | | ID người/nhóm sửa cuối | ❌ |
| 18 | `PropertyId` | FixedString(16) | ❌ | FK | ID khách sạn/bất động sản | ❌ |
| 19 | `OrganizationId` | Nullable(FixedString(16)) | ✅ | | ID tổ chức/công ty | ❌ |
| 20 | `FromDate` | Nullable(Date32) | ✅ | | Ngày bắt đầu (có thể khác PlanArrivalDate) | ❌ |
| 21 | `ToDate` | Nullable(Date32) | ✅ | | Ngày kết thúc (có thể khác PlanDepartureDate) | ❌ |
| 22 | `RoomAssignmentId` | Nullable(FixedString(16)) | ✅ | FK | ID phân công phòng | ❌ |
| 23 | `CheckInId` | Nullable(FixedString(16)) | ✅ | FK | ID bản ghi check-in | ❌ |
| 24 | `CustomerId` | Nullable(String) | ✅ | | ID khách hàng (dạng UUID string) | ⚠️ PII |
| 25 | `ProfileId` | FixedString(16) | ❌ | FK | ID hồ sơ khách trong PMS | ⚠️ PII |
| 26 | `ReservationId` | FixedString(16) | ❌ | FK | ID đặt phòng gốc | ❌ |
| 27 | `SourceCode` | Nullable(String) | ✅ | | Mã kênh đặt phòng (DR, OTA, etc.) | ❌ |
| 28 | `MarketCode` | Nullable(String) | ✅ | | Mã phân khúc thị trường | ❌ |
| 29 | `SysDateReinsateCheckoutAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian system khôi phục checkout | ❌ |
| 30 | `BizDateReinsateCheckoutAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian business date khôi phục checkout | ❌ |
| 31 | `SysDateReinstateCheckoutAt` | Nullable(DateTime64(3)) | ✅ | | (Trùng/alias) Thời gian system khôi phục checkout | ❌ |
| 32 | `BizDateReinstateCheckoutAt` | Nullable(DateTime64(3)) | ✅ | | (Trùng/alias) Thời gian business khôi phục checkout | ❌ |
| 33 | `SysDateReinstateNoShowAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian system đánh dấu NoShow | ❌ |
| 34 | `BizDateReinstateNoShowAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian business date đánh dấu NoShow | ❌ |
| 35 | `SysDateReinstateCancelAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian system khôi phục hủy | ❌ |
| 36 | `BizDateReinstateCancelAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian business date khôi phục hủy | ❌ |
| 37 | `SysDateCancelAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian system hủy | ❌ |
| 38 | `BizDateCancelAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian business date hủy | ❌ |
| 39 | `SysDateMarkNoShowAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian system đánh dấu NoShow | ❌ |
| 40 | `BizDateMarkNoShowAt` | Nullable(DateTime64(3)) | ✅ | | Thời gian business date đánh dấu NoShow | ❌ |
| 41 | `HealthDeclarationCode` | Nullable(String) | ✅ | | Mã khai báo y tế (COVID-19) | ⚠️ PII |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `CustomerId` | Định danh cá nhân (UUID) | Mask khi export, access control |
| **PII** | `ProfileId` | ID hồ sơ khách trong PMS | Internal use only |
| **PII** | `HealthDeclarationCode` | Thông tin sức khỏe | Special protection required |
| **Business** | `SourceCode`, `MarketCode` | Thông tin kinh doanh | Internal use only |
| **Audit** | `CreatedBy`, `ModifiedBy` | Audit trail | Internal use only |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 12,026,409 bản ghi

### Khoảng dữ liệu
| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| PlanArrivalDate | 2019-12-31 | 2027-12-27 |
| PlanDepartureDate | 2020-01-01 | 2028-01-01 |
| CheckinAt | 2020-02-23 00:00:00 | 2026-04-10 23:48:11 |

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| ReservationId | 0 | 0.00% | ✅ Tốt |
| Id | 0 | 0.00% | ✅ Tốt |
| ProfileId | 0 | 0.00% | ✅ Tốt |
| PropertyId | 0 | 0.00% | ✅ Tốt |
| PlanArrivalDate | 0 | 0.00% | ✅ Tốt |
| PlanDepartureDate | 0 | 0.00% | ✅ Tốt |
| Status | 0 | 0.00% | ✅ Tốt |
| CheckinAt | 1,803,257 | 14.99% | ⚠️ Expected (chưa check-in) |
| CheckoutAt | 1,853,974 | 15.42% | ⚠️ Expected (chưa checkout) |

**Nhận xét:** 
- Các trường khóa chính và khóa ngoại đều có dữ liệu đầy đủ (0% NULL)
- `CheckinAt` và `CheckoutAt` có ~15% NULL là hợp lý vì bao gồm cả reservation chưa đến và đã hủy

### Phân bố trạng thái

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| Checkout | 10,172,832 | 84.59% | Đã check-out |
| Canceled | 1,488,754 | 12.38% | Đã hủy |
| Reserved | 225,054 | 1.87% | Đặt trước, chưa đến |
| Noshow | 113,691 | 0.95% | Không đến |
| Inhouse | 26,036 | 0.22% | Đang lưu trú |
| Precheckin | 42 | 0.00% | Sắp check-in |

**Nhận xét:** 
- 84.59% đã checkout - dữ liệu lịch sử chiếm đa số
- 0.22% đang lưu trú (Inhouse) - ~26k stay hiện tại
- 12.38% hủy - tỷ lệ hủy khá cao, cần phân tích sâu

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Reservation (1) ──< Staying (N)
   │
   └── ReservationId (FK)

PmsProfile (1) ──< Staying (N)
   │
   └── ProfileId (FK)

Property (1) ──< Staying (N)
   │
   └── PropertyId (FK)

RoomAssignment (1) ──< Staying (N)
   │
   └── RoomAssignmentId (FK)

CheckIn (1) ──< Staying (N)
   │
   └── CheckInId (FK)
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo Bản Ghi

1. **Pre-arrival**: Bản ghi được tạo từ Reservation trước ngày `PlanArrivalDate`
2. **Check-in**: Cập nhật `CheckinAt`, `Status = 'Inhouse'`
3. **During stay**: Cập nhật thông tin nếu có thay đổi (room change, extension)
4. **Check-out**: Cập nhật `CheckoutAt`, `Status = 'Checkout'`

### Trạng Thái Lưu Trú

| Status | Mô tả |
|--------|-------|
| `Reserved` | Đặt trước, chưa check-in |
| `Precheckin` | Đã làm thủ tục trước, chờ đến |
| `Inhouse` | Đang lưu trú |
| `Checkout` | Đã check-out |
| `Noshow` | Không đến, không hủy |
| `Canceled` | Hủy trước khi check-in |

### Trường Audit Trail

Các trường `*At` và `*By` ghi nhận lịch sử thay đổi trạng thái:
- `SysDate*`: Theo giờ hệ thống
- `BizDate*`: Theo ngày nghiệp vụ (business date)
- `Reinstate`: Khôi phục trạng thái (undo)
- `Cancel`: Hủy
- `NoShow`: Đánh dấu không đến

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách khách đang lưu trú (Inhouse)

```sql
SELECT 
    Id,
    Code,
    ProfileId,
    PropertyId,
    PlanArrivalDate,
    PlanDepartureDate,
    CheckinAt
FROM vp_prod_ops_front_office.Staying
WHERE Status = 'Inhouse'
ORDER BY CheckinAt DESC;
```

### 2. Số khách check-in hôm nay

```sql
SELECT count() 
FROM vp_prod_ops_front_office.Staying
WHERE toDate(CheckinAt) = today();
```

### 3. Tỷ lệ hủy theo tháng

```sql
SELECT 
    toStartOfMonth(PlanArrivalDate) as month,
    countIf(Status = 'Canceled') as canceled,
    count() as total,
    canceled * 100.0 / total as cancel_rate
FROM vp_prod_ops_front_office.Staying
WHERE PlanArrivalDate >= '2025-01-01'
GROUP BY month
ORDER BY month;
```

### 4. Số đêm lưu trú trung bình

```sql
SELECT 
    avg(dateDiff('day', PlanArrivalDate, PlanDepartureDate)) as avg_nights,
    median(dateDiff('day', PlanArrivalDate, PlanDepartureDate)) as median_nights
FROM vp_prod_ops_front_office.Staying
WHERE Status IN ('Checkout', 'Inhouse')
  AND PlanDepartureDate > PlanArrivalDate;
```

### 5. Top 10 kênh đặt phòng

```sql
SELECT 
    SourceCode,
    count() as cnt,
    countIf(Status = 'Canceled') * 100.0 / count() as cancel_rate
FROM vp_prod_ops_front_office.Staying
WHERE PlanArrivalDate >= '2025-01-01'
GROUP BY SourceCode
ORDER BY cnt DESC
LIMIT 10;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Access Control**: Bảng chứa PII (`CustomerId`, `ProfileId`, `HealthDeclarationCode`) - chỉ cấp quyền cho user cần thiết
2. **Data Retention**: Dữ liệu từ 2019-2028, nên archive dữ liệu cũ > 5 năm
3. **Performance**: 
   - Index các trường `PlanArrivalDate`, `Status`, `PropertyId`, `ProfileId`
   - Partition theo `PlanArrivalDate` (year/month) để query nhanh hơn
4. **Data Quality**: 
   - 15% NULL ở `CheckinAt`/`CheckoutAt` là bình thường
   - Kiểm tra `Status` trước khi join với bảng khác
5. **Business Date vs System Date**: Các trường `BizDate*` và `SysDate*` có thể khác nhau - sử dụng đúng ngữ cảnh

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-10 | DA1 | Tạo khung tài liệu ban đầu |
| 2026-04-10 | DA1 | Cập nhật cấu trúc bảng thực tế từ Bytehouse |
| 2026-04-10 | DA1 | Bổ sung phân tích metrics: 12M bản ghi, 41 trường, 6 trạng thái |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-10*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_ops_front_office.Staying*
