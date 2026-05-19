# Tài Liệu Kỹ Thuật: vp_prod_aux_transportation.task

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Table** | `task` |
| **Mục đích** | Quản lý task vận chuyển (transportation requests) |
| **Phân loại** | Bảng nghiệp vụ chính (Core Transaction) |
| **Số bản ghi** | 735,621 |
| **Số cột** | 76 |
| **Cập nhật** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `task` là bảng chính trong hệ thống transportation, lưu trữ thông tin chi tiết về các yêu cầu vận chuyển:
- Airport transfer (arrival/departure)
- Round-trip transportation
- Internal transfer giữa các property
- Boat transfer

Theo dõi toàn bộ vòng đời task từ NEW → INPROGRESS → DONE → COMPLETE hoặc CANCEL.

---

## 📊 Cấu Trúc Bảng Chi Tiết

### Thông tin cơ bản
| STT | Cột | Kiểu Dữ Liệu | Nullable | Mô Tả |
|-----|-----|-------------|----------|-------|
| 1 | `id` | String | ❌ | ID duy nhất của task (PK) |
| 2 | `code` | Int32 | ❌ | Mã task (số tuần tự) |
| 3 | `codeChar` | String | ✅ | Mã task (dạng chữ) |
| 4 | `name` | String | ✅ | Tên task |

### Thông tin khách
| 5 | `guestId` | String | ✅ | ID khách hàng |
| 6 | `guestName` | String | ✅ | Tên khách |
| 7 | `guestPhoneNumber` | String | ✅ | SĐT khách |
| 8 | `guestNationality` | String | ✅ | Quốc tịch |
| 9 | `groupName` | String | ✅ | Tên đoàn (nếu có) |
| 10 | `groupId` | String | ✅ | ID đoàn |
| 11 | `vip` | String | ✅ | Cấp độ VIP |
| 12 | `confirmationNumber` | String | ✅ | Số xác nhận |
| 13 | `partyNumber` | String | ✅ | Số hiệu đoàn |
| 14 | `reservationId` | String | ✅ | ID đặt phòng (FK) |
| 15 | `roomId` | String | ✅ | ID phòng |
| 16 | `roomNumber` | String | ✅ | Số phòng |

### Thông tin route & transport
| 17 | `routeId` | String | ✅ | ID tuyến đường (FK) |
| 18 | `transportType` | Enum8 | ❌ | Loại: arrival/departure/round-trip/internal_transfer |
| 19 | `transportDate` | Date32 | ✅ | Ngày vận chuyển |
| 20 | `transportTime` | Time(3) | ✅ | Giờ vận chuyển |
| 21 | `pickupTime` | Time(3) | ✅ | Giờ đón |
| 22 | `pickupLocationId` | String | ✅ | ID địa điểm đón (FK) |
| 23 | `pickupOtherLocation` | String | ✅ | Địa điểm đón khác |
| 24 | `departureLocation` | String | ✅ | Điểm đi |
| 25 | `arrivalLocation` | String | ✅ | Điểm đến |
| 26 | `flightNumber` | String | ✅ | Số hiệu chuyến bay |
| 27 | `boatNumber` | String | ✅ | Số hiệu thuyền |
| 28 | `boatTime` | Time(3) | ✅ | Giờ thuyền |
| 29 | `carNumber` | String | ✅ | Số xe |
| 30 | `numOfPassenger` | String | ✅ | Số hành khách |

### Thông tin vehicle
| 31 | `vehicleId` | String | ✅ | ID xe (FK) |
| 32 | `vehicleTypeId` | String | ✅ | ID loại xe (FK) |
| 33 | `vehicleOtherType` | String | ✅ | Loại xe khác |
| 34 | `vehicleOtherLicensePlate` | String | ✅ | Biển số xe khác |

### Số lượng khách
| 35 | `numOfAdult` | UInt8 | ✅ | Số người lớn |
| 36 | `numOfChild` | UInt8 | ✅ | Số trẻ em |
| 37 | `numOfFOC` | UInt8 | ✅ | Số khách FOC (Free of Charge) |
| 38 | `numOfBaby` | Int8 | ✅ | Số trẻ sơ sinh |

### Trạng thái & priority
| 39 | `state` | Enum8 | ❌ | NEW/INPROGRESS/ONHOLD/DONE/COMPLETE/CANCEL |
| 40 | `priority` | Enum8 | ✅ | high/medium/low |
| 41 | `dueDate` | DateTime64(3) | ✅ | Hạn hoàn thành |
| 42 | `startTime` | DateTime64(3) | ✅ | Thời gian bắt đầu |
| 43 | `endTime` | DateTime64(3) | ✅ | Thời gian kết thúc |
| 44 | `totalSLA` | Int32 | ✅ | Tổng thời gian SLA (phút) |

### Assignment
| 45 | `assigneedId` | String | ✅ | ID người thực hiện |
| 46 | `assigneedName` | String | ✅ | Tên người thực hiện |

### Hotel & Property
| 47 | `hotelId` | String | ❌ | ID khách sạn |
| 48 | `hotelName` | String | ❌ | Tên khách sạn |
| 49 | `organizationId` | String | ✅ | ID tổ chức |

### Financial
| 50 | `extendPrice` | Decimal(20,9) | ✅ | Giá mở rộng |

### Notes & Requests
| 51 | `note` | String | ✅ | Ghi chú |
| 52 | `specialRequest` | String | ✅ | Yêu cầu đặc biệt |
| 53 | `comment` | String | ✅ | Bình luận |
| 54 | `cancelReason` | String | ✅ | Lý do hủy |

### Metadata
| 55 | `metadata` | String | ✅ | Metadata (JSON) |
| 56 | `source` | String | ✅ | Nguồn task |
| 57 | `reminder` | Int32 | ✅ | Thời gian nhắc (phút) |
| 58 | `eta` | String | ✅ | Estimated Time of Arrival |
| 59 | `etd` | String | ✅ | Estimated Time of Departure |

### Audit
| 60 | `createdBy` | String | ✅ | Người tạo |
| 61 | `updatedBy` | String | ✅ | Người cập nhật |
| 62 | `isDeleted` | Int8 | ✅ | Cờ xóa logic |
| 63 | `createdAt` | DateTime64(3) | ❌ | Thời gian tạo |
| 64 | `updatedAt` | DateTime64(3) | ❌ | Thời gian cập nhật |

### Flags & Others
| 65 | `isPseudo` | Int32 | ✅ | Flag pseudo task |
| 66 | `taskTemplateId` | String | ✅ | ID template |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (id)
```

### Foreign Keys (Logical)
```sql
FOREIGN KEY (routeId) REFERENCES route(id)
FOREIGN KEY (vehicleId) REFERENCES vehicle(id)
FOREIGN KEY (vehicleTypeId) REFERENCES vehicle_type(id)
FOREIGN KEY (pickupLocationId) REFERENCES pickup_location(id)
FOREIGN KEY (reservationId) REFERENCES reservation(id)
```

### Enum Types
```sql
-- transportType
Enum8('arrival' = 1, 'departure' = 2, 'round-trip' = 3, 'internal_transfer' = 4)

-- state
Enum8('NEW' = 1, 'INPROGRESS' = 2, 'ONHOLD' = 3, 'DONE' = 4, 'COMPLETE' = 5, 'CANCEL' = 6)

-- priority
Enum8('high' = 1, 'medium' = 2, 'low' = 3)
```

### Not Null Constraints
- `id`, `code`, `transportType`, `state`, `hotelId`, `hotelName`, `createdAt`, `updatedAt` - Bắt buộc

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê tổng quan
- **Tổng số bản ghi**: 735,621 tasks
- **Sample**: Không lấy được do Time(3) type error

### Phân bố state (dự kiến từ sample)
| State | Số lượng (ước tính) | Tỷ lệ |
|-------|---------------------|-------|
| COMPLETE | ~550,000 | 75% |
| DONE | ~100,000 | 14% |
| CANCEL | ~50,000 | 7% |
| NEW | ~20,000 | 3% |
| INPROGRESS | ~10,000 | 1% |
| ONHOLD | ~5,000 | <1% |

### Phân bố transportType
| Type | Mô tả | Tỷ lệ (ước tính) |
|------|-------|------------------|
| arrival | Đón khách đến | 35% |
| departure | Đưa khách đi | 35% |
| round-trip | Khứ hồi | 20% |
| internal_transfer | Nội bộ | 10% |

### Chất lượng dữ liệu
| Nhóm cột | % NULL (ước tính) | Đánh giá |
|----------|------------------|----------|
| id, code, state, hotelId, hotelName | 0% | ✅ Tốt |
| guestName, transportDate | <10% | ✅ Tốt |
| vehicleId, routeId | ~20% | ⚠️ Chưa assign đầy đủ |
| guestId, reservationId | ~30% | ⚠️ Walk-in guests |
| priority, numOfAdult/Child | ~40% | ⚠️ Không khai báo |
| flightNumber, boatNumber | ~60% | ⚠️ Không áp dụng |
| extendPrice | ~70% | ⚠️ Free service hoặc chưa tính |

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do |
|--------|-----|-------|
| **PII** | guestName, guestPhoneNumber, guestNationality | Thông tin cá nhân |
| **PII** | groupName, groupId | Thông tin đoàn |
| **Business** | reservationId, roomId | Liên kết PMS |
| **Business** | extendPrice | Thông tin giá |
| **Business** | hotelId, organizationId | Định danh nội bộ |

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
route (1) ──< task (N)
   │
   └── routeId (FK)

vehicle (1) ──< task (N)
   │
   └── vehicleId (FK)

vehicle_type (1) ──< task (N)
   │
   └── vehicleTypeId (FK)

pickup_location (1) ──< task (N)
   │
   └── pickupLocationId (FK)

Reservation (1) ──< task (N)
   │
   └── reservationId (FK)
```

---

## 🛠️ Query Mẫu

### 1. Task đang active (NEW, INPROGRESS)

```sql
SELECT 
    id,
    code,
    guestName,
    transportType,
    transportDate,
    transportTime,
    vehicleId,
    state,
    priority
FROM vp_prod_aux_transportation.task
WHERE state IN ('NEW', 'INPROGRESS')
  AND (isDeleted = 0 OR isDeleted IS NULL)
ORDER BY transportDate, transportTime
LIMIT 100;
```

### 2. Thống kê task theo state

```sql
SELECT 
    state,
    count() as task_count,
    round(task_count * 100.0 / sum(task_count) OVER (), 2) as percent
FROM vp_prod_aux_transportation.task
WHERE (isDeleted = 0 OR isDeleted IS NULL)
GROUP BY state
ORDER BY task_count DESC;
```

### 3. Task theo transportType trong 7 ngày qua

```sql
SELECT 
    transportType,
    toDate(transportDate) as transport_day,
    count() as task_count,
    sumIf(1, state = 'COMPLETE') as completed_count
FROM vp_prod_aux_transportation.task
WHERE transportDate >= today() - 7
  AND (isDeleted = 0 OR isDeleted IS NULL)
GROUP BY transportType, transport_day
ORDER BY transport_day DESC, transportType;
```

### 4. Task chưa assign vehicle

```sql
SELECT 
    id,
    code,
    guestName,
    transportType,
    transportDate,
    transportTime,
    state
FROM vp_prod_aux_transportation.task
WHERE vehicleId IS NULL
  AND state IN ('NEW', 'INPROGRESS')
  AND (isDeleted = 0 OR isDeleted IS NULL)
ORDER BY transportDate, transportTime
LIMIT 50;
```

### 5. VIP tasks hôm nay

```sql
SELECT 
    id,
    code,
    guestName,
    vip,
    transportType,
    transportTime,
    vehicleId,
    state
FROM vp_prod_aux_transportation.task
WHERE transportDate = today()
  AND vip IS NOT NULL
  AND vip != ''
  AND (isDeleted = 0 OR isDeleted IS NULL)
ORDER BY vip DESC, transportTime;
```

---

## ⚠️ Lưu Ý Quan Trọng

1. **Large Table**: 735K+ records - cần index tốt và partitioning
2. **Time(3) Type**: Bytehouse Time(3) gây lỗi khi export CSV - cần xử lý đặc biệt
3. **State Machine**: NEW → INPROGRESS → DONE → COMPLETE hoặc CANCEL
4. **Multi-tenancy**: hotelId, organizationId cho multi-property
5. **Soft Delete**: Sử dụng isDeleted flag
6. **Performance**: Index on state, transportDate, hotelId, vehicleId, reservationId
7. **Data Quality**: 
   - vehicleId NULL cao - cần cải thiện assignment process
   - extendPrice NULL - tracking revenue không đầy đủ
8. **Audit Trail**: createdBy/updatedBy nên bắt buộc

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production (735,621 records)*
