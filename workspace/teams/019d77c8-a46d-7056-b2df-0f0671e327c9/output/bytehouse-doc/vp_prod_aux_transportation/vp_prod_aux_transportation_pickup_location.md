# Tài Liệu Kỹ Thuật: vp_prod_aux_transportation.pickup_location

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_aux_transportation` |
| **Table** | `pickup_location` |
| **Mục đích** | Lưu trữ danh sách địa điểm đón/trả khách cho dịch vụ vận chuyển |
| **Phân loại** | Secondary |

---

## 📊 Cấu Trúc Bảng Chi Tiết

**Tổng số trường:** 16  
**Tổng số bản ghi:** 360

### Nhóm 1: Trường Khóa và Định Danh

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 1 | `id` | String | ❌ | **PK** - Định danh location | ❌ |
| 2 | `name` | String | ❌ | Tên địa điểm | ❌ |

### Nhóm 2: Thông Tin Địa Chỉ

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 3 | `description` | Nullable(String) | ✅ | Mô tả chi tiết | ❌ |
| 4 | `address` | Nullable(String) | ❌ | Địa chỉ đầy đủ | ❌ |
| 5 | `city` | Nullable(String) | ✅ | Thành phố | ❌ |
| 6 | `countryCode` | Nullable(String) | ❌ | Mã quốc gia (VN, PH, KH) | ❌ |
| 7 | `stateCode` | Nullable(String) | ✅ | Mã tỉnh/thành | ❌ |
| 8 | `latitude` | Nullable(String) | ❌ | Vĩ độ | ❌ |
| 9 | `longitude` | Nullable(String) | ❌ | Kinh độ | ❌ |

### Nhóm 3: Thông Tin Tổ Chức

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 10 | `propertyId` | String | ❌ | FK - Property ID | ❌ |
| 11 | `organizationId` | String | ❌ | FK - Organization ID | ❌ |

### Nhóm 4: Audit Trail

| # | Trường | Kiểu Dữ Liệu | Null | Mô Tả | Nhạy Cảm |
|---|--------|-------------|------|-------|----------|
| 12 | `createdAt` | Nullable(DateTime64(3)) | ❌ | Thời gian tạo | ❌ |
| 13 | `updatedAt` | Nullable(DateTime64(3)) | ❌ | Thời gian cập nhật | ❌ |
| 14 | `createdBy` | Nullable(String) | ❌ | User tạo | ❌ |
| 15 | `updatedBy` | Nullable(String) | ✅ | User cập nhật | ❌ |
| 16 | `isDeleted` | Nullable(Int32) | ❌ | Soft delete flag (0: Active) | ❌ |

---

## 📈 Phân Tích Nhanh

### Số lượng bản ghi
- **Tổng:** 360 bản ghi

### Kiểm tra NULL các trường quan trọng

| Trường | Số NULL | Tỷ lệ | Đánh giá |
|--------|---------|-------|----------|
| id | 0 | 0.00% | ✅ Tốt |
| name | 0 | 0.00% | ✅ Tốt |
| address | 0 | 0.00% | ✅ Tốt |
| propertyId | 0 | 0.00% | ✅ Tốt |
| organizationId | 0 | 0.00% | ✅ Tốt |
| latitude | 0 | 0.00% | ✅ Tốt |
| longitude | 0 | 0.00% | ✅ Tốt |
| countryCode | 0 | 0.00% | ✅ Tốt |
| description | 283 | 78.61% | ⚠️ 79% không có mô tả |
| stateCode | 252 | 70.00% | ⚠️ 70% không có state |
| city | 244 | 67.78% | ⚠️ 68% không có city |

**Nhận xét:**
- Các trường chính (id, name, address, lat/long) 100% đầy đủ
- description 79% NULL - ít locations có mô tả chi tiết
- stateCode, city >67% NULL - thông tin địa lý không đầy đủ

### countryCode distribution

| Country | Count | Tỷ lệ |
|---------|-------|-------|
| VN | 351 | 97.50% |
| PH | 8 | 2.22% |
| KH | 1 | 0.28% |

**Nhận xét:**
- 97.5% locations tại Việt Nam
- 2.2% tại Philippines
- 0.3% tại Cambodia

### Top stateCode (VN provinces)

| StateCode | Count | Tỷ lệ | Province |
|-----------|-------|-------|----------|
| VN.KG | 52 | 14.44% | Kiên Giang |
| VN.NA | 16 | 4.44% | Nghệ An |
| VN.HC | 12 | 3.33% | Hà Nội |
| VN.KH | 8 | 2.22% | Khánh Hòa |
| VN.TT | 6 | 1.67% | Thừa Thiên Huế |

**Nhận xét:**
- Kiên Giang có nhiều locations nhất (52)
- Top 5 states chiếm 26% tổng số

### Top organizationId

| OrganizationId | Count | Tỷ lệ |
|----------------|-------|-------|
| 00000001-0000-0000-0000-000000000000 | 182 | 50.56% |
| 206e6567-5056-452e-b791-b0da17a28441 | 85 | 23.61% |
| 83e75dc5-517b-4851-b34d-bceb6bc0c21a | 83 | 23.06% |

**Nhận xét:**
- 3 organizations chiếm 97.2% locations
- Organization chính (0x01) chiếm 50.6%

### isDeleted distribution

| Value | Count | Tỷ lệ |
|-------|-------|-------|
| 0 | 357 | 99.17% |
| 1 | 3 | 0.83% |

**Nhận xét:**
- 99.2% locations đang active
- Chỉ 0.8% đã soft delete

### latitude/longitude stats

| Metric | Giá trị |
|--------|---------|
| Primary lat | 10.774433016853342 |
| Primary long | 106.64779915531892 |
| Count at primary | 358/360 (99.4%) |

**Nhận xét:**
- 99.4% locations tập trung tại 1 tọa độ (TP.HCM area)
- Chỉ 2 locations ở tọa độ khác

---

## 🛠️ Hướng Dẫn Query Mẫu

### 1. Lấy danh sách pickup locations active

```sql
SELECT id, name, address, city, countryCode, latitude, longitude
FROM vp_prod_aux_transportation.pickup_location
WHERE propertyId = {property_id}
  AND isDeleted = 0
ORDER BY name ASC;
```

### 2. Đếm locations theo country

```sql
SELECT countryCode, count() as location_count
FROM vp_prod_aux_transportation.pickup_location
WHERE isDeleted = 0
GROUP BY countryCode
ORDER BY location_count DESC;
```

### 3. Locations theo state (VN provinces)

```sql
SELECT stateCode, count() as cnt
FROM vp_prod_aux_transportation.pickup_location
WHERE countryCode = 'VN'
  AND isDeleted = 0
GROUP BY stateCode
ORDER BY cnt DESC
LIMIT 20;
```

### 4. Locations theo organization

```sql
SELECT organizationId, count() as loc_count
FROM vp_prod_aux_transportation.pickup_location
WHERE isDeleted = 0
GROUP BY organizationId
ORDER BY loc_count DESC;
```

### 5. Tìm locations không có city/state

```sql
SELECT id, name, address, city, stateCode
FROM vp_prod_aux_transportation.pickup_location
WHERE (city IS NULL OR stateCode IS NULL)
  AND isDeleted = 0;
```

---

## 📝 Lịch Sử Cập Nhật Tài Liệu

| Ngày | Người cập nhật | Nội dung |
|------|---------------|----------|
| 2026-04-14 12:38:00 | DA2 | Rewrite theo db-doc v26 |

---

*Document generated by DA2 - Data Analysis Agent*  
*Last updated: 2026-04-14*  
*Data source: Bytehouse - vp_prod_aux_transportation.pickup_location*
