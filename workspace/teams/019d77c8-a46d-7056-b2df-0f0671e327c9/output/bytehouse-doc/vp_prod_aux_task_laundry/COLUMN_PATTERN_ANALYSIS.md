# Column Pattern Analysis: vp_prod_aux_task_laundry

## Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_aux_task_laundry` |
| **Tables** | 7 |
| **Total FKs** | 27 |
| **Internal FKs** | 1 |
| **External FKs** | 26 |

## FK Patterns Detected

| Pattern | Count | Example |
|---------|-------|----------|
| `(\w+)Id` | 25 | propertyId, userId |
| `(\w+)Code` | 2 | propertyId, userId |

## Tables Summary

### task

- Columns: 48
- Internal FKs: 1
- External FKs: 11

### task_cancel_reason

- Columns: 14
- Internal FKs: 0
- External FKs: 3

### task_discount

- Columns: 16
- Internal FKs: 0
- External FKs: 2

### task_group

- Columns: 15
- Internal FKs: 0
- External FKs: 3

### task_item

- Columns: 17
- Internal FKs: 0
- External FKs: 2

### task_job

- Columns: 19
- Internal FKs: 0
- External FKs: 3

### task_service

- Columns: 17
- Internal FKs: 0
- External FKs: 2

