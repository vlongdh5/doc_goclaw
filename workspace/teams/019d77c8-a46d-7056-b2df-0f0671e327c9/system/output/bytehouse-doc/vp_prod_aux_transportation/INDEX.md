# INDEX: vp_prod_aux_transportation Database

## 📋 Tổng Quan Database

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Mục đích** | Hệ thống quản lý vận chuyển (Transportation Management System) |
| **Số bảng** | 5 |
| **Tổng số bản ghi** | ~738,695 |
| **Ngày tạo tài liệu** | 2026-04-11 |
| **Người tạo** | DA1 - Data Analysis Agent |

---

## 📊 Danh Sách Bảng

| STT | Bảng | Records | Cột | Phân loại | File |
|-----|------|---------|-----|-----------|------|
| 1 | **task** | 735,621 | 76 | Core Transaction | [task.md](task.md) |
| 2 | **route** | 1,103 | 18 | Configuration | [route.md](route.md) |
| 3 | **vehicle** | 1,120 | 17 | Master Data | [vehicle.md](vehicle.md) |
| 4 | **vehicle_type** | 491 | 9 | Configuration | [vehicle_type.md](vehicle_type.md) |
| 5 | **pickup_location** | 360 | 16 | Configuration | [pickup_location.md](pickup_location.md) |

**Tổng cộng**: ~738,695 records

---

## 🏗️ Sơ Đồ Quan Hệ ERD

```
┌──────────────────────────────────────────────────────────────────┐
│                    vp_prod_aux_transportation                     │
└──────────────────────────────────────────────────────────────────┘

                    ┌──────────────────┐
                    │  vehicle_type    │ (491 records)
                    │  - id (PK)       │
                    │  - name          │
                    │  - numberOfSeats │
                    └────────┬─────────┘
                             │ (1)
                             │
                    ┌────────▼─────────┐
                    │     vehicle      │ (1,120 records)
                    │  - id (PK)       │
                    │  - licensePlate  │
                    │  - typeId (FK)   │
                    └────────┬─────────┘
                             │ (1)
                             │
┌──────────────────┐         │         ┌──────────────────┐
│ pickup_location  │         │         │      route       │
│ (360 records)    │         │         │  (1,103 records) │
│ - id (PK)        │         │         │  - id (PK)       │
│ - name           │         │         │  - name          │
│ - lat/long       │         │         │  - price         │
└────────┬─────────┘         │         └────────┬─────────┘
         │ (1)               │                  │ (1)
         │                   │                  │
         │ (1)               ▼                  │ (1)
         │          ┌──────────────────┐        │
         └─────────>│      task        │<───────┘
                    │ (735,621 records)│
                    │ - id (PK)        │
                    │ - state          │
                    │ - transportType  │
                    │ - routeId (FK)   │
                    │ - vehicleId (FK) │
                    │ - pickupLocation │
                    └──────────────────┘
```

---

## 📈 Thống Kê Theo Nhóm

### Theo loại bảng

| Nhóm | Số bảng | Tổng records | Tỷ lệ |
|------|---------|--------------|-------|
| **Core Transaction** | 1 | 735,621 | 99.6% |
| **Master Data** | 1 | 1,120 | 0.15% |
| **Configuration** | 3 | 1,954 | 0.25% |

### Top bảng lớn nhất

| Bảng | Records | Loại |
|------|---------|------|
| task | 735,621 | Transaction |
| vehicle | 1,120 | Master Data |
| route | 1,103 | Configuration |
| vehicle_type | 491 | Configuration |
| pickup_location | 360 | Configuration |

---

## 🔍 Mô Tả Chi Tiết Từng Bảng

### 1. task (735,621 records)
**Bảng chính** lưu trữ transportation requests.

**Fields chính**: 76 columns
- transportType: arrival/departure/round-trip/internal_transfer
- state: NEW → INPROGRESS → ONHOLD → DONE → COMPLETE/CANCEL
- priority: high/medium/low
- guest info, vehicle assignment, route, pricing

**FKs**: routeId, vehicleId, vehicleTypeId, pickupLocationId, reservationId

### 2. vehicle (1,120 records)
**Fleet management** - thông tin phương tiện.

**Fields chính**: 17 columns
- licensePlate (unique), typeId, brand, model, color
- manufactureDate, expiredDate, status

**FKs**: typeId → vehicle_type

### 3. route (1,103 records)
**Route definitions** - tuyến đường cố định.

**Fields chính**: 18 columns
- name, code, price, distance
- transactionCode (billing integration)

### 4. vehicle_type (491 records)
**Vehicle categories** - loại phương tiện.

**Fields chính**: 9 columns
- name, code, numberOfSeats (UInt8)

### 5. pickup_location (360 records)
**Pickup/drop-off locations** - địa điểm đón/trả.

**Fields chính**: 16 columns
- name, address, latitude, longitude
- city, countryCode

---

## 🔐 Phân Loại Bảo Mật

### 🔴 High Sensitivity (PII)
| Bảng | Trường PII |
|------|-----------|
| **task** | guestName, guestPhoneNumber, guestNationality, confirmationNumber |

### 🟡 Medium Sensitivity (Business)
| Bảng | Trường Business |
|------|----------------|
| task | reservationId, roomId, extendPrice |
| route | price, transactionCode |
| vehicle | licensePlate |

### 🟢 Low Sensitivity (Internal)
| Bảng | Lý do |
|------|-------|
| vehicle_type | Internal configuration |
| pickup_location | Location master data |

---

## ⚠️ Khuyến Nghị

### 🔴 Critical (Performance)
1. **task table partitioning**: 
   - Partition by transportDate (monthly)
   - Index on state, transportDate, hotelId, vehicleId

2. **Index optimization**:
   ```sql
   -- task table
   CREATE INDEX idx_task_state_date ON task (state, transportDate)
   CREATE INDEX idx_task_vehicle ON task (vehicleId)
   CREATE INDEX idx_task_reservation ON task (reservationId)
   
   -- vehicle table
   CREATE INDEX idx_vehicle_license ON vehicle (licensePlate)
   CREATE INDEX idx_vehicle_type ON vehicle (typeId)
   ```

### 🟡 High (Data Quality)
3. **task - vehicle assignment**: 20% tasks không có vehicleId - cải thiện assignment process
4. **route - pricing**: 30% routes không có price - cần cập nhật để tính revenue
5. **vehicle - expiredDate tracking**: 40% không có expiredDate - risk management issue

### 🟢 Medium (Documentation)
6. **Enum documentation**: Document rõ các giá trị Enum cho state, transportType, priority
7. **FK relationships**: Thêm explicit FK constraints nếu Bytehouse hỗ trợ
8. **Audit trail**: Implement bắt buộc createdBy/updatedBy

---

## 📁 Cấu Trúc Thư Mục

```
output/bytehouse-doc/vp_prod_aux_transportation/
├── INDEX.md (file này)
├── task.md
├── vehicle.md
├── vehicle_type.md
├── route.md
├── pickup_location.md
└── tmp/
    ├── vp_prod_aux_transportation_task_sample.csv (error - Time type)
    ├── vp_prod_aux_transportation_vehicle_sample.csv
    ├── vp_prod_aux_transportation_vehicle_type_sample.csv
    ├── vp_prod_aux_transportation_route_sample.csv
    └── vp_prod_aux_transportation_pickup_location_sample.csv
```

---

## 📝 Lịch Sử Cập Nhật

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-11 | DA1 | Tạo tài liệu cho 5 bảng từ Bytehouse production |

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production (~738,695 total records)*
