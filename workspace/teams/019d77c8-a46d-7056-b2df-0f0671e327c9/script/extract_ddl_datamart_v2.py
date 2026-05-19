#!/usr/bin/env python3
"""
Extract DDL for all Tables and Views in datamart_v2 database
Uses clickhouse_driver (same as bytehouse_query.py)

Usage:
    python3 script/extract_ddl_datamart_v2.py

Output:
    output/bytehouse-doc/datamart_v2/
    ├── INDEX.md              # Danh sách tổng hợp
    ├── tables/
    │   ├── table1.md
    │   └── ...
    └── views/
        ├── view1.md
        └── ...
"""

import sys
import os
from pathlib import Path
from datetime import datetime
import re
from clickhouse_driver import Client

# Load environment variables from .env file (same as bytehouse_query.py)
def load_env():
    """Load ByteHouse config from .env file."""
    script_dir = Path(__file__).parent
    env_paths = [
        script_dir / 'common' / '.env',  # script/common/.env
        script_dir.parent / '.env',  # team workspace root
        Path.cwd() / '.env',  # current directory
        Path.home() / '.goclaw' / '.env',  # user home
    ]
    
    config = {
        'host': 'localhost',
        'port': 9000,
        'database': 'default',
        'user': 'default',
        'password': '',
        'secure': False,
    }
    
    env_file = None
    for p in env_paths:
        if p.exists():
            env_file = p
            break
    
    if env_file and env_file.exists():
        with open(env_file, 'r') as f:
            for line in f:
                line = line.strip()
                if line and not line.startswith('#') and '=' in line:
                    key, value = line.split('=', 1)
                    key = key.strip()
                    value = value.strip()
                    
                    if key == 'BYTEHOUSE_HOST':
                        config['host'] = value
                    elif key == 'BYTEHOUSE_PORT':
                        config['port'] = int(value)
                    elif key == 'BYTEHOUSE_USER':
                        config['user'] = value
                    elif key == 'BYTEHOUSE_PASSWORD':
                        config['password'] = value
                    elif key == 'BYTEHOUSE_DATABASE':
                        config['database'] = value
                    elif key == 'BYTEHOUSE_SECURE':
                        config['secure'] = value.lower() == 'true'
    
    return config

BYTEHOUSE_CONFIG = load_env()

def get_bytehouse_config():
    """Get Bytehouse connection config from loaded env."""
    return BYTEHOUSE_CONFIG

def get_client(database='datamart_v2'):
    """Create ByteHouse client connection using clickhouse_driver."""
    config = get_bytehouse_config()
    return Client(
        host=config["host"],
        port=config["port"],
        user=config["user"],
        password=config["password"],
        database=database,
        secure=config.get("secure", False),
        verify=False,
    )

def list_tables_and_views(client):
    """List all tables and views in datamart_v2 from system.tables."""
    query = """
    SELECT 
        name,
        engine,
        metadata_modification_time,
        total_rows,
        total_bytes
    FROM system.tables 
    WHERE database = 'datamart_v2'
    ORDER BY name
    """
    result = client.execute(query)
    
    tables = []
    views = []
    
    for row in result:
        name, engine, metadata_mod_time, total_rows, total_bytes = row
        # Classify by engine type
        if 'View' in engine or 'MaterializedView' in engine:
            views.append(row)
        else:
            tables.append(row)
    
    return tables, views

def get_ddl(client, table_name, database='datamart_v2'):
    """Get CREATE statement for table or view."""
    # Determine if it's a view based on name prefix
    is_view = table_name.startswith('v_')
    object_type = 'VIEW' if is_view else 'TABLE'
    
    try:
        query = f"SHOW CREATE {object_type} {database}.{table_name}"
        result = client.execute(query)
        if result and len(result) > 0:
            return result[0][0]
    except Exception as e:
        # Table might not exist or permission issue
        print(f"      ⚠️  Warning: {e}")
        return None
    return None

def count_columns(ddl):
    """Count columns in DDL statement."""
    # Extract content between first ( and last )
    match = re.search(r'\((.*?)\)\s*(?:ENGINE|TO|AS|ORDER BY|SETTINGS)', ddl, re.DOTALL | re.IGNORECASE)
    if match:
        columns_str = match.group(1)
        # Split by comma but not inside nested parentheses
        depth = 0
        columns = []
        current = ""
        for char in columns_str:
            if char == '(':
                depth += 1
            elif char == ')':
                depth -= 1
            elif char == ',' and depth == 0:
                columns.append(current.strip())
                current = ""
                continue
            current += char
        if current.strip():
            columns.append(current.strip())
        return len(columns)
    return 0

def save_ddl_file(filepath, table_name, ddl, engine, column_count, created_time, is_view=False):
    """Save DDL to markdown file."""
    created_str = created_time.strftime('%Y-%m-%d %H:%M:%S') if created_time else 'N/A'
    
    content = f"""# {'View' if is_view else 'Table'}: {table_name}

## DDL

```sql
{ddl}
```

## Metadata

- **Engine:** {engine}
- **Columns:** {column_count}
- **Created:** {created_str}
- **Extracted:** {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}
"""
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

def create_index_file(output_dir, tables, views):
    """Create INDEX.md with summary of all objects."""
    content = f"""# Database: datamart_v2

## Overview

- **Database:** datamart_v2
- **Type:** Data Mart (Aggregated data for reporting/analytics)
- **Extracted:** {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}
- **Total Tables:** {len(tables)}
- **Total Views:** {len(views)}
- **Total Objects:** {len(tables) + len(views)}

---

## Tables ({len(tables)})

| # | Table Name | Engine | Columns | Rows | Size (bytes) | Created |
|---|------------|--------|---------|------|--------------|---------|
"""
    
    for i, (name, engine, created, rows, bytes_) in enumerate(tables, 1):
        rows_str = f"{rows:,}" if rows else '0'
        bytes_str = f"{bytes_:,}" if bytes_ else '0'
        created_str = created.strftime('%Y-%m-%d') if created else 'N/A'
        content += f"| {i} | {name} | {engine} | - | {rows_str} | {bytes_str} | {created_str} |\n"
    
    content += f"""
---

## Views ({len(views)})

| # | View Name | Engine | Created |
|---|-----------|--------|---------|
"""
    
    for i, (name, engine, created, _, _) in enumerate(views, 1):
        created_str = created.strftime('%Y-%m-%d') if created else 'N/A'
        content += f"| {i} | {name} | {engine} | {created_str} |\n"
    
    content += f"""
---

## Folder Structure

```
output/bytehouse-doc/datamart_v2/
├── INDEX.md              # This file - Danh sách tổng hợp
├── tables/               # {len(tables)} table DDL files
│   └── *.md
└── views/                # {len(views)} view DDL files
    └── *.md
```

---

## Notes

- DDL extracted from Bytehouse system tables
- Format: Markdown with SQL code blocks
- Metadata includes: Engine, Column count, Creation time
- Views identified by 'v_' prefix or View engine type
"""
    
    index_path = os.path.join(output_dir, 'INDEX.md')
    with open(index_path, 'w', encoding='utf-8') as f:
        f.write(content)
    
    return index_path

def main():
    print("🔍 Connecting to Bytehouse...")
    client = get_client('datamart_v2')
    
    output_base = "output/bytehouse-doc/datamart_v2"
    tables_dir = os.path.join(output_base, 'tables')
    views_dir = os.path.join(output_base, 'views')
    
    os.makedirs(tables_dir, exist_ok=True)
    os.makedirs(views_dir, exist_ok=True)
    
    print("📋 Listing tables and views from system.tables...")
    tables, views = list_tables_and_views(client)
    print(f"   Found {len(tables)} tables")
    print(f"   Found {len(views)} views")
    
    # Extract DDL for tables
    print(f"\n📝 Extracting DDL for {len(tables)} tables...")
    for i, (name, engine, created, rows, bytes_) in enumerate(tables, 1):
        print(f"   [{i}/{len(tables)}] {name}...")
        ddl = get_ddl(client, name)
        if ddl:
            col_count = count_columns(ddl)
            filepath = os.path.join(tables_dir, f"{name}.md")
            save_ddl_file(filepath, name, ddl, engine, col_count, created, is_view=False)
        else:
            print(f"      ⚠️  Warning: Could not get DDL for {name}")
    
    # Extract DDL for views
    print(f"\n📝 Extracting DDL for {len(views)} views...")
    for i, (name, engine, created, _, _) in enumerate(views, 1):
        print(f"   [{i}/{len(views)}] {name}...")
        ddl = get_ddl(client, name)
        if ddl:
            col_count = count_columns(ddl)
            filepath = os.path.join(views_dir, f"{name}.md")
            save_ddl_file(filepath, name, ddl, engine, col_count, created, is_view=True)
        else:
            print(f"      ⚠️  Warning: Could not get DDL for {name}")
    
    # Create index file
    print("\n📄 Creating INDEX.md...")
    index_path = create_index_file(output_base, tables, views)
    
    client.disconnect()
    
    print(f"\n✅ COMPLETE!")
    print(f"   Tables: {len(tables)} files in {tables_dir}/")
    print(f"   Views: {len(views)} files in {views_dir}/")
    print(f"   Index: {index_path}")

if __name__ == '__main__':
    main()
