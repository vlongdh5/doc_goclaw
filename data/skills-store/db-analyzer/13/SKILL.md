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

```sql
-- Example: Reservation → Staying
SELECT r.ReservationId, s.StayingId, r.ConfirmationNumber, s.CheckInDate
FROM vp_prod_ops_front_office.Reservation r
INNER JOIN vp_prod_ops_front_office.Staying s ON r.ReservationId = s.ReservationId
LIMIT 2000;
```

```bash
# Execute using script
python3 script/common/bytehouse_query.py \
    --query "SELECT r.ReservationId, s.StayingId FROM db.Reservation r JOIN db.Staying s ON r.ReservationId = s.ReservationId LIMIT 2000" \
    --output output/db-analyzer/vp_prod_ops_front_office/validation_result/reservation_staying.csv
```

**Validation Status:**
- Row count > 0 → VALID ✅
- Row count = 0 → INVALID ❌
- High NULL rate → Data quality issue ⚠️

### Step 5: Generate Outputs

**Output 1: RELATIONSHIP_ANALYSIS.md**
```markdown
# Database Relationship Analysis: [database_name]

## Summary
- Total Tables: [n]
- Total Relationships: [n]
- VALID: [n] ✅
- INVALID: [n] ❌

## Relationship Details
| # | Type | From | To | Status | Row Count | CSV Path |
|---|------|------|-----|--------|-----------|----------|
| 1 | one-to-many | Reservation | Staying | ✅ VALID | 847 | output/db-analyzer/.../reservation_staying.csv |

## SQL Validation Queries
### Query 1: Reservation → Staying
```sql
SELECT r.ReservationId, s.StayingId FROM db.Reservation r JOIN db.Staying s ON r.ReservationId = s.ReservationId LIMIT 2000;
```
**Result:** 847 rows ✅ VALID

## ER Diagram (Mermaid)
```mermaid
erDiagram
    RESERVATION ||--o{ STAYING : has
    RESERVATION { string Id PK; string ConfirmationNumber; }
    STAYING { string Id PK; string ReservationId FK; date CheckInDate; }
```
```

**Output 2: ER_DIAGRAM.mermaid** - Mermaid diagram file

**Output 3: ER_DIAGRAM.png** - PNG image (OPTIONAL)

Optional conversion methods:
```bash
# Method 1: mmdc (Node.js >= 18 required)
mmdc -i ER_DIAGRAM.mermaid -o ER_DIAGRAM.png --width 1200 --height 800

# Method 2: Python script (uses mermaid.ink API)
python3 script/common/mermaid_to_png.py ER_DIAGRAM.mermaid ER_DIAGRAM.png

# Method 3: Online (manual)
# Open https://mermaid.live/, paste content, export PNG
```

**Note:** PNG is OPTIONAL. View .mermaid files on:
- https://mermaid.live/
- VS Code with Mermaid extension
- GitHub/GitLab markdown

**Output 4: VALIDATION_QUERIES.sql** - All SQL queries executed

**Output 5: validation_result/*.csv** - Sample data (2000 rows/relationship)
- Path: `output/db-analyzer/<database_name>/validation_result/`
- Naming: `<table1>_<table2>.csv` (lowercase)
- Example: `reservation_staying.csv`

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

1. ✅ Use bytehouse_query.py for ALL validation queries
2. ✅ Validate EVERY relationship with SQL
3. ✅ Save CSVs to `validation_result/<table1>_<table2>.csv`
4. ✅ Mark status: VALID/INVALID/NOT_VALIDATED
5. ✅ No recommendations
6. ✅ PNG conversion is OPTIONAL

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
