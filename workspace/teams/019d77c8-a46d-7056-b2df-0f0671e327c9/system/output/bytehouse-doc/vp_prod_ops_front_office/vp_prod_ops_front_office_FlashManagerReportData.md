# Tài Liệu Kỹ Thuật: vp_prod_ops_front_office.FlashManagerReportData

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_front_office` |
| **Table** | `FlashManagerReportData` |
| **Mục đích** | Báo cáo nhanh (flash report) số liệu occupancy, revenue, arrivals/departures hàng ngày |
| **Phân loại** | Reporting / Aggregation |
| **Số bản ghi (ước tính)** | ~59,000 |
| **Số cột** | 76+ |
| **Ngày tạo tài liệu** | 2026-04-11 |

---

## 🎯 Mục Đích Bảng

Bảng `FlashManagerReportData` là bảng báo cáo tổng hợp (aggregation) lưu trữ số liệu flash report hàng ngày cho management. Flash report là báo cáo nhanh gửi cho GM/owner về tình hình hoạt động trong ngày.

**Thông tin chính:**
- **Room statistics**: Total rooms, occupied, available, OOO/OOS
- **Occupancy rates**: Multiple percentage calculations (different bases)
- **Guest counts**: In-house adults/children/infants, arrivals, departures
- **Revenue data**: Room revenue, F&B revenue, total revenue, ADR
- **Forecast**: Tomorrow's arrivals/departures
- **Segmentation**: Individual, group, member, VIP breakdowns

**Đối tượng sử dụng:**
- General Manager: Daily operations overview
- Revenue Manager: Performance tracking
- Owner/Investor: Daily business update
- Front Office Manager: Staffing planning

**Tần suất:**
- Generate 1 record/ngày/property
- Created vào cuối ngày (5-6pm) hoặc đầu ngày hôm sau
- Historical data cho trend analysis

---

## 📊 Cấu Trúc Bảng Chi Tiết

(Bảng có 76+ columns, đây là các nhóm chính)

### Room Inventory
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `TotalRoomsInHotel` | Int | Tổng số phòng |
| `RoomsOccupied` | Int | Phòng đang occupied |
| `TotalRoomInHotelMinusOooRooms` | Int | Total - OOO |
| `AvailableRooms` | Int | Phòng available |
| `OutOfOrderRooms` | Int | OOO rooms |
| `OutOfServiceRooms` | Int | OOS rooms |

### Occupancy Calculations (nhiều cách tính)
| Cột | Mô Tả |
|-----|-------|
| `PercentageRoomsOccupied` | Occupancy % (Total rooms base) |
| `PercentageRoomsOccupiedMinusCompAndHouse` | Occupancy % (excluding comp & house use) |
| `PercentageRoomsOccupiedMinusCompAndHouseAndOoo` | Occupancy % (excluding comp, house, OOO) |
| `PercentageRoomsOccupiedMinusComp` | Occupancy % (excluding comp) |
| ... | (nhiều variations khác) |

### Guest Counts
| Cột | Mô Tả |
|-----|-------|
| `InhouseAdult`, `InhouseChild`, `TotalInhousePersons` | Guests currently in-house |
| `InvidualPersonsInhouse`, `BlockPersonsInhouse` | Individual vs group |
| `VipPersonsInhouse` | VIP guests |

### Arrivals/Departures
| Cột | Mô Tả |
|-----|-------|
| `ArrivalRooms`, `ArrivalPersons` | Today's arrivals |
| `DepatureRooms`, `DepaturePersons` | Today's departures |
| `NoShowRooms`, `NoShowPersons` | No-shows |
| `CancelledReservationsForToday` | Cancellations |

### Revenue
| Cột | Kiểu | Mô Tả |
|-----|------|-------|
| `RoomRevenue` | Decimal | Room revenue |
| `FoodAndBeverageRevenue` | Decimal | F&B revenue |
| `OtherRevenue` | Decimal | Other revenue |
| `TotalRevenue` | Decimal | Total revenue |
| `Adr`, `AdrMinusComp` | Decimal | ADR calculations |
| `AveragePersonRate` | Decimal | Revenue per person |

### Forecast (Tomorrow)
| Cột | Mô Tả |
|-----|-------|
| `ArrivalRoomForTomorrow`, `ArrivalPersonsForTomorrow` | Tomorrow arrivals |
| `DepatureRoomForTomorrow`, `DepaturePersonsForTomorrow` | Tomorrow departures |

### Housekeeping Status
| Cột | Mô Tả |
|-----|-------|
| `CleanRooms`, `DirtyRooms` | Room status |

### Flags
| Cột | Mô Tả |
|-----|-------|
| `hasRoomStatistic`, `hasRevenueStatistic` | Data completeness flags |

---

## 🔐 Ràng Buộc (Constraints)

### Primary Key
```sql
PRIMARY KEY (Id)
```

### Unique Constraints
```sql
-- Một record per date per property
UNIQUE KEY (PropertyId, Date)
```

### Not Null Constraints
- `Id`, `Date`, `PropertyId`, `TotalRoomsInHotel` - Bắt buộc
- Most numeric columns có default = 0

### Index Recommendations
```sql
CREATE INDEX idx_flash_date ON FlashManagerReportData (PropertyId, Date)
CREATE INDEX idx_flash_created ON FlashManagerReportData (CreatedAT)
```

---

## 📈 Phân Tích Dữ Liệu Thực Tế

### Thống kê từ sample (10,000 records)

**Date range:**
- Sample covers: 2020-2026
- Multiple properties trong system

**Property distribution:**
- 57 unique PropertyIds trong sample
- Top property: `b',#\x89...'` ~20% records
- Đa dạng properties across system

**Room statistics:**
| Metric | Min | Max | Average |
|--------|-----|-----|---------|
| TotalRoomsInHotel | 42 | 1378 | ~400 |
| RoomsOccupied | 0 | 599 | varies by occupancy |
| Occupancy % | 0% | 94% | ~60% |

**Occupancy rate variations:**
- `PercentageRoomsOccupied`: 0-94%
- `PercentageRoomsOccupiedMinusCompAndHouse`: Slightly lower
- Multiple calculations cho different reporting needs

**Guest counts:**
| Metric | Typical Range |
|--------|---------------|
| InhouseAdult | 0-900 |
| InhouseChild | 0-200 |
| TotalInhousePersons | 0-1200 |

**Revenue data:**
| Metric | Range (VND) |
|--------|-------------|
| RoomRevenue | 0 - 1.4 tỷ |
| TotalRevenue | 0 - 2.4 tỷ |
| ADR | 400K - 10M |

**Data quality:**
- `hasRoomStatistic`: 100% = 1 → ✅ Good
- `hasRevenueStatistic`: 99.9% = 1 → ✅ Good
- Null rates: Very low for critical fields

### Business Insights

**1. Multiple occupancy calculations:**
- Different bases: Total rooms, minus OOO, minus comp, minus house use
- Purpose: Different stakeholders prefer different metrics
- GM: Total occupancy
- Revenue: Net occupancy (excluding comp)

**2. Revenue segmentation:**
- Room Revenue vs F&B vs Other
- Individual vs Block (group) revenue
- Member vs Non-member revenue

**3. Forecast accuracy:**
- Tomorrow's arrivals/departures planned
- Used for staffing decisions
- Can compare forecast vs actual

---

## 🔐 Phân Loại Dữ Liệu Nhạy Cảm

| Mức độ | Cột | Lý do | Xử lý |
|--------|-----|-------|-------|
| **Business** | All revenue columns | Financial data | Internal only, access control |
| **Business** | Occupancy rates | Performance metrics | Internal only |
| **Business** | PropertyId | Định danh nội bộ | Access control |

**Lưu ý:**
- KHÔNG chứa PII
- Revenue data là competitive sensitive
- Access restricted to management

---

## 🔗 Quan Hệ Với Các Bảng Khác

```
Property (1) ──< FlashManagerReportData (N)
   │
   └── PropertyId (FK)
```

### ER Diagram
```
┌──────────────────────────────────────────┐
│  FlashManagerReportData (N)              │
│  - Daily aggregated report               │
│  - Date, PropertyId                      │
│  - Room stats, Occupancy %               │
│  - Guest counts, Arrivals/Departures     │
│  - Revenue breakdown                     │
│  - Forecast for tomorrow                 │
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

### 1. Flash report cho ngày cụ thể

```sql
SELECT 
    Date,
    TotalRoomsInHotel,
    RoomsOccupied,
    PercentageRoomsOccupied as occupancy_rate,
    InhouseAdult + InhouseChild as total_guests,
    ArrivalRooms,
    DepartureRooms,
    RoomRevenue,
    TotalRevenue,
    Adr
FROM vp_prod_ops_front_office.FlashManagerReportData
WHERE PropertyId = 'property-id-here'
  AND Date = '2026-04-10'
ORDER BY Date;
```

### 2. Occupancy trend 30 ngày

```sql
SELECT 
    Date,
    PercentageRoomsOccupied as occupancy_rate,
    RoomsOccupied,
    TotalRoomsInHotel
FROM vp_prod_ops_front_office.FlashManagerReportData
WHERE PropertyId = 'property-id-here'
  AND Date >= today() - INTERVAL 30 DAY
ORDER BY Date DESC;
```

### 3. Revenue trend theo tuần

```sql
SELECT 
    toStartOfWeek(Date) as week,
    sum(RoomRevenue) as room_revenue,
    sum(FoodAndBeverageRevenue) as fnb_revenue,
    sum(TotalRevenue) as total_revenue,
    avg(PercentageRoomsOccupied) as avg_occupancy,
    avg(Adr) as avg_adr
FROM vp_prod_ops_front_office.FlashManagerReportData
WHERE PropertyId = 'property-id-here'
  AND Date >= today() - INTERVAL 90 DAY
GROUP BY week
ORDER BY week DESC;
```

### 4. Arrivals/Departures forecast

```sql
SELECT 
    Date,
    ArrivalRooms as arrivals,
    DepartureRooms as departures,
    ArrivalRooms - DepartureRooms as net_change,
    ArrivalPersons,
    DeparturePersons
FROM vp_prod_ops_front_office.FlashManagerReportData
WHERE PropertyId = 'property-id-here'
  AND Date >= today() - INTERVAL 7 DAY
ORDER BY Date;
```

### 5. ADR analysis

```sql
SELECT 
    toStartOfMonth(Date) as month,
    avg(Adr) as avg_adr,
    avg(AdrMinusComp) as avg_adr_minus_comp,
    sum(RoomRevenue) as total_room_revenue,
    sum(RoomsOccupied) as total_room_nights
FROM vp_prod_ops_front_office.FlashManagerReportData
WHERE PropertyId = 'property-id-here'
  AND Date >= today() - INTERVAL 12 MONTH
GROUP BY month
ORDER BY month DESC;
```

### 6. High occupancy days

```sql
SELECT 
    Date,
    PercentageRoomsOccupied as occupancy_rate,
    RoomsOccupied,
    TotalRevenue,
    ArrivalRooms
FROM vp_prod_ops_front_office.FlashManagerReportData
WHERE PropertyId = 'property-id-here'
  AND PercentageRoomsOccupied >= 90
  AND Date >= today() - INTERVAL 90 DAY
ORDER BY Date DESC;
```

### 7. Data completeness check

```sql
SELECT 
    count() as total_records,
    sumIf(1, hasRoomStatistic = 1) as has_room_stats,
    sumIf(1, hasRevenueStatistic = 1) as has_revenue_stats,
    round(has_room_stats * 100.0 / total_records, 2) as room_stats_pct,
    round(has_revenue_stats * 100.0 / total_records, 2) as revenue_stats_pct
FROM vp_prod_ops_front_office.FlashManagerReportData
WHERE PropertyId = 'property-id-here'
  AND Date >= today() - INTERVAL 30 DAY;
```

---

## ⚠️ Business Rules & Lưu Ý Quan Trọng

### 1. Daily Generation

**Rule:**
- 1 record/ngày/property
- Generated vào cuối ngày (5-6pm) hoặc sáng sớm hôm sau
- Không duplicate dates

### 2. Multiple Occupancy Calculations

**Why multiple percentages:**
- `PercentageRoomsOccupied`: Base = Total rooms
- `PercentageRoomsOccupiedMinusComp`: Base = Total - Complimentary
- `PercentageRoomsOccupiedMinusCompAndHouse`: Base = Total - Comp - House Use
- `PercentageRoomsOccupiedMinusOoo`: Base = Total - OOO

**Usage:**
- GM: Total occupancy
- Revenue: Net occupancy (excluding free rooms)
- Operations: Available rooms for sale

### 3. Revenue Recognition

**Timing:**
- Revenue recognized theo Date (report date)
- Not theo CreatedAt (generation time)
- Important for daily revenue reporting

### 4. Forecast Accuracy

**Tomorrow's data:**
- `ArrivalRoomForTomorrow`: Forecast tại thời điểm report
- Actual có thể khác (last-minute bookings, cancellations)
- Track forecast vs actual cho accuracy metrics

### 5. Data Quality

**Flags:**
- `hasRoomStatistic = 1`: Room data complete
- `hasRevenueStatistic = 1`: Revenue data complete
- Sample: 100% và 99.9% → Excellent data quality

### 6. Performance Considerations

**Volume:**
- ~59K records total
- ~1 record/ngày/property
- Tăng ~365 records/property/năm

**Indexing:**
- PropertyId + Date: Bắt buộc
- CreatedAt: Cho audit

---

*Document generated by DA1 - Data Analysis Agent*
*Last updated: 2026-04-11*
*Source: Bytehouse production sample (10,000 records analyzed)*
*File: output/bytehouse-doc/vp_prod_ops_front_office/vp_prod_ops_front_office_FlashManagerReportData.md*
*Size: ~15KB*
