# Column Pattern Analysis: vp_prod_ptn_ta

## Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_ptn_ta` |
| **Tables** | 3 |
| **Total FKs** | 19 |
| **Internal FKs** | 1 |
| **External FKs** | 18 |

## FK Patterns Detected

| Pattern | Count | Example |
|---------|-------|----------|
| `(\w+)Id` | 9 | propertyId, userId |
| `(\w+)Code` | 9 | propertyId, userId |
| `(\w+)No` | 1 | propertyId, userId |

## Tables Summary

### TravelAgentLinkageCategories

- Columns: 9
- Internal FKs: 0
- External FKs: 3

### TravelAgentPropertyMappings

- Columns: 6
- Internal FKs: 0
- External FKs: 4

### TravelAgents

- Columns: 55
- Internal FKs: 1
- External FKs: 11

