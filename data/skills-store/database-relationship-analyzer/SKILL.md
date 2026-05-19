---
name: database-relationship-analyzer
description: Phân tích và khám phá mối quan hệ giữa các bảng trong ClickHouse/ByteHouse database với validation qua query thực tế
trigger: Khi cần phân tích schema database, khám phá relationships (explicit và implicit), tạo ER diagram, validate tài liệu với dữ liệu thực tế
---

# Database Relationship Analyzer

Skill để phân tích và khám phá mối quan hệ giữa các bảng trong database ClickHouse/ByteHouse, với validation thông qua query thực tế.

## Trigger Conditions

Sử dụng skill này khi:
- Cần phân tích schema của database ClickHouse/ByteHouse
- Muốn khám phá relationships giữa các bảng (cả explicit và implicit)
- Cần tạo ER diagram từ database thực tế
- Muốn validate tài liệu kỹ thuật với dữ liệu thực tế trong DB

## Required Setup

### 1. Python Dependencies

**Important:** Có 2 driver khác nhau cho ClickHouse/ByteHouse:

- `clickhouse-driver` - Official ClickHouse driver (works with ByteHouse)
- `bytehouse-driver` - ByteHouse-specific driver (different API)

Khuyến nghị dùng `clickhouse-driver` vì phổ biến hơn và tương thích tốt.

```bash
pip install clickhouse-driver graphviz pandas numpy python-dotenv
```

### 2. Verify Driver Compatibility

```bash
# Test với clickhouse-driver
python -c "from clickhouse_driver import Client; print('OK')"

# Test với bytehouse-driver  
python -c "from bytehouse_driver import Client; print('OK')"
```

Chọn driver phù hợp với ByteHouse instance của bạn.

### 2. Execution Environment

Scripts có thể chạy ở 3 chế độ:

**Option A: Global Python environment** (đơn giản nhất)
```bash
pip install clickhouse-driver graphviz keyring  # cài global
```

**Option B: Hermes venv** (khi dùng qua Hermes agent)
```bash
source ~/.hermes/venv/bin/activate
pip install clickhouse-driver graphviz keyring
```

**Option C: Riêng cho db-analysis** (isolated)
```bash
python -m venv ~/.hermes/db-analysis/venv
source ~/.hermes/db-analysis/venv/bin/activate
pip install clickhouse-driver graphviz keyring
```

### 3. Connection Script

Tạo file `~/.hermes/scripts/clickhouse_query.py`:

```python
#!/usr/bin/env python3
"""
ClickHouse query executor - dùng để connect và chạy SQL queries
Usage: python clickhouse_query.py "SELECT * FROM table LIMIT 10"

Credentials được quản lý qua secure credential manager hoặc environment variables.
Tham khảo hermes_cli/auth.py cho pattern an toàn.
"""
import os
import sys
import json
from clickhouse_driver import Client

def get_credentials():
    """
    Lấy credentials từ secure source.
    Implement theo pattern trong hermes_cli/auth.py
    """
    # Option 1: Từ environment variables (đã được set an toàn)
    # Option 2: Từ credential manager (keyring, aws secrets, v.v.)
    # Option 3: Từ config file với encryption
    
    # Placeholder - implement theo security requirements của bạn
    config = {
        'host': os.getenv('DB_HOST'),
        'port': int(os.getenv('DB_PORT', '9000')),
        'user': os.getenv('DB_USER'),
        'database': os.getenv('DB_NAME', 'default'),
        'secure': os.getenv('DB_SECURE', 'false').lower() == 'true',
    }
    
    # Password nên được lấy từ secure source, không hardcode
    # Ví dụ: từ keyring, secrets manager, hoặc encrypted config
    import keyring
    config['password'] = keyring.get_password('clickhouse', config['host'])
    
    return config

def execute_query(sql):
    config = get_credentials()
    client = Client(**config)
    try:
        result = client.execute(sql)
        columns = [col[0] for col in client.columns] if client.columns else []
        return {"success": True, "data": result, "columns": columns}
    except Exception as e:
        return {"success": False, "error": str(e)}
    finally:
        client.disconnect()

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(json.dumps({"success": False, "error": "No SQL query provided"}))
        sys.exit(1)
    
    sql = sys.argv[1]
    result = execute_query(sql)
    print(json.dumps(result, default=str))
```

```bash
chmod +x ~/.hermes/scripts/clickhouse_query.py
pip install keyring  # Để quản lý credentials an toàn
```

### 3. Setup Credentials

```bash
# Set credentials vào keyring (an toàn hơn environment variables)
python -c "import keyring; keyring.set_password('clickhouse', 'your-host', 'your-password')"

# Hoặc dùng hermes setup command nếu có
hermes auth add clickhouse
```

## Workflow

### Bước 1: Đọc tài liệu markdown
## Workflow

### Bước 1: Đọc tài liệu markdown

```bash
# Đọc tài liệu schema
read_file path/to/database-docs.md
```

Trích xuất thông tin:
- Danh sách bảng
- Column names và types
- Mô tả relationships (nếu có)

### Bước 2: Kết nối database và lấy metadata

```bash
# Lấy danh sách tất cả tables
python ~/.hermes/scripts/clickhouse_query.py "SHOW TABLES"

# Lấy schema chi tiết của từng bảng
python ~/.hermes/scripts/clickhouse_query.py "DESCRIBE TABLE table_name"

# Lấy thông tin từ system tables
python ~/.hermes/scripts/clickhouse_query.py "SELECT name, engine, total_rows FROM system.tables WHERE database = 'your_db'"

# Lấy TẤT CẢ potential FK columns (155+ columns)
python ~/.hermes/scripts/clickhouse_query.py "SELECT table, name, type FROM system.columns WHERE database = 'your_db' AND (name LIKE '%Id' OR name LIKE '%_id') AND name != 'Id'"
```

### Bước 3: Phân tích relationships

#### 3.1 Explicit Relationships (từ documentation)

ClickHouse không hỗ trợ FK constraints, nhưng có thể có:
- `*_id` columns gợi ý quan hệ
- Documentation đề cập relationships

```sql
-- Tìm columns có pattern *_id
SELECT table, name, type 
FROM system.columns 
WHERE database = 'your_db' 
AND name LIKE '%_id'
```

#### 3.2 Infer target tables from column names

Pattern matching để suy ra target table:
```python
TARGETS = {
    'Reservation': 'Reservation', 'reservation': 'Reservation',
    'Room': 'Room', 'RoomId': 'Room', 'AssignedRoom': 'Room',
    'PmsProfile': 'PmsProfile', 'Profile': 'PmsProfile', 'Guest': 'PmsProfile',
    'Organization': 'PmsProfile', 'RoomAssignment': 'RoomAssignment',
    'CheckIn': 'CheckIn', 'AlertConfig': 'AlertConfig',
    # ... thêm patterns tùy database
}
```

#### 3.3 Implicit Relationships (Data Analysis)

**⚠️ QUAN TRỌNG**: Với tables lớn (>1M rows), dùng SAMPLING thay vì full scan để tránh timeout:

```sql
-- Sampling-based integrity check (FAST - 1000 rows)
SELECT COUNT(*), COUNT(t.Id) FROM (
    SELECT DISTINCT source_fk as c FROM large_table
    WHERE source_fk IS NOT NULL AND source_fk != ''
    ORDER BY rand() LIMIT 1000
) s LEFT JOIN target_table t ON s.c = t.Id
```

```sql
-- NULL rate check (FAST - full table scan OK vì chỉ aggregate)
SELECT 
    COUNT(*) as total_rows,
    COUNT(column_name) as non_null,
    round((COUNT(*) - COUNT(column_name)) * 100.0 / COUNT(*), 2) as null_rate
FROM table_name
```

```sql
-- Cardinality analysis (sampling for large tables)
SELECT 
    round(avg(cnt), 2) as avg_children,
    max(cnt) as max_children
FROM (
    SELECT parent_id, COUNT(*) as cnt
    FROM child_table
    GROUP BY parent_id
    ORDER BY rand() LIMIT 10000
)
```

### Bước 4: Tạo ER Diagram

Tạo script Python `~/.hermes/scripts/generate_er_diagram.py`:

```python
#!/usr/bin/env python3
"""
Generate ER Diagram từ database relationships
Output: PNG file
"""
import graphviz
import json
import sys

def generate_er_diagram(tables, relationships, output_path='er_diagram.png'):
    dot = graphviz.Digraph('ER_Diagram', format='png')
    dot.attr(rankdir='TB')  # Top to Bottom
    
    # Add tables
    for table_name, columns in tables.items():
        label = f"{table_name}\\n" + "\\n".join([f"{col['name']}: {col['type']}" for col in columns])
        dot.node(table_name, label=label, shape='record')
    
    # Add relationships
    for rel in relationships:
        dot.edge(
            rel['from_table'], 
            rel['to_table'],
            label=rel['type'],
            style='solid' if rel['is_explicit'] else 'dashed'
        )
    
    dot.render(output_path, cleanup=True)
    return output_path

if __name__ == "__main__":
    # Đọc data từ stdin hoặc file
    data = json.loads(sys.stdin.read())
    generate_er_diagram(data['tables'], data['relationships'])
```

### Bước 5: Tạo Report Markdown

Template report:

```markdown
# Database Relationship Analysis Report

## Overview
- Database: {database_name}
- Total Tables: {count}
- Analysis Date: {timestamp}

## Tables Summary

| Table | Rows | Columns | Primary Key |
|-------|------|---------|-------------|
| table_1 | 1,000,000 | 15 | id |
| table_2 | 500,000 | 8 | id |

## Relationships

### Explicit Relationships (from documentation)

| From Table | From Column | To Table | To Column | Type |
|------------|-------------|----------|-----------|------|
| orders | user_id | users | id | Many-to-One |

### Implicit Relationships (discovered)

| From Table | From Column | To Table | To Column | Confidence | Evidence |
|------------|-------------|----------|-----------|------------|----------|
| orders | product_id | products | id | 99.8% | 99.8% referential integrity |

## Data Quality Analysis

### Null Rates

| Table | Column | Null Rate |
|-------|--------|-----------|
| users | email | 0.5% |
| orders | shipped_date | 45% |

### Cardinality Analysis

| Relationship | Parent Rows | Child Rows | Avg Children per Parent |
|--------------|-------------|------------|------------------------|
| users → orders | 10,000 | 100,000 | 10 |

## Orphan Records

| Table | Orphan Count | Orphan Rate |
|-------|--------------|-------------|
| order_items | 15 | 0.015% |

## Recommendations

1. [Recommendation based on analysis]
2. [Data quality issues to address]
```

## Example Session (PMS Database Analysis)

```
User: "Phân tích relationships trong database vp_prod_ops_front_office"

1. Đọc INDEX_TASK20.md → 25 tables, ~130M records
2. Query system.columns → 178 potential FK columns
3. Query system.tables → row counts per table
4. Validate core relationships:
   - RoomAssignment → Reservation: 100% integrity
   - RoomAssignment → Room: 0 orphan records
   - CheckIn → Reservation: 100% integrity
   - Cancellation → Reservation: 100% integrity
5. Cardinality analysis:
   - Avg 1.46 RoomAssignments per Reservation
   - Avg 1.58 SpecialRequests per Reservation
6. Generate output:
   - output/relationship-analysis-report.md
   - output/er_diagram.dot (GraphViz)
   - output/er_diagram_data.json
```

## Pitfalls

1. **ClickHouse không có FK constraints**: Tất cả relationships đều là implicit - cần validate bằng data analysis
2. **Distributed tables**: ClickHouse có thể có distributed tables - cần query đúng local table
3. **Large tables**: Tránh SELECT * trên tables lớn - luôn dùng LIMIT và aggregations
4. **Timezone issues**: ClickHouse DateTime có thể có timezone khác - chuẩn hóa trước khi so sánh
5. **Nullable columns**: ClickHouse hỗ trợ Nullable type - kiểm tra null rates cẩn thận
6. **Materialized Views**: Có thể có materialized views - phân biệt với base tables
7. **Credential security**: Dùng keyring hoặc secrets manager, không hardcode credentials
8. **Column name mismatches**: Một số tables dùng `ReservationId` thay vì `Id` làm PK - integrity checks có thể fail do mismatch này
9. **Timeout với large tables**: Tables >10M rows cần sampling-based validation (LIMIT 1000-10000)
10. **Snapshot tables**: Có thể có nhiều snapshots per base record (17M snapshots cho 5.6M reservations)

## Advanced Techniques

### Target Table Inference Pattern

```python
TARGETS = {
    'Reservation': 'Reservation', 'reservation': 'Reservation',
    'Room': 'Room', 'RoomId': 'Room', 'AssignedRoom': 'Room',
    'PmsProfile': 'PmsProfile', 'Profile': 'PmsProfile', 'Guest': 'PmsProfile',
    'RoomAssignment': 'RoomAssignment', 'CheckIn': 'CheckIn',
    'AlertConfig': 'AlertConfig', 'Code': 'AlertConfig',
    'PaymentMethod': 'PaymentMethodConfig', 'PurposeOfStay': 'PurposeOfStay',
    # ... add more mappings based on your schema
}

for table, col, typ in fk_columns:
    for pattern, target in TARGETS.items():
        if pattern.lower() in col.lower():
            # Found potential relationship
            break
```

### Sampling-Based Validation (for large tables)

```python
# For tables >100K rows, use sampling
sample_check = client.execute(f'''
    SELECT COUNT(*), COUNT(t.Id) FROM (
        SELECT DISTINCT {source_col} as c FROM {source_table}
        WHERE {source_col} IS NOT NULL AND {source_col} != ''
        ORDER BY rand() LIMIT 1000
    ) s LEFT JOIN {target_table} t ON s.c = t.Id
''')
integrity_rate = matched * 100.0 / sample_total
```

### ER Diagram Generation

```python
# Generate DOT format for GraphViz
dot = '''digraph ERDiagram {
    rankdir=TB;
    node [shape=record, fontname="Helvetica"];
    
    // Core tables with colors
    PmsProfile [label="{ PmsProfile\\n(24M)\\l| Id\\l| FirstName\\l}", fillcolor="#ffcccc"];
    Reservation [label="{ Reservation\\n(5.6M)\\l| ReservationId\\l}", fillcolor="#cce5ff"];
    
    // Relationships
    PmsProfile -> Reservation [label="1:N", color="#cc0000", penwidth=2.5];
}'''

# Generate PNG
# dot -Tpng er_diagram.dot -o er_diagram.png
```

### Comprehensive Analysis Workflow

1. **Extract all FK columns** from `system.columns` (pattern: `%Id`, `%_id`)
2. **Map to target tables** using inference pattern
3. **Group by target table** to find most-referenced entities
4. **Validate key relationships** with sampling for large tables
5. **Generate reports**: Markdown + ER diagram + JSON data
6. **Document findings**: integrity rates, NULL rates, cardinality

### ClickHouse/ByteHouse Specific

- Use `system.columns` and `system.tables` for metadata
- `total_rows` in `system.tables` may be approximate for MergeTree engines
- Use `ORDER BY rand() LIMIT N` for efficient sampling
- Secure connection: `secure=True, verify=False` for internal ByteHouse
8. **Column name mismatch**: Một số tables dùng `ReservationId` thay vì `Id` làm PK - integrity check có thể fail do mismatch này
9. **Timeout với large tables**: Với tables > 1M rows, dùng sampling (ORDER BY rand() LIMIT 1000) thay vì full scan
10. **ByteHouse API auth**: ByteHouse dùng API key authentication, không phải password - có thể gặp lỗi "operator is unauthorized" nếu key không hợp lệ

## Optimized Query Patterns (for large tables)

### Sampling-based integrity check (FAST)
```sql
-- Thay vì full JOIN (chậm với 10M+ rows)
SELECT COUNT(*), COUNT(t.Id) FROM (
    SELECT DISTINCT source_fk as c FROM large_table
    WHERE source_fk IS NOT NULL AND source_fk != ''
    ORDER BY rand() LIMIT 1000
) s LEFT JOIN target_table t ON s.c = t.Id
```

### Target table inference from column names
```python
TARGETS = {
    'Reservation': 'Reservation', 'reservation': 'Reservation',
    'Room': 'Room', 'RoomId': 'Room', 'AssignedRoom': 'Room',
    'PmsProfile': 'PmsProfile', 'Profile': 'PmsProfile', 'Guest': 'PmsProfile',
    'Organization': 'PmsProfile', 'organization': 'PmsProfile',
    'RoomAssignment': 'RoomAssignment', 'CheckIn': 'CheckIn',
    # ... add more patterns
}
```

## Real-World Example: vp_prod_ops_front_office Analysis

### Key Findings from 25 tables, 155 FK columns:
- **Most referenced tables**: PmsProfile (55 FKs), Room (55 FKs), Reservation (15 FKs)
- **Core flow**: PmsProfile → Reservation → CheckIn → Staying → Snapshots
- **Data quality**: 100% integrity on validated relationships
- **Snapshot tables**: ReservationSnapshot (17M), StayingSnapshot (38M) for audit trail

### Validated Relationships (sample-based):
| Relationship | NULL Rate | Integrity | Status |
|--------------|-----------|-----------|--------|
| CheckIn → RoomAssignment | 0.0% | 100% | ✅ |
| ReservationAlert → AlertConfig | 0.0% | 100% | ✅ |
| RoomAssignment → Room | 0.0% | 100% | ✅ |
| Staying → PmsProfile | 0.0% | 100% | ✅ |
| ReservationSnapshot → RoomAssignment | 19.6% | 100% | ✅ |
8. **ByteHouse specific**: Dùng `bytehouse_driver` hoặc `clickhouse_driver` đều được, nhưng cần set `secure=True, verify=False` cho ByteHouse cloud
9. **Database name**: Luôn set `BYTEHOUSE_DATABASE` trong .env - nếu không sẽ connect vào default database (có thể không có tables)

## Proven Query Patterns (ByteHouse/ClickHouse)

### Find Potential Foreign Keys
```sql
SELECT table, name, type
FROM system.columns
WHERE database = 'your_db'
AND (name LIKE '%Id' OR name LIKE '%_id')
ORDER BY table, name
```

### Referential Integrity Check
```sql
SELECT 
    COUNT(*) as total,
    COUNT(parent.id) as valid,
    round(COUNT(parent.id) * 100.0 / COUNT(*), 2) as integrity_rate
FROM child_table c
LEFT JOIN parent_table p ON c.parent_id = p.id
```

### NULL Rate for FK Column
```sql
SELECT 
    round((COUNT(*) - COUNT(fk_column)) * 100.0 / COUNT(*), 2) as null_rate
FROM table_name
```

### Cardinality Analysis
```sql
SELECT 
    round(avg(cnt), 2) as avg_children,
    median(cnt) as median_children,
    max(cnt) as max_children
FROM (
    SELECT parent_id, COUNT(*) as cnt
    FROM child_table
    GROUP BY parent_id
)
```

## Example Output Structure

Sau khi phân tích xong, tạo các files sau trong `output/`:

1. **relationship-analysis-report.md** - Report chi tiết với:
   - Table summary (rows, category, PK)
   - Relationships (explicit & discovered)
   - Referential integrity summary
   - NULL rates for key FK columns
   - Cardinality analysis
   - Recommendations

2. **er_diagram.dot** - GraphViz DOT format
   - 9-12 core tables cho dễ đọc
   - Relationships với labels (1:N, 1:1)
   - Generate PNG: `dot -Tpng er_diagram.dot -o er_diagram.png`

3. **er_diagram_data.json** - JSON data cho các tools khác
8. **bytehouse_driver vs clickhouse_driver**: Là 2 library khác nhau - bytehouse_driver là ByteHouse-specific fork, clickhouse_driver là official. Chọn library phù hợp với database provider.
9. **Database parameter**: Luôn set `database` trong connection - nếu không SHOW TABLES sẽ trả về 0 tables.
10. **Secure connection**: ByteHouse cloud yêu cầu `secure=True, verify=False` cho SSL.
8. **Two different drivers**: `clickhouse-driver` và `bytehouse-driver` là 2 library khác nhau - verify driver nào compatible với ByteHouse instance của bạn
9. **API key expiration**: ByteHouse API keys có thể bị revoke/expired - luôn test connection trước khi chạy analysis
10. **Database selection**: ByteHouse có nhiều databases - ensure `BYTEHOUSE_DATABASE` được set đúng, nếu không `SHOW TABLES` sẽ trả về 0

## Verification

Sau khi phân tích, verify bằng cách:

1. ✅ ER diagram hiển thị đúng tất cả tables
2. ✅ Relationships có evidence từ data (không phải guess)
3. ✅ Null rates và cardinality khớp với query results
4. ✅ Report markdown có thể đọc và actionable

## Troubleshooting

### Connection Error: "api key does not exist or has been deleted"
- Password trong .env đã hết hạn hoặc bị revoke
- Lấy API key mới từ ByteHouse console/admin portal
- Cập nhật vào `.env` file

### SHOW TABLES returns 0 tables
- Chưa set `BYTEHOUSE_DATABASE` đúng
- List databases: `SELECT name FROM system.databases`
- Set đúng database: `BYTEHOUSE_DATABASE=your_database_name`

### Driver import error
- Verify đúng driver: `clickhouse-driver` vs `bytehouse-driver`
- Reinstall: `pip uninstall clickhouse-driver bytehouse-driver && pip install clickhouse-driver`

## Example Session

```
User: "Phân tích relationships trong database analytics"

1. Đọc tài liệu: read_file docs/analytics-db.md
2. Lấy tables: execute_query("SHOW TABLES")
3. Lấy schemas: execute_query("DESCRIBE TABLE users"), ...
4. Phân tích:
   - execute_query("SELECT COUNT(*) FROM users")
   - execute_query("SELECT COUNT(DISTINCT user_id) FROM orders")
   - execute_query("SELECT ... orphan check ...")
5. Tạo ER diagram: generate_er_diagram.py
6. Tạo report: write_file analysis-report.md
```

## Complete Workflow Example (vp_prod_ops_front_office)

### Step 1: Extract All FK Columns
```sql
SELECT table, name, type
FROM system.columns
WHERE database = 'vp_prod_ops_front_office'
AND (name LIKE '%Id' OR name LIKE '%_id')
AND name != 'Id'
ORDER BY table, name
```

### Step 2: Get Table Statistics
```sql
SELECT name, total_rows
FROM system.tables
WHERE database = 'vp_prod_ops_front_office'
ORDER BY total_rows DESC
```

### Step 3: Map Relationships
- Use target inference pattern (see Advanced Techniques)
- Group by target table to find most-referenced entities
- Result: 155 FK columns → 149 mapped relationships

### Step 4: Validate Key Relationships
```python
# Sample-based validation for large tables
key_checks = [
    ('CheckIn', 'RoomAssignmentId', 'RoomAssignment'),
    ('ReservationPayment', 'ReservationId', 'Reservation'),
    ('RoomAssignment', 'RoomId', 'Room'),
    ('Staying', 'ProfileId', 'PmsProfile'),
]

for src, col, tgt in key_checks:
    # NULL rate
    null_result = execute(f'SELECT COUNT(*), COUNT({col}) FROM {src}')
    
    # Sample integrity (1000 rows)
    sample = execute(f'''
        SELECT COUNT(*), COUNT(t.Id) FROM (
            SELECT DISTINCT {col} FROM {src}
            WHERE {col} IS NOT NULL ORDER BY rand() LIMIT 1000
        ) s LEFT JOIN {tgt} t ON s.{col} = t.Id
    ''')
```

### Step 5: Generate Outputs
- **Markdown report**: comprehensive-relationship-report.md
- **ER diagram (full)**: er_diagram_full.png (25 tables, 133 edges)
- **ER diagram (core)**: er_diagram_core.png (10 tables, recommended)
- **JSON data**: full_map.json (machine-readable)

### Step 6: Key Findings Template
```markdown
## Most Referenced Tables
| Table | Rows | FK References | Source Tables |
|-------|------|---------------|---------------|
| PmsProfile | 24M | 55 FKs | 24 tables |
| Room | 50K | 55 FKs | 24 tables |
| Reservation | 5.6M | 15 FKs | 13 tables |

## Referential Integrity
| Relationship | NULL Rate | Integrity | Status |
|--------------|-----------|-----------|--------|
| RoomAssignment → Room | 0.0% | 100% | ✅ |
| CheckIn → RoomAssignment | 0.0% | 100% | ✅ |
| Staying → PmsProfile | 0.0% | 100% | ✅ |
```

## Project Structure Template

```
~/.hermes/db-analysis/
├── docs/                    # Tài liệu markdown schema từng bảng
│   ├── table_name.md
│   └── ...
├── samples/                 # Sample CSV data (nếu có)
│   ├── table_name_sample.csv
│   └── ...
├── scripts/
│   ├── .env                 # Credentials (KHÔNG commit vào git)
│   ├── bytehouse_query.py   # Query executor
│   ├── test_connection.py   # Connection test
│   └── generate_er_diagram.py
└── output/                  # Generated reports & diagrams
    ├── er_diagram.png
    └── analysis-report.md
```

## Connection Troubleshooting

| Symptom | Cause | Solution |
|---------|-------|----------|
| SHOW TABLES returns 0 | Missing database parameter | Add `database=xxx` to Client() |
| API key unauthorized | Password expired/invalid | Get new API key from admin console |
| Connection timeout | Wrong host/port | Verify ByteHouse connection string |
| SSL error | secure=False on cloud | Set `secure=True, verify=False` |
