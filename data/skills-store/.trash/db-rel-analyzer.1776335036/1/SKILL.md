---
name: database-relationship-analyzer
description: |
  Analyze database table relationships by reading documentation. 
  Use this skill when the user wants to understand how tables connect in a database, 
  needs an ER diagram, or wants to map foreign key relationships from existing documentation.
  Activate when user mentions: database relationships, table connections, ER diagram, 
  foreign keys, schema analysis, or understanding table links.
license: MIT
metadata:
  author: Leader
  version: "1.0.0"
  tags: [database, relationship, analysis, er-diagram, documentation]
---

# Database Relationship Analyzer

Analyze table relationships from documentation. Extract foreign keys, logical connections, and generate ER diagrams.

## What This Skill Does

- Reads table documentation (.md files) from a database folder
- Extracts foreign keys, primary keys, and logical relationships
- Identifies one-to-many, many-to-many, and one-to-one relationships
- Generates Mermaid ER diagrams
- Produces a relationship mapping report

## When to Use

✅ Use this skill when:
- User asks about "database relationships" or "how tables connect"
- Need to create an ER diagram from existing docs
- Want to understand foreign key constraints
- Analyzing schema for migration or integration

❌ Don't use when:
- User has no documentation to read (need DB connection instead)
- Just need a simple table count or list
- Doing performance tuning (use profiling tools)

## Scope & Limitations

**This skill handles:**
- Reading markdown documentation files
- Parsing table structures, columns, keys
- Identifying explicit foreign key relationships
- Generating relationship reports and diagrams

**This skill does NOT handle:**
- Connecting to live databases
- Extracting data from actual DBMS
- Performance analysis or query optimization
- Writing data back to files or databases
- Handling non-markdown documentation formats

**Security note:** This skill only reads files. It does not modify documentation, execute queries, or expose sensitive data beyond what's already in the documentation.

## Required Input

Before starting, need from user:

1. **Database name** - Which database to analyze (e.g., `vp_prod_ops_front_office`)
2. **Documentation path** - Where .md files are located (e.g., `output/bytehouse-doc/vp_prod_ops_front_office/`)

Optional:
- Specific tables of interest (if not analyzing all)
- Output format preferences (Markdown, Mermaid only, etc.)

## Workflow

### Step 1: Discovery
- List all `.md` files in the documentation folder
- Filter out INDEX, TABLE_LIST, QC_REPORT, README files
- Count total tables for analysis

### Step 2: Read & Parse
For each table document:
- Read the .md file content
- Extract table name, database, purpose
- Parse column definitions (name, type, nullable, keys)
- Identify primary keys
- Identify foreign keys (explicit FK constraints or logical references)
- Extract any "Relationships" or "Ràng Buộc" sections

### Step 3: Analyze Relationships
Build relationship objects:
```
{
  type: "one-to-many" | "many-to-one" | "many-to-many" | "one-to-one",
  from_table: "...",
  from_column: "...",
  to_table: "...",
  to_column: "...",
  constraint_name: "..." | null,
  description: "..."
}
```

Detect patterns:
- Explicit FK constraints in "Ràng Buộc" sections
- Implicit relationships via column naming (e.g., `ReservationId` → `Reservation.Id`)
- Junction tables (2+ FKs, composite PK)
- Self-referencing relationships

### Step 4: Generate Outputs

**Output 1: Relationship Report (Markdown)**
```markdown
# Database Relationship Analysis: [database_name]

## Summary
- Total Tables: [n]
- Total Relationships: [n]
- One-to-Many: [n]
- Many-to-One: [n]
- Many-to-Many: [n]
- One-to-One: [n]

## Table Inventory
| Table | Columns | PK | FK Count | Referenced By |
|-------|---------|-----|----------|---------------|
| ... | ... | ... | ... | ... |

## Relationship Details
| # | Type | From | To | Via Column | Description |
|---|------|------|-----|------------|-------------|
| 1 | one-to-many | Reservation | Staying | ReservationId | One reservation can have multiple stay records |
| ... | ... | ... | ... | ... | ... |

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

**Output 2: Mermaid ER Diagram Only**
Save as `[database_name]_er_diagram.mermaid`

### Step 5: Deliver Results
- Present relationship report to user
- Highlight key findings (central tables, complex relationships, orphaned tables)
- Provide recommendations (missing indexes, denormalization opportunities, etc.)

## Error Handling

### Case: No Documentation Files
- **Error:** "No .md files found in [path]"
- **Action:** Check path correctness, verify documentation exists, ask user for correct path

### Case: Empty or Invalid Files
- **Error:** "File [name] contains no parsable table structure"
- **Action:** Note in report, skip file, continue with others, warn user

### Case: Circular References
- **Error:** "Circular dependency detected: A → B → C → A"
- **Action:** Break cycle in diagram, note in report, continue analysis

### Case: Missing Foreign Key Info
- **Warning:** "Table [name] has columns like [X]Id but no explicit FK"
- **Action:** Flag as "inferred relationship", include with confidence level, note in report

## Best Practices

1. **Read thoroughly:** Don't assume relationship direction—check both tables
2. **Cross-reference:** If Table A mentions FK to B, verify B's documentation confirms
3. **Note confidence:** Distinguish explicit FKs from inferred relationships
4. **Be complete:** Don't skip tables—even simple lookup tables have relationships
5. **Visual clarity:** In ER diagrams, group related tables, use consistent notation
6. **Stay current:** Documentation may not match live DB—note discrepancies

## Example Session

**User:** "Analyze relationships in vp_prod_ops_front_office"

**Claude:** "I'll analyze the table relationships in vp_prod_ops_front_office. Let me start by discovering what documentation is available.

Step 1: Discovery
- Found 24 table documentation files
- Total tables to analyze: 24

Step 2: Reading and parsing... [progress updates]

Step 3: Analyzing relationships... [key findings]

Step 4: Generating outputs...

## Results

**Key Findings:**
- Central hub table: `Reservation` (connected to 12 other tables)
- Most complex relationship: Reservation → Staying (one-to-many with history)
- Orphaned tables: 2 (no FK relationships found)
- Missing explicit FKs: 5 inferred relationships

**Total Relationships:** 38
- One-to-Many: 28
- Many-to-One: 8
- Many-to-Many: 2 (via junction tables)

[Full report and Mermaid ER diagram follow]"

## Resources

- **Examples:** See `references/examples/` for sample analyses
- **Templates:** Use `references/templates/` for consistent output formats
- **Best practices:** `references/best-practices.md`
- **Troubleshooting:** `references/troubleshooting.md`

---

**Scope confirmation:** This skill handles analysis of documented database schemas only. It does not connect to live databases, execute queries, or modify data. All analysis is based on provided documentation files.