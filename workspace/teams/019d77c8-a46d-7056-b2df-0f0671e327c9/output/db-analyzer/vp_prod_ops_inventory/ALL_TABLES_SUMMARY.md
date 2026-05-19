# Database Summary: vp_prod_ops_inventory

## 📋 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_ops_inventory` |
| **Mục đích** | Quản lý inventory, kho chứa, vật tư, thiết bị trong hệ thống khách sạn |
| **Tổng số tables** | 11 |
| **Tổng số records** | 903,703 |
| **Core tables** | 4 |
| **Secondary tables** | 5 |
| **Config tables** | 2 |

---

## 📊 Danh Sách Tables

### Core Tables (4)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 1 | **Items** | 15 | 474 | Danh mục vật tư, thiết bị, hàng hóa |
| 2 | **ItemStocks** | 5 | 357 | Số lượng tồn kho tại mỗi warehouse |
| 3 | **Transactions** | 36 | 285,571 | Header giao dịch nhập/xuất kho |
| 4 | **TransactionDetails** | 22 | 1,212 | Chi tiết từng item trong giao dịch |

### Secondary Tables (5)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 5 | **Categories** | 16 | 59 | Danh mục phân loại items (hierarchy) |
| 6 | **ItemCategories** | 3 | 126 | Bảng liên kết Items-Categories (many-to-many) |
| 7 | **Uoms** | 13 | 83 | Đơn vị tính (Unit of Measure) |
| 8 | **Warehouses** | 19 | 133 | Thông tin kho chứa |
| 9 | **UsersSync** | 12 | 8,187 | Users đồng bộ từ hệ thống khác |

### Config Tables (2)

| # | Table | Columns | Records | Purpose |
|---|-------|---------|---------|---------|
| 10 | **RunnerPreOrderEnriches** | 9 | 285,209 | Làm giàu dữ liệu pre-order |
| 11 | **RunnerPreOrderRawDetails** | 14 | 617,419 | Chi tiết raw data pre-order |

---

## 📈 Thống Kê Tổng Hợp

| Metric | Giá trị |
|--------|---------|
| **Total tables** | 11 |
| **Total columns** | 164 |
| **Total records** | 903,703 |
| **Core tables** | 4 (36%) |
| **Secondary tables** | 5 (45%) |
| **Config tables** | 2 (18%) |

### Phân Bổ Records

| Category | Tables | Records | % Total |
|----------|--------|---------|---------|
| Core | 4 | 287,614 | 31.8% |
| Secondary | 5 | 8,538 | 0.9% |
| Config | 2 | 902,628 | 99.9% |
| **Largest table** | RunnerPreOrderRawDetails | 617,419 | 68.3% |

---

## 🔗 Quan Hệ Giữa Các Tables

### Relationship Diagram

```
Items (Core)
   │
   ├───< ItemStocks (Core)
   ├───< ItemCategories (Secondary) ───< Categories (Secondary)
   ├───< TransactionDetails (Core) ───< Transactions (Core)
   └───< RunnerPreOrderRawDetails (Config) ───< RunnerPreOrderEnriches (Config)

Warehouses (Secondary)
   │
   ├───< ItemStocks (Core)
   ├───< Transactions (Core)
   └───< Items (Core)

Uoms (Secondary)
   │
   └───< TransactionDetails (Core)

UsersSync (Secondary)
   │
   └───< Transactions (Core) [audit fields]
```

### Chi Tiết Relationships

| # | Source Table | Source Column | Target Table | Target Column | Type | Status |
|---|--------------|---------------|--------------|---------------|------|--------|
| 1 | ItemStocks | ItemId | Items | Id | FK | ✅ VALID |
| 2 | ItemStocks | WarehouseId | Warehouses | Id | FK | ✅ VALID |
| 3 | TransactionDetails | TransactionId | Transactions | Id | FK | ✅ VALID |
| 4 | TransactionDetails | ItemId | Items | Id | FK | ✅ VALID |
| 5 | TransactionDetails | UomId | Uoms | Id | FK | ✅ VALID |
| 6 | ItemCategories | ItemId | Items | Id | FK | ✅ VALID |
| 7 | ItemCategories | CategoryId | Categories | Id | FK | ✅ VALID |
| 8 | Transactions | FromWarehouseId | Warehouses | Id | FK | ✅ VALID |
| 9 | Transactions | ToWarehouseId | Warehouses | Id | FK | ✅ VALID |
| 10 | RunnerPreOrderEnriches | TransactionId | Transactions | Id | FK | ⚠️ PARTIAL |
| 11 | RunnerPreOrderRawDetails | TransactionId | Transactions | Id | FK | ⚠️ PARTIAL |
| 12 | RunnerPreOrderRawDetails | ItemId | Items | Id | FK | ✅ VALID |
| 13 | Categories | ParentId | Categories | Id | Self-Ref | ✅ VALID |
| 14 | Items | WarehouseId | Warehouses | Id | FK | ⚠️ PARTIAL |

---

## ✅ SQL Validation Results

### Summary

| Metric | Value |
|--------|-------|
| **Total Relationships** | 14 |
| **VALID (100%)** | 11 |
| **PARTIAL (94-99%)** | 3 |
| **Overall Match Rate** | 99.97% |

### Valid Relationships (100% match)

| Relationship | Orphans | Status |
|--------------|---------|--------|
| ItemStocks → Items | 0 | ✅ VALID |
| ItemStocks → Warehouses | 0 | ✅ VALID |
| TransactionDetails → Transactions | 0 | ✅ VALID |
| TransactionDetails → Items | 0 | ✅ VALID |
| TransactionDetails → Uoms | 0 | ✅ VALID |
| ItemCategories → Items | 0 | ✅ VALID |
| ItemCategories → Categories | 0 | ✅ VALID |
| Transactions → Warehouses (From) | 0 | ✅ VALID |
| Transactions → Warehouses (To) | 0 | ✅ VALID |
| RunnerPreOrderRawDetails → Items | 0 | ✅ VALID |
| Categories → Categories (Parent) | 0 | ✅ VALID |

### Partial Relationships

| Relationship | Orphans | Match Rate | Status |
|--------------|---------|------------|--------|
| RunnerPreOrderEnriches → Transactions | 377 | 99.87% | ⚠️ PARTIAL |
| RunnerPreOrderRawDetails → Transactions | 507 | 99.92% | ⚠️ PARTIAL |
| Items → Warehouses | 27 | 94.30% | ⚠️ PARTIAL |

---

## 🔍 Data Quality Highlights

### Items (474 records)
- TaxId: 100% NULL (not used)
- Description: 51.90% NULL
- Activated: 98.52% active
- Data range: 2020-07-10 to 2026-04-14

### Transactions (285,571 records)
- ToWarehouseId: 99.30% NULL (expected for outbound)
- SupplierId: 100% NULL (not used)
- Financial amounts: All 0 (internal transactions)
- Cancelled: 30%
- TransactionType: 106 (98.68%)
- TransactionStatus: 8 (66.55%), 7 (29.99%)

### RunnerPreOrder Tables
- RunnerPreOrderEnriches: 285,209 records
- RunnerPreOrderRawDetails: 617,419 records
- Transaction linkage: 99.87-99.92% valid
- High NULL rates in optional fields

### UsersSync (8,187 records)
- Email: 99.8% complete
- Phone: 100% NULL
- Activated: 71.04%

---

## 📝 Files Generated

| File | Path | Description |
|------|------|-------------|
| COLUMN_PATTERN_ANALYSIS.md | `output/db-analyzer/vp_prod_ops_inventory/` | Phân tích pattern cột |
| RELATIONSHIP_MATRIX.csv | `output/db-analyzer/vp_prod_ops_inventory/` | Ma trận relationships (8 cột) |
| VALIDATION_QUERIES_DETAILED.sql | `output/db-analyzer/vp_prod_ops_inventory/` | SQL validation queries |
| ALL_TABLES_SUMMARY.md | `output/db-analyzer/vp_prod_ops_inventory/` | Tổng hợp này |

---

*Analysis generated by DA3 - Database Analyzer*  
*Date: 2026-05-03*  
*Database: vp_prod_ops_inventory*
