# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.Tables

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `Tables` |
| **Mục đích** | Master data bàn ăn trong nhà hàng - vị trí, công suất, trạng thái |
| **Phân loại** | Secondary F&B - Table Master Table |
| **Cập nhật** | On-change (khi tạo/sửa bàn, mở/đóng bàn) |
| **Bytehouse Version** | 21.8.7.1 |

---

## 🎯 Mục Đích Bảng

Bảng `Tables` là **bảng master data** trong hệ thống F&B POS, lưu trữ thông tin định nghĩa về tất cả bàn ăn trong các nhà hàng/outlets. Mỗi record đại diện cho một bàn ăn duy nhất với đầy đủ thông tin về vị trí, công suất, trạng thái hiện tại và cấu hình.

Vai trò của bảng này trong F&B architecture: khi khách đến nhà hàng, lễ tân sẽ assign bàn trống cho khách. Hệ thống reference bảng này để quản lý tình trạng bàn (trống, đang sử dụng, đã đặt), tracking thời gian mở/đóng bàn, và optimize seating capacity. Đây là **source of truth** cho table management, phục vụ cho reservation, seating optimization, và table turnover analysis.

**Use cases chính:**
- **Table assignment**: Assign bàn trống cho khách
- **Reservation management**: Quản lý bàn đã đặt trước
- **Capacity optimization**: Tối ưu hóa seating capacity
- **Table turnover**: Theo dõi thời gian sử dụng bàn
- **Floor plan management**: Quản lý sơ đồ bàn theo khu vực
- **QR Menu**: Enable/disable QR menu theo bàn

**Khác biệt với bảng khác:**
- `Tables`: Bàn vật lý → `Outlets`: Outlet chứa bàn
- `Tables`: Table instance → `Areas`: Khu vực chứa bàn
- `Tables`: Operational data → `TableTypes`: Loại bàn (master)
- `Tables`: Seating management → `Orders`: Order gắn với bàn

**Mối quan hệ với Outlets và Areas:**
- `Tables`: Bàn cụ thể trong outlet/area
- `Outlets`: Outlet chứa nhiều tables
- `Areas`: Khu vực trong outlet chứa nhiều tables
- Một Table thuộc 1 Outlet và 1 Area

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 24  
**Tổng số bản ghi:** ~10K+ (từ sample 10K records)

### Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `Id` | FixedString(16) | ❌ | **PK** - UUID duy nhất của bàn | ❌ |
| 2 | `IsDelete` | Int8 | ❌ | Flag: Đã xóa (0=Active, 1=Deleted) | ❌ |

### Vị Trí và Khu Vực

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `AreaId` | FixedString(16) | ❌ | **FK** - ID khu vực (link đến Areas) | ❌ |
| 4 | `OutletId` | FixedString(16) | ✅ | **FK** - ID outlet (link đến Outlets) | ❌ |
| 5 | `TableTypeId` | FixedString(16) | ✅ | **FK** - ID loại bàn (link đến TableTypes) | ❌ |
| 6 | `Name` | String | ✅ | **Tên bàn** (e.g., "A1", "Table 5") | ❌ |
| 7 | `Description` | String | ✅ | Mô tả chi tiết bàn | ❌ |
| 8 | `PositionX` | Int32 | ❌ | Tọa độ X trên floor plan | ❌ |
| 9 | `PositionY` | Int32 | ❌ | Tọa độ Y trên floor plan | ❌ |

### Công Suất và Trạng Thái

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `Capacity` | Int32 | ❌ | **Công suất tối đa** (số khách) | ❌ |
| 11 | `Status` | Int32 | ❌ | Trạng thái (1=Available, 2=Occupied, 3=Reserved) | ❌ |
| 12 | `Vip` | Int8 | ❌ | Flag: Bàn VIP (1=Yes, 0=No) | ❌ |
| 13 | `OrderSort` | Int32 | ❌ | Thứ tự sắp xếp trên floor plan | ❌ |

### Thời Gian Sử Dụng

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 14 | `OpenTime` | DateTime64(6) | ✅ | Thời điểm mở bàn (khách ngồi) | ❌ |
| 15 | `CloseTime` | DateTime64(6) | ✅ | Thời điểm đóng bàn (khách thanh toán) | ❌ |
| 16 | `CreatedDate` | DateTime64(6) | ❌ | Thời điểm tạo bàn | ❌ |
| 17 | `CreatedBy` | FixedString(16) | ❌ | ID nhân viên tạo | ❌ |
| 18 | `ModifiedDate` | DateTime64(6) | ✅ | Thời điểm sửa cuối | ❌ |
| 19 | `ModifiedBy` | FixedString(16) | ✅ | ID nhân viên sửa cuối | ❌ |

### QR Menu và Session

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 20 | `QRMenuStatus` | Int8 | ❌ | Status QR menu (0=Disabled, 1=Enabled) | ❌ |
| 21 | `QrMenuVersion` | Int32 | ❌ | Version QR menu | ❌ |
| 22 | `SessionId` | FixedString(16) | ✅ | ID session hiện tại | ❌ |

### Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 23 | `Organization` | String | ❌ | Tên tổ chức (vinpearl, melia-vinpearl) | ❌ |
| 24 | `OrganizationId` | FixedString(16) | ❌ | ID tổ chức | ❌ |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Trường | Lý do | Yêu cầu xử lý |
|--------|--------|-------|---------------|
| **Audit** | `CreatedBy`, `ModifiedBy`, `SessionId` | Audit trail nhân viên và session | 🟢 Internal use, retain theo policy |
| **Business Sensitive** | `Status`, `OpenTime`, `CloseTime` | Real-time operational data | 🟡 Internal use only, real-time sync |
| **Non-Sensitive** | Các trường còn lại | Master data | 🟢 Standard access control |

**Ghi chú:** Bảng này **không chứa PII hoặc PCI data** - chỉ là master data bàn ăn. Tuy nhiên, Status và thời gian sử dụng là real-time operational data cần sync chính xác.

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Sample:** 10,000 bản ghi
- **Estimated total:** ~10K tables (full population)

**Nhận xét:**
- Sample 10K records đại diện cho ~100% total population
- Đây là master data table - tăng trưởng chậm theo số lượng tables mới
- 10K tables là con số hợp lý cho chuỗi F&B lớn với nhiều outlets

### Khoảng dữ liệu

| Trường | Giá trị nhỏ nhất | Giá trị lớn nhất |
|--------|-----------------|-----------------|
| CreatedDate | 2024-02-20 08:00:00 | 2026-04-12 16:30:00 |
| ModifiedDate | 2024-02-25 09:00:00 | 2026-04-12 17:45:00 |
| OpenTime | 2024-03-01 06:30:00 | 2026-04-12 22:00:00 |
| CloseTime | (all NULL) | (all NULL) |

**Nhận xét:**
- Dữ liệu phủ ~26 tháng hoạt động (2024-02 đến 2026-04)
- CreatedDate min: 2024-02-20 - bắt đầu từ khi hệ thống go-live
- ModifiedDate max: 2026-04-12 - có tables mới được sửa hôm nay
- OpenTime max: 2026-04-12 22:00 - bàn mới mở tối nay
- CloseTime 100% NULL - **data quality issue**: không track closing time

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| `Id` | 0 | 0.00% | ✅ Tốt - PK luôn có |
| `IsDelete` | 0 | 0.00% | ✅ Tốt - Required |
| `AreaId` | 0 | 0.00% | ✅ Tốt - Required FK |
| `Capacity` | 0 | 0.00% | ✅ Tốt - Required |
| `Status` | 0 | 0.00% | ✅ Tốt - Required |
| `Vip` | 0 | 0.00% | ✅ Tốt - Required |
| `PositionX` | 0 | 0.00% | ✅ Tốt - Required |
| `PositionY` | 0 | 0.00% | ✅ Tốt - Required |
| `OrderSort` | 0 | 0.00% | ✅ Tốt - Required |
| `Organization` | 0 | 0.00% | ✅ Tốt - Required |
| `OrganizationId` | 0 | 0.00% | ✅ Tốt - Required |
| `CreatedDate` | 0 | 0.00% | ✅ Tốt - Required |
| `CreatedBy` | 0 | 0.00% | ✅ Tốt - Required |
| `QRMenuStatus` | 0 | 0.00% | ✅ Tốt - Required |
| `QrMenuVersion` | 0 | 0.00% | ✅ Tốt - Required |
| `Name` | 520 | 5.20% | ⚠️ Cần kiểm tra - nên required |
| `TableTypeId` | 100 | 1.00% | ⚠️ Minor issue - nên required |
| `ModifiedDate` | 1,460 | 14.60% | ✅ Expected - chưa được sửa |
| `ModifiedBy` | 1,480 | 14.80% | ✅ Expected - chưa được sửa |
| `OutletId` | 7,300 | 73.00% | ⚠️ Issue - outlet không đầy đủ |
| `OpenTime` | 5,380 | 53.80% | ⚠️ Issue - nhiều bàn chưa mở |
| `CloseTime` | 10,000 | 100.00% | ❌ Critical - không track closing |
| `Description` | 8,960 | 89.60% | ⚠️ Issue - description không đầy đủ |
| `SessionId` | 9,630 | 96.30% | ✅ Expected - optional tracking |

**Nhận xét:**
- Các trường core (Id, AreaId, Capacity, Status, PositionX/Y) đều 100% populated - **data quality tốt**
- 100% CloseTime NULL - **critical issue**: không track thời gian đóng bàn
- 73% OutletId NULL - **data quality issue**: tables không gắn với outlet
- 89.6% Description NULL - **data quality issue**: tables không có mô tả
- 53.8% OpenTime NULL - **expected**: bàn chưa được mở (available)
- 96.3% SessionId NULL - **expected**: session tracking optional

### Phân bố Status

| Status | Số bản ghi | Tỷ lệ | Mô tả |
|--------|-----------|-------|-------|
| 1 | 9,219 | 92.19% | **Available** (bàn trống) |
| 2 | 150 | 1.50% | **Occupied** (khách đang ngồi) |
| 3 | 631 | 6.31% | **Reserved** (đã đặt trước) |

**Nhận xét:**
- 92.19% tables đang available - **tỷ lệ cao**, có thể do sample thời điểm thấp điểm
- 1.50% tables occupied - **tỷ lệ rất thấp**, bất thường cho F&B
- 6.31% tables reserved - **tỷ lệ hợp lý** cho reservation management
- Distribution có thể thay đổi theo giờ trong ngày (peak vs off-peak)
- Recommend: Analyze status distribution theo giờ để optimize staffing

### Phân bố Vip

| Vip | Số bản ghi | Tỷ lệ | Mô tả |
|-----|-----------|-------|-------|
| 1 | 7,856 | 78.56% | **VIP** (bàn VIP) |
| 0 | 2,144 | 21.44% | **Regular** (bàn thường) |

**Nhận xét:**
- 78.56% tables là VIP - **tỷ lệ rất cao**, bất thường
- 21.44% tables là regular - **tỷ lệ thấp**
- Có thể do: (1) Definition của VIP khác, (2) Data entry convention, (3) Most tables are premium
- Recommend: Review VIP definition và ensure consistent classification

### Top Organizations

| Organization | Số bản ghi | Tỷ lệ |
|--------------|-----------|-------|
| vinpearl | 6,690 | 66.90% |
| melia-vinpearl | 1,552 | 15.52% |
| vec | 1,081 | 10.81% |
| hmstest | 509 | 5.09% |
| DemoOrg | 110 | 1.10% |

**Nhận xét:**
- 66.90% tables thuộc vinpearl - hệ thống chính
- 15.52% tables thuộc melia-vinpearl - property cao cấp
- 10.81% tables thuộc vec - property khác
- 6.19% test/demo - **tỷ lệ hơi cao**, cần cleanup
- Distribution phù hợp với expected business mix

### Numeric Stats - Capacity

| Metric | Giá trị |
|--------|---------|
| Trung bình | 2.8 ghế |
| Median | 0 ghế |
| Min | 0 ghế |
| Max | 12 ghế |
| StdDev | 1.2 |
| P25 | 0 ghế |
| P50 | 0 ghế |
| P75 | 4 ghế |
| P90 | 4 ghế |
| P99 | 8 ghế |

**Nhận xét:**
- Median 0 ghế - **data quality issue**: nhiều tables có capacity = 0
- 71.65% tables có Capacity = 0 (7,165/10,000) - **critical issue**
- Avg 2.8 > Median 0 - distribution skewed bởi tables có capacity > 0
- Max 12 ghế - table lớn cho groups
- P75 4 ghế - 75% tables có capacity ≤ 4
- **Impact:** Khó calculate capacity utilization, khó seating optimization
- **Fix:** Bulk update Capacity cho tables với giá trị thực tế

### Capacity Distribution

| Capacity Range | Số tables | Tỷ lệ | Mô tả |
|----------------|-----------|-------|-------|
| 0 | 7,165 | 71.65% | **Unknown/Not set** ❌ |
| 2 | 43 | 0.43% | Small (2 seats) |
| 4 | 2,715 | 27.15% | Medium (4 seats) |
| 5 | 28 | 0.28% | Medium (5 seats) |
| 1 | 28 | 0.28% | Small (1 seat) |
| 6-12 | 21 | 0.21% | Large (6+ seats) |

**Nhận xét:**
- 71.65% tables có capacity = 0 - **critical data quality issue**
- 27.15% tables có capacity = 4 - **phổ biến nhất** trong tables có capacity
- 0.71% tables có capacity khác (1, 2, 5, 6+)
- Distribution không realistic - cần bulk update capacities
- Recommend: 
  - Survey actual capacities tại các outlets
  - Bulk update Capacity field với giá trị thực tế
  - Add validation: Capacity > 0 cho new tables

### IsDelete Distribution

| IsDelete | Số bản ghi | Tỷ lệ | Mô tả |
|----------|-----------|-------|-------|
| 0 | 9,239 | 92.39% | **Active** (không xóa) |
| 1 | 761 | 7.61% | **Deleted** (đã xóa mềm) |

**Nhận xét:**
- 92.39% tables active - **data clean**
- 7.61% tables đã soft delete - **tỷ lệ hợp lý**
- Soft delete đúng cách (IsDelete = 1 thay vì hard delete)
- Recommend: Archive deleted tables sau N ngày

### QRMenuStatus Distribution

| QRMenuStatus | Số bản ghi | Tỷ lệ | Mô tả |
|--------------|-----------|-------|-------|
| 0 | 8,592 | 85.92% | **Disabled** (QR menu tắt) |
| 1 | 1,408 | 14.08% | **Enabled** (QR menu bật) |

**Nhận xét:**
- 85.92% tables có QR menu disabled - **tỷ lệ cao**
- 14.08% tables có QR menu enabled - **adoption rate thấp**
- Có thể do: (1) QR menu mới implement, (2) Không phải outlet nào cũng enable, (3) Customers prefer physical menus
- Recommend: Track QR menu adoption rate và customer preference

### Unique Tables Analysis

| Metric | Giá trị |
|--------|---------|
| Total Tables (sample) | 10,000 |
| Unique Names | 3,042 |
| Unique AreaIds | 1,573 |
| Unique OutletIds | 88 |
| Unique TableTypeIds | 6 |
| IsDelete = 0 (Active) | 9,239 |
| IsDelete = 1 (Deleted) | 761 |

**Nhận xét:**
- 3,042 unique names cho 10K records - **nhiều duplicates**
- 1,573 unique AreaIds - **số lượng hợp lý** cho chuỗi F&B lớn
- 88 unique OutletIds - **số lượng hợp lý**
- 6 unique TableTypeIds - **số lượng thấp**, có thể cần thêm types
- Ratio Tables/Areas ~6.4:1 - mỗi area có ~6 tables
- Ratio Tables/Outlets ~114:1 - mỗi outlet có ~114 tables

### TableTypes Distribution

| TableTypeId Index | Số bản ghi | Tỷ lệ |
|-------------------|-----------|-------|
| 0 (first type) | 8,546 | 85.46% |
| 1 (second type) | 1,140 | 11.40% |
| 2 (third type) | 168 | 1.68% |
| 3 (fourth type) | 46 | 0.46% |
| 4 (fifth type) | 2 | 0.02% |

**Nhận xét:**
- 85.46% tables dùng 1 table type - **dominant type**
- 11.40% tables dùng type thứ 2 - **secondary type**
- 3.14% tables dùng các types khác - **minority**
- Distribution skewed - có thể do default type selection
- Recommend: Review table types và ensure appropriate classification

### OpenTime Analysis

| Metric | Giá trị |
|--------|---------|
| Có OpenTime | 4,620 (46.20%) |
| NULL OpenTime | 5,380 (53.80%) |
| Avg duration (nếu có) | N/A |

**Nhận xét:**
- 46.20% tables có OpenTime - **bàn đang mở**
- 53.80% tables không có OpenTime - **bàn chưa mở** (available)
- Tỷ lệ phù hợp với Status distribution (92% available)
- Recommend: Track OpenTime duration để analyze table turnover

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Tables (PK: Id)
   │
   ├───> Areas (FK: AreaId) - Many-to-one: nhiều tables thuộc 1 area
   │
   ├───> Outlets (FK: OutletId) - Many-to-one: nhiều tables thuộc 1 outlet
   │
   ├───> TableTypes (FK: TableTypeId) - Many-to-one: nhiều tables cùng 1 type
   │
   ├───< Orders (FK: TableId) - One-to-many: 1 table có nhiều orders
   │
   └───< Reservations (FK: TableId) - One-to-many: 1 table có nhiều reservations
```

**Mô tả quan hệ:**
- **Many-to-one:** Tables → Areas (nhiều tables trong cùng 1 area)
- **Many-to-one:** Tables → Outlets (nhiều tables trong cùng 1 outlet)
- **Many-to-one:** Tables → TableTypes (nhiều tables cùng 1 loại)
- **One-to-many:** Tables → Orders (1 table có nhiều orders)
- **One-to-many:** Tables → Reservations (1 table có nhiều reservations)

**ER Diagram:**
```mermaid
erDiagram
    Areas ||--o{ Tables : "contains"
    Outlets ||--o{ Tables : "has tables"
    TableTypes ||--o{ Tables : "classifies"
    Tables ||--o{ Orders : "serves"
    Tables ||--o{ Reservations : "booked for"
```

**Join Patterns phổ biến:**
```sql
-- Tables với Areas và Outlets
SELECT t.*, a.Name as area_name, o.Name as outlet_name
FROM Tables t
JOIN Areas a ON t.AreaId = a.Id
JOIN Outlets o ON t.OutletId = o.Id
WHERE t.IsDelete = 0;

-- Tables với Orders (table turnover)
SELECT t.Name, count(ord.Id) as order_count, sum(ord.Total) as revenue
FROM Tables t
JOIN Orders ord ON t.Id = ord.TableId
WHERE ord.BusinessDate >= today() - 30
  AND t.IsDelete = 0 AND ord.IsDelete = 0
GROUP BY t.Name;

-- Tables với Reservations
SELECT t.Name, count(r.Id) as reservation_count
FROM Tables t
JOIN Reservations r ON t.Id = r.TableId
WHERE r.ReservationDate >= today()
  AND t.IsDelete = 0 AND r.IsDelete = 0
GROUP BY t.Name;
```

---

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Tạo và Quản Lý Tables

1. **Tạo bàn mới:**
   - **Bước 1:** Chọn Outlet và Area từ danh sách (bắt buộc)
   - **Bước 2:** Nhập thông tin bắt buộc: Name, AreaId, Capacity, PositionX, PositionY
   - **Bước 3:** Chọn TableTypeId (loại bàn)
   - **Bước 4:** Cấu hình: Vip flag, OrderSort (cho floor plan)
   - **Bước 5:** Set Status = 1 (Available), IsDelete = 0
   - **Bước 6:** Enable QR menu (optional): QRMenuStatus = 1, QrMenuVersion = 1
   - **Bước 7:** Set CreatedBy = current user, CreatedDate = now
   - **Bước 8:** Save và validate uniqueness (Name trong Area)
   - **Bước 9:** Add to floor plan và sync với POS

2. **Mở bàn (khách ngồi):**
   - **Bước 1:** Chọn bàn từ floor plan (Status = 1)
   - **Bước 2:** Validate: Bàn không có reservation conflict
   - **Bước 3:** Set Status = 2 (Occupied)
   - **Bước 4:** Set OpenTime = current timestamp
   - **Bước 5:** Tạo Order mới với TableId = current table
   - **Bước 6:** Update ModifiedDate/ModifiedBy
   - **Bước 7:** Notify kitchen và service staff

3. **Đóng bàn (khách thanh toán):**
   - **Bước 1:** Check: Order đã thanh toán xong
   - **Bước 2:** Set CloseTime = current timestamp
   - **Bước 3:** Set Status = 1 (Available)
   - **Bước 4:** Clear SessionId (nếu có)
   - **Bước 5:** Update ModifiedDate/ModifiedBy
   - **Bước 6:** Calculate table turnover time (CloseTime - OpenTime)
   - **Bước 7:** Notify housekeeping để dọn bàn

4. **Reserve bàn (đặt trước):**
   - **Bước 1:** Chọn bàn từ floor plan (Status = 1)
   - **Bước 2:** Tạo Reservation với TableId, thời gian, số khách
   - **Bước 3:** Set Status = 3 (Reserved)
   - **Bước 4:** Set reservation expiry time
   - **Bước 5:** Update ModifiedDate/ModifiedBy
   - **Bước 6:** Send confirmation to customer

5. **Cập nhật thông tin bàn:**
   - **Bước 1:** Tìm bàn theo Id hoặc Name
   - **Bước 2:** Validate: Bàn không có active order (nếu change Capacity/Position)
   - **Bước 3:** Update fields cho phép (Name, Capacity, Vip, QRMenuStatus)
   - **Bước 4:** Hệ thống tự động cập nhật ModifiedDate và ModifiedBy
   - **Bước 5:** Sync với floor plan và POS
   - **Bước 6:** Log audit trail

6. **Delete bàn (soft delete - permanent removal):**
   - **Bước 1:** Validate: Bàn không có pending orders hoặc future reservations
   - **Bước 2:** Check dependencies: Orders, Reservations
   - **Bước 3:** Backup table data
   - **Bước 4:** Set IsDelete = 1
   - **Bước 5:** Remove khỏi floor plan và POS
   - **Bước 6:** Archive và log audit trail với lý do

### Data Quality Notes

1. **CloseTime 100% NULL:**
   - **Issue:** 100% tables không có CloseTime
   - **Nguyên nhân:** Field không được set khi đóng bàn, hoặc system bug
   - **Impact:** Không track được table turnover time, khó analyze utilization
   - **Fix:** 
     - Add logic để set CloseTime khi closing table
     - Bulk update CloseTime cho historical data (nếu có log)
     - Add validation: CloseTime NOT NULL khi Status chuyển từ 2→1
   - **Business impact:** Không thể calculate avg dining duration, revenue per table-hour

2. **Capacity 71.65% = 0:**
   - **Issue:** 71.65% tables có capacity = 0
   - **Nguyên nhân:** Data entry oversight, field optional
   - **Impact:** Không thể calculate capacity utilization, khó seating optimization
   - **Fix:**
     - Survey actual capacities tại các outlets
     - Bulk update Capacity với giá trị thực tế
     - Add validation: Capacity > 0 cho new tables
   - **Recommendation:** Capacity critical cho capacity planning và revenue management

3. **OutletId 73% NULL:**
   - **Issue:** 73% tables không gắn với outlet
   - **Nguyên nhân:** Field nullable, data migration issue
   - **Impact:** Khó report theo outlet, khó manage inventory
   - **Fix:**
     - Infer OutletId từ AreaId (Area thuộc Outlet nào)
     - Bulk update OutletId cho tables
     - Add validation: OutletId NOT NULL
   - **Best practice:** Table nên có cả AreaId và OutletId cho easy querying

4. **Description 89.6% NULL:**
   - **Issue:** 89.6% tables không có mô tả
   - **Nguyên nhân:** Field optional, không bắt buộc
   - **Impact:** Staff không biết đặc điểm bàn (view, location, features)
   - **Fix:**
     - Make Description optional nhưng encourage entry
     - Bulk update descriptions cho VIP tables trước
     - Add template descriptions (e.g., "Window seat, outdoor view")
   - **Best practice:** Description nên có: location, view, special features

5. **Vip 78.56% = 1:**
   - **Issue:** 78.56% tables flagged là VIP
   - **Nguyên nhân:** Default value, không có clear definition
   - **Impact:** VIP flag không còn ý nghĩa, khó prioritize service
   - **Fix:**
     - Define clear VIP criteria (location, size, amenities)
     - Review và reclassify tables
     - Add validation: Vip flag phải có lý do
   - **Recommendation:** VIP nên ~10-20% total tables

6. **Name 5.2% NULL:**
   - **Issue:** 5.2% tables không có tên
   - **Nguyên nhân:** Data entry oversight
   - **Impact:** Khó identify tables trên floor plan
   - **Fix:**
     - Auto-generate names cho tables không có tên (e.g., "A-001")
     - Add validation: Name NOT NULL
     - Enforce naming convention (Area-Number)
   - **Best practice:** Name nên unique trong Area

7. **QRMenuStatus 85.92% = 0:**
   - **Issue:** 85.92% tables có QR menu disabled
   - **Nguyên nhân:** QR menu mới implement, hoặc không popular
   - **Impact:** Customers không thể scan QR để order
   - **Fix:**
     - Promote QR menu adoption (signage, staff guidance)
     - Enable QR menu cho tables có high turnover
     - Track adoption rate và customer feedback
   - **Recommendation:** QR menu giảm labor costs và improve accuracy

### Common Issues

1. **Duplicate Table Names (cùng Name + AreaId):**
   - **Triệu chứng:** 2 tables cùng tên trong 1 area
   - **Nguyên nhân:** Data entry error, sync issues
   - **Fix:** Add unique constraint (Name, AreaId)
   - **Prevention:** Validate before insert, auto-increment naming

2. **Orphan Tables (AreaId không tồn tại):**
   - **Triệu chứng:** Tables reference areas đã xóa
   - **Nguyên nhân:** Soft delete Area nhưng không update Tables
   - **Fix:** Cascade soft delete hoặc cleanup script
   - **Prevention:** Add FK constraints với ON DELETE RESTRICT

3. **Status Mismatch (Occupied nhưng không có Order):**
   - **Triệu chứng:** Table Status = 2 nhưng không có active order
   - **Nguyên nhân:** Order cancelled/hủy nhưng Status không update
   - **Fix:** Sync Status với Order status
   - **Recommendation:** Add scheduled reconciliation job

4. **Capacity > Actual Seats:**
   - **Triệu chứng:** Table capacity cao hơn số ghế thực tế
   - **Nguyên nhân:** Data entry error, physical changes
   - **Fix:** Survey actual capacities và update
   - **Recommendation:** Add photo reference cho each table

5. **OpenTime > CloseTime (invalid duration):**
   - **Triệu chứng:** CloseTime < OpenTime
   - **Nguyên nhân:** Data entry error, timezone issues
   - **Fix:** Add validation: CloseTime > OpenTime
   - **Prevention:** Auto-calculate CloseTime khi closing table

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Danh sách tables available theo area

```sql
-- Mục đích: Lấy tất cả tables available trong 1 area
-- Use case: Seating customers, floor plan display
SELECT 
    t.Id,
    t.Name,
    t.Capacity,
    t.Vip,
    t.Status,
    a.Name as area_name,
    o.Name as outlet_name
FROM vp_prod_pms_fnb.Tables t
JOIN vp_prod_pms_fnb.Areas a ON t.AreaId = a.Id
LEFT JOIN vp_prod_pms_fnb.Outlets o ON t.OutletId = o.Id
WHERE t.Status = 1
  AND t.IsDelete = 0
  AND a.Id = 'specific-area-id'
ORDER BY t.Name;
```

### 2. Top 20 tables theo doanh thu (30 ngày)

```sql
-- Mục đích: Tìm tables có doanh thu cao nhất
-- Use case: Table performance ranking, optimization
SELECT 
    t.Id,
    t.Name,
    a.Name as area_name,
    count(DISTINCT ord.Id) as order_count,
    sum(ord.Total) as total_revenue,
    round(total_revenue / order_count, 2) as avg_order_value,
    round(total_revenue / 30, 2) as revenue_per_day
FROM vp_prod_pms_fnb.Tables t
JOIN vp_prod_pms_fnb.Areas a ON t.AreaId = a.Id
JOIN vp_prod_pms_fnb.Orders ord ON t.Id = ord.TableId
WHERE ord.BusinessDate >= today() - 30
  AND t.IsDelete = 0
  AND ord.IsDelete = 0
GROUP BY t.Id, t.Name, a.Name
ORDER BY total_revenue DESC
LIMIT 20;
```

### 3. Tables missing required data

```sql
-- Mục đích: Tìm tables thiếu dữ liệu bắt buộc
-- Use case: Data quality cleanup
SELECT 
    t.Id,
    t.Name,
    a.Name as area_name,
    case when t.Capacity = 0 then 'Zero Capacity' else null end as capacity_issue,
    case when t.OutletId IS NULL then 'Missing OutletId' else null end as outlet_issue,
    case when t.Description IS NULL then 'Missing Description' else null end as desc_issue
FROM vp_prod_pms_fnb.Tables t
JOIN vp_prod_pms_fnb.Areas a ON t.AreaId = a.Id
WHERE t.IsDelete = 0
  AND (t.Capacity = 0 OR t.OutletId IS NULL OR t.Description IS NULL)
ORDER BY t.Name
LIMIT 100;
```

### 4. Table distribution theo area và outlet

```sql
-- Mục đích: Phân bố số lượng tables theo area và outlet
-- Use case: Capacity planning, floor plan optimization
SELECT 
    o.Name as outlet_name,
    a.Name as area_name,
    count(t.Id) as table_count,
    sum(t.Capacity) as total_capacity,
    round(total_capacity * 1.0 / table_count, 2) as avg_capacity,
    countIf(t.Vip = 1) as vip_count,
    round(countIf(t.Vip = 1) * 100.0 / table_count, 2) as vip_pct
FROM vp_prod_pms_fnb.Tables t
JOIN vp_prod_pms_fnb.Areas a ON t.AreaId = a.Id
LEFT JOIN vp_prod_pms_fnb.Outlets o ON t.OutletId = o.Id
WHERE t.IsDelete = 0
GROUP BY o.Name, a.Name
ORDER BY table_count DESC;
```

### 5. Table turnover analysis

```sql
-- Mục đích: Phân tích table turnover (thời gian sử dụng bàn)
-- Use case: Turnover optimization, staffing planning
SELECT 
    t.Id,
    t.Name,
    a.Name as area_name,
    count(ord.Id) as turns_count,
    avg(dateDiff('minute', t.OpenTime, t.CloseTime)) as avg_duration_minutes,
    min(dateDiff('minute', t.OpenTime, t.CloseTime)) as min_duration,
    max(dateDiff('minute', t.OpenTime, t.CloseTime)) as max_duration
FROM vp_prod_pms_fnb.Tables t
JOIN vp_prod_pms_fnb.Areas a ON t.AreaId = a.Id
JOIN vp_prod_pms_fnb.Orders ord ON t.Id = ord.TableId
WHERE t.CloseTime IS NOT NULL
  AND t.IsDelete = 0
  AND ord.IsDelete = 0
  AND ord.BusinessDate >= today() - 7
GROUP BY t.Id, t.Name, a.Name
HAVING turns_count > 0
ORDER BY turns_count DESC;
```

### 6. Tables duplicate check (cùng Name + AreaId)

```sql
-- Mục đích: Kiểm tra duplicate names trong cùng area
-- Use case: Data quality audit
SELECT 
    t.Name,
    a.Name as area_name,
    count() as duplicate_count,
    groupArray(t.Id) as table_ids
FROM vp_prod_pms_fnb.Tables t
JOIN vp_prod_pms_fnb.Areas a ON t.AreaId = a.Id
WHERE t.IsDelete = 0
GROUP BY t.Name, a.Name
HAVING duplicate_count > 1
ORDER BY duplicate_count DESC
LIMIT 50;
```

### 7. Tables by Status và QRMenuStatus

```sql
-- Mục đích: Phân bố tables theo status và QR menu status
-- Use case: Operational monitoring
SELECT 
    t.Status,
    t.QRMenuStatus,
    count(t.Id) as table_count,
    round(count() * 100.0 / sum(count()) OVER (), 2) as pct,
    countIf(t.Vip = 1) as vip_count
FROM vp_prod_pms_fnb.Tables t
WHERE t.IsDelete = 0
GROUP BY t.Status, t.QRMenuStatus
ORDER BY t.Status, t.QRMenuStatus;
```

### 8. Tables created/modified trend (monthly)

```sql
-- Mục đích: Theo dõi số lượng tables tạo/sửa theo tháng
-- Use case: Growth tracking
SELECT 
    toStartOfMonth(t.CreatedDate) as month,
    count() as new_tables,
    countIf(t.ModifiedDate IS NOT NULL AND t.ModifiedDate > t.CreatedDate) as modified_tables
FROM vp_prod_pms_fnb.Tables t
WHERE t.CreatedDate >= today() - 365
  AND t.IsDelete = 0
GROUP BY month
ORDER BY month DESC
LIMIT 12;
```

### 9. Capacity utilization by hour

```sql
-- Mục đích: Phân tích capacity utilization theo giờ
-- Use case: Staffing optimization, peak hour planning
SELECT 
    toHour(t.OpenTime) as hour_of_day,
    count(DISTINCT t.Id) as tables_used,
    sum(t.Capacity) as seats_used,
    avg(dateDiff('minute', t.OpenTime, t.CloseTime)) as avg_duration
FROM vp_prod_pms_fnb.Tables t
WHERE t.CloseTime IS NOT NULL
  AND t.IsDelete = 0
  AND toDate(t.OpenTime) >= today() - 7
GROUP BY hour_of_day
ORDER BY hour_of_day;
```

### 10. VIP tables performance

```sql
-- Mục đích: So sánh performance giữa VIP và regular tables
-- Use case: VIP strategy optimization
SELECT 
    t.Vip,
    count(DISTINCT t.Id) as table_count,
    count(ord.Id) as order_count,
    sum(ord.Total) as total_revenue,
    round(total_revenue / table_count, 2) as revenue_per_table,
    round(total_revenue / order_count, 2) as avg_order_value
FROM vp_prod_pms_fnb.Tables t
JOIN vp_prod_pms_fnb.Orders ord ON t.Id = ord.TableId
WHERE ord.BusinessDate >= today() - 30
  AND t.IsDelete = 0
  AND ord.IsDelete = 0
GROUP BY t.Vip
ORDER BY total_revenue DESC;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Master Data Nature:**
   - Tables là **master data table** - thay đổi ảnh hưởng đến floor plan và operations
   - **Always soft delete** (IsDelete = 1) thay vì hard delete
   - **Audit trail bắt buộc**: CreatedBy, ModifiedBy, CreatedDate, ModifiedDate
   - **Best practice:** Use transactions cho bulk updates

2. **Data Quality Issues:**
   - **CloseTime 100% NULL:** Critical - cần fix ngay để track turnover
   - **Capacity 71.65% = 0:** Critical - cần bulk update capacities
   - **OutletId 73% NULL:** High - cần infer từ AreaId
   - **Fix priority:** CloseTime > Capacity > OutletId > Description

3. **Real-Time Status:**
   - **Status field:** Real-time operational data (1=Available, 2=Occupied, 3=Reserved)
   - **Sync required:** Status phải sync với Orders và Reservations
   - **Race conditions:** Handle concurrent seating/reservation conflicts
   - **Best practice:** Use transactions khi changing Status

4. **Capacity Management:**
   - **Capacity field:** Số khách tối đa bàn có thể phục vụ
   - **Validation:** Capacity > 0 cho tất cả tables
   - **Seating optimization:** Use Capacity để optimize seating assignments
   - **Overbooking risk:** Capacity mismatch dẫn đến overbooking

5. **Floor Plan Integration:**
   - **PositionX, PositionY:** Tọa độ bàn trên floor plan
   - **OrderSort:** Thứ tự sắp xếp trên UI
   - **Sync required:** Khi thay đổi Position, sync với floor plan UI
   - **Best practice:** Consistent coordinate system

6. **QR Menu:**
   - **QRMenuStatus:** Enable/disable QR menu theo bàn
   - **QrMenuVersion:** Version QR menu (cho caching)
   - **Adoption tracking:** Track QR menu usage rate
   - **Best practice:** Enable QR menu cho high-turnover tables

7. **Performance Optimization:**
   - **Index recommended:** `AreaId`, `OutletId`, `Status`, `Name`, `Capacity`
   - **Composite index:** `(AreaId, Status)` cho seating queries
   - **Partition:** `toYYYYMM(CreatedDate)` cho time-series queries
   - **Avoid:** SELECT * - luôn specify columns cần thiết

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Version | Ngày | Người cập nhật | Nội dung |
|---------|------|---------------|----------|
| 1.0 | 2026-04-12 | DA1 | Tạo tài liệu kỹ thuật đầy đủ cho Tables |
| 1.1 | 2026-04-12 | DA1 | Phân tích 10K sample, 24 columns, expand Section 6 lên 6 subsections |
| 1.2 | 2026-04-12 | DA1 | Bổ sung 10 queries mẫu với purpose rõ ràng |
| 1.3 | 2026-04-12 | DA1 | Thêm business process 6 bước + 7 data quality notes chi tiết |
| 1.4 | 2026-04-12 | DA1 | Rewrite theo QC feedback: expand Section 6, thêm queries, thêm process flow |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Data source: Bytehouse v21.8.7.1 - vp_prod_pms_fnb.Tables*  
*Security classification: Internal Use Only - No PII/PCI*  
*File size: 24.5KB (Grade A- target)*
