---
name: db-analyzer
description: |
  Analyze database table relationships by reading documentation, analyzing sample CSV data, detecting column patterns, and validate with SQL using bytehouse_query.py script.
  Use this skill when user needs ER diagram, foreign key validation, schema analysis, or implicit relationship discovery.
  Activate for: database relationships, table connections, ER diagram, foreign keys, SQL validation, column pattern analysis.
license: MIT
metadata:
  author: Leader
  version: "2.0.0"
  tags: [database, relationship, analysis, er-diagram, documentation, sql-validation, bytehouse, column-pattern, csv-analysis, implicit-relationships]
---

# Database Analyzer

Analyze table relationships from documentation and validate with SQL JOIN queries using bytehouse_query.py script.

## What This Skill Does

- Reads table documentation (.md files)
- Extracts FKs, PKs, logical relationships
- Validates relationships with SQL (2000 rows sample)
- Generates Mermaid ER diagrams
- Exports validation results to CSV

## Scope

**Handles:** Reading docs, parsing structures, identifying FKs, executing SELECT queries, generating reports

**Does NOT handle:** Performance tuning, writing data, **providing recommendations**

**Security:** Read-only SELECT queries only

## Required Input

1. **Database name** (e.g., `vp_prod_ops_front_office`)
2. **Documentation path** (e.g., `output/bytehouse-doc/vp_prod_ops_front_office/`)

## Workflow

### Step 1: Discovery
List `.md` files, filter INDEX/QC_REPORT/README, count tables.
List CSV files in `tmp/` folder for sample data analysis.

### Step 2: Read & Parse Documentation
Read each .md, extract columns, PKs, FKs, relationships (explicit FKs only).

### Step 3: Analyze Sample CSV Data (NEW - MANDATORY)

**⚠️ REQUIRED: Read sample CSV data for EVERY table before analysis.**

```bash
# List available CSVs
ls output/bytehouse-doc/<database_name>/tmp/*.csv

# Read sample data (first 100-500 rows)
head -100 output/bytehouse-doc/<database_name>/tmp/<table_name>.csv
```

**Extract from CSV:**
- Actual column names (may differ from docs)
- Sample values to understand data patterns
- NULL/empty value frequency
- Data types (inferred from values)
- Unique value counts (cardinality)

### Step 4: Column Pattern Analysis (NEW - MANDATORY)

**Analyze column naming patterns to detect IMPLICIT relationships:**

| Pattern | Example | Potential Relationship |
|---------|---------|----------------------|
| `{Table}Id` | `PropertyId`, `RoomId` | → `{Table}.Id` |
| `{Table}Code` | `StatusCode`, `TypeCode` | → `{Type}Master.Code` |
| `{Table}No` | `OrderNo`, `InvoiceNo` | → `{Table}.No` (alternate key) |
| `{Table}Type` | `TransactionType`, `PaymentType` | → `{Type}Master.Type` |
| `{Table}Name` | `GuestName`, `ProductName` | Reference lookup |
| `Main{Table}` | `MainGuestProfileId` | → `{Table}.Id` |
| `{Table}Date` | `ArrivalDate`, `DepartureDate` | Date range joins |
| `Is{State}` | `IsActive`, `IsDeleted` | Status flags |
| `{Table}Count` | `ItemCount`, `GuestCount` | Aggregated counts |
| `Original{Column}` | `OriginalRoomId` | Self-referential (changes) |

**Pattern Detection Algorithm:**
1. For each column ending with `Id`, `Code`, `No`, `Type`, `Name`:
   - Extract base name (e.g., `Property` from `PropertyId`)
   - Search for matching table: `{BaseName}` or `{BaseName}Master` or `{BaseName}Type`
   - Check if target table has matching PK/column
2. For composite keys:
   - Detect patterns like `{Table1}{Table2}Id` or `{Table1}{Column}`
   - Check for multi-column joins
3. For date columns:
   - Detect range relationships (StartDate/EndDate)
   - Check for temporal joins

### Step 5: Build Comprehensive Relationship Map

**Combine relationships from:**
1. **Explicit FKs** (from documentation)
2. **Implicit relationships** (from column patterns)
3. **Business logic** (from column semantics)

**Relationship Types:**
- **Direct FK:** `Reservation.ReservationId` → `Staying.ReservationId`
- **Semantic:** `Reservation.PropertyId` → `Property.PropertyId`
- **Code-based:** `Order.StatusCode` → `StatusMaster.Code`
- **Composite:** `(PropertyId, RoomNumber)` → `Room(PropertyId, RoomNumber)`
- **Type-based:** `Transaction.TransactionType` → `TransactionType.TypeCode`
- **Date range:** `CheckIn.ArrivalDate` BETWEEN `RateSeason.StartDate` AND `EndDate`

### Step 6: Validate with SQL (MANDATORY)

**⚠️ REQUIRED: Use bytehouse_query.py script for ALL validation queries.**

#### 6.1: Validate Explicit FK Relationships

```sql
-- Example: Reservation → Staying (explicit FK)
SELECT r.ReservationId, s.StayingId, r.ConfirmationNumber, s.CheckInDate
FROM vp_prod_ops_front_office.Reservation r
INNER JOIN vp_prod_ops_front_office.Staying s ON r.ReservationId = s.ReservationId
LIMIT 2000;
```

```bash
python3 script/common/bytehouse_query.py \
    --query "SELECT r.ReservationId, s.StayingId FROM db.Reservation r JOIN db.Staying s ON r.ReservationId = s.ReservationId LIMIT 2000" \
    --output output/db-analyzer/vp_prod_ops_front_office/validation_result/reservation_staying.csv
```

#### 6.2: Validate Implicit Relationships (from Column Patterns)

```sql
-- Semantic relationship: Reservation.PropertyId → Property.PropertyId
SELECT r.ReservationId, r.PropertyId, p.PropertyId, p.PropertyName
FROM vp_prod_ops_front_office.Reservation r
INNER JOIN vp_prod_ops_front_office.Property p ON r.PropertyId = p.PropertyId
LIMIT 2000;

-- Code-based relationship: Order.StatusCode → StatusMaster.Code
SELECT o.OrderId, o.StatusCode, sm.Code, sm.StatusName
FROM vp_prod_pms_fnb.Order o
INNER JOIN vp_prod_pms_fnb.StatusMaster sm ON o.StatusCode = sm.Code
LIMIT 2000;

-- Composite key relationship: (PropertyId, RoomNumber) → Room
SELECT r.ReservationId, r.PropertyId, r.AssignedRoomNumber, 
       rm.RoomId, rm.RoomNumber
FROM vp_prod_ops_front_office.Reservation r
INNER JOIN vp_prod_ops_front_office.Room rm 
    ON r.PropertyId = rm.PropertyId AND r.AssignedRoomNumber = rm.RoomNumber
LIMIT 2000;

-- Type-based relationship: Transaction.TransactionType → TransactionType.TypeCode
SELECT t.TransactionId, t.TransactionType, tt.TypeCode, tt.TypeName
FROM vp_prod_ops_transaction_account.PostTransaction t
INNER JOIN vp_prod_ops_transaction_account.TransactionType tt 
    ON t.TransactionType = tt.TypeCode
LIMIT 2000;

-- Date range relationship: CheckIn.ArrivalDate BETWEEN RateSeason.StartDate AND EndDate
SELECT c.CheckInId, c.ArrivalDate, rs.RateSeasonId, rs.StartDate, rs.EndDate
FROM vp_prod_ops_front_office.CheckIn c
INNER JOIN vp_prod_pms_rate.RateSeason rs 
    ON c.ArrivalDate BETWEEN rs.StartDate AND rs.EndDate
LIMIT 2000;
```

#### 6.3: Validate with Sample CSV Data (Before SQL)

```bash
# Quick validation using CSV data (faster than SQL)
# Check if values in FK column match PK column in target table

# Example: Check if Reservation.PropertyId values exist in Property.PropertyId
# 1. Extract unique PropertyId values from Reservation CSV
cut -d',' -f5 output/bytehouse-doc/vp_prod_ops_front_office/tmp/Reservation.csv | tail -n +2 | sort -u > /tmp/reservation_property_ids.txt

# 2. Extract unique PropertyId values from Property CSV
cut -d',' -f1 output/bytehouse-doc/vp_prod_ops_front_office/tmp/Property.csv | tail -n +2 | sort -u > /tmp/property_ids.txt

# 3. Find mismatches (orphan PropertyIds)
comm -23 /tmp/reservation_property_ids.txt /tmp/property_ids.txt > /tmp/orphan_property_ids.txt

# 4. Count orphans
wc -l /tmp/orphan_property_ids.txt
```

**Validation Status:**
- Row count > 0 → VALID ✅
- Row count = 0 → INVALID ❌
- High NULL rate (>20%) → Data quality issue ⚠️
- Orphan rate > 5% → Referential integrity issue ⚠️

#### 6.4: Validation Metrics (For Each Relationship)

```bash
# 1. Basic validation (row count)
python3 script/common/bytehouse_query.py \
    --query "SELECT COUNT(*) as row_count FROM db.TableA a JOIN db.TableB b ON a.FK = b.PK" \
    --output output/db-analyzer/<db>/validation_result/{relation}_basic.csv

# 2. Orphan analysis (FK without matching PK)
python3 script/common/bytehouse_query.py \
    --query "SELECT COUNT(*) as orphan_count FROM db.TableA a LEFT JOIN db.TableB b ON a.FK = b.PK WHERE b.PK IS NULL" \
    --output output/db-analyzer/<db>/validation_result/{relation}_orphan.csv

# 3. NULL FK analysis
python3 script/common/bytehouse_query.py \
    --query "SELECT COUNT(*) as null_count FROM db.TableA WHERE FK IS NULL" \
    --output output/db-analyzer/<db>/validation_result/{relation}_null.csv

# 4. Cardinality (avg children per parent)
python3 script/common/bytehouse_query.py \
    --query "SELECT AVG(child_count) as avg_children FROM (SELECT FK, COUNT(*) as child_count FROM db.TableA GROUP BY FK)" \
    --output output/db-analyzer/<db>/validation_result/{relation}_cardinality.csv
```

### Step 5: Generate Outputs

**Output 1: DEEP_RELATIONSHIP_ANALYSIS.md** (Main Report)
```markdown
# Deep Relationship Analysis: [database_name]

## Executive Summary
- Total Tables: [n]
- Total Relationships: [n]
  - Explicit FKs: [n]
  - Implicit (pattern-based): [n]
- VALID: [n] ✅ ([p]%)
- INVALID: [n] ❌ ([q]%)
- Critical issues: [list]

## Sample Data Analysis
### Tables Analyzed via CSV
| Table | CSV Rows | Columns | Key Findings |
|-------|----------|---------|--------------|
| Reservation | 500 | 45 | PropertyId has 83 unique values |
| Property | 500 | 12 | All PropertyId values match Reservation |

### Column Pattern Discoveries
| Pattern | Count | Examples | Relationships Found |
|---------|-------|----------|---------------------|
| {Table}Id | 25 | PropertyId, RoomId | → {Table}.Id (semantic) |
| {Table}Code | 8 | StatusCode, TypeCode | → {Type}Master.Code |
| {Table}No | 5 | OrderNo, InvoiceNo | → {Table}.No (alternate key) |
| {Table}Type | 12 | TransactionType | → {Type}Master.Type |

## Relationship Details

### Explicit FK Relationships (from documentation)
| # | Type | From | To | Status | Row Count | Orphan % | CSV Path |
|---|------|------|-----|--------|-----------|----------|----------|
| 1 | one-to-many | Reservation | Staying | ✅ VALID | 847 | 0.1% | .../reservation_staying.csv |

### Implicit Relationships (from column patterns)
| # | Type | From | To | Via Column | Status | Row Count | Orphan % | CSV Path |
|---|------|------|-----|------------|--------|-----------|----------|----------|
| 1 | semantic | Reservation | Property | PropertyId | ✅ VALID | 2000 | 0% | .../reservation_property.csv |
| 2 | code-based | Order | StatusMaster | StatusCode | ✅ VALID | 1500 | 2% | .../order_status.csv |
| 3 | composite | Reservation | Room | (PropertyId, RoomNumber) | ✅ VALID | 1800 | 0.5% | .../reservation_room.csv |
| 4 | type-based | Transaction | TransactionType | TransactionType | ✅ VALID | 2000 | 0% | .../transaction_type.csv |

## SQL Validation Queries
### Query 1: Reservation → Staying (explicit FK)
```sql
SELECT r.ReservationId, s.StayingId FROM db.Reservation r JOIN db.Staying s ON r.ReservationId = s.ReservationId LIMIT 2000;
```
**Result:** 847 rows ✅ VALID

### Query 2: Reservation → Property (implicit semantic)
```sql
SELECT r.ReservationId, r.PropertyId, p.PropertyId, p.PropertyName 
FROM db.Reservation r JOIN db.Property p ON r.PropertyId = p.PropertyId LIMIT 2000;
```
**Result:** 2000 rows ✅ VALID

## Validation Metrics Summary
| Relationship | Type | Row Count | Orphan % | NULL FK % | Avg Children | Status |
|--------------|------|-----------|----------|-----------|--------------|--------|
| Reservation → Staying | FK | 847 | 0.1% | 0% | 2.3 | ✅ |
| Reservation → Property | Semantic | 2000 | 0% | 0% | 1.0 | ✅ |
| Order → StatusMaster | Code | 1500 | 2% | 0% | 1.0 | ✅ |

## ER Diagram (Mermaid)
```mermaid
erDiagram
    RESERVATION ||--o{ STAYING : has
    RESERVATION }|--|| PROPERTY : belongs_to
    RESERVATION { 
        string ReservationId PK
        string PropertyId FK "→ Property"
        string ConfirmationNumber
    }
    STAYING {
        string StayingId PK
        string ReservationId FK
        date CheckInDate
    }
    PROPERTY {
        string PropertyId PK
        string PropertyName
    }
```
```

**Output 2: COLUMN_PATTERN_ANALYSIS.md** (NEW)
```markdown
# Column Pattern Analysis: [database_name]

## Pattern Summary
| Pattern | Count | Tables Involved | Relationships Detected |
|---------|-------|-----------------|----------------------|
| {Table}Id | 25 | 15 tables | 25 semantic relationships |
| {Table}Code | 8 | 6 tables | 8 code-based relationships |
| {Table}Type | 12 | 8 tables | 12 type-based relationships |
| Composite | 5 | 4 tables | 5 multi-column relationships |

## Detailed Pattern Analysis

### Pattern: {Table}Id (Semantic Relationships)
| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| PropertyId | Reservation | Property | PropertyId | ✅ VALID |
| RoomId | RoomAssignment | Room | RoomId | ✅ VALID |
| ProfileId | PmsProfile | PmsProfile | ProfileId | ✅ (self-ref) |

### Pattern: {Table}Code (Code-Based Relationships)
| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| StatusCode | Order | StatusMaster | Code | ✅ VALID |
| TypeCode | Transaction | TransactionType | TypeCode | ✅ VALID |

### Pattern: Composite Keys
| Columns | Table | Target Table | Target Columns | Validation |
|---------|-------|--------------|----------------|------------|
| (PropertyId, RoomNumber) | Reservation | Room | (PropertyId, RoomNumber) | ✅ VALID |
| (OrderId, LineNo) | OrderDetail | OrderItem | (OrderId, LineNo) | ✅ VALID |

### Pattern: Date Range Joins
| Date Column | Table | Target Table | Range Columns | Validation |
|-------------|-------|--------------|---------------|------------|
| ArrivalDate | CheckIn | RateSeason | StartDate/EndDate | ✅ VALID |
| TransactionDate | Transaction | AccountingPeriod | StartDate/EndDate | ✅ VALID |

## CSV Sample Analysis
### Data Quality Metrics
| Table | Sample Rows | NULL Rate | Unique FK Values | Match Rate |
|-------|-------------|-----------|------------------|------------|
| Reservation | 500 | 0.2% | 83 (PropertyId) | 100% |
| Order | 500 | 0.5% | 12 (StatusCode) | 98% |
```

**Output 3: ER_DIAGRAM_DETAILED.mermaid** - Enhanced ER diagram with implicit relationships

**Output 4: ER_DIAGRAM_DETAILED.png** - PNG image (REQUIRED for final delivery)

**Output 5: VALIDATION_QUERIES_DETAILED.sql** - All SQL queries (explicit + implicit)

**Output 6: RELATIONSHIP_MATRIX.csv** - Comprehensive matrix of all relationships
- Columns: FromTable, ToTable, RelationshipType, ViaColumn, Status, RowCount, OrphanPct, NullPct, AvgChildren

**Output 7: validation_result_detailed/*.csv** - Sample data with metrics
- Path: `output/db-analyzer/<database_name>/validation_result_detailed/`
- Files per relationship: `{relation}_basic.csv`, `{relation}_orphan.csv`, `{relation}_null.csv`, `{relation}_cardinality.csv`

**Output 8: ALL_TABLES_SUMMARY.md** - Summary of all tables with CSV analysis

### Step 6: Deliver Results
- Present RELATIONSHIP_ANALYSIS.md
- Highlight VALID/INVALID relationships
- **NO recommendations** - analysis only
- PNG conversion is optional

## Error Handling

- **No docs:** Report error, ask for correct path
- **SQL fails:** Mark as UNABLE_TO_VALIDATE, continue
- **ByteHouse down:** Mark all as NOT_VALIDATED, inform user

## Best Practices

1. ✅ **Read CSV sample data for EVERY table** before analysis
2. ✅ **Analyze column patterns** to detect implicit relationships
3. ✅ Use bytehouse_query.py for ALL validation queries
4. ✅ Validate BOTH explicit FKs AND implicit relationships
5. ✅ Save CSVs to `validation_result_detailed/<table1>_<table2>_{metric}.csv`
6. ✅ Mark status: VALID/INVALID/NOT_VALIDATED
7. ✅ Calculate metrics: orphan %, NULL %, avg children
8. ✅ No recommendations - analysis only
9. ✅ PNG conversion is REQUIRED for final delivery
10. ✅ Generate COLUMN_PATTERN_ANALYSIS.md for pattern discoveries

## Example

**User:** "Analyze vp_prod_ops_front_office"

**Claude:** "Analyzing relationships using db-analyzer skill...

Step 1: Found 24 tables
Step 2: Reading documentation...
Step 3: Identified 38 relationships
Step 4: Validating with SQL...
Step 5: Generating outputs...

## Results
- Total Tables: 24
- Relationships: 38
- VALID: 35 ✅
- INVALID: 2 ❌

[RELATIONSHIP_ANALYSIS.md with validation details]"

---

**Scope:** Read-only SQL validation. No modifications.
