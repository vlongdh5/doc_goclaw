# Column Pattern Analysis: vp_prod_ops_accounts_receivable

## Overview

| Metric | Value |
|--------|-------|
| **Database** | `vp_prod_ops_accounts_receivable` |
| **Tables** | 5 |
| **Total FKs** | 42 |
| **Internal FKs** | 3 |
| **External FKs** | 39 |

## FK Patterns Detected

| Pattern | Count | Example |
|---------|-------|----------|
| `(\w+)Id` | 27 | propertyId, userId |
| `(\w+)No` | 9 | propertyId, userId |
| `(\w+)Code` | 5 | propertyId, userId |
| `(\w+)id` | 1 | propertyId, userId |

## Tables Summary

### ARCreditLimit

- Columns: 6
- Internal FKs: 1
- External FKs: 2

### ARInvoice

- Columns: 43
- Internal FKs: 1
- External FKs: 23

### AccountsReceivable

- Columns: 25
- Internal FKs: 0
- External FKs: 6

### CurrencyRate

- Columns: 13
- Internal FKs: 0
- External FKs: 5

### ProfileLinkAR

- Columns: 13
- Internal FKs: 1
- External FKs: 3

