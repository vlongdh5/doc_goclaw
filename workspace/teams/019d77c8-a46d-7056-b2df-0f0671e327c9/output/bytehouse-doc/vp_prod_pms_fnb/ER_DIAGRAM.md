# 🔗 ER Diagram: vp_prod_pms_fnb

## 🎯 Tổng Quan

Database `vp_prod_pms_fnb` gồm **30 tables** với các quan hệ chính giữa Core tables và quan hệ phụ với Secondary/Supporting tables.

---

## 📊 Core ER Diagram

```mermaid
erDiagram
    %% Core Tables
    Orders ||--o{ OrderItems : "contains"
    Orders ||--o{ OrderDetails : "contains"
    Orders ||--o{ OrderPayments : "paid by"
    Orders ||--o{ OrderDiscounts : "has discount"
    Orders ||--o{ OrderSaps : "synced to"
    
    OrderItems }o--|| Products : "references"
    OrderDetails }o--|| Products : "references"
    
    OrderPayments }o--|| Outlets : "at outlet"
    OrderPayments }o--|| Property : "at property"
    
    OrderDetails }o--|| Discounts : "uses discount"
    
    Products }o--|| Categories : "belongs to"
    Products }o--|| Outlets : "sold at"
    Products }o--|| Uoms : "measured in"
    
    Outlets }o--|| Property : "located in"
    Outlets ||--o{ Tables : "has"
    
    Menus ||--o{ MenuItems : "contains"
    MenuItems }o--|| Products : "includes"
    
    Categories ||--o{ Categories : "parent-child"
    
    %% Supporting
    Orders }o--|| Users : "created by"
    Orders }o--|| Tables : "at table"
    Orders }o--|| OrderPeriods : "in period"
    
    Discounts ||--o{ OrderDiscounts : "applied in"
    
    Property ||--o{ Outlets : "contains"
    Property ||--o{ Property : "parent property"
```

---

## 📋 Relationship Details

### Core Relationships

| Parent Table | Child Table | Relationship | Cardinality | Description |
|--------------|-------------|--------------|-------------|-------------|
| `Orders` | `OrderItems` | contains | 1:N | 1 đơn hàng có nhiều items |
| `Orders` | `OrderDetails` | contains | 1:N | 1 đơn hàng có nhiều chi tiết |
| `Orders` | `OrderPayments` | paid by | 1:N | 1 đơn hàng có nhiều thanh toán |
| `Orders` | `OrderDiscounts` | has discount | 1:N | 1 đơn hàng có nhiều discounts |
| `Orders` | `OrderSaps` | synced to | 1:1 | 1 đơn hàng sync 1 lần SAP |
| `OrderItems` | `Products` | references | N:1 | Items reference Products |
| `OrderDetails` | `Products` | references | N:1 | Details reference Products |
| `OrderPayments` | `Outlets` | at outlet | N:1 | Payments at Outlets |
| `Products` | `Categories` | belongs to | N:1 | Products in Categories |
| `Outlets` | `Tables` | has | 1:N | Outlets have Tables |
| `Menus` | `MenuItems` | contains | 1:N | Menus contain Items |
| `MenuItems` | `Products` | includes | N:1 | MenuItems include Products |

### Secondary Relationships

| Parent Table | Child Table | Relationship | Description |
|--------------|-------------|--------------|-------------|
| `Categories` | `Categories` | parent-child | Hierarchical structure |
| `Discounts` | `OrderDiscounts` | applied in | Discount definitions |
| `Property` | `Outlets` | contains | Property contains Outlets |
| `Floors` | `Tables` | located on | Tables on Floors |
| `Areas` | `Tables` | grouped by | Tables in Areas |
| `Uoms` | `Products` | measured in | Product UOMs |

---

## 🏗️ Table Grouping

### Order Management Group

```
Orders (PK: Id)
   │
   ├───< OrderItems (FK: OrderId)
   │      └───> Products (FK: ItemId)
   │
   ├───< OrderDetails (FK: OrderId)
   │      ├───> Products (FK: ItemId)
   │      └───> Discounts (FK: DiscountId)
   │
   ├───< OrderPayments (FK: OrderId)
   │      ├───> Outlets (FK: OutletId)
   │      └───> Property (FK: PropertyId)
   │
   ├───< OrderDiscounts (FK: OrderId)
   │      └───> Discounts (FK: DiscountId)
   │
   └───< OrderSaps (FK: OrderId)
```

### Product & Menu Group

```
Products (PK: Id)
   │
   ├───> Categories (FK: CategoryId)
   │      └───> Categories (FK: ParentCategoryId) - self-reference
   │
   ├───> Uoms (FK: UomId)
   │
   └───< MenuItems (FK: ItemId)
          └───> Menus (FK: MenuId)
```

### Outlet & Location Group

```
Property (PK: Id)
   │
   └───< Outlets (FK: PropertyId)
          │
          ├───< Tables (FK: OutletId)
          │      ├───> Floors (FK: FloorId)
          │      └───> Areas (FK: AreaId)
          │
          └───< CategoryOutlets (FK: OutletId)
                 └───> Categories (FK: CategoryId)
```

### Configuration Group

```
Uoms (PK: Id)
Reasons (PK: Id)
Periods (PK: Id)
Floors (PK: Id)
Areas (PK: Id)
```

---

## 🔑 Key Fields by Table

### Orders (103 columns)
- **PK:** Id
- **FKs:** OutletId, PropertyId, TableId, UserId, PeriodId, ReservationId
- **Core:** Code, Total, OrderStatus, BusinessDate, CreatedDate

### OrderDetails (94 columns)
- **PK:** Id
- **FKs:** OrderId, ItemId, MenuId, DiscountId, OutletId
- **Core:** Quantity, Price, TotalPrice, Tax, SVC, OrderDetailStatus

### OrderPayments (80 columns)
- **PK:** Id
- **FKs:** OrderId, OutletId, PropertyId
- **Core:** Amount, PaymentMethod, StatusPayment, CardNumber (PCI)

### Products (27 columns)
- **PK:** Id
- **FKs:** CategoryId, UomId, OutletId, PropertyId, MasterProductId
- **Core:** Code, Name, Type, Status

### Outlets (23 columns)
- **PK:** Id
- **FKs:** PropertyId
- **Core:** Code, Name, OutletType, Status, Capacity

---

## 📊 Relationship Statistics

| Metric | Value |
|--------|-------|
| **Total Tables** | 30 |
| **Total Relationships** | 45+ |
| **Core Relationships** | 15 |
| **Secondary Relationships** | 20 |
| **Self-Referencing Tables** | 2 (Categories, Property) |
| **Tables with FKs** | 28/30 (93%) |

---

## 🎯 Central Tables

### Most Connected Tables

| Rank | Table | Connections | Role |
|------|-------|-------------|------|
| 1 | `Orders` | 12+ | Central transaction hub |
| 2 | `OrderDetails` | 10+ | Detailed transaction data |
| 3 | `Products` | 8+ | Master data center |
| 4 | `Outlets` | 7+ | Location center |
| 5 | `OrderPayments` | 6+ | Payment center |

---

## 🔄 Data Flow Patterns

### Order Flow
```
Customer Order
    │
    ▼
Orders (header created)
    │
    ├──▶ OrderItems (product links)
    │
    └──▶ OrderDetails (line items with pricing)
            │
            ▼
        OrderPayments (payment processing)
            │
            ▼
        OrderSaps (SAP integration)
```

### Menu Flow
```
Products (master data)
    │
    ▼
MenuItems (product-menu links)
    │
    ▼
Menus (menu definitions)
    │
    ▼
MenuAvailables (availability tracking)
```

### Discount Flow
```
Discounts (master definitions)
    │
    ▼
OrderDiscounts (application tracking)
    │
    ├──▶ Orders (order-level)
    │
    └──▶ OrderDetails (item-level)
```

---

## ⚠️ Important Notes

### Referential Integrity

1. **Soft Deletes:** All tables use `IsDelete` flag - no physical deletes
2. **Cascade Rules:** No CASCADE DELETE - manual cleanup required
3. **Orphan Records:** Possible if parent deleted without updating children

### Performance Considerations

1. **Indexing:** All FK columns should be indexed
2. **Partitioning:** Large tables (Orders, OrderDetails) partitioned by date
3. **JOIN Strategy:** Always filter child tables before JOINing

### Data Quality

1. **NULL FKs:** Some FKs allow NULL (optional relationships)
2. **Circular References:** Categories has self-reference for hierarchy
3. **Denormalization:** Some fields duplicated for performance (e.g., ItemName in OrderDetails)

---

## 📞 Support

| Issue | Contact |
|-------|---------|
| Schema changes | PMS Development Team |
| Data issues | Data Owner (F&B Ops) |
| Performance | Database Admin Team |
| Documentation | DA1 |

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Database: Bytehouse v21.8.7.1 - vp_prod_pms_fnb*
