# Column Pattern Analysis: vp_prod_pms_room_management

## Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_pms_room_management` |
| **Tables** | 3 |
| **Total FKs** | 16 |
| **Internal FKs** | 0 |
| **External FKs** | 16 |

## FK Patterns Detected

| Pattern | Count | Example |
|---------|-------|----------|
| `(\w+)Id` | 14 | propertyId, userId |
| `(\w+)Code` | 1 | propertyId, userId |
| `(\w+)No` | 1 | propertyId, userId |

## Tables Summary

### pro_room_blocking_history

- Columns: 18
- Internal FKs: 0
- External FKs: 3

### pro_room_status

- Columns: 33
- Internal FKs: 0
- External FKs: 10

### pro_room_type

- Columns: 34
- Internal FKs: 0
- External FKs: 3

