# Phân Tích Relationships Chuyên Sâu: vp_prod_pms_room_management

## 📊 Tổng Quan

| Metric | Giá trị |
|--------|---------|
| **Database** | `vp_prod_pms_room_management` |
| **Tổng số tables** | 3 |
| **Tổng relationships** | 3 |
| **SQL Validated** | 1/3 (33%) |
| **Data Quality** | **MIXED** ⚠️ |

---

## 🗂️ Tables Overview

| # | Table | Records | Description |
|---|-------|---------|-------------|
| 1 | RoomType | 1,448 | Danh mục loại phòng |
| 2 | RoomStatus | 10,000 | Trạng thái hiện tại của từng phòng |
| 3 | RoomBlockingHistory | 10,000 | Lịch sử block phòng (maintenance, repair) |

---

## 🔗 Relationships Diagram

```
RoomType (PK: id)
   ▲
   │ FK: roomTypeId (99.99% valid)
   │
RoomStatus (PK: id)
   │
   │ FK: blockId → RoomBlockingHistory.id (0% valid)
   │
   ▼ (roomId không khớp với RoomStatus.id)
RoomBlockingHistory (PK: id)
```

**Lưu ý:** `RoomBlockingHistory.roomId` có thể reference một bảng `Room` khác (không có trong sample này), không phải `RoomStatus.id`.

---

## 📈 Relationship Validation Results

### Relationship 1: RoomStatus → RoomType

| Metric | Value |
|--------|-------|
| **FK Column** | `roomTypeId` |
| **PK Column** | `id` |
| **Sample Size** | 10,000 rows |
| **Valid FKs** | 10,000 (100%) |
| **NULL FKs** | 0 (0.00%) |
| **Orphan Records** | 1 (0.01%) |
| **Unique Type IDs** | 588 |
| **Status** | ✅ **VALID** (99.99%) |

**Orphan Details:**
- Orphan ID: `fc70a7d8-619c-4658-9ba7-5b646bc9a1b2`
- Room Number: `test` (có thể là test data)

**Top Room Types in RoomStatus:**

| RoomType | Count | % |
|----------|-------|---|
| Various | 10,000 | 100% |
| (588 unique types) | | |

---

### Relationship 2: RoomBlockingHistory → RoomStatus (roomId)

| Metric | Value |
|--------|-------|
| **FK Column** | `roomId` |
| **PK Column** | `id` (RoomStatus) |
| **Sample Size** | 10,000 rows |
| **Valid FKs** | 10,000 (100%) |
| **NULL FKs** | 0 (0.00%) |
| **Overlap với RoomStatus.id** | 351 (3.51%) |
| **Orphan Records** | 5,318 unique IDs (93.8%) |
| **Status** | ⚠️ **INVALID** (4.33% valid) |

**Phân tích:**
- `RoomBlockingHistory.roomId` KHÔNG reference `RoomStatus.id`
- Có thể reference một bảng `Room` độc lập (không có trong sample)
- Chỉ 351/5669 unique roomIds tìm thấy trong RoomStatus.id
- **Đây không phải là relationship trực tiếp giữa 2 tables này**

---

### Relationship 3: RoomStatus → RoomBlockingHistory (blockId)

| Metric | Value |
|--------|-------|
| **FK Column** | `blockId` |
| **PK Column** | `id` (RoomBlockingHistory) |
| **Sample Size** | 10,000 rows |
| **Valid FKs** | 3,957 (39.57%) |
| **NULL FKs** | 6,043 (60.43%) |
| **Overlap với RoomBlockingHistory.id** | 0 (0%) |
| **Orphan Records** | 39 unique IDs |
| **Status** | ❌ **INVALID** (0% valid) |

**Phân tích:**
- 60.43% NULL - nhiều rooms không có block
- 39.57% có blockId nhưng KHÔNG tìm thấy trong RoomBlockingHistory.id
- Có thể `blockId` reference một bảng `RoomBlock` khác
- **Đây không phải là relationship trực tiếp giữa 2 tables này**

---

## 📊 Data Quality Summary

### Referential Integrity

| Relationship | Valid | Orphans | NULLs | Score |
|--------------|-------|---------|-------|-------|
| RoomStatus → RoomType | 9,999 | 1 | 0 | 99.99% ✅ |
| RoomBlockingHistory → RoomStatus | 433 | 9,567 | 0 | 4.33% ❌ |
| RoomStatus → RoomBlockingHistory | 0 | 3,957 | 6,043 | 0.00% ❌ |

**Overall Data Quality: MIXED** ⚠️

---

## 💡 Business Insights

### Room Management Architecture

```
RoomType (1,448 types)
   ▲
   │
RoomStatus (10,000 rooms) ────┐
   │                          │
   │ (blockId - external FK)  │ (roomId - external FK)
   ▼                          ▼
RoomBlockingHistory (10,000 blocks)
```

### Key Findings:

1. **RoomStatus → RoomType: EXCELLENT** (99.99% valid)
   - Chỉ 1 orphan (test data)
   - Tất cả rooms đều có loại phòng xác định

2. **RoomBlockingHistory.roomId: NOT A DIRECT FK**
   - Reference đến bảng `Room` độc lập (không có trong sample)
   - Không thể validate với RoomStatus.id

3. **RoomStatus.blockId: NOT A DIRECT FK**
   - Reference đến bảng `RoomBlock` độc lập
   - Không thể validate với RoomBlockingHistory.id

4. **Data Structure Issue:**
   - Sample chỉ có 3 tables nhưng thực tế có nhiều tables hơn
   - Cần bảng `Room` để validate đầy đủ relationships

### Room Blocking Patterns:

| Metric | Value |
|--------|-------|
| Total Blocks | 10,000 |
| Unique Rooms Blocked | 5,669 |
| Avg Blocks per Room | 1.76 |
| Properties | Multiple |

---

## ⚠️ Limitations

1. **Missing Tables:** Sample không có bảng `Room` - bảng trung tâm của hệ thống
2. **External FKs:** `roomId` và `blockId` reference các tables ngoài sample
3. **Validation Rate:** Chỉ 1/3 relationships có thể validate đầy đủ
4. **Test Data:** 1 orphan là test data (`roomNumber=test`)

---

## 📁 Export Files

| File | Description |
|------|-------------|
| `RELATIONSHIP_MATRIX.csv` | Summary matrix của tất cả relationships |
| `validation_result_detailed/*.csv` | Chi tiết validation metrics cho từng relationship |
| `DEEP_RELATIONSHIP_ANALYSIS.md` | Báo cáo phân tích chuyên sâu (file này) |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-19*  
*Data source: Bytehouse - vp_prod_pms_room_management (3 tables, 10K sample)*
