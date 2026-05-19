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
- Generates column pattern analysis report
- Exports relationship matrix and validation queries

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

### Step 7: Generate Outputs

Chỉ giữ lại 4 file output sau:

**Output 1: COLUMN_PATTERN_ANALYSIS.md**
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

### Pattern: {Table}Code (Code-Based Relationships)
| Column | Table | Target Table | Target Column | Validation |
|--------|-------|--------------|---------------|------------|
| StatusCode | Order | StatusMaster | Code | ✅ VALID |
| TypeCode | Transaction | TransactionType | TypeCode | ✅ VALID |

### Pattern: Composite Keys
| Columns | Table | Target Table | Target Columns | Validation |
|---------|-------|--------------|----------------|------------|
| (PropertyId, RoomNumber) | Reservation | Room | (PropertyId, RoomNumber) | ✅ VALID |

### Pattern: Date Range Joins
| Date Column | Table | Target Table | Range Columns | Validation |
|-------------|-------|--------------|---------------|------------|
| ArrivalDate | CheckIn | RateSeason | StartDate/EndDate | ✅ VALID |

## CSV Sample Analysis
### Data Quality Metrics
| Table | Sample Rows | NULL Rate | Unique FK Values | Match Rate |
|-------|-------------|-----------|------------------|------------|
| Reservation | 500 | 0.2% | 83 (PropertyId) | 100% |
```

**Output 2: VALIDATION_QUERIES_DETAILED.sql**
- Tập hợp toàn bộ câu lệnh SQL đã sử dụng để validate (explicit + implicit).
- Bao gồm queries cho semantic, code-based, composite, type-based, và date range relationships.

**Output 3: RELATIONSHIP_MATRIX.csv**
- Ma trận tổng hợp tất cả quan hệ dưới dạng bảng dữ liệu.
- Cấu trúc cột: `FromTable`, `ToTable`, `RelationshipType`, `ViaColumn`, `Status`, `RowCount`, `OrphanPct`, `NullPct`, `AvgChildren`

**Output 4: ALL_TABLES_SUMMARY.md**
- Tổng hợp thông tin của tất cả các bảng trong database.
- Kết hợp phân tích từ CSV sample để cung cấp cái nhìn nhanh về cấu trúc, dữ liệu mẫu và chất lượng dữ liệu từng bảng.

### Step 8: Deliver Results
- Present `COLUMN_PATTERN_ANALYSIS.md`, `VALIDATION_QUERIES_DETAILED.sql`, `RELATIONSHIP_MATRIX.csv`, và `ALL_TABLES_SUMMARY.md`
- Highlight VALID/INVALID relationships
- **NO recommendations** - analysis only

## Error Handling

- **No docs:** Report error, ask for correct path
- **SQL fails:** Mark as UNABLE_TO_VALIDATE, continue
- **ByteHouse down:** Mark all as NOT_VALIDATED, inform user

## Best Practices

1. ✅ **Read CSV sample data for EVERY table** before analysis
2. ✅ **Analyze column patterns** to detect implicit relationships
3. ✅ Use bytehouse_query.py for ALL validation queries
4. ✅ Validate BOTH explicit FKs AND implicit relationships
5. ✅ Mark status: VALID/INVALID/NOT_VALIDATED
6. ✅ No recommendations - analysis only
7. ✅ Generate all 4 output files in Step 7

## Example

**User:** "Analyze vp_prod_ops_front_office"

**Claude:** "Analyzing relationships using db-analyzer skill...

Step 1: Found 24 tables
Step 2: Reading documentation...
Step 3: Reading CSV sample data...
Step 4: Detected 25 implicit relationships from column patterns
Step 5: Built relationship map (38 total)
Step 6: Validating with SQL...
Step 7: Generating outputs...

## Results
- Total Tables: 24
- Relationships: 38
- VALID: 35 ✅
- INVALID: 2 ❌

Generated 4 output files:
1. COLUMN_PATTERN_ANALYSIS.md
2. VALIDATION_QUERIES_DETAILED.sql
3. RELATIONSHIP_MATRIX.csv
4. ALL_TABLES_SUMMARY.md"

---

**Scope:** Read-only SQL validation. No modifications.
