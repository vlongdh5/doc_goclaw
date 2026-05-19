---
name: db-analyzer
version: 31
description: Database relationship analyzer - reads table docs, CSV samples, analyzes column patterns, validates with SQL, produces relationship matrix and summary
---

# DB Analyzer v31

## Workflow
1. Read table documentation (.md files)
2. Read CSV sample data (if available)
3. Analyze column patterns → detect implicit relationships
4. Validate with SQL queries
5. Generate output files:
   - COLUMN_PATTERN_ANALYSIS.md
   - VALIDATION_QUERIES_DETAILED.sql
   - RELATIONSHIP_MATRIX.csv
   - ALL_TABLES_SUMMARY.md
