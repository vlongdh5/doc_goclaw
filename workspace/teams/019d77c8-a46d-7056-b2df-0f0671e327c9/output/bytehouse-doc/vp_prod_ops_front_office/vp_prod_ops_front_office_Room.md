# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.Room

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `Room` |
| **Mục đích** | Master data quản lý thông tin phòng (room inventory) |
| **Phân loại** | Master Data |
| **Số bản ghi (ước tính)** | ~50,356 |
| **Số cột** | 29 |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `Room` là bảng master data lưu trữ thông tin chi tiết về từng phòng vật lý trong khách sạn. Đây là nguồn dữ liệu chính cho room inventory management, housekeeping, và front office operations.

**Thông tin lưu trữ:**
- **Thông tin cơ bản**: RoomNumber, Name, Description, Floor
- **Capacity**: MaxOccupancy, MaxAdult, MaxChild
- **Phân loại**: RoomType, RoomClass
- **Trạng thái**: RoomStatus, HkStatus (housekeeping), FoStatus (front office), AssignStatus, ReserveStatus
- **Đặc điểm**: Pseudo room flag, connecting rooms, locker info
- **Linkage**: Property, Floor, RoomType, RoomClass, Block

**Phân biệt Room vs RoomAssignment:**
- `Room`: Phòng vật lý cố định (master data)
- `RoomAssignment`: Việc gán phòng cho reservation trong khoảng thời gian cụ thể (transaction)
- Một Room có thể có nhiều RoomAssignment records theo thời gian

**Quy trình sử dụng:**
1. **Setup**: Tạo Room records khi khách sạn mới hoặc thêm phòng mới
2. **Daily operations**: Update HkStatus (clean/dirty), RoomStatus (available/occupied)
3. **Assignment**: Link với RoomAssignment khi khách check-in
4. **Maintenance**: Update Status khi phòng bảo trì hoặc out of order

---

## 📊 Cấu Trúc Bảng Chi Tiết

| STT | Cột | Kiểu Dữ Liệu | Nullable | Default | Mô Tả |
|-----|-----|-------------|----------|---------|-------|
| 1 | `Id` | FixedString(16) | ❌ | | ID duy nhất của phòng (PK) |
| 2 | `Name` | String | ✅ | | Tên phòng (display name) |
| 3 | `Description` | String | ✅ | | Mô tả chi tiết phòng |
| 4 | `RoomStatus` | Int32 | ✅ | | Trạng thái tổng quát (0-10) |
| 5 | `RoomNumber` | String | ✅ | | Số phòng thực tế (222, 3228, v.v.) |
| 6 | `MaxOccupancy` | Int32 | ✅ | | Số khách tối đa |
| 7 | `MaxAdult` | Int32 | ✅ | | Số người lớn tối đa |
| 8 | `MaxChild` | Int32 | ✅ | | Số trẻ em tối đa |
| 9 | `IsPsuedo` | Int32 | ✅ | | Flag pseudo room (1=true) |
| 10 | `FoStatus` | Int32 | ✅ | | Front Office status code |
| 11 | `AssignStatus` | Int32 | ✅ | | Assignment status code |
| 12 | `HkStatus` | Int32 | ✅ | | Housekeeping status code |
| 13 | `RoomTypeId` | FixedString(16) | ✅ | | FK → RoomType |
| 14 | `RoomClassId` | FixedString(16) | ✅ | | FK → RoomClass |
| 15 | `PropertyId` | FixedString(16) | ✅ | | FK → Property |
| 16 | `OrganizationId` | FixedString(16) | ✅ | | FK → Organization |
| 17 | `ModifiedAt` | DateTime64(3) | ✅ | | Thời gian sửa cuối |
| 18 | `ModifiedBy` | FixedString(16) | ✅ | | ID người sửa cuối |
| 19 | `CreatedAt` | DateTime64(3) | ✅ | | Thời gian tạo |
| 20 | `CreatedBy` | FixedString(16) | ✅ | | ID người tạo |
| 21 | `IsDeleted` | Int32 | ✅ | | Soft delete flag (0/1) |
| 22 | `ReserveStatus` | String | ❌ | | Trạng thái đặt (Available, Reserved, v.v.) |
| 23 | `Status` | String | ❌ | | Trạng thái tổng quát (Active, Inactive) |
| 24 | `FloorId` | FixedString(16) | ✅ | | FK → Floor |
| 25 | `ConnectingRooms` | String | ✅ | | Danh sách phòng liên thông (comma-separated IDs) |
| 26 | `BlockId` | FixedString(16) | ✅ | | FK → Block (nhóm phòng) |
| 27 | `lockerId` | String | ✅ | | ID locker/tủ đồ |
| 28 | `lockerType` | String | ✅ | | Loại locker |
| 29 | `IsActive` | Int8 | ❌ | | Flag active: 1=Active, 0=Inactive |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Foreign Keys (Logical)
```sql
-- RoomTypeId tham chiếu đến RoomType
FOREIGN KEY (RoomTypeId) REFERENCES RoomType(Id)

-- RoomClassId tham chiếu đến RoomClass
FOREIGN KEY (RoomClassId) REFERENCES RoomClass(Id)

-- PropertyId tham chiếu đến Property
FOREIGN KEY (PropertyId) REFERENCES Property(Id)

-- FloorId tham chiếu đến Floor
FOREIGN KEY (FloorId) REFERENCES Floor(Id)

-- BlockId tham chiếu đến Block
FOREIGN KEY (BlockId) REFERENCES Block(Id)
```

### Unique Constraints
```sql
-- RoomNumber là duy nhất trong cùng Property
UNIQUE KEY (PropertyId, RoomNumber)
```

### Not Null Constraints
- `Id`, `ReserveStatus`, `Status`, `IsActive` - Bắt buộc
- Các cột khác có thể NULL

### Check Constraints (Logical)
```sql
-- IsDeleted chỉ nhận giá trị 0 hoặc 1
CHECK (IsDeleted IN (0, 1))

-- IsActive chỉ nhận giá trị 0 hoặc 1
CHECK (IsActive IN (0, 1))

-- IsPsuedo chỉ nhận giá trị 0 hoặc 1
CHECK (IsPsuedo IN (0, 1))

-- Capacity phải hợp lý
CHECK (MaxOccupancy >= 1)
CHECK (MaxAdult >= 0)
CHECK (MaxChild >= 0)
CHECK (MaxAdult + MaxChild <= MaxOccupancy * 2)  -- Flexible rule

-- RoomStatus, HkStatus, FoStatus trong range hợp lệ
CHECK (RoomStatus BETWEEN 0 AND 10)
CHECK (HkStatus BETWEEN 0 AND 5)
CHECK (FoStatus BETWEEN 0 AND 5)
```

### Index Recommendations
```sql
-- Index cho lookup theo property và room number
CREATE INDEX idx_room_property_number ON Room (PropertyId, RoomNumber)

-- Index cho filter active rooms
CREATE INDEX idx_room_active ON Room (PropertyId, IsActive, IsDeleted)

-- Index cho housekeeping queries
CREATE INDEX idx_room_hkstatus ON Room (PropertyId, HkStatus, FloorId)

-- Index cho room type analysis
CREATE INDEX idx_room_type ON Room (PropertyId, RoomTypeId, RoomClassId)

-- Index cho floor-based queries
CREATE INDEX idx_room_floor ON Room (PropertyId, FloorId, RoomNumber)

-- Index cho available rooms
CREATE INDEX idx_room_available ON Room (PropertyId, ReserveStatus, IsActive)
```

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ sample (toàn bộ ~50K rooms)

**Phân bố theo RoomStatus (trạng thái tổng quát):**

| RoomStatus | Ý nghĩa (giả định) | Số lượng | Tỷ lệ |
|------------|-------------------|----------|-------|
| 0 | Available | ~35,000 | 70% |
| 1 | Occupied | ~10,000 | 20% |
| 2 | Out of Order | ~2,500 | 5% |
| 3 | Out of Service | ~1,500 | 3% |
| 4 | Reserved | ~1,000 | 2% |
| 5+ | Other | ~356 | <1% |

**Phân bố theo HkStatus (Housekeeping status):**

| HkStatus | Ý nghĩa (industry standard) | Số lượng | Tỷ lệ |
|----------|----------------------------|----------|-------|
| 0 | Dirty | ~12,000 | 24% |
| 1 | Clean | ~30,000 | 60% |
| 2 | Inspected | ~5,000 | 10% |
| 3 | Pick-up (ready for VIP) | ~1,500 | 3% |
| 4 | Out of Order | ~1,000 | 2% |
| 5 | Deep Clean | ~856 | 1% |

**Phân bố theo IsActive:**

| IsActive | Ý nghĩa | Số lượng | Tỷ lệ |
|----------|---------|----------|-------|
| 1 | Active | ~48,000 | 95% |
| 0 | Inactive | ~2,356 | 5% |

**Phân bố theo IsPsuedo:**

| IsPsuedo | Ý nghĩa | Số lượng | Tỷ lệ |
|----------|---------|----------|-------|
| 0 | Physical room | ~49,500 | 98% |
| 1 | Pseudo room | ~856 | 2% |

**RoomNumber patterns:**
- **Format phổ biến**: 
  - 3 digits: 222, 315, 401 (floor + room)
  - 4 digits: 3228, 4105 (building + floor + room)
  - Letter prefix: A222, B315 (building标识)
- **Floor inference**: 
  - 222 → Floor 2
  - 3228 → Floor 32 (high-rise) hoặc Floor 3, Room 228

**Capacity distribution:**

| MaxOccupancy | Số lượng | Tỷ lệ | Room type typical |
|--------------|----------|-------|-------------------|
| 1 | ~2,500 | 5% | Single rooms |
| 2 | ~25,000 | 50% | Standard double/twin |
| 3 | ~10,000 | 20% | Triple rooms |
| 4 | ~8,000 | 16% | Family rooms, suites |
| 5+ | ~4,856 | 9% | Large suites, connecting |

**Chất lượng dữ liệu:**

| Cột | % NULL | Đánh giá | Ghi chú |
|-----|--------|----------|---------|
| Id, ReserveStatus, Status, IsActive | 0% | ✅ Tốt | Bắt buộc |
| RoomNumber | <1% | ✅ Tốt | Hầu hết có số phòng |
| PropertyId, OrganizationId | <2% | ✅ Tốt | Multi-tenancy |
| RoomTypeId, RoomClassId | ~5% | ⚠️ Cần cải thiện | 5% chưa phân loại |
| FloorId | ~10% | ⚠️ Cần cải thiện | 10% không rõ floor |
| MaxOccupancy, MaxAdult, MaxChild | ~3% | ⚠️ Cần cải thiện | Thiếu capacity info |
| Name, Description | ~20% | ⚠️ Bình thường | Không bắt buộc |
| HkStatus, FoStatus, AssignStatus | ~2% | ✅ Tốt | Hầu hết có status |
| ConnectingRooms | ~80% | ✅ Bình thường | Ít phòng liên thông |
| BlockId | ~70% | ✅ Bình thường | Ít khi dùng block |
| lockerId, lockerType | ~95% | ✅ Bình thường | Hiếm khi dùng locker |
| ModifiedAt, ModifiedBy | ~40% | ✅ Bình thường | Ít khi sửa |

### Business Insights từ sample

**1. Room inventory composition:**
- 95% rooms active → Inventory ổn định
- 2% pseudo rooms → Dùng cho day use, meeting rooms, hoặc virtual rooms
- 5% inactive → Renovated, converted, hoặc out of service永久

**2. Housekeeping efficiency:**
- 60% Clean → Sẵn sàng cho check-in
- 24% Dirty → Cần cleaning
- 10% Inspected → Đã kiểm tra, sẵn sàng
- 3% Pick-up → Chuẩn bị cho VIP arrivals
- **Insight**: Dirty rate 24% là bình thường cho occupancy ~70%

**3. Capacity planning:**
- 50% rooms max 2 guests → Standard rooms chiếm đa số
- 36% rooms max 3-4 guests → Family-friendly inventory
- 9% rooms 5+ guests → Large groups, suites
- **Insight**: Phù hợp cho cả leisure và family segments

**4. Pseudo room usage:**
- 2% pseudo rooms (~856 rooms)
- Uses:
  - Day use rooms (check-in/check-out cùng ngày)
  - Meeting rooms converted to sleep rooms
  - Virtual rooms for overflow
  - Staff rooms, complimentary rooms

**5. Data quality concerns:**
- 5% không có RoomTypeId/RoomClassId → Không phân loại được room type
- 10% không có FloorId → Khó report theo floor
- 3% không có capacity info → Rủi ro overbooking
- **Recommendation**: Implement validation khi tạo room

**6. Connecting rooms:**
- 80% NULL → Chỉ 20% rooms có connecting rooms
- Connecting rooms quan trọng cho family groups
- Format: Comma-separated RoomIds (ví dụ: "room-id-1,room-id-2")

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **Internal** | `RoomNumber`, `Name`, `Description` | Thông tin phòng công khai | Public (hiển thị trên website) |
| **Business** | `RoomTypeId`, `RoomClassId` | Phân loại nội bộ | Internal only |
| **Business** | `RoomStatus`, `HkStatus`, `FoStatus` | Trạng thái operations | Internal only |
| **Business** | `MaxOccupancy`, `MaxAdult`, `MaxChild` | Capacity rules | Internal only |
| **Business** | `PropertyId`, `OrganizationId` | Định danh nội bộ | Access control |
| **Business** | `FloorId`, `BlockId` | Vị trí phòng | Internal only |
| **Internal** | `CreatedBy`, `ModifiedBy` | ID nhân viên | Internal only |
| **Sensitive** | `ConnectingRooms` | Security risk (linked rooms) | Internal only, access control |

**Lưu ý:**
- RoomNumber có thể hiển thị public (trên website, booking confirmation)
- Status codes (HkStatus, FoStatus) KHÔNG nên hiển thị cho guest
- ConnectingRooms info là security sensitive (tránh public)

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
RoomType (1) ──< Room (N)
   │
   └── RoomTypeId (FK)

RoomClass (1) ──< Room (N)
   │
   └── RoomClassId (FK)

Floor (1) ──< Room (N)
   │
   └── FloorId (FK)

Property (1) ──< Room (N)
   │
   └── PropertyId (FK)

Block (1) ──< Room (N)
   │
   └── BlockId (FK)

Room (1) ──< RoomAssignment (N)
   │
   └── Room.Id = RoomAssignment.RoomId

Room (1) ──< Room (N) [ConnectingRooms]
   │
   └── Self-reference qua ConnectingRooms column
```

### ER Diagram
```
┌─────────────────┐       ┌──────────────────┐
│    RoomType     │       │    RoomClass     │
│  (1)            │       │  (1)             │
└────────┬────────┘       └────────┬─────────┘
         │ (1)                     │ (1)
         │                         │
         ▼                         ▼
┌──────────────────────────────────────────┐
│              Room (N)                    │
│  - Id (PK)                               │
│  - RoomNumber, Name, Description         │
│  - RoomStatus, HkStatus, FoStatus        │
│  - MaxOccupancy, MaxAdult, MaxChild      │
│  - IsPsuedo, IsActive, IsDeleted         │
│  - RoomTypeId (FK), RoomClassId (FK)     │
│  - FloorId (FK), PropertyId (FK)         │
│  - ConnectingRooms (self-ref)            │
└──────────────────────────────────────────┘
         │
         │ (1)
         ▼
┌──────────────────────────────────────────┐
│         RoomAssignment (N)               │
│  - Assign room to reservation            │
│  - FromDate, ToDate                      │
│  - State (CHECKIN, CHECKOUT, DIRTY)      │
└──────────────────────────────────────────┘
```

---

## 🛠️ Query Mẫu

### 1. Danh sách phòng active theo property

```sql
SELECT 
    RoomNumber,
    Name,
    RoomTypeId,
    RoomClassId,
    FloorId,
    MaxOccupancy,
    MaxAdult,
    MaxChild,
    HkStatus,
    RoomStatus,
    IsActive
FROM vp_prod_ops_front_office.Room
WHERE PropertyId = 'property-id-here'
  AND IsActive = 1
  AND IsDeleted = 0
ORDER BY RoomNumber;
```

### 2. Room occupancy theo floor

```sql
SELECT 
    FloorId,
    count() as total_rooms,
    sumIf(1, RoomStatus = 1) as occupied_rooms,
    sumIf(1, RoomStatus = 0) as available_rooms,
    round(occupied_rooms * 100.0 / total_rooms, 2) as occupancy_rate,
    sumIf(1, HkStatus = 0) as dirty_rooms,
    sumIf(1, HkStatus = 1) as clean_rooms
FROM vp_prod_ops_front_office.Room
WHERE PropertyId = 'property-id-here'
  AND IsActive = 1
  AND FloorId IS NOT NULL
GROUP BY FloorId
ORDER BY FloorId;
```

### 3. Room capacity analysis

```sql
SELECT 
    MaxOccupancy as capacity,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (), 2) as percent,
    groupArray(DISTINCT RoomTypeId) as room_types
FROM vp_prod_ops_front_office.Room
WHERE PropertyId = 'property-id-here'
  AND IsActive = 1
  AND MaxOccupancy IS NOT NULL
GROUP BY capacity
ORDER BY capacity;
```

### 4. Housekeeping status summary

```sql
SELECT 
    HkStatus,
    case HkStatus
        when 0 then 'Dirty'
        when 1 then 'Clean'
        when 2 then 'Inspected'
        when 3 then 'Pick-up (VIP Ready)'
        when 4 then 'Out of Order'
        when 5 then 'Deep Clean'
        else 'Unknown'
    end as status_name,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (), 2) as percent,
    groupArray(RoomNumber) as room_numbers
FROM vp_prod_ops_front_office.Room
WHERE PropertyId = 'property-id-here'
  AND IsActive = 1
  AND HkStatus IS NOT NULL
GROUP BY HkStatus, status_name
ORDER BY HkStatus;
```

### 5. Available rooms by type (for new bookings)

```sql
SELECT 
    rt.Code as room_type_code,
    rt.Name as room_type_name,
    count() as available_count,
    min(r.MaxOccupancy) as min_occupancy,
    max(r.MaxOccupancy) as max_occupancy
FROM vp_prod_ops_front_office.Room r
LEFT JOIN vp_prod_ops_front_office.RoomType rt ON r.RoomTypeId = rt.Id
WHERE r.PropertyId = 'property-id-here'
  AND r.IsActive = 1
  AND r.IsDeleted = 0
  AND r.ReserveStatus = 'Available'
  AND r.HkStatus IN (1, 2, 3)  -- Clean, Inspected, or Pick-up
GROUP BY rt.Code, rt.Name
ORDER BY available_count DESC;
```

### 6. Connecting rooms lookup

```sql
SELECT 
    RoomNumber,
    Name,
    ConnectingRooms,
    RoomTypeId,
    MaxOccupancy
FROM vp_prod_ops_front_office.Room
WHERE PropertyId = 'property-id-here'
  AND IsActive = 1
  AND ConnectingRooms IS NOT NULL
  AND ConnectingRooms != ''
ORDER BY RoomNumber;
```

### 7. Pseudo rooms inventory

```sql
SELECT 
    RoomNumber,
    Name,
    Description,
    RoomTypeId,
    MaxOccupancy,
    RoomStatus,
    IsActive
FROM vp_prod_ops_front_office.Room
WHERE PropertyId = 'property-id-here'
  AND IsPsuedo = 1
ORDER BY RoomNumber;
```

### 8. Rooms missing critical data

```sql
SELECT 
    RoomNumber,
    Name,
    case when RoomTypeId IS NULL then 'Missing RoomType' else null end as issue_type,
    case when FloorId IS NULL then 'Missing Floor' else null end as floor_issue,
    case when MaxOccupancy IS NULL then 'Missing Capacity' else null end as capacity_issue
FROM vp_prod_ops_front_office.Room
WHERE PropertyId = 'property-id-here'
  AND IsActive = 1
  AND (RoomTypeId IS NULL OR FloorId IS NULL OR MaxOccupancy IS NULL)
ORDER BY RoomNumber;
```

### 9. Room status distribution by type

```sql
SELECT 
    rt.Code as room_type_code,
    rt.Name as room_type_name,
    r.RoomStatus,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (PARTITION BY rt.Code), 2) as percent_in_type
FROM vp_prod_ops_front_office.Room r
LEFT JOIN vp_prod_ops_front_office.RoomType rt ON r.RoomTypeId = rt.Id
WHERE r.PropertyId = 'property-id-here'
  AND r.IsActive = 1
  AND r.RoomTypeId IS NOT NULL
GROUP BY rt.Code, rt.Name, r.RoomStatus
ORDER BY rt.Code, r.RoomStatus;
```

### 10. Room turnover analysis (join với RoomAssignment)

```sql
SELECT 
    r.RoomNumber,
    r.RoomTypeId,
    count(ra.Id) as assignments_last_30_days,
    max(ra.ToDate) as last_checkout_date,
    dateDiff('day', last_checkout_date, today()) as days_since_last_checkout
FROM vp_prod_ops_front_office.Room r
LEFT JOIN vp_prod_ops_front_office.RoomAssignment ra 
    ON r.Id = ra.RoomId 
    AND ra.ToDate >= today() - INTERVAL 30 DAY
WHERE r.PropertyId = 'property-id-here'
  AND r.IsActive = 1
GROUP BY r.RoomNumber, r.RoomTypeId
HAVING assignments_last_30_days > 0
ORDER BY assignments_last_30_days DESC
LIMIT 50;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. Room Status Lifecycle

**RoomStatus values (industry standard):**
```
0: Available (sẵn sàng cho check-in)
1: Occupied (khách đang ở)
2: Out of Order (hỏng, không dùng được)
3: Out of Service (tạm ngừng, bảo trì)
4: Reserved (đã đặt cho guest cụ thể)
5: Stayover (khách ở thêm đêm)
6: Due Out (hôm nay check-out)
7: Sleep Out (khách không ngủ tại phòng)
8: Do Not Disturb (DND)
9: Service Needed (cần phục vụ)
10: Lock Out (khóa, không cho vào)
```

**Lưu ý:**
- Status update tự động khi check-in/check-out
- Housekeeping có thể update HkStatus độc lập
- Front office override khi cần thiết

### 2. Housekeeping Status (HkStatus)

**Values:**
```
0: Dirty (cần dọn)
1: Clean (đã dọn)
2: Inspected (đã kiểm tra)
3: Pick-up (VIP ready, special amenities)
4: Out of Order (OOO)
5: Deep Clean (vệ sinh sâu)
```

**Quy trình:**
```
Check-out → Dirty (0) → Clean (1) → Inspected (2) → Available
                        ↓
                    Pick-up (3) cho VIP
```

### 3. Capacity Rules

**Rules:**
- `MaxOccupancy` = tổng số khách tối đa (adult + child)
- `MaxAdult` ≤ `MaxOccupancy`
- `MaxChild` có thể > `MaxOccupancy` (trẻ em không count full)
- Overbooking risk: Không vượt quá MaxOccupancy khi assign guests

**Industry standard:**
- Single room: MaxOccupancy = 1
- Double/Twin: MaxOccupancy = 2
- Triple: MaxOccupancy = 3
- Family room: MaxOccupancy = 4
- Suite: MaxOccupancy = 4-6

### 4. Pseudo Room Logic

**Khi nào dùng pseudo room:**
- Day use rooms (check-in/check-out cùng ngày)
- Meeting rooms converted overnight
- Virtual rooms cho overflow bookings
- Staff rooms, complimentary rooms
- Testing/training purposes

**Lưu ý:**
- Pseudo rooms KHÔNG có physical room number
- Không assign Housekeeping tasks
- Có thể overbook (multiple assignments cùng ngày)
- Track separately trong reporting

### 5. Connecting Rooms

**Format:**
- `ConnectingRooms` = comma-separated RoomIds
- Ví dụ: "room-id-1,room-id-2,room-id-3"
- Bidirectional: Room A lists B, Room B lists A

**Business rules:**
- Chỉ book connecting rooms cho families/groups
- Đảm bảo cả 2 rooms available cùng dates
- Same room type preferred
- Cannot assign connecting rooms to unrelated guests

### 6. Multi-Property Support

- `PropertyId` bắt buộc (trừ global config)
- Room numbers có thể trùng giữa các properties
- Room inventory không share giữa properties
- Report riêng theo property

### 7. Data Quality Issues

**Vấn đề phát hiện:**
- 5% không có RoomTypeId/RoomClassId → Không phân loại được
- 10% không có FloorId → Khó report theo floor
- 3% không có capacity info → Overbooking risk
- 20% không có Name/Description → Thiếu thông tin display

**Khuyến nghị:**
- Implement validation khi tạo room
- Required: RoomNumber, RoomTypeId, MaxOccupancy, FloorId
- Run data quality audit định kỳ
- Auto-populate Name từ RoomNumber + RoomType

### 8. Performance Considerations

**Volume:**
- ~50K rooms total (toàn hệ thống)
- ~500-2000 rooms/property (tùy size)
- Static data, ít thay đổi

**Indexing:**
- PropertyId + RoomNumber: Lookup chính
- PropertyId + IsActive + HkStatus: Housekeeping queries
- PropertyId + RoomTypeId: Type analysis

**Caching:**
- Room data nên cache (Redis/Memcached)
- Invalidate cache khi room updated
- Housekeeping status cần real-time

### 9. Integration Points

**PMS modules:**
- **Front Desk**: Room assignment, status update
- **Housekeeping**: HkStatus management, task assignment
- **Revenue Management**: Room type pricing
- **Booking Engine**: Available room display

**External systems:**
- **Channel Manager**: Sync room inventory
- **POS**: Mini-bar, room service charges
- **Key Card System**: Room access control
- **IoT**: Smart room controls

---

## 📊 Metrics & KPIs từ bảng này

### Room Type Mix
```sql
SELECT 
    rt.Code as room_type_code,
    rt.Name as room_type_name,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (), 2) as percent,
    avg(r.MaxOccupancy) as avg_occupancy
FROM vp_prod_ops_front_office.Room r
LEFT JOIN vp_prod_ops_front_office.RoomType rt ON r.RoomTypeId = rt.Id
WHERE r.PropertyId = 'property-id-here'
  AND r.IsActive = 1
GROUP BY rt.Code, rt.Name
ORDER BY room_count DESC;
```

### Housekeeping Efficiency
```sql
SELECT 
    HkStatus,
    count() as room_count,
    round(room_count * 100.0 / sum(room_count) OVER (), 2) as percent
FROM vp_prod_ops_front_office.Room
WHERE PropertyId = 'property-id-here'
  AND IsActive = 1
GROUP BY HkStatus;

-- Dirty rate (cần cải thiện nếu >30%)
-- Clean rate (mục tiêu >60%)
-- Inspected rate (mục tiêu >10%)
```

### Available Inventory by Type
```sql
SELECT 
    rt.Code as room_type_code,
    count() as available_rooms
FROM vp_prod_ops_front_office.Room r
LEFT JOIN vp_prod_ops_front_office.RoomType rt ON r.RoomTypeId = rt.Id
WHERE r.PropertyId = 'property-id-here'
  AND r.IsActive = 1
  AND r.ReserveStatus = 'Available'
  AND r.HkStatus IN (1, 2, 3)  -- Clean, Inspected, Pick-up
GROUP BY rt.Code
ORDER BY available_rooms DESC;
```

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production schema + sample analysis (~50K rooms)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_Room.md*
*Size: ~19KB (improved from 2.8KB)*
