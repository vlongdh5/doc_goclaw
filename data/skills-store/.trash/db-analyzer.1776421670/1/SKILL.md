---
name: db-analyzer
description: |
  Analyze database table relationships by reading documentation and validate with SQL queries.
  Use this skill when the user wants to understand how tables connect, needs an ER diagram, 
  or wants to validate foreign key relationships with actual data from ByteHouse.
  Activate when user mentions: database relationships, table connections, ER diagram, 
  foreign keys, schema analysis, SQL validation, or understanding table links.
license: MIT
metadata:
  author: Leader
  version: "1.0.0"
  tags: [database, relationship, analysis, er-diagram, documentation, sql-validation]
---

# Database Analyzer

Analyze table relationships from documentation and validate with SQL JOIN queries against ByteHouse.

## What This Skill Does

- Reads table documentation (.md files) from a database folder
- Extracts foreign keys, primary keys, and logical relationships
- Identifies one-to-many, many-to-many, and one-to-one relationships
- **VALIDATES relationships by executing SQL JOIN queries** (1000 rows sample)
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

**Handles:** Reading docs, parsing structures, identifying FKs, executing SELECT queries, generating reports

**Does NOT handle:** Performance tuning, writing data, **providing recommendations**

**Security:** Read-only SELECT queries. No INSERT/UPDATE/DELETE.

## Required Input

1. **Database name** (e.g., `vp_prod_ops_front_office`)
2. **Documentation path** (e.g., `output/bytehouse-doc/vp_prod_ops_front_office/`)

## Workflow

### Step 1: Discovery
List all `.md` files, filter INDEX/QC_REPORT/README, count tables.

### Step 2: Read & Parse
For each table: read .md, extract columns, PKs, FKs, relationships.

### Step 3: Analyze Relationships
Build relationship objects with type, from_table, from_column, to_table, to_column.

### Step 4: Validate with SQL (CRITICAL)

**4.1 Generate SQL:**
```sql
SELECT r.Id, s.Id, r.ConfirmationNumber, s.CheckInDate
FROM db.Reservation r
INNER JOIN db.Staying s ON r.ReservationId = s.ReservationId
LIMIT 1000;
```

**4.2 Execute Query:**
```bash
python3 script/common/bytehouse_query.py \
    --query "SELECT ..." \
    --limit 1000 \
    --output /tmp/validation.csv
```

**4.3 Analyze Results:**
- Row count > 0 → VALID ✅
- Row count = 0 → INVALID ❌
- High NULL rate → Data quality issue ⚠️

### Step 5: Generate Outputs

1. **RELATIONSHIP_ANALYSIS.md** - Report with validation status
2. **ER_DIAGRAM.mermaid** - Mermaid diagram
3. **VALIDATION_QUERIES.sql** - All SQL queries executed
4. **VALIDATION_RESULTS.csv** - Sample data (1000 rows per query)

### Step 6: Deliver
Present report with validation results. **NO recommendations.**

## Error Handling

- **No docs:** Report error, ask for correct path
- **SQL fails:** Mark as UNABLE_TO_VALIDATE, continue
- **ByteHouse down:** Mark all as NOT_VALIDATED, inform user

## Best Practices

1. Validate EVERY relationship with SQL
2. Mark status clearly: VALID/INVALID/NOT_VALIDATED
3. No recommendations - analysis only
4. Use bytehouse_query.py script for all queries

---

**Scope:** Read-only analysis with SQL validation. No modifications.