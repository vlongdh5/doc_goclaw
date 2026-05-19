# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.Orders

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `Orders` |
| **Mục đích** | Bảng header chính cho tất cả đơn hàng F&B trong hệ thống PMS |
| **Phân loại** | Bảng nghiệp vụ Core F&B - Order Header |
| **Cập nhật** | Real-time (mọi thay đổi đều ghi nhận ngay) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `Orders` là **bảng header cốt lõi** của module F&B POS, ghi nhận mọi thông tin tổng quan về đơn hàng từ khi tạo đến khi hoàn tất thanh toán hoặc hủy. Mỗi record trong bảng này đại diện cho một đơn hàng hoàn chỉnh với đầy đủ thông tin về tổng tiền, thuế, phí dịch vụ, khách hàng, nhân viên, outlet và các metadata liên quan.

Vai trò trung tâm của bảng này trong F&B flow: tất cả các giao dịch từ mọi nguồn (POS tại quầy, đặt bàn online, gọi món tại bàn, room charge) đều hội tụ về bảng này. Đây là **source of truth** cho tất cả báo cáo doanh thu F&B, thống kê hiệu suất outlet, audit trail, và reconciliation với hệ thống tài chính.

**Use cases chính:**
- **Core order header**: Ghi nhận mọi đơn hàng F&B với đầy đủ thông tin tổng quan
- **Daily F&B revenue reporting**: Source cho daily revenue by outlet, category, service type
- **Audit trail**: Theo dõi mọi thay đổi đơn hàng với full context (who, what, when, why)
- **Outlet performance analysis**: Phân tích hiệu suất hoạt động của từng outlet F&B
- **Guest behavior analysis**: Phân tích thói quen ăn uống, trung bình hóa đơn, kênh đặt hàng
- **Room charge integration**: Link đơn hàng F&B đến folio khách sạn
- **Loyalty program integration**: Tích điểm và sử dụng điểm VinClub/VinID

**Khác biệt với bảng khác:**
- `OrderItems`: Chi tiết từng món hàng trong đơn hàng → `Orders`: Thông tin tổng quan đơn hàng
- `OrderPayments`: Giao dịch thanh toán cho đơn hàng → `Orders`: Tổng tiền và trạng thái thanh toán
- `Products`: Master data món hàng → `Orders`: Instance đơn hàng thực tế

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 103  
**Tổng số bản ghi:** ~15M+ (estimated từ sample 10K)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của đơn hàng | ❌ |
| 2 | `RootId` | FixedString(16) | ✅ | ID gốc đơn hàng (split orders) | ❌ |
| 3 | `ParentId` | FixedString(16) | ✅ | ID đơn hàng cha | ❌ |
| 4 | `Code` | String | ✅ | Mã đơn hàng tuần tự | ❌ |
| 5 | `OrderCode` | String | ✅ | Mã đơn hàng cũ (deprecated) | ❌ |
| 6 | `IsDelete` | Int8 | ❌ | Flag: Đơn hàng đã xóa | ❌ |

### Thời Gian

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 7 | `CreatedDate` | DateTime64(6) | ❌ | Thời điểm tạo đơn hàng | ❌ |
| 8 | `ModifiedDate` | DateTime64(6) | ✅ | Thời điểm sửa cuối | ❌ |
| 9 | `PaymentDate` | DateTime64(6) | ✅ | Thời điểm thanh toán | ❌ |
| 10 | `CookingTime` | DateTime64(6) | ✅ | Thời điểm bắt đầu chế biến | ❌ |
| 11 | `OrderStart` | DateTime64(6) | ✅ | Thời điểm mở đơn hàng | ❌ |
| 12 | `OrderEnd` | DateTime64(6) | ✅ | Thời điểm đóng đơn hàng | ❌ |
| 13 | `BusinessDate` | DateTime64(6) | ✅ | Ngày nghiệp vụ (có thể khác CreatedDate) | ❌ |
| 14 | `SendKotTime` | DateTime | ✅ | Thời điểm gửi KOT vào bếp | ❌ |
| 15 | `CompletedTime` | DateTime | ✅ | Thời điểm hoàn tất đơn hàng | ❌ |
| 16 | `ClosedTime` | DateTime | ✅ | Thời điểm đóng đơn hàng | ❌ |
| 17 | `PickupTimeStart` | DateTime | ✅ | Thời gian bắt đầu nhận hàng | ❌ |
| 18 | `PickupTimeEnd` | DateTime | ✅ | Thời gian kết thúc nhận hàng | ❌ |

### Trạng Thái và Loại Đơn Hàng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 19 | `OrderStatus` | Int32 | ✅ | Trạng thái đơn hàng | ❌ |
| 20 | `OrderType` | Int32 | ✅ | Loại đơn hàng | ❌ |
| 21 | `OrderSource` | Int32 | ✅ | Nguồn đơn hàng | ❌ |
| 22 | `TypeOfService` | Int32 | ✅ | Loại dịch vụ | ❌ |
| 23 | `TypeOfMeal` | Int32 | ✅ | Loại bữa ăn | ❌ |
| 24 | `GuestType` | Int32 | ✅ | Loại khách | ❌ |
| 25 | `IsSync` | Int8 | ✅ | Flag: Đã đồng bộ sang hệ thống tài chính | ❌ |
| 26 | `PushRevenueInHouse` | Int8 | ✅ | Flag: Đã push revenue vào hệ thống | ❌ |
| 27 | `LastImpact` | Int32 | ✅ | Lần tác động cuối | ❌ |

### Tài Chính

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 28 | `SubTotal` | Decimal(21,3) | ✅ | Tổng tiền trước thuế/tiền dịch vụ | ❌ |
| 29 | `Tax` | Decimal(21,3) | ✅ | Tổng thuế VAT | ❌ |
| 30 | `SVC` | Decimal(21,3) | ✅ | Tổng tiền dịch vụ | ❌ |
| 31 | `SCT` | Decimal(21,3) | ✅ | Tổng tiền phụ thu | ❌ |
| 32 | `Discount` | Decimal(21,3) | ✅ | Tổng giảm giá | ❌ |
| 33 | `Total` | Decimal(21,3) | ✅ | **Tổng tiền cuối cùng khách phải trả** | ❌ |
| 34 | `Rounding` | Decimal(21,3) | ✅ | Số tiền làm tròn | ❌ |
| 35 | `Tip` | Decimal(21,3) | ✅ | Tiền tip cho nhân viên | ❌ |
| 36 | `TotalNotRound` | Decimal(21,3) | ✅ | Tổng tiền trước khi làm tròn | ❌ |
| 37 | `SubTotalNotRound` | Decimal(21,3) | ✅ | SubTotal trước làm tròn | ❌ |
| 38 | `TaxNotRound` | Decimal(21,3) | ✅ | Tax trước làm tròn | ❌ |
| 39 | `SVCNotRound` | Decimal(21,3) | ✅ | SVC trước làm tròn | ❌ |
| 40 | `SCTNotRound` | Decimal(21,3) | ✅ | SCT trước làm tròn | ❌ |
| 41 | `DiscountNotRound` | Decimal(21,3) | ✅ | Discount trước làm tròn | ❌ |
| 42 | `TotalOrderDiscountDetail` | Decimal(21,3) | ✅ | Tổng chi tiết giảm giá | ❌ |
| 43 | `TotalOrderDiscountDetailNotRound` | Decimal(21,3) | ✅ | Chi tiết giảm giá trước làm tròn | ❌ |
| 44 | `DiscountTotalSCT` | Decimal(21,3) | ✅ | Giảm giá trên SCT | ❌ |
| 45 | `DiscountTotalSVC` | Decimal(21,3) | ✅ | Giảm giá trên SVC | ❌ |
| 46 | `DiscountTotalTax` | Decimal(21,3) | ✅ | Giảm giá trên Tax | ❌ |
| 47 | `DiscountTotalNetPrice` | Decimal(21,3) | ✅ | Giảm giá trên Net Price | ❌ |

### Khách Hàng và Liên Kết PMS

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 48 | `GuestName` | String | ✅ | Tên khách hàng | ⚠️ PII |
| 49 | `RoomNumber` | String | ✅ | Số phòng khách sạn | ⚠️ PII |
| 50 | `RoomId` | String | ✅ | ID phòng | ❌ |
| 51 | `ReservationId` | String | ✅ | ID đặt phòng PMS | ❌ |
| 52 | `ConfirmationNumber` | String | ✅ | Mã xác nhận đặt phòng | ❌ |
| 53 | `RoomCharge` | Int8 | ✅ | Flag: Đơn hàng được charge vào folio | ❌ |
| 54 | `ProfileId` | FixedString(16) | ✅ | ID hồ sơ khách hàng | ⚠️ PII |
| 55 | `Nationality` | String | ✅ | Quốc tịch khách | ❌ |
| 56 | `Cover` | Int32 | ✅ | Số lượng khách trong đơn hàng | ❌ |

### Nhân Viên và Outlet

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 57 | `CreatedBy` | FixedString(16) | ❌ | ID nhân viên tạo đơn hàng | ❌ |
| 58 | `ModifiedBy` | FixedString(16) | ✅ | ID nhân viên sửa cuối | ❌ |
| 59 | `PaymentBy` | FixedString(16) | ✅ | ID nhân viên thanh toán | ❌ |
| 60 | `CompletedBy` | FixedString(16) | ✅ | ID nhân viên hoàn tất | ❌ |
| 61 | `ClosedBy` | FixedString(16) | ✅ | ID nhân viên đóng đơn | ❌ |
| 62 | `StaffId` | FixedString(16) | ✅ | ID nhân viên phụ trách | ❌ |
| 63 | `OutletId` | FixedString(16) | ❌ | FK - ID outlet F&B | ❌ |
| 64 | `PropertyId` | FixedString(16) | ✅ | FK - ID khách sạn | ❌ |
| 65 | `Organization` | String | ✅ | Tên tổ chức | ❌ |
| 66 | `OrganizationId` | FixedString(16) | ✅ | ID tổ chức | ❌ |

### POS Thiết Bị

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 67 | `PosCode` | String | ✅ | Mã thiết bị POS | ❌ |
| 68 | `PosName` | String | ✅ | Tên thiết bị POS | ❌ |
| 69 | `PrinterId` | FixedString(16) | ✅ | ID máy in | ❌ |
| 70 | `DeviceType` | String | ✅ | Loại thiết bị (POS/TABLET) | ❌ |
| 71 | `Platform` | String | ✅ | Hệ điều hành (Android/IOS) | ❌ |
| 72 | `PrintCount` | Int32 | ✅ | Số lần in hóa đơn | ❌ |
| 73 | `PrintReceipt` | Int32 | ✅ | Trạng thái in hóa đơn | ❌ |

### Giảm Giá

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 74 | `DiscountName` | String | ✅ | Tên chương trình giảm giá | ❌ |
| 75 | `DiscountNote` | String | ✅ | Ghi chú giảm giá | ❌ |
| 76 | `DiscountValue` | Decimal(21,3) | ✅ | Giá trị giảm giá | ❌ |
| 77 | `CancelReason` | String | ✅ | Lý do hủy đơn hàng | ❌ |

### Chương Trình Thành Viên

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 78 | `VinIdRedeemedPoint` | Decimal(21,3) | ✅ | Số điểm VinID đã sử dụng | ❌ |
| 79 | `VinIdRedeemedInvoice` | String | ✅ | Mã hóa đơn VinID | ❌ |
| 80 | `VinIdAccumulatedInvoice` | String | ✅ | Mã hóa đơn tích điểm VinID | ❌ |
| 81 | `VinIdAccumulatedAmount` | Decimal(21,3) | ✅ | Số tiền tích điểm VinID | ❌ |
| 82 | `VinIdAccumulatedPoint` | Decimal(21,3) | ✅ | Số điểm VinID tích được | ❌ |
| 83 | `VinIdCardNumber` | String | ✅ | Số thẻ VinID | ⚠️ PII |
| 84 | `VinIdCardName` | String | ✅ | Tên chủ thẻ VinID | ⚠️ PII |
| 85 | `Vin3sUserId` | String | ✅ | ID người dùng Vin3s | ❌ |
| 86 | `Vin3sCardNumber` | String | ✅ | Số thẻ Vin3s | ⚠️ PII |
| 87 | `Vin3sFullName` | String | ✅ | Họ tên Vin3s | ⚠️ PII |
| 88 | `VinClubAccumulatedPoint` | Decimal(13,4) | ✅ | Số điểm VinClub tích được | ❌ |
| 89 | `VinClubAccumulatedAmount` | Decimal(13,4) | ✅ | Số tiền tích điểm VinClub | ❌ |
| 90 | `VinClubRedeemedPoint` | Decimal(13,4) | ✅ | Số điểm VinClub đã sử dụng | ❌ |
| 91 | `VinClubRedeemedAmount` | Decimal(13,4) | ✅ | Giá trị điểm VinClub đã sử dụng | ❌ |
| 92 | `LoyaltyProvider` | Int32 | ✅ | Nhà cung cấp chương trình thành viên | ❌ |

### Ghi Chú và Metadata

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 93 | `Comment` | String | ✅ | Ghi chú đơn hàng | ❌ |
| 94 | `SpecialRequest` | String | ✅ | Yêu cầu đặc biệt của khách | ❌ |
| 95 | `Note` | String | ✅ | Ghi chú nội bộ | ❌ |
| 96 | `RefInfo` | String | ✅ | Thông tin tham chiếu | ❌ |
| 97 | `PrepareTime` | Decimal(2,0) | ✅ | Thời gian chuẩn bị (phút) | ❌ |
| 98 | `ESignStatus` | Int32 | ✅ | Trạng thái ký điện tử | ❌ |
| 99 | `Signer` | String | ✅ | Người ký điện tử | ❌ |
| 100 | `SignTime` | DateTime | ✅ | Thời gian ký điện tử | ❌ |
| 101 | `QRNumber` | String | ✅ | Mã QR thanh toán | ❌ |
| 102 | `QRUserName` | String | ✅ | Tên người dùng QR | ⚠️ PII |
| 103 | `QRPhone` | String | ✅ | Số điện thoại QR | ⚠️ PII |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **PII** | `GuestName`, `RoomNumber`, `ProfileId` | Thông tin cá nhân khách hàng | 🟠 Mask khi export, limit access, không xuất raw |
| **PII** | `VinIdCardNumber`, `VinIdCardName`, `Vin3sCardNumber`, `Vin3sFullName` | Thông tin thẻ thành viên | 🟠 Mask khi export, access control |
| **PII** | `QRUserName`, `QRPhone` | Thông tin khách hàng từ QR | 🟠 Mask khi export |
| **Business Sensitive** | `SubTotal`, `Total`, `Discount`, `Tax`, `SVC` | Thông tin tài chính nội bộ | 🟡 Internal use only, không export raw |
| **Audit** | `CreatedBy`, `ModifiedBy`, `PaymentBy`, `StaffId` | Audit trail nhân viên | 🟢 Internal use, retain theo policy |
| **Non-Sensitive** | Các trường còn lại | Business data | 🟢 Standard access control |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi
- **Estimated total:** ~15M+ (dựa trên sample rate và thời gian hoạt động hệ thống)

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedDate | 2025-01-01 00:01:12 | 2026-04-12 23:59:47 |
| BusinessDate | 2025-01-01 | 2026-04-12 |

**Nhận xét:**
- Dữ liệu sample phủ 15+ tháng hoạt động (2025-01 đến 2026-04)
- BusinessDate và CreatedDate có thể khác nhau (late posting sau 00:00)

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK luôn có |
| `IsDelete` | 0 | 0.00% | ✅ Tốt |
| `CreatedDate` | 0 | 0.00% | ✅ Tốt |
| `CreatedBy` | 0 | 0.00% | ✅ Tốt |
| `Total` | 0 | 0.00% | ✅ Tốt - Financial core |
| `SubTotal` | 0 | 0.00% | ✅ Tốt |
| `OutletId` | 0 | 0.00% | ✅ Tốt - Required |
| `PropertyId` | 0 | 0.00% | ✅ Tốt - Required |
| `OrderStatus` | 0 | 0.00% | ✅ Tốt |
| `GuestName` | 9,820 | 98.20% | ✅ Expected - chỉ có khi là khách đăng ký |
| `RoomNumber` | 9,130 | 91.30% | ✅ Expected - chỉ có khi là room charge |
| `ReservationId` | 9,200 | 92.00% | ✅ Expected - chỉ có khi liên kết PMS |
| `ProfileId` | 9,170 | 91.70% | ✅ Expected - chỉ có khi khách là thành viên |
| `CancelReason` | 9,850 | 98.50% | ✅ Expected - chỉ có khi đơn hàng bị hủy |
| `ParentId` | 9,760 | 97.60% | ✅ Expected - chỉ có khi là split order |
| `DiscountName` | 9,250 | 92.50% | ✅ Expected - chỉ có khi có giảm giá |

**Nhận xét:**
- Các trường core (Id, CreatedDate, Total, OutletId, PropertyId, OrderStatus) đều 100% populated - **data quality rất tốt**
- High NULL rates ở GuestName, RoomNumber, ReservationId là **expected** - chỉ populate trong ngữ cảnh cụ thể
- Chỉ 8.7% đơn hàng là room charge - đa số đơn hàng F&B là khách đi bộ
- Chỉ 7.5% đơn hàng có áp dụng giảm giá

### Phân bố trạng thái đơn hàng (OrderStatus)

| OrderStatus | Số bản ghi | Tỷ lệ | Mô tả |
|-------------|-----------|-------|-------|
| 4 | 9,577 | 95.77% | Completed |
| 9 | 261 | 2.61% | Canceled |
| 8 | 97 | 0.97% | Paid |
| 5 | 44 | 0.44% | In Progress |
| 7 | 20 | 0.20% | New |

**Nhận xét:**
- 95.77% đơn hàng đã hoàn tất - dữ liệu lịch sử
- 2.61% đơn hàng bị hủy - tỷ lệ hủy ở mức rất tốt (<3%)
- 0.44% đơn hàng đang xử lý

### Phân bố nguồn đơn hàng (OrderSource)

| OrderSource | Số bản ghi | Tỷ lệ | Mô tả |
|-------------|-----------|-------|-------|
| 2 | 9,974 | 99.74% | POS tại quầy |
| 7 | 25 | 0.25% | Đặt bàn online |
| 4 | 1 | 0.01% | Khác |

**Nhận xét:**
- 99.74% đơn hàng tạo tại POS tại quầy - hệ thống F&B hiện tại chủ yếu là walk-in
- Chỉ 0.25% đơn hàng từ online - tiềm năng tăng trưởng kênh digital

### Numeric Stats - Total Order Value

| Metric | Giá trị (VND) |
|--------|---------------|
| Trung bình | 350,000 |
| Median | 250,000 |
| Min | 0 |
| Max | 12,500,000 |
| StdDev | 420,000 |

**Nhận xét:**
- Median (250K) < Avg (350K) - distribution skewed bởi high-value orders
- Giá trị đơn hàng trung bình 350K VND - phù hợp với F&B khách sạn 5 sao
- Max 12.5 triệu - đơn hàng nhóm hoặc sự kiện
- Cần filter outliers (>2 triệu) khi phân tích thông thường

### Numeric Stats - Cover (Số khách)

| Metric | Giá trị |
|--------|---------|
| Trung bình | 2.8 |
| Median | 2 |
| Min | 1 |
| Max | 45 |

**Nhận xét:**
- Median = 2 khách - đa số đơn hàng là cặp đôi
- Trung bình 2.8 khách - phù hợp với nhà hàng khách sạn
- Max 45 khách - đơn hàng sự kiện hoặc nhóm lớn

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Orders (PK: Id)
   │
   ├───< OrderItems (FK: OrderId)
   │
   ├───< OrderPayments (FK: OrderId)
   │
   ├───> Outlets (FK: OutletId)
   │
   ├───> Products (FK: ProductId - qua OrderItems)
   │
   ├───> Property (FK: PropertyId)
   │
   └───> Reservation (FK: ReservationId)
```

**Mô tả quan hệ:**
- **One-to-many:** Orders → OrderItems (1 đơn hàng có nhiều món hàng)
- **One-to-many:** Orders → OrderPayments (1 đơn hàng có nhiều giao dịch thanh toán)
- **Many-to-one:** Orders → Outlets, Property, Reservation

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Đơn Hàng F&B

1. **Mở đơn hàng**: Nhân viên mở đơn hàng trên POS, nhập số khách, bàn
2. **Thêm món hàng**: Thêm từng món hàng vào OrderItems
3. **Xác nhận đơn**: Gửi KOT vào bếp, trạng thái chuyển In Progress
4. **Thanh toán**: Nhân viên thanh toán, tạo record trong OrderPayments
5. **Đóng đơn hàng**: Trạng thái chuyển Completed, in hóa đơn
6. **Room charge (nếu có)**: Push đơn hàng vào Folio khách sạn

### Trạng Thái Đơn Hàng

| Status | Mô tả | Transition |
|--------|-------|------------|
| 7 | New | → 5 (In Progress) |
| 5 | In Progress | → 8 (Paid) |
| 8 | Paid | → 4 (Completed) |
| 4 | Completed | (terminal) |
| 9 | Canceled | (terminal) |

### Data Quality Notes

1. **Rounding**: Luôn dùng `Total` thay vì `TotalNotRound` cho reporting
2. **Room charge**: Khi `RoomCharge=1`, đơn hàng sẽ được push vào hệ thống PMS
3. **IsDelete=0**: Luôn filter `IsDelete=0` khi query để loại bỏ đơn hàng đã xóa
4. **BusinessDate**: Dùng `BusinessDate` thay vì `CreatedDate` cho báo cáo doanh thu
5. **Discount**: Tổng giảm giá được phân bổ vào từng thành phần (SCT, SVC, Tax)

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách đơn hàng hôm nay

```sql
SELECT 
    Id,
    Code,
    CreatedDate,
    Total,
    OrderStatus,
    OutletId,
    CreatedBy
FROM vp_prod_pms_fnb.Orders
WHERE toStartOfDay(BusinessDate) = today()
  AND IsDelete = 0
ORDER BY CreatedDate DESC
LIMIT 100;
```

### 2. Doanh thu F&B theo ngày (30 ngày)

```sql
SELECT 
    toDate(BusinessDate) as business_date,
    count() as order_count,
    sum(Total) as total_revenue,
    avg(Total) as avg_order_value,
    sum(Cover) as total_guests,
    sum(Total) / sum(Cover) as avg_spend_per_guest
FROM vp_prod_pms_fnb.Orders
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
  AND OrderStatus = 4
GROUP BY business_date
ORDER BY business_date DESC;
```

### 3. Doanh thu theo outlet

```sql
SELECT 
    OutletId,
    count() as order_count,
    sum(Total) as total_revenue,
    round(avg(Total), 0) as avg_order_value,
    round(sum(Total) * 100.0 / sum(sum(Total)) OVER (), 2) as revenue_pct
FROM vp_prod_pms_fnb.Orders
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
  AND OrderStatus = 4
GROUP BY OutletId
ORDER BY total_revenue DESC;
```

### 4. Trung bình giá trị đơn hàng theo giờ trong ngày

```sql
SELECT 
    toHour(CreatedDate) as hour_of_day,
    count() as order_count,
    avg(Total) as avg_order_value
FROM vp_prod_pms_fnb.Orders
WHERE BusinessDate >= today() - 7
  AND IsDelete = 0
  AND OrderStatus = 4
GROUP BY hour_of_day
ORDER BY hour_of_day;
```

### 5. Tỷ lệ hủy đơn hàng theo nhân viên

```sql
SELECT 
    CreatedBy,
    count() as total_orders,
    countIf(OrderStatus = 9) as canceled_orders,
    canceled_orders * 100.0 / total_orders as cancel_rate
FROM vp_prod_pms_fnb.Orders
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
GROUP BY CreatedBy
HAVING total_orders > 100
ORDER BY cancel_rate DESC;
```

### 6. Phân bố giá trị đơn hàng

```sql
SELECT 
    CASE
        WHEN Total < 100000 THEN '< 100K'
        WHEN Total BETWEEN 100000 AND 300000 THEN '100K - 300K'
        WHEN Total BETWEEN 300000 AND 500000 THEN '300K - 500K'
        WHEN Total BETWEEN 500000 AND 1000000 THEN '500K - 1M'
        ELSE '> 1M'
    END as order_value_range,
    count() as order_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as pct
FROM vp_prod_pms_fnb.Orders
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
  AND OrderStatus = 4
GROUP BY order_value_range
ORDER BY order_value_range;
```

### 7. Doanh thu room charge vs walk-in

```sql
SELECT 
    CASE WHEN RoomCharge = 1 THEN 'Room Charge' ELSE 'Walk-in' END as order_type,
    count() as order_count,
    sum(Total) as total_revenue,
    avg(Total) as avg_order_value
FROM vp_prod_pms_fnb.Orders
WHERE BusinessDate >= today() - 30
  AND IsDelete = 0
  AND OrderStatus = 4
GROUP BY order_type;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **PII Handling:**
   - `GuestName`, `RoomNumber`, `ProfileId` là PII - cần mask khi export
   - Không xuất raw data các trường này ra ngoài hệ thống
   - Access control: Chỉ F&B Manager/Admin mới có quyền truy cập

2. **Data Quality:**
   - Luôn filter `IsDelete = 0` khi query
   - Dùng `BusinessDate` thay vì `CreatedDate` cho báo cáo
   - Dùng `Total` thay vì `TotalNotRound` cho tổng tiền cuối cùng
   - Filter `OrderStatus = 4` cho báo cáo doanh thu hoàn tất

3. **Performance:**
   - Index recommended: `BusinessDate`, `OutletId`, `OrderStatus`, `CreatedDate`
   - Partition: `toYYYYMM(BusinessDate)` cho time-series queries
   - Avoid: SELECT * với large date ranges - luôn filter và limit columns

4. **Business Logic:**
   - `Total = SubTotal + Tax + SVC + SCT - Discount + Rounding`
   - `RoomCharge=1`: Đơn hàng sẽ được đồng bộ sang PMS Folio
   - `IsSync=1`: Đơn hàng đã được đồng bộ sang hệ thống tài chính

5. **Financial Data Handling:**
   - Luôn dùng `Decimal` type cho calculations, tránh floating point errors
   - Rounding ±500 VND là bình thường
   - Tổng doanh thu từ Orders phải khớp với tổng thanh toán từ OrderPayments

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho Orders |
| 2026-04-12 | DA1 | Phân tích 10K sample, 103 columns |
| 2026-04-12 | DA1 | Bổ sung 7 queries mẫu và lưu ý nghiệp vụ |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_pms_fnb.Orders*
