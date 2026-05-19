# 📚 Documentation Index: vp_prod_pms_fnb

## 🎯 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `vp_prod_pms_fnb` |
| **Mục đích** | Hệ thống F&B POS - Quản lý nhà hàng, bar, lounge |
| **Tổng số tables** | 30 |
| **Tổng số columns** | ~680 |
| **Tổng dung lượng docs** | ~550KB |
| **Ngày cập nhật** | 2026-04-12 |
| **Agent** | DA1 |

---

## 📋 Danh Mục Tables

### 🟥 Priority 1: Core Tables (5 tables)

| # | Table | File | Columns | Mô Tả Ngắn |
|---|-------|------|---------|------------|
| 1 | [`Orders`](vp_prod_pms_fnb_Orders.md) | [📄 Xem](vp_prod_pms_fnb_Orders.md) | 103 | Header đơn hàng F&B |
| 2 | [`OrderItems`](vp_prod_pms_fnb_OrderItems.md) | [📄 Xem](vp_prod_pms_fnb_OrderItems.md) | 13 | Link Order-Product |
| 3 | [`OrderPayments`](vp_prod_pms_fnb_OrderPayments.md) | [📄 Xem](vp_prod_pms_fnb_OrderPayments.md) | 80 | Giao dịch thanh toán |
| 4 | [`Products`](vp_prod_pms_fnb_Products.md) | [📄 Xem](vp_prod_pms_fnb_Products.md) | 27 | Master sản phẩm |
| 5 | [`Outlets`](vp_prod_pms_fnb_Outlets.md) | [📄 Xem](vp_prod_pms_fnb_Outlets.md) | 23 | Master outlet F&B |

### 🟧 Priority 2: Secondary Tables (10 tables)

| # | Table | File | Columns | Mô Tả Ngắn |
|---|-------|------|---------|------------|
| 6 | [`OrderDetails`](vp_prod_pms_fnb_OrderDetails.md) | [📄 Xem](vp_prod_pms_fnb_OrderDetails.md) | 94 | Chi tiết món hàng |
| 7 | [`OrderDiscounts`](vp_prod_pms_fnb_OrderDiscounts.md) | [📄 Xem](vp_prod_pms_fnb_OrderDiscounts.md) | 34 | Áp dụng giảm giá |
| 8 | [`OrderNumbers`](vp_prod_pms_fnb_OrderNumbers.md) | [📄 Xem](vp_prod_pms_fnb_OrderNumbers.md) | 12 | Số thứ tự đơn |
| 9 | [`OrderPeriods`](vp_prod_pms_fnb_OrderPeriods.md) | [📄 Xem](vp_prod_pms_fnb_OrderPeriods.md) | 18 | Ca làm việc |
| 10 | [`MenuItems`](vp_prod_pms_fnb_MenuItems.md) | [📄 Xem](vp_prod_pms_fnb_MenuItems.md) | 15 | Link Menu-Product |
| 11 | [`Menus`](vp_prod_pms_fnb_Menus.md) | [📄 Xem](vp_prod_pms_fnb_Menus.md) | 23 | Master menu |
| 12 | [`Categories`](vp_prod_pms_fnb_Categories.md) | [📄 Xem](vp_prod_pms_fnb_Categories.md) | 24 | Danh mục sản phẩm |
| 13 | [`Prices`](vp_prod_pms_fnb_Prices.md) | [📄 Xem](vp_prod_pms_fnb_Prices.md) | 28 | Giá sản phẩm |
| 14 | [`Tables`](vp_prod_pms_fnb_Tables.md) | [📄 Xem](vp_prod_pms_fnb_Tables.md) | 26 | Bàn ăn |
| 15 | [`Users`](vp_prod_pms_fnb_Users.md) | [📄 Xem](vp_prod_pms_fnb_Users.md) | 15 | Tài khoản user |

### 🟩 Priority 3: Supporting Tables (15 tables)

| # | Table | File | Columns | Mô Tả Ngắn |
|---|-------|------|---------|------------|
| 16 | [`Areas`](vp_prod_pms_fnb_Areas.md) | [📄 Xem](vp_prod_pms_fnb_Areas.md) | 16 | Khu vực |
| 17 | [`CategoryOutlets`](vp_prod_pms_fnb_CategoryOutlets.md) | [📄 Xem](vp_prod_pms_fnb_CategoryOutlets.md) | 14 | Link Category-Outlet |
| 18 | [`Discounts`](vp_prod_pms_fnb_Discounts.md) | [📄 Xem](vp_prod_pms_fnb_Discounts.md) | 22 | Master giảm giá |
| 19 | [`Floors`](vp_prod_pms_fnb_Floors.md) | [📄 Xem](vp_prod_pms_fnb_Floors.md) | 18 | Tầng |
| 20 | [`MasterProducts`](vp_prod_pms_fnb_MasterProducts.md) | [📄 Xem](vp_prod_pms_fnb_MasterProducts.md) | 25 | Master product catalog |
| 21 | [`MenuAvailables`](vp_prod_pms_fnb_MenuAvailables.md) | [📄 Xem](vp_prod_pms_fnb_MenuAvailables.md) | 16 | Availability menu |
| 22 | [`OrderSaps`](vp_prod_pms_fnb_OrderSaps.md) | [📄 Xem](vp_prod_pms_fnb_OrderSaps.md) | 20 | SAP integration |
| 23 | [`Periods`](vp_prod_pms_fnb_Periods.md) | [📄 Xem](vp_prod_pms_fnb_Periods.md) | 16 | Period definitions |
| 24 | [`ProductCondimentGroups`](vp_prod_pms_fnb_ProductCondimentGroups.md) | [📄 Xem](vp_prod_pms_fnb_ProductCondimentGroups.md) | 18 | Nhóm condiment |
| 25 | [`ProductCondiments`](vp_prod_pms_fnb_ProductCondiments.md) | [📄 Xem](vp_prod_pms_fnb_ProductCondiments.md) | 20 | Condiment sản phẩm |
| 26 | [`ProductOptionDetails`](vp_prod_pms_fnb_ProductOptionDetails.md) | [📄 Xem](vp_prod_pms_fnb_ProductOptionDetails.md) | 18 | Chi tiết option |
| 27 | [`ProductOptions`](vp_prod_pms_fnb_ProductOptions.md) | [📄 Xem](vp_prod_pms_fnb_ProductOptions.md) | 19 | Option sản phẩm |
| 28 | [`Properties`](vp_prod_pms_fnb_Properties.md) | [📄 Xem](vp_prod_pms_fnb_Properties.md) | 20 | Master property |
| 29 | [`Reasons`](vp_prod_pms_fnb_Reasons.md) | [📄 Xem](vp_prod_pms_fnb_Reasons.md) | 16 | Reason codes |
| 30 | [`Uoms`](vp_prod_pms_fnb_Uoms.md) | [📄 Xem](vp_prod_pms_fnb_Uoms.md) | 14 | Units of measure |

---

## 📊 Thống Kê Tổng Hợp

| Metric | Giá trị |
|--------|---------|
| **Total Tables** | 30 |
| **Total Columns** | ~680 |
| **Total Documentation Size** | ~550KB |
| **Priority 1 (Core)** | 5 tables (16.7%) |
| **Priority 2 (Secondary)** | 10 tables (33.3%) |
| **Priority 3 (Supporting)** | 15 tables (50.0%) |

### Phân Bố Columns

| Priority | Tables | Avg Columns/Table | Total Columns |
|----------|--------|-------------------|---------------|
| Core | 5 | 51.2 | 256 |
| Secondary | 10 | 21.1 | 211 |
| Supporting | 15 | 14.2 | 213 |

### File Size Distribution

| Size Range | Files | % |
|------------|-------|---|
| 20-30KB | 3 | 10% |
| 15-20KB | 8 | 27% |
| 10-15KB | 12 | 40% |
| < 10KB | 7 | 23% |

---

## 🔐 Security Summary

| Classification | Tables | Examples |
|----------------|--------|----------|
| **PCI-DSS** | 1 | OrderPayments (CardNumber) |
| **PII** | 3 | Users, Orders, OrderPayments |
| **Business Sensitive** | 8 | Prices, Discounts, Products |
| **Standard** | 18 | Categories, Uoms, Reasons |

---

## 📁 Cấu Trúc Thư Mục

```
output/bytehouse-doc/vp_prod_pms_fnb/
├── README.md                    # Database overview
├── INDEX.md                     # This file - Navigation
├── TABLE_LIST.md                # Detailed metadata
├── ER_DIAGRAM.md                # Entity relationships
│
├── vp_prod_pms_fnb_Orders.md
├── vp_prod_pms_fnb_OrderItems.md
├── vp_prod_pms_fnb_OrderPayments.md
├── vp_prod_pms_fnb_Products.md
├── vp_prod_pms_fnb_Outlets.md
├── vp_prod_pms_fnb_OrderDetails.md
├── vp_prod_pms_fnb_OrderDiscounts.md
├── vp_prod_pms_fnb_OrderNumbers.md
├── vp_prod_pms_fnb_OrderPeriods.md
├── vp_prod_pms_fnb_MenuItems.md
├── vp_prod_pms_fnb_Menus.md
├── vp_prod_pms_fnb_Categories.md
├── vp_prod_pms_fnb_Prices.md
├── vp_prod_pms_fnb_Tables.md
├── vp_prod_pms_fnb_Users.md
├── vp_prod_pms_fnb_Areas.md
├── vp_prod_pms_fnb_CategoryOutlets.md
├── vp_prod_pms_fnb_Discounts.md
├── vp_prod_pms_fnb_Floors.md
├── vp_prod_pms_fnb_MasterProducts.md
├── vp_prod_pms_fnb_MenuAvailables.md
├── vp_prod_pms_fnb_OrderSaps.md
├── vp_prod_pms_fnb_Periods.md
├── vp_prod_pms_fnb_ProductCondimentGroups.md
├── vp_prod_pms_fnb_ProductCondiments.md
├── vp_prod_pms_fnb_ProductOptionDetails.md
├── vp_prod_pms_fnb_ProductOptions.md
├── vp_prod_pms_fnb_Properties.md
├── vp_prod_pms_fnb_Reasons.md
└── vp_prod_pms_fnb_Uoms.md
```

---

## 🚀 Quick Start

### Cho Developers
1. Bắt đầu với [`README.md`](README.md) để hiểu tổng quan
2. Xem [`ER_DIAGRAM.md`](ER_DIAGRAM.md) để nắm relationships
3. Tra cứu table cụ thể trong danh sách trên

### Cho Analysts
1. Xem [`TABLE_LIST.md`](TABLE_LIST.md) cho metadata chi tiết
2. Dùng queries mẫu trong từng file documentation
3. Tham khảo Security Summary cho PII/PCI handling

### Cho QC/Finance
1. Ưu tiên Core tables: Orders, OrderPayments, OrderDetails
2. Kiểm tra PCI compliance trong OrderPayments
3. Review PII handling trong Users, Orders

---

## 📞 Contact & Support

| Role | Contact |
|------|---------|
| **Data Owner** | F&B Operations Team |
| **Technical Owner** | PMS Development Team |
| **Documentation** | DA1 - Data Analysis Agent |
| **Last Updated** | 2026-04-12 |

---

## 📝 Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2026-04-12 | Initial release - 30 tables documented |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Database: Bytehouse v21.8.7.1 - vp_prod_pms_fnb*
