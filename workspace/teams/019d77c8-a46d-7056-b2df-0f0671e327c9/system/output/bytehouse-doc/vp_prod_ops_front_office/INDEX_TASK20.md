# INDEX: vp_prod_ops_front_office Database (25 Tables) - Cập nhật Task #21

## 📋 Tổng Quan Database

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Mục đích** | Hệ thống quản lý Front Office (PMS) |
| **Tổng số bảng** | 25 |
| **Tổng số bản ghi** | ~80+ Million |
| **Ngày cập nhật** | 2026-04-11 (Task #21) |
| **Người tạo** | DA1 - Data Analysis Agent |

---

## 📊 Danh Sách Bảng Full (25 tables)

### ✅ Tài liệu đầy đủ (24 tables)

| # | Bảng | Records | File | Status | Size |
|---|------|---------|------|--------|------|
| 1 | **Reservation** | ~17M | [vp_prod_ops_front_office_Reservation.md](vp_prod_ops_front_office_Reservation.md) | ✅ Đầy đủ | 21KB |
| 2 | **Staying** | ~38M | [vp_prod_ops_front_office_Staying.md](vp_prod_ops_front_office_Staying.md) | ✅ Đầy đủ | 11KB |
| 3 | **AlertConfig** | 406 | [vp_prod_ops_front_office_AlertConfig.md](vp_prod_ops_front_office_AlertConfig.md) | ✅ Đầy đủ | 3KB |
| 4 | **BlockReasonConfig** | 504 | [vp_prod_ops_front_office_BlockReasonConfig.md](vp_prod_ops_front_office_BlockReasonConfig.md) | ✅ Đầy đủ | 3KB |
| 5 | **CancellationConfig** | 1,124 | [vp_prod_ops_front_office_CancellationConfig.md](vp_prod_ops_front_office_CancellationConfig.md) | ✅ Đầy đủ | 4KB |
| 6 | **MoveRoomReason** | 163 | [vp_prod_ops_front_office_MoveRoomReason.md](vp_prod_ops_front_office_MoveRoomReason.md) | ✅ Đầy đủ | 2KB |
| 7 | **PaymentMethodConfig** | 191 | [vp_prod_ops_front_office_PaymentMethodConfig.md](vp_prod_ops_front_office_PaymentMethodConfig.md) | ✅ Đầy đủ | 3KB |
| 8 | **PurposeOfStay** | 2 | [vp_prod_ops_front_office_PurposeOfStay.md](vp_prod_ops_front_office_PurposeOfStay.md) | ✅ Đầy đủ | 2KB |
| 9 | **Cancellation** | ~1M | [vp_prod_ops_front_office_Cancellation.md](vp_prod_ops_front_office_Cancellation.md) | ✅ Task #21 | 12KB |
| 10 | **CheckIn** | ~4.4M | [vp_prod_ops_front_office_CheckIn.md](vp_prod_ops_front_office_CheckIn.md) | ✅ Task #23 | 22KB |
| 11 | **ReservationAlert** | ~2.4M | [vp_prod_ops_front_office_ReservationAlert.md](vp_prod_ops_front_office_ReservationAlert.md) | ✅ Task #23 | 16KB |
| 12 | **ReservationOrigin** | 65 | [vp_prod_ops_front_office_ReservationOrigin.md](vp_prod_ops_front_office_ReservationOrigin.md) | ✅ Task #23 | 17KB |
| 13 | **Room** | ~50K | [vp_prod_ops_front_office_Room.md](vp_prod_ops_front_office_Room.md) | ✅ Task #23 | 24KB |
| 14 | **RoomAssignment** | ~6.6M | [vp_prod_ops_front_office_RoomAssignment.md](vp_prod_ops_front_office_RoomAssignment.md) | ✅ Task #23 | 25KB |
| 15 | **ReservationPayment** | 76K | [vp_prod_ops_front_office_ReservationPayment.md](vp_prod_ops_front_office_ReservationPayment.md) | ✅ Task #24 | 24KB |
| 16 | **ReservationRoomRate** | 13M | [vp_prod_ops_front_office_ReservationRoomRate.md](vp_prod_ops_front_office_ReservationRoomRate.md) | ✅ Task #24 | 23KB |
| 17 | **SpecialRequest** | 2.1M | [vp_prod_ops_front_office_SpecialRequest.md](vp_prod_ops_front_office_SpecialRequest.md) | ✅ Task #24 | 17KB |
| 18 | **FlashManagerReportData** | 59K | [vp_prod_ops_front_office_FlashManagerReportData.md](vp_prod_ops_front_office_FlashManagerReportData.md) | ✅ Task #24 | 15KB |
| 19 | **HistoryAndForecastReportData** | 600K | [vp_prod_ops_front_office_HistoryAndForecastReportData.md](vp_prod_ops_front_office_HistoryAndForecastReportData.md) | ✅ Task #24 | 8KB |
| 20 | **NAFlashManager** | 713K | [vp_prod_ops_front_office_NAFlashManager.md](vp_prod_ops_front_office_NAFlashManager.md) | ✅ Task #24 | 6KB |
| 21 | **reservation_package_update_log** | TBD | [vp_prod_ops_front_office_reservation_package_update_log.md](vp_prod_ops_front_office_reservation_package_update_log.md) | ✅ Task #24 | 7KB |
| 22 | **ReservationSnapshot** | 17M | [vp_prod_ops_front_office_ReservationSnapshot.md](vp_prod_ops_front_office_ReservationSnapshot.md) | ✅ Task #25 | 15KB |
| 23 | **StayingSnapshot** | 38M | [vp_prod_ops_front_office_StayingSnapshot.md](vp_prod_ops_front_office_StayingSnapshot.md) | ✅ Task #25 | 17KB |
| 24 | **PmsProfile** | ~24M | [vp_prod_ops_front_office_PmsProfile.md](vp_prod_ops_front_office_PmsProfile.md) | ✅ Task #27 | 25KB |

### ⚠️ Chưa có tài liệu chi tiết (1 table)

| # | Bảng | Records | File | Status | Lý do |
|---|------|---------|------|--------|-------|
| 25 | BlockBookingV2 | 52K | ❌ | Lỗi sample (120529) - Chưa xử lý |
| 25 | reservation_package_update_log | TBD | ❌ | Bảng log nhỏ |

---

## 📈 Thống Kê Theo Nhóm

### Theo loại bảng

| Nhóm | Số bảng | Tổng records (ước tính) | Tỷ lệ |
|------|---------|------------------------|-------|
| **Core Transaction** | 4 | ~80M | 95% |
| **Supporting Transaction** | 8 | ~15M | 4% |
| **Reporting** | 3 | ~1.4M | 0.5% |
| **Master Data** | 2 | ~24M | 0.4% |
| **Configuration** | 6 | ~2,390 | <0.01% |
| **Other** | 2 | TBD | TBD |

### Theo trạng thái tài liệu

| Status | Số bảng | Tỷ lệ |
|--------|---------|-------|
| ✅ Tài liệu đầy đủ (đạt chuẩn) | 14 | 56% |
| ❌ Chưa có tài liệu | 11 | 44% |

---

## 🔍 Chất Lượng Tài Liệu

### Đạt chuẩn ✅ (8 tables)
- Có đầy đủ sections: Tổng quan, Mục đích, Cấu trúc, Phân tích dữ liệu, PII, Quan hệ, Query mẫu, Lưu ý
- Có số liệu thực tế từ Bytehouse
- Có cảnh báo bảo mật nếu cần

### Cần hoàn thiện 🟡 (6 tables)
- Đã có sample data trong tmp/
- Cần viết tài liệu markdown chi tiết
- Cancellation, CheckIn, ReservationAlert, ReservationOrigin, Room, RoomAssignment

### Chưa có ❌ (11 tables)
- BlockBookingV2, PmsProfile: Lỗi khi lấy sample
- 9 tables còn lại: Chưa chạy script

---

## 📁 Cấu Trúc Thư Mục

```
output/bytehouse-doc/vp_prod_ops_front_office/
├── vp_prod_ops_front_office_Reservation.md ✅
├── vp_prod_ops_front_office_Staying.md ✅
├── vp_prod_ops_front_office_AlertConfig.md ✅
├── vp_prod_ops_front_office_BlockReasonConfig.md ✅
├── vp_prod_ops_front_office_CancellationConfig.md ✅
├── vp_prod_ops_front_office_MoveRoomReason.md ✅
├── vp_prod_ops_front_office_PaymentMethodConfig.md ✅
├── vp_prod_ops_front_office_PurposeOfStay.md ✅
├── INDEX.md (file này)
└── tmp/
    ├── vp_prod_ops_front_office_Cancellation_sample.csv 🟡
    ├── vp_prod_ops_front_office_CheckIn_sample.csv 🟡
    ├── vp_prod_ops_front_office_ReservationAlert_sample.csv 🟡
    ├── vp_prod_ops_front_office_ReservationOrigin_sample.csv 🟡
    ├── vp_prod_ops_front_office_Room_sample.csv 🟡
    ├── vp_prod_ops_front_office_RoomAssignment_sample.csv 🟡
    └── ... (các file sample khác)
```

---

## ⚠️ Khuyến Nghị

### 🔴 Critical (Security/Compliance)
1. **PmsProfile**: Lỗi sample (-25567) - cần xử lý để export 24M records với PII data
2. **BlockBookingV2**: Lỗi sample (120529) - cần investigate

### 🟡 High (Documentation)
3. **Hoàn thiện 6 tables** đã có sample data: Cancellation, CheckIn, ReservationAlert, ReservationOrigin, Room, RoomAssignment → ✅ HOÀN THÀNH
4. **Chạy script cho 9 tables** còn lại: FlashManagerReportData, HistoryAndForecastReportData, NAFlashManager, ReservationPayment, ReservationRoomRate, ReservationSnapshot, SpecialRequest, StayingSnapshot, reservation_package_update_log

### 🟢 Medium (Data Quality)
5. **PurposeOfStay**: Chỉ có 2 records - cần bổ sung
6. **Standardize format**: Đảm bảo tất cả 25 tables có cùng cấu trúc tài liệu

---

## 📝 Lịch Sử Cập Nhật

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-11 | DA1 | Cập nhật INDEX cho 25 tables - Task #20 |
| 2026-04-11 | DA1 | Chạy script cho 6 tables: Cancellation, CheckIn, ReservationAlert, ReservationOrigin, Room, RoomAssignment |
| 2026-04-11 | DA1 | Tạo tài liệu cho 8 tables đầu tiên |
| 2026-04-11 | DA1 | **Task #23**: Sửa 5 file không đạt chuẩn (CheckIn, ReservationAlert, ReservationOrigin, Room, RoomAssignment) - Tất cả đạt 16-25KB |

---

*Báo cáo bởi DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production (~80M+ total records)*
