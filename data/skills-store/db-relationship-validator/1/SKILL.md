---
name: db-relationship-validator
description: Update database relationship documentation — read COLUMN_PATTERN_ANALYSIS.md, generate RELATIONSHIP_MATRIX.csv with 8 columns, run SQL validation via bytehouse_query.py, and update Status. Use this skill whenever the user needs to validate database relationships, update relationship matrices, run SQL validation queries against Bytehouse, or sync relationship status across documentation files.
---

# Database Relationship Validator

This skill updates and validates database relationship documentation by reading analysis files, generating standardized CSV matrices, and running SQL validation against Bytehouse.

## Scope

**Handles:** Reading COLUMN_PATTERN_ANALYSIS.md, generating RELATIONSHIP_MATRIX.csv (8 columns), running SQL validation queries, updating Status columns.
**Does NOT handle:** Creating new relationship analysis, schema discovery, ER diagram generation, or modifying database structures.

## Workflow

### Step 1: Read COLUMN_PATTERN_ANALYSIS.md

Locate and read the file at `output/db-analyzer/<database>/COLUMN_PATTERN_ANALYSIS.md`.

Extract ALL relationships found in the file:
- Source table and column
- Target table and column
- Relationship type (FK, reference, lookup, etc.)
- Match rate / confidence score (if available)
- SQL validation query (if available)

### Step 2: Generate RELATIONSHIP_MATRIX.csv

Create or overwrite `output/db-analyzer/<database>/RELATIONSHIP_MATRIX.csv` with exactly 8 columns:

| Column | Description |
|--------|-------------|
| SourceTable | Name of the source table |
| SourceColumn | Name of the source column (FK or reference) |
| TargetTable | Name of the target/parent table |
| TargetColumn | Name of the target column (usually PK) |
| MatchRate | Percentage or ratio of matching values (e.g. "95.2%" or "0.952") |
| Type | Relationship type: FK, REFERENCE, LOOKUP, COMPOSITE, INDIRECT |
| Status | Validation result: PENDING, PASS, FAIL, ERROR |
| SQLValidation | The SQL query used to validate this relationship |

Rules:
- Encode as UTF-8
- Use comma as delimiter
- Quote fields containing commas or special characters
- Include ALL relationships from the .md file — do not skip any
- Initialize Status as "PENDING" for all rows

### Step 3: Run SQL Validation

For each row with a non-empty SQLValidation:

1. Locate `bytehouse_query.py` in the team workspace
2. Execute the SQL query against Bytehouse
3. Parse the result to determine:
   - **PASS**: Query returns expected result (e.g., count = 0 for orphan check, or match rate meets threshold)
   - **FAIL**: Query returns unexpected result (orphans found, mismatch detected)
   - **ERROR**: Query failed to execute (syntax error, table not found, timeout)

### Step 4: Update Status

1. Update the `Status` column in RELATIONSHIP_MATRIX.csv with the validation result
2. Update the corresponding status in COLUMN_PATTERN_ANALYSIS.md for consistency
3. If a query fails with ERROR, log the error message in Status (e.g., "ERROR: Table not found")

## SQL Validation Patterns

If SQLValidation is missing, generate queries using these patterns:

**Orphan FK check:**
```sql
SELECT COUNT(*) FROM <SourceTable> s
LEFT JOIN <TargetTable> t ON s.<SourceColumn> = t.<TargetColumn>
WHERE s.<SourceColumn> IS NOT NULL AND t.<TargetColumn> IS NULL
```
PASS if count = 0.

**Match rate check:**
```sql
SELECT
  COUNT(CASE WHEN t.<TargetColumn> IS NOT NULL THEN 1 END) * 1.0 / COUNT(*) AS match_rate
FROM <SourceTable> s
LEFT JOIN <TargetTable> t ON s.<SourceColumn> = t.<TargetColumn>
```
PASS if match_rate >= 0.95 (adjust threshold per relationship).

## Security

- This skill reads and writes files only within the team workspace
- SQL queries are read from trusted documentation files — never execute user-provided arbitrary SQL
- Does not expose database credentials or connection strings
- Validation results are written to workspace files only — not sent externally

## Error Handling

- If COLUMN_PATTERN_ANALYSIS.md is missing or empty: report error, do not create empty CSV
- If bytehouse_query.py is not found: report error with search paths attempted
- If a SQL query times out: mark Status as "ERROR: Timeout" and continue with remaining queries
- If the CSV write fails: report the specific error and partial state