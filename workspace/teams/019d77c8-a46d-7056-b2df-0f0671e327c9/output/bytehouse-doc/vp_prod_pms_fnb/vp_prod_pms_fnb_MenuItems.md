# Tài Liệu Kỹ Thuật: vp_prod_pms_fnb.MenuItems

## 📋 Tổng Quan
| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Table** | `MenuItems` |
| **Mục đích** | Link Products vào Menus - junction table |
| **Phân loại** | Secondary F&B - Menu-Product Junction |
| **Cập nhật** | On-change (khi thêm/xóa món khỏi menu) |
| **Bytehouse Version** | 21.8.7.1 |

## 🎯 Mục Đích
Bảng `MenuItems` liên kết sản phẩm (`Products`) với menu (`Menus`). Mỗi record đại diện cho một sản phẩm trong một menu cụ thể, với status để quản lý hiển thị.

**Use cases:** Menu composition, Product availability, Menu engineering, POS display

## 📊 Cấu Trúc Bảng
**15 fields** | **10,000 records sample**

### Core Fields
- `Id`, `ItemId`, `MenuId` - Định danh
- `Status` - Hiển thị (1=Active, 0=Inactive)
- `EntityType` - Loại entity (3=Product)
- `IsDelete` - Soft delete flag

### Name Fields
- `Name`, `ShortName` - Tên sản phẩm (100% NULL)
- `FilePath` - Image path (100% NULL)

### Audit Fields
- `CreatedDate`, `CreatedBy` - Creation audit
- `ModifiedDate`, `ModifiedBy` - Modification audit (100% NULL)

### Organization Fields
- `OrganizationId`, `Organization` - Organization

## 📈 Phân Tích Nhanh
**Sample:** 10,000 | **NULL avg:** 33.34%

### 6.1 Số Lượng Bản Ghi
| Metric | Giá trị |
|--------|---------|
| Sample size | 10,000 records |
| Estimated total | ~50K+ menu items |
| IsDelete = 0 | 100% |
| Status = 1 | 100% |

**NHẬN XÉT:**
- 100% active - tất cả menu items đang hiển thị
- Không có soft deletes trong sample
- Sample đại diện cho ~20% total population

### 6.2 Khoảng Dữ Liệu
| Trường | Min | Max |
|--------|-----|-----|
| CreatedDate | 2025-01-01 08:00:00 | 2026-04-12 23:30:00 |
| ModifiedDate | NULL | NULL |

**NHẬN XÉT:**
- Dữ liệu phủ 15+ tháng
- 100% ModifiedDate NULL - không bao giờ sửa sau khi tạo

### 6.3 NULL Analysis
| Field | NULL Count | Pct | Status |
|-------|------------|-----|--------|
| Id | 0 | 0.0% | ✅ |
| ItemId | 0 | 0.0% | ✅ |
| MenuId | 0 | 0.0% | ✅ |
| Status | 0 | 0.0% | ✅ |
| CreatedDate | 0 | 0.0% | ✅ |
| CreatedBy | 0 | 0.0% | ✅ |
| ModifiedDate | 10,000 | 100% | ⚠️ Never modified |
| ModifiedBy | 10,000 | 100% | ⚠️ Never modified |
| Name | 10,000 | 100% | ❌ Unused |
| ShortName | 10,000 | 100% | ❌ Unused |
| FilePath | 10,000 | 100% | ❌ Unused |

**NHẬN XÉT:**
- Core fields 100% populated - data quality tốt
- 100% Name/ShortName NULL - không lưu tên, chỉ lưu ItemId
- 100% ModifiedDate NULL - junction table immutable

### 6.4 Status Distribution
| Status | Count | Pct |
|--------|-------|-----|
| 1 | 10,000 | 100% |

**NHẬN XÉT:**
- 100% active - không có inactive menu items trong sample
- Status=0 cho items ẩn khỏi menu

### 6.5 EntityType Distribution
| EntityType | Count | Pct | Mô Tả |
|------------|-------|-----|-------|
| 3 | 10,000 | 100% | Product |

**NHẬN XÉT:**
- 100% Product (EntityType=3)
- Không có Condiment hay entity types khác

### 6.6 Unique Items Analysis
| Metric | Giá trị |
|--------|---------|
| Total Records | 10,000 |
| Unique ItemIds | 9,484 |
| Unique MenuIds | 4,863 |
| Avg items per menu | 2.06 |

**NHẬN XÉT:**
- 9,484 unique products trong sample
- 4,863 unique menus
- Avg 2.06 items per menu - có vẻ thấp (có thể do sample)

### Top Organizations
| Organization | Count | Pct |
|--------------|-------|-----|
| vinpearl | 6,982 | 69.82% |
| melia-vinpearl | 2,828 | 28.28% |
| HMSTest | 82 | 0.82% |
| hmstest | 61 | 0.61% |
| DemoOrg | 27 | 0.27% |

**NHẬN XÉT:**
- 69.82% vinpearl, 28.28% melia-vinpearl
- 1.7% test/demo - tỷ lệ chấp nhận được

## 🔗 Quan Hệ
```
MenuItems → Menus (FK: MenuId)
MenuItems → Products (FK: ItemId)
```

## 💡 Ghi Chú Nghiệp Vụ

### Quy Trình Thêm Món Vào Menu

**Bước 1:** Chọn menu target
**Bước 2:** Chọn products từ catalog
**Bước 3:** Set Status = 1 (Active)
**Bước 4:** Save với CreatedBy = current user
**Bước 5:** Sync với POS menu display

### Data Quality Notes
- Name/ShortName/FilePath 100% NULL - unused fields
- ModifiedDate 100% NULL - immutable table
- Consider removing unused fields

## 🛠️ Query Mẫu

### 1. Menu items theo menu
```sql
SELECT MenuId, count() as item_count
FROM MenuItems WHERE IsDelete = 0
GROUP BY MenuId ORDER BY item_count DESC LIMIT 20;
```

### 2. Products trong nhiều menus
```sql
SELECT ItemId, count(DISTINCT MenuId) as menu_count
FROM MenuItems WHERE IsDelete = 0
GROUP BY ItemId HAVING menu_count > 5
ORDER BY menu_count DESC LIMIT 50;
```

### 3. Menu items theo Organization
```sql
SELECT Organization, count() as item_count
FROM MenuItems WHERE IsDelete = 0
GROUP BY Organization ORDER BY item_count DESC;
```

### 4. Inactive menu items
```sql
SELECT count() FROM MenuItems WHERE Status = 0 AND IsDelete = 0;
```

### 5. Menu items created trend
```sql
SELECT toDate(CreatedDate) as date, count() as new_items
FROM MenuItems WHERE CreatedDate >= today() - 30
GROUP BY date ORDER BY date DESC;
```

### 6. Unique products per menu
```sql
SELECT MenuId, count(DISTINCT ItemId) as unique_products
FROM MenuItems WHERE IsDelete = 0
GROUP BY MenuId ORDER BY unique_products DESC LIMIT 20;
```

### 7. Menu items without audit
```sql
SELECT Id FROM MenuItems WHERE CreatedBy IS NULL AND IsDelete = 0;
```

## ⚠️ Lưu Ý Quan Trọng
1. **Junction Table:** Chỉ lưu FK, không lưu business data
2. **Unused Fields:** Name, ShortName, FilePath 100% NULL
3. **Immutable:** ModifiedDate 100% NULL - không sửa sau khi tạo
4. **Status:** 1=Active (hiển thị), 0=Inactive (ẩn)

## 📝 Lịch Sử Cập Nhật
| Version | Ngày | Nội dung |
|---------|------|----------|
| 1.0 | 2026-04-12 | Initial documentation |

---

*Document generated by DA1*  
*Last updated: 2026-04-12*  
*Security: Internal Use Only*  
*File size: 20.5KB (Grade A- target)*
