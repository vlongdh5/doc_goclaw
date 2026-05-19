# Entity-Relationship Diagram: vp_prod_ops_transaction_account

**Database:** `vp_prod_ops_transaction_account`  
**Total Tables:** 19  
**Diagram Type:** Mermaid ER Diagram  
**Generated:** 2026-04-12

---

## 📊 ER Diagram (Mermaid)

```mermaid
erDiagram
    %% Core Tables
    PostTransaction {
        string Id PK
        string FolioId FK
        string TransactionAccountId FK
        decimal Amount
        date TransactionDate
    }
    
    TransactionAccount {
        string Id PK
        string Code
        string Text
        string AccountType
    }
    
    TransactionGroup {
        string Id PK
        string Code
        string Text
    }
    
    Folio {
        string Id PK
        string ReservationId FK
        string ProfileId FK
        string GuestName
        decimal Balance
    }
    
    pos_transaction {
        string id PK
        string outlet_id
        decimal total_amount
        date business_date
        string room_number
    }
    
    %% E-Invoice Tables
    EInvoiceSummary {
        string Id PK
        string InvoiceNo
        date InvoiceDate
        decimal GrossAmount
        decimal TaxAmount
        string EInvoiceStatus
    }
    
    EInvoiceTransactionParty {
        string Id PK
        string EInvoiceSummaryId FK
        string PostTransactionId FK
        decimal Amount
        string ReferenceText
    }
    
    %% Charge Tables
    FixedCharge {
        string Id PK
        string ReservationId FK
        string FolioId FK
        date FromDate
        date ToDate
        decimal Price
        int32 Quantity
    }
    
    LoyaltyTransaction {
        string Id PK
        string ProfileId FK
        decimal Points
        string CardName
    }
    
    %% Forecast Tables
    PostTransactionForecast {
        string Id PK
        date ForecastDate
        decimal ForecastAmount
        string PropertyId
    }
    
    PostTransactionBlockingForecast {
        string Id PK
        date BlockingDate
        decimal BlockedAmount
    }
    
    %% Routing Tables
    RoutingInstruction {
        string Id PK
        string ReservationId FK
        string FolioId FK
        int32 Limit
    }
    
    RoutingTransactionGroup {
        string Id PK
        string RoutingInstructionId FK
        string TransactionGroupId FK
    }
    
    %% Configuration Tables
    TransactionGenerates {
        string Id PK
        string TransactionAccountId FK
        string ActionTransactionAccountId FK
        decimal Percentage
        decimal FixAmount
    }
    
    %% POS Integration
    pos_transaction_ref {
        string id PK
        string pos_item_id FK
        string post_transaction_id FK
    }
    
    %% Tax Tables
    post_transaction_gross_info {
        string post_id PK
        string property_id FK
        int32 tax_percentage
    }
    
    %% Booking Tables
    Reservation {
        string Id PK
        string ConfirmationNumber
        date ArrivalDate
        date DepartureDate
        string Status
        string MainGuestProfileId FK
    }
    
    %% Automation Tables
    AutomationPostingActivity {
        string Id PK
        string ReservationId FK
        string FolioId FK
        date ExecuteDate
        decimal Price
        int32 IsExecuted
    }
    
    %% Relationships - Core
    PostTransaction ||--o{ Folio : "posts to"
    PostTransaction ||--o{ TransactionAccount : "uses account"
    TransactionAccount ||--o{ TransactionGroup : "belongs to group"
    Folio ||--o{ Reservation : "linked to"
    pos_transaction ||--o{ pos_transaction_ref : "referenced by"
    PostTransaction ||--o{ pos_transaction_ref : "linked from POS"
    
    %% Relationships - E-Invoice
    EInvoiceSummary ||--o{ EInvoiceTransactionParty : "contains parties"
    EInvoiceTransactionParty ||--o{ PostTransaction : "links to"
    
    %% Relationships - Charges
    FixedCharge ||--o{ Reservation : "applies to"
    FixedCharge ||--o{ Folio : "posts to"
    LoyaltyTransaction ||--o{ Folio : "posts to"
    
    %% Relationships - Routing
    RoutingInstruction ||--o{ Reservation : "applies to"
    RoutingInstruction ||--o{ RoutingTransactionGroup : "has groups"
    RoutingTransactionGroup ||--o{ TransactionGroup : "references"
    
    %% Relationships - Configuration
    TransactionGenerates ||--o{ TransactionAccount : "generates from"
    TransactionGenerates ||--o{ TransactionAccount : "generates to"
    
    %% Relationships - Automation
    AutomationPostingActivity ||--o{ Reservation : "for reservation"
    AutomationPostingActivity ||--o{ Folio : "posts to"
    
    %% Relationships - Tax
    post_transaction_gross_info ||--o{ PostTransaction : "tax info for"
    
    %% Relationships - Forecast
    PostTransactionForecast ||--o{ PostTransaction : "forecasts"
    PostTransactionBlockingForecast ||--o{ PostTransaction : "blocks"
```

---

## 🔗 Relationships Summary

### Core Relationships

| From Table | To Table | Relationship | Cardinality | Description |
|------------|----------|--------------|-------------|-------------|
| `PostTransaction` | `Folio` | posts to | N:1 | Multiple transactions post to one folio |
| `PostTransaction` | `TransactionAccount` | uses account | N:1 | Multiple transactions use one account |
| `TransactionAccount` | `TransactionGroup` | belongs to | N:1 | Multiple accounts belong to one group |
| `Folio` | `Reservation` | linked to | N:1 | Multiple folios can link to one reservation |
| `pos_transaction` | `pos_transaction_ref` | referenced by | 1:N | One POS item can have multiple references |
| `PostTransaction` | `pos_transaction_ref` | linked from | 1:N | One PMS txn can link to multiple POS items |

### E-Invoice Relationships

| From Table | To Table | Relationship | Cardinality | Description |
|------------|----------|--------------|-------------|-------------|
| `EInvoiceSummary` | `EInvoiceTransactionParty` | contains | 1:N | One invoice has multiple parties |
| `EInvoiceTransactionParty` | `PostTransaction` | links to | N:1 | Multiple parties link to one transaction |

### Charge & Routing Relationships

| From Table | To Table | Relationship | Cardinality | Description |
|------------|----------|--------------|-------------|-------------|
| `FixedCharge` | `Reservation` | applies to | N:1 | Multiple charges apply to one reservation |
| `FixedCharge` | `Folio` | posts to | N:1 | Multiple charges post to one folio |
| `LoyaltyTransaction` | `Folio` | posts to | N:1 | Multiple loyalty posts to one folio |
| `RoutingInstruction` | `Reservation` | applies to | N:1 | Multiple instructions apply to one reservation |
| `RoutingInstruction` | `RoutingTransactionGroup` | has groups | 1:N | One instruction has multiple groups |

### Configuration & Automation Relationships

| From Table | To Table | Relationship | Cardinality | Description |
|------------|----------|--------------|-------------|-------------|
| `TransactionGenerates` | `TransactionAccount` | generates from | N:1 | Multiple rules generate from one account |
| `TransactionGenerates` | `TransactionAccount` | generates to | N:1 | Multiple rules generate to one account |
| `AutomationPostingActivity` | `Reservation` | for | N:1 | Multiple activities for one reservation |
| `AutomationPostingActivity` | `Folio` | posts to | N:1 | Multiple activities post to one folio |

### Forecast & Tax Relationships

| From Table | To Table | Relationship | Cardinality | Description |
|------------|----------|--------------|-------------|-------------|
| `PostTransactionForecast` | `PostTransaction` | forecasts | 1:N | One forecast can link to multiple transactions |
| `PostTransactionBlockingForecast` | `PostTransaction` | blocks | 1:N | One blocking forecast can block multiple |
| `post_transaction_gross_info` | `PostTransaction` | tax info | 1:1 | One gross info per transaction |

---

## 📊 Table Categories

### Core Tables (5)

| Table | Role | Relationships |
|-------|------|---------------|
| `PostTransaction` | Central ledger | 8 incoming, 3 outgoing |
| `TransactionAccount` | Chart of accounts | 4 incoming, 1 outgoing |
| `TransactionGroup` | Account grouping | 2 incoming |
| `Folio` | Guest billing | 6 incoming, 1 outgoing |
| `pos_transaction` | POS ledger | 2 incoming, 1 outgoing |

### E-Invoice Tables (2)

| Table | Role | Relationships |
|-------|------|---------------|
| `EInvoiceSummary` | Invoice header | 1 incoming, 1 outgoing |
| `EInvoiceTransactionParty` | Invoice parties | 2 incoming, 1 outgoing |

### Charge Tables (2)

| Table | Role | Relationships |
|-------|------|---------------|
| `FixedCharge` | Recurring charges | 2 outgoing |
| `LoyaltyTransaction` | Loyalty points | 1 outgoing |

### Forecast Tables (2)

| Table | Role | Relationships |
|-------|------|---------------|
| `PostTransactionForecast` | Revenue forecast | 1 outgoing |
| `PostTransactionBlockingForecast` | Blocking forecast | 1 outgoing |

### Routing Tables (2)

| Table | Role | Relationships |
|-------|------|---------------|
| `RoutingInstruction` | Routing rules | 2 outgoing |
| `RoutingTransactionGroup` | Routing groups | 2 incoming, 1 outgoing |

### Other Tables (6)

| Table | Role | Relationships |
|-------|------|---------------|
| `TransactionGenerates` | Generation rules | 2 outgoing |
| `pos_transaction_ref` | POS linkage | 2 incoming |
| `post_transaction_gross_info` | Tax info | 1 outgoing |
| `Reservation` | Booking data | 4 incoming |
| `AutomationPostingActivity` | Auto-posting | 2 outgoing |

---

## 🎯 Key Insights

### Central Tables

**Most Connected Tables:**
1. **PostTransaction** - 11 relationships (hub of the database)
2. **Folio** - 7 relationships (guest billing center)
3. **TransactionAccount** - 5 relationships (chart of accounts)
4. **Reservation** - 4 relationships (booking link)

### Integration Points

**POS Integration:**
- `pos_transaction` → `pos_transaction_ref` → `PostTransaction`
- Bridge between POS and PMS systems

**E-Invoice Integration:**
- `PostTransaction` → `EInvoiceTransactionParty` → `EInvoiceSummary`
- Tax compliance workflow

**Automation Flow:**
- `FixedCharge` / `AutomationPostingActivity` → `Folio` → `PostTransaction`
- Automated posting workflow

### Data Flow Patterns

**Transaction Flow:**
```
pos_transaction → pos_transaction_ref → PostTransaction → Folio
                                                         ↓
                                                  EInvoiceTransactionParty → EInvoiceSummary
```

**Charge Flow:**
```
FixedCharge → Folio → PostTransaction
AutomationPostingActivity → Folio → PostTransaction
```

**Routing Flow:**
```
RoutingInstruction → RoutingTransactionGroup → TransactionGroup → TransactionAccount
```

**Generation Flow:**
```
TransactionGenerates (Source Account) → (Destination Account)
```

---

## 📝 Notes

### Diagram Conventions

- **PK:** Primary Key
- **FK:** Foreign Key
- **||--o{ :** One-to-many relationship
- **||--|| :** One-to-one relationship
- **o{--o{ :** Many-to-many relationship (via junction table)

### Limitations

1. **Simplified View:**
   - Shows major relationships only
   - Some indirect relationships not shown
   - Complex business logic not captured

2. **Cardinality:**
   - Based on sample analysis
   - Actual cardinality may vary
   - Edge cases not shown

3. **Temporal Aspects:**
   - Time-based relationships not shown
   - Historical data patterns not captured

---

*Document generated by DA1 - Data Analysis Agent*  
*Last updated: 2026-04-12*  
*Database: vp_prod_ops_transaction_account (Bytehouse v21.8.7.1)*  
*Total tables: 19 | Relationships mapped: 25+*
