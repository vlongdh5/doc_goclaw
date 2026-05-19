# Column Pattern Analysis: vp_prod_ops_activity_log

## Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_ops_activity_log` |
| **Tables** | 3 |
| **Total FKs** | 5 |
| **Internal FKs** | 0 |
| **External FKs** | 5 |

## FK Patterns Detected

| Pattern | Count | Example |
|---------|-------|----------|
| `(\w+)id` | 5 | propertyId, userId |

## Tables Summary

### activity_group

- Columns: 4
- Internal FKs: 0
- External FKs: 0

### activity_log

- Columns: 20
- Internal FKs: 0
- External FKs: 4

### activity_type

- Columns: 4
- Internal FKs: 0
- External FKs: 1

