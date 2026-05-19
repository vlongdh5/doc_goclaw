# Database Relationship Analysis: vp_prod_aux_task_laundry

## 📊 Summary

| Metric | Value |
|--------|-------|
| **Total Tables** | 7 |
| **Total Relationships** | 26 |
| **One-to-Many** | 18 |
| **Many-to-One** | 5 |
| **Self-Referencing** | 3 |
| **External References** | 10+ (Guest, Reservation, User, Room, Area, Hotel, Organization) |

---

## 📁 Table Inventory

| Table | Columns | PK | FK Count | Referenced By | Category |
|-------|---------|-----|----------|---------------|----------|
| `task` | 48 | id | 11 | - | Core |
| `task_item` | 17 | id | 2 | - | Core |
| `task_service` | 17 | id | 2 | task.serviceId | Secondary |
| `task_job` | 19 | id | 2 | - | Core |
| `task_group` | 15 | id | 3 | - | Secondary |
| `task_discount` | 16 | id | 2 | - | Secondary |
| `task_cancel_reason` | 14 | id | 3 | task.cancelReasonId | Config |

---

## 🔗 Relationship Details

### Internal Relationships (within database)

| # | Type | From Table | From Column | To Table | To Column | Description |
|---|------|------------|-------------|----------|-----------|-------------|
| 1 | many-to-one | task | serviceId | task_service | id | Task sử dụng dịch vụ laundry |
| 2 | many-to-one | task | cancelReasonId | task_cancel_reason | id | Task hủy có lý do |
| 3 | self-referencing | task | parentTaskId | task | id | Subtask hierarchy |
| 4 | self-referencing | task_group | parentGroupId | task_group | id | Group hierarchy (departments) |
| 5 | self-referencing | task_cancel_reason | cancelReasonId | task_cancel_reason | id | Reason hierarchy (deprecated) |

### External References (to other databases)

| # | Type | From Table | From Column | To Database | To Table | Description |
|---|------|------------|-------------|-------------|----------|-------------|
| 6 | many-to-one | task | guestId | vp_prod_pms_guest | guest | Task thuộc về khách |
| 7 | many-to-one | task | reservationId | vp_prod_pms_reservation | reservation | Task thuộc reservation |
| 8 | many-to-one | task | assigneedId | vp_prod_sys_user | user | User được giao task |
| 9 | many-to-one | task | reporterId | vp_prod_sys_user | user | User báo cáo task |
| 10 | many-to-one | task | roomId | vp_prod_pms_room | room | Task tại phòng |
| 11 | many-to-one | task | areaId | vp_prod_pms_area | area | Task tại khu vực |
| 12 | many-to-one | task | hotelId | vp_prod_sys_hotel | hotel | Task thuộc hotel |
| 13 | many-to-one | task | organizationId | vp_prod_cts_customer | cts_organization | Task thuộc organization |
| 14 | many-to-one | task_item | hotelId | vp_prod_sys_hotel | hotel | Item thuộc hotel |
| 15 | many-to-one | task_item | organizationId | vp_prod_cts_customer | cts_organization | Item thuộc organization |
| 16 | many-to-one | task_service | hotelId | vp_prod_sys_hotel | hotel | Service thuộc hotel |
| 17 | many-to-one | task_service | organizationId | vp_prod_cts_customer | cts_organization | Service thuộc organization |
| 18 | many-to-one | task_job | hotelId | vp_prod_sys_hotel | hotel | Job thuộc hotel |
| 19 | many-to-one | task_job | organizationId | vp_prod_cts_customer | cts_organization | Job thuộc organization |
| 20 | many-to-one | task_group | hotelId | vp_prod_sys_hotel | hotel | Group thuộc hotel |
| 21 | many-to-one | task_group | organizationId | vp_prod_cts_customer | cts_organization | Group thuộc organization |
| 22 | many-to-one | task_discount | hotelId | vp_prod_sys_hotel | hotel | Discount thuộc hotel |
| 23 | many-to-one | task_discount | organizationId | vp_prod_cts_customer | cts_organization | Discount thuộc organization |
| 24 | many-to-one | task_cancel_reason | hotelId | vp_prod_sys_hotel | hotel | Reason thuộc hotel |
| 25 | many-to-one | task_cancel_reason | organizationId | vp_prod_cts_customer | cts_organization | Reason thuộc organization |
| 26 | many-to-one | task | areaId | vp_prod_pms_area | area | Task tại area |

---

## 🎯 Key Findings

### Central Hub Table
**`task`** là bảng trung tâm với:
- 48 columns (nhiều nhất)
- 11 foreign keys
- Kết nối với 6 tables nội bộ + 7+ tables external
- 10,000+ records (nhiều nhất)

### Self-Referencing Tables
3 tables có hierarchical structure:
1. **task**: parentTaskId cho subtasks
2. **task_group**: parentGroupId cho department hierarchy
3. **task_cancel_reason**: cancelReasonId (deprecated)

### Orphaned Tables (no incoming FKs)
- `task_item`: Không được reference trực tiếp từ task
- `task_job`: Không được reference trực tiếp từ task
- `task_discount`: Không được reference trực tiếp từ task

### Data Quality Issues
1. **task.reporterId**: 100% NULL - field không được sử dụng
2. **task.cancelReasonId**: 100% NULL trong sample - tasks không lưu lý do hủy
3. **task.roomId**: 84.6% NULL - nhiều tasks không gắn với phòng
4. **task_cancel_reason.cancelReasonId**: 100% NULL - deprecated field

---

## 📐 ER Diagram (Mermaid)

```mermaid
erDiagram
    task ||--o{ task : "parent-child (subtasks)"
    task_group ||--o{ task_group : "parent-child (hierarchy)"
    task_cancel_reason ||--o{ task_cancel_reason : "parent-child (deprecated)"
    
    task_service ||--o{ task : "provides"
    task_cancel_reason ||--o{ task : "explains"
    
    task {
        string id PK
        int32 code
        string guestId FK
        string reservationId FK
        string serviceId FK
        string cancelReasonId FK
        string parentTaskId FK
        string hotelId FK
        string organizationId FK
        Enum8 state
        float64 totalPrice
    }
    
    task_service {
        string id PK
        string code
        string name
        int32 cost
        int32 sla
        string hotelId FK
        string organizationId FK
    }
    
    task_item {
        string id PK
        string code
        string name
        float32 weight
        string hotelId FK
        string organizationId FK
    }
    
    task_job {
        string id PK
        string code
        string name
        Enum8 type
        string hotelId FK
        string organizationId FK
    }
    
    task_group {
        string id PK
        string code
        string name
        string parentGroupId FK
        Enum8 category
        string hotelId FK
        string organizationId FK
    }
    
    task_discount {
        string id PK
        string code
        string name
        int32 percent
        float64 price
        string hotelId FK
        string organizationId FK
    }
    
    task_cancel_reason {
        string id PK
        string code
        string name
        string cancelReasonId FK
        string hotelId FK
        string organizationId FK
    }
```

---

## 💡 Recommendations

### 1. Missing Relationships
- **task → task_item**: Không có FK trực tiếp. Cần bảng junction `task_item_mapping` nếu 1 task có nhiều items
- **task → task_job**: Tương tự, cần mapping table
- **task → task_discount**: Cần bảng `task_discount_mapping` để lưu discounts áp dụng

### 2. Data Cleanup
- Remove `task.reporterId` (100% NULL, deprecated)
- Remove `task_cancel_reason.cancelReasonId` (100% NULL, deprecated)
- Investigate `task.roomId` - 84.6% NULL có thể do business logic hoặc data quality issue

### 3. Indexing Strategy
Recommended indexes:
```sql
-- task table
CREATE INDEX idx_task_serviceId ON task(serviceId)
CREATE INDEX idx_task_cancelReasonId ON task(cancelReasonId)
CREATE INDEX idx_task_parentTaskId ON task(parentTaskId)
CREATE INDEX idx_task_state ON task(state)
CREATE INDEX idx_task_hotelId ON task(hotelId)

-- task_group hierarchy
CREATE INDEX idx_task_group_parentId ON task_group(parentGroupId)

-- Multi-column for common queries
CREATE INDEX idx_task_hotel_state ON task(hotelId, state)
CREATE INDEX task_guest_reservation ON task(guestId, reservationId)
```

### 4. Documentation Gaps
- Cần làm rõ relationship giữa task và task_item/job/discount
- Cần document business logic cho operationType (pickup, laundry, packaging, delivery)
- Cần clarify khi nào thì task có roomId NULL vs có roomId

---

## 📄 Mapping Table Export

### Internal Relationships (CSV format)

```csv
From Table,From Column,To Table,To Column,Type,Description
task,serviceId,task_service,id,many-to-one,Task sử dụng dịch vụ laundry
task,cancelReasonId,task_cancel_reason,id,many-to-one,Task hủy có lý do
task,parentTaskId,task,id,self-referencing,Subtask hierarchy
task_group,parentGroupId,task_group,id,self-referencing,Department hierarchy
task_cancel_reason,cancelReasonId,task_cancel_reason,id,self-referencing,Reason hierarchy (deprecated)
```

### External Relationships (CSV format)

```csv
From Table,From Column,To Database,To Table,Type,Description
task,guestId,vp_prod_pms_guest,guest,many-to-one,Task thuộc về khách
task,reservationId,vp_prod_pms_reservation,reservation,many-to-one,Task thuộc reservation
task,assigneedId,vp_prod_sys_user,user,many-to-one,User được giao task
task,roomId,vp_prod_pms_room,room,many-to-one,Task tại phòng
task,areaId,vp_prod_pms_area,area,many-to-one,Task tại khu vực
task,hotelId,vp_prod_sys_hotel,hotel,many-to-one,Task thuộc hotel
task,organizationId,vp_prod_cts_customer,cts_organization,many-to-one,Task thuộc organization
task_item,hotelId,vp_prod_sys_hotel,hotel,many-to-one,Item thuộc hotel
task_item,organizationId,vp_prod_cts_customer,cts_organization,many-to-one,Item thuộc organization
task_service,hotelId,vp_prod_sys_hotel,hotel,many-to-one,Service thuộc hotel
task_service,organizationId,vp_prod_cts_customer,cts_organization,many-to-one,Service thuộc organization
task_job,hotelId,vp_prod_sys_hotel,hotel,many-to-one,Job thuộc hotel
task_job,organizationId,vp_prod_cts_customer,cts_organization,many-to-one,Job thuộc organization
task_group,hotelId,vp_prod_sys_hotel,hotel,many-to-one,Group thuộc hotel
task_group,organizationId,vp_prod_cts_customer,cts_organization,many-to-one,Group thuộc organization
task_discount,hotelId,vp_prod_sys_hotel,hotel,many-to-one,Discount thuộc hotel
task_discount,organizationId,vp_prod_cts_customer,cts_organization,many-to-one,Discount thuộc organization
task_cancel_reason,hotelId,vp_prod_sys_hotel,hotel,many-to-one,Reason thuộc hotel
task_cancel_reason,organizationId,vp_prod_cts_customer,cts_organization,many-to-one,Reason thuộc organization
```

---

*Report generated by DA1 using db-analyzer skill*  
*Date: 2026-04-16*  
*Database: vp_prod_aux_task_laundry*  
*Total Tables: 7 | Total Relationships: 26*
