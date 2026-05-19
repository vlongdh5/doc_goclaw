# 🍽️ vp_prod_pms_fnb - F&B POS Database

## 🎯 Giới Thiệu

**Database:** `vp_prod_pms_fnb`  
**Hệ thống:** F&B Point of Sale (POS)  
**Mục đích:** Quản lý hoạt động nhà hàng, bar, lounge trong hệ thống Vinpearl/Melia  
**Engine:** Bytehouse (Clickhouse) v21.8.7.1  
**Ngày documentation:** 2026-04-12

---

## 📋 Mục Lục

1. [Giới Thiệu](#-giới-thiệu)
2. [Kiến Trúc Hệ Thống](#-kiến-trúc-hệ-thống)
3. [Core Capabilities](#-core-capabilities)
4. [Database Statistics](#-database-statistics)
5. [Security & Compliance](#-security--compliance)
6. [Hướng Dẫn Sử Dụng](#-hướng-dẫn-sử-dụng)
7. [Quick Reference](#-quick-reference)
8. [Contact & Support](#-contact--support)

---

## 🏗️ Kiến Trúc Hệ Thống

### Tổng Quan

```
┌─────────────────────────────────────────────────────────────┐
│                    F&B POS System                            │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐               │
│  │  Orders  │───▶│OrderItems│───▶│OrderDetails│              │
│  └──────────┘    └──────────┘    └──────────┘               │
│       │                │                  │                  │
│       ▼                ▼                  ▼                  │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐               │
│  │Outlets   │    │ Products │    │OrderPayments│             │
│  └──────────┘    └──────────┘    └──────────┘               │
│       │                │                  │                  │
│       ▼                ▼                  ▼                  │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐               │
│  │ Tables   │    │  Menus   │    │ Discounts │               │
│  └──────────┘    └──────────┘    └──────────┘               │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### Data Flow

1. **Khách order** → Orders (header) → OrderItems → OrderDetails (chi tiết món)
2. **Thanh toán** → OrderPayments (cash/card/QR/loyalty)
3. **Đồng bộ SAP** → OrderSaps (financial integration)
4. **Báo cáo** → Aggregate từ Core tables

---

## ⚡ Core Capabilities

### 1. Order Management
- **Orders**: Header đơn hàng với 103 columns
- **OrderItems**: Mapping Order-Product
- **OrderDetails**: Chi tiết món (số lượng, giá, thuế, discount)
- **OrderNumbers**: Sequential numbering theo outlet/ngày
- **OrderPeriods**: Ca làm việc (breakfast, lunch, dinner)

### 2. Payment Processing
- **OrderPayments**: 80 columns, hỗ trợ multiple payment methods
- Payment types: Cash, Card, QR Code, Loyalty Points, AR Billing
- **PCI-DSS compliant** cho card data
- Cross-property posting support

### 3. Product & Menu Management
- **Products**: Master data 15K+ sản phẩm
- **Menus**: Menu definitions theo period/season
- **MenuItems**: Link Products vào Menus
- **Categories**: Hierarchical category structure
- **Prices**: Dynamic pricing theo outlet/period/customer type

### 4. Outlet & Table Management
- **Outlets**: 800+ outlets (restaurants, bars, lounges)
- **Tables**: 3.5K+ tables với capacity, location
- **Floors & Areas**: Floor plan organization
- **MenuAvailables**: Real-time availability tracking

### 5. Discount & Promotion
- **Discounts**: Master discount definitions
- **OrderDiscounts**: Application tracking
- **Reasons**: Reason codes cho audit
- Support: Order-level và Item-level discounts

### 6. Integration
- **OrderSaps**: SAP financial integration (25M+ records)
- **MasterProducts**: Global product catalog
- **Properties**: Multi-property support

---

## 📊 Database Statistics

| Metric | Value |
|--------|-------|
| **Total Tables** | 30 |
| **Total Columns** | ~680 |
| **Estimated Total Rows** | ~412M |
| **Documentation Size** | ~550KB |
| **Date Range** | 2024-01 to Present |

### Row Distribution

| Category | Est. Rows | % |
|----------|-----------|---|
| Transaction (Orders, Details, Payments) | ~200M | 48.5% |
| Integration (OrderSaps) | ~25M | 6.1% |
| Master Data (Products, Menus, Users) | ~100K | 0.02% |
| Configuration (Categories, Uoms, Reasons) | ~2K | <0.01% |

### Growth Rate

| Table | Daily Growth | Monthly Growth |
|-------|--------------|----------------|
| Orders | ~50K | ~1.5M |
| OrderDetails | ~250K | ~7.5M |
| OrderPayments | ~100K | ~3M |

---

## 🔐 Security & Compliance

### PCI-DSS Scope

**Tables:** `OrderPayments`

| Requirement | Implementation |
|-------------|----------------|
| Encryption at rest | ✅ CardNumber encrypted |
| Masking in UI | ✅ Display `****1234` |
| Access control | ✅ Finance/Admin only |
| Audit logging | ✅ All SELECT logged |

### PII Scope

**Tables:** `Users`, `Orders`, `OrderPayments`

| Field Type | Handling |
|------------|----------|
| Customer Name | Mask when export |
| Email/Phone | Mask when export |
| Room Number | Internal use only |
| Profile ID | Access control |

### Data Retention

| Data Type | Retention Period |
|-----------|------------------|
| Transaction data | 7 years |
| Master data | Indefinite |
| Audit logs | 2 years |
| Temporary data | 90 days |

---

## 📖 Hướng Dẫn Sử Dụng

### Cho Developers

1. **Bắt đầu:** Đọc [README.md](README.md) và [ER_DIAGRAM.md](ER_DIAGRAM.md)
2. **Schema:** Tra cứu table trong [TABLE_LIST.md](TABLE_LIST.md)
3. **Queries:** Dùng sample queries trong từng file documentation
4. **Best Practices:**
   - Luôn filter `IsDelete = 0`
   - Dùng `BusinessDate` thay vì `CreatedDate` cho reporting
   - Mask PII/PCI data trong queries

### Cho Data Analysts

1. **Core tables:** Orders, OrderDetails, OrderPayments
2. **Revenue queries:** Filter `Status = 1` và `IsDelete = 0`
3. **Date ranges:** Dùng `BusinessDate` cho consistency
4. **Aggregations:** Pre-filter trước khi JOIN

### Cho Finance/QC

1. **PCI compliance:** Review OrderPayments documentation
2. **Audit trails:** CreatedBy/ModifiedBy trong mọi tables
3. **Reconciliation:** Orders ↔ OrderPayments ↔ OrderSaps
4. **Discount tracking:** OrderDiscounts + Reasons

---

## 🚀 Quick Reference

### Common Queries

**Doanh thu hôm nay:**
```sql
SELECT sum(Total) as revenue FROM vp_prod_pms_fnb.Orders
WHERE toStartOfDay(BusinessDate) = today() AND IsDelete = 0;
```

**Top 10 món bán chạy:**
```sql
SELECT ItemName, sum(Quantity) as qty FROM vp_prod_pms_fnb.OrderDetails
WHERE BusinessDate >= today() - 30 AND IsDelete = 0
GROUP BY ItemName ORDER BY qty DESC LIMIT 10;
```

**Payment method breakdown:**
```sql
SELECT PaymentMethod, count(), sum(Amount) as total
FROM vp_prod_pms_fnb.OrderPayments
WHERE CreatedDate >= today() - 30 AND IsDelete = 0
GROUP BY PaymentMethod;
```

### Key Relationships

```
Orders (1) ────< OrderItems (N)
Orders (1) ────< OrderDetails (N)
Orders (1) ────< OrderPayments (N)
Products (1) ────< OrderItems (N)
Outlets (1) ────< Orders (N)
Menus (1) ────< MenuItems (N)
```

### Important Flags

| Flag | Meaning | Common Values |
|------|---------|---------------|
| `IsDelete` | Soft delete | 0 = Active, 1 = Deleted |
| `Status` | Record status | 1 = Active, 0 = Inactive |
| `OrderStatus` | Order status | 4 = Completed, 9 = Canceled |
| `PaymentStatus` | Payment status | 1 = Success |

---

## 📞 Contact & Support

| Role | Team/Person |
|------|-------------|
| **Data Owner** | F&B Operations Team |
| **Technical Owner** | PMS Development Team |
| **Database Admin** | Infrastructure Team |
| **Documentation** | DA1 - Data Analysis Agent |
| **Security/Compliance** | InfoSec Team |

### Escalation Path

1. Technical issues → PMS Development Team
2. Data access requests → Data Owner
3. Security concerns → InfoSec Team
4. Documentation updates → DA1

---

## 📝 Version History

| Version | Date | Changes | Author |
|---------|------|---------|--------|
| 1.0 | 2026-04-12 | Initial release - 30 tables | DA1 |

---

## 🔗 Quick Links

- [📚 INDEX.md](INDEX.md) - Navigation index
- [📋 TABLE_LIST.md](TABLE_LIST.md) - Detailed metadata
- [🔗 ER_DIAGRAM.md](ER_DIAGRAM.md) - Entity relationships

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Database: Bytehouse v21.8.7.1 - vp_prod_pms_fnb*
