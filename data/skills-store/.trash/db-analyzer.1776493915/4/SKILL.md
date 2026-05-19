---
name: db-analyzer
description: |
  Analyze database table relationships by reading documentation and validate with SQL using bytehouse_query.py script.
  Use this skill when the user wants to understand how tables connect, needs an ER diagram, 
  or wants to validate foreign key relationships with actual data from ByteHouse.
  Activate when user mentions: database relationships, table connections, ER diagram, 
  foreign keys, schema analysis, SQL validation, or understanding table links.
license: MIT
metadata:
  author: Leader
  version: "1.0.0"
  tags: [database, relationship, analysis, er-diagram, documentation, sql-validation, bytehouse]
---

# Database Analyzer

Analyze table relationships from documentation and validate with SQL JOIN queries using bytehouse_query.py script.

## What This Skill Does

- Reads table documentation (.md files) from a database folder
- Extracts foreign keys, primary keys, and logical relationships
- Identifies one-to-many, many-to-many, and one-to-one relationships
- **VALIDATES relationships by executing SQL JOIN queries** using bytehouse_query.py script
- Saves validation results to CSV files (2000 rows sample per relationship)
- Generates Mermaid ER diagrams and validation reports

## When to Use

✅ Use this skill when:
- User asks about "database relationships" or "how tables connect"
- Need to validate FK constraints with actual data
- Analyzing schema for migration or integration

❌ Don't use when:
- No documentation available
- Just need table count/list
- Doing performance tuning

## Scope

**Handles:** Reading docs, parsing structures, identifying FKs, executing SELECT queries via script, generating reports

**Does NOT handle:** Performance tuning, writing data, **providing recommendations**

**Security:** Read-only SELECT queries. No INSERT/UPDATE/DELETE.

## Required Input

1. **Database name** (e.g., `vp_prod_ops_front_office`)
2. **Documentation path** (e.g., `output/bytehouse-doc/vp_prod_ops_front_office/`)

## Workflow

### Step 1: Discovery
List all `.md` files in documentation folder, filter INDEX/QC_REPORT/README, count tables.

### Step 2: Read & Parse
For each table: read .md file, extract columns, PKs, FKs, relationships.

### Step 3: Analyze Relationships
Build relationship objects with type, from_table, from_column, to_table, to_column.

### Step 4: Validate with SQL (CRITICAL - MANDATORY)

**⚠️ REQUIRED: Use bytehouse_query.py script for ALL validation queries. Do NOT execute SQL directly.**

**4.1 Generate SQL for Each Relationship:**

```sql
-- Example: Reservation → Staying (one-to-many)
SELECT r.ReservationId, r.ConfirmationNumber, s.StayingId, s.CheckInDate, s.CheckOutDate
FROM vp_prod_ops_front_office.Reservation r
INNER JOIN vp_prod_ops_front_office.Staying s ON r.ReservationId = s.ReservationId
LIMIT 2000;
```

**4.2 Execute Query Using bytehouse_query.py Script:**

```bash
# MANDATORY: Use script/common/bytehouse_query.py for ALL validation queries
# Output path format: output/db-analyzer/<database_name>/<relationship_name>/validation_result.csv

python3 script/common/bytehouse_query.py \
    --query "SELECT r.ReservationId, s.StayingId FROM vp_prod_ops_front_office.Reservation r JOIN vp_prod_ops_front_office.Staying s ON r.ReservationId = s.ReservationId LIMIT 2000" \
    --output output/db-analyzer/vp_prod_ops_front_office/Reservation_Staying/validation_result.csv
```

**What the script does automatically:**
- Loads ByteHouse config from `script/common/.env`
- Executes query with 2000 rows limit (default)
- Saves results to specified CSV path
- Creates directory if it doesn't exist

**4.3 Output File Structure:**

```
output/db-analyzer/<database_name>/
├── RELATIONSHIP_ANALYSIS.md
├── ER_DIAGRAM.mermaid
├── VALIDATION_QUERIES.sql
└── <relationship_name>/
    ├── Reservation_Staying/
    │   └── validation_result.csv    (2000 rows sample)
    ├── Guest_Profile/
    │   └── validation_result.csv
    ├── Payment_Folio/
    │   └── validation_result.csv
    └── ... (one folder per relationship)
```

**4.4 Analyze Results from CSV:**

Read the CSV file to determine validation status:

- **Row count > 0** → VALID ✅ (relationship exists in data)
- **Row count = 0** → INVALID ❌ (relationship may not exist or data quality issue)
- **High NULL rate in join columns** → Data quality issue ⚠️

**4.5 Update Relationship Object:**

```python
{
  "type": "one-to-many",
  "from_table": "Reservation",
  "from_column": "ReservationId",
  "to_table": "Staying",
  "to_column": "ReservationId",
  "validation": {
    "sql_query": "SELECT r.ReservationId, s.StayingId FROM ...",
    "script_command": "python3 script/common/bytehouse_query.py --query ... --output ...",
    "output_path": "output/db-analyzer/vp_prod_ops_front_office/Reservation_Staying/validation_result.csv",
    "row_count": 847,
    "status": "VALID",
    "null_rate": 0.02
  }
}
```

### Step 5: Generate Outputs

**Output 1: RELATIONSHIP_ANALYSIS.md**
```markdown
# Database Relationship Analysis: [database_name]

## Summary
- Total Tables: [n]
- Total Relationships: [n]
- Validated: [n]
- VALID: [n] ✅
- INVALID: [n] ❌

## Relationship Details (WITH VALIDATION)
| # | Type | From | To | Via Column | Status | Row Count | Output Path |
|---|------|------|-----|------------|--------|-----------|-------------|
| 1 | one-to-many | Reservation | Staying | ReservationId | ✅ VALID | 847 | output/db-analyzer/.../Reservation_Staying/validation_result.csv |
| 2 | one-to-many | Guest | Profile | ProfileId | ❌ INVALID | 0 | output/db-analyzer/.../Guest_Profile/validation_result.csv |

## SQL Validation Queries
### Query 1: Reservation → Staying
```sql
SELECT r.ReservationId, s.StayingId, r.ConfirmationNumber
FROM vp_prod_ops_front_office.Reservation r
INNER JOIN vp_prod_ops_front_office.Staying s ON r.ReservationId = s.ReservationId
LIMIT 2000;
```
**Command:** `python3 script/common/bytehouse_query.py --query "..." --output output/db-analyzer/.../Reservation_Staying/validation_result.csv`
**Result:** 847 rows ✅ VALID

## ER Diagram (Mermaid)
```mermaid
erDiagram
    RESERVATION ||--o{ STAYING : has
    RESERVATION {
        string Id PK
        string ConfirmationNumber
    }
    STAYING {
        string Id PK
        string ReservationId FK
        date CheckInDate
    }
```
```

**Output 2: ER_DIAGRAM.mermaid** - Mermaid diagram file

**Output 3: VALIDATION_QUERIES.sql** - All SQL queries executed

**Output 4: validation_result.csv** (per relationship) - Sample data (2000 rows) in `output/db-analyzer/<database_name>/<relationship_name>/`

### Step 6: Deliver Results
- Present RELATIONSHIP_ANALYSIS.md with validation status
- Highlight validated relationships with row counts
- Flag invalid/partial relationships for review
- **DO NOT include recommendations** - Focus on analysis and validation only

## Error Handling

- **No docs:** Report error, ask for correct path
- **SQL fails:** Mark as UNABLE_TO_VALIDATE, note error, continue
- **ByteHouse down:** Mark all as NOT_VALIDATED, inform user
- **Script not found:** Error - ensure script/common/bytehouse_query.py exists

## Best Practices

1. **MANDATORY:** Use bytehouse_query.py script for ALL validation queries
2. Validate EVERY relationship with SQL
3. Save results to `output/db-analyzer/<database_name>/<relationship_name>/validation_result.csv`
4. Mark status clearly: VALID/INVALID/NOT_VALIDATED
5. No recommendations - analysis only
6. Create one folder per relationship for organized output

## Example Session

**User:** "Analyze relationships in vp_prod_ops_front_office"

**Claude:** "I'll analyze table relationships in vp_prod_ops_front_office using the db-analyzer skill.

Step 1: Discovery - Found 24 table documentation files
Step 2: Reading and parsing tables...
Step 3: Analyzing relationships... Identified 38 relationships
Step 4: Validating with bytehouse_query.py script...

```bash
python3 script/common/bytehouse_query.py \
    --query "SELECT r.ReservationId, s.StayingId FROM vp_prod_ops_front_office.Reservation r JOIN vp_prod_ops_front_office.Staying s ON r.ReservationId = s.ReservationId LIMIT 2000" \
    --output output/db-analyzer/vp_prod_ops_front_office/Reservation_Staying/validation_result.csv
# Result: 847 rows saved to CSV ✅ VALID
```

Step 5: Generating outputs...
Step 6: Delivering results...

## Results Summary
- Total Tables: 24
- Total Relationships: 38
- Validated: 38/38 (100%)
- VALID: 35 relationships ✅
- INVALID: 2 relationships ❌
- UNABLE_TO_VALIDATE: 1 relationship ⚠️

[Full RELATIONSHIP_ANALYSIS.md report with output paths follows]"

---

**Scope:** Read-only analysis with SQL validation via bytehouse_query.py script. No modifications.
