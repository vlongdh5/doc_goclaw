# Column Pattern Analysis: vp_prod_pms_house_keeping

## Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_pms_house_keeping` |
| **Tables** | 7 |
| **Total FKs** | 28 |
| **Internal FKs** | 0 |
| **External FKs** | 28 |

## FK Patterns Detected

| Pattern | Count | Example |
|---------|-------|----------|
| `(\w+)Id` | 26 | propertyId, userId |
| `(\w+)No` | 1 | propertyId, userId |
| `(\w+)Code` | 1 | propertyId, userId |

## Tables Summary

### hk_shift

- Columns: 13
- Internal FKs: 0
- External FKs: 2

### hk_user

- Columns: 22
- Internal FKs: 0
- External FKs: 4

### hk_v2_group

- Columns: 12
- Internal FKs: 0
- External FKs: 2

### hk_v2_group_room

- Columns: 15
- Internal FKs: 0
- External FKs: 4

### hk_v2_group_user_task

- Columns: 9
- Internal FKs: 0
- External FKs: 4

### hk_v2_room

- Columns: 23
- Internal FKs: 0
- External FKs: 8

### hk_v2_room_reservation

- Columns: 24
- Internal FKs: 0
- External FKs: 4

