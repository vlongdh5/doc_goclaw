#!/usr/bin/env python3
"""
List all tables in a Bytehouse database.

Usage:
    python3 script/common/list_tables.py <database_name>

Example:
    python3 script/common/list_tables.py vp_prod_ops_activity_log

Output:
    - Prints table list to console
    - Saves to /tmp/<database_name>_tables.txt
"""

import sys
import os
from datetime import datetime

try:
    from bytehouse_driver import Client
except ImportError:
    print("Error: bytehouse_driver not installed. Run: pip install bytehouse-driver")
    sys.exit(1)


def get_bytehouse_config():
    """Get Bytehouse connection config from environment or defaults."""
    return {
        "host": os.getenv("BYTEHOUSE_HOST", "localhost"),
        "port": int(os.getenv("BYTEHOUSE_PORT", "9000")),
        "user": os.getenv("BYTEHOUSE_USER", "default"),
        "password": os.getenv("BYTEHOUSE_PASSWORD", ""),
    }


def list_tables(database_name):
    """
    Connect to Bytehouse and list all tables in the specified database.
    
    Args:
        database_name: Name of the database to query
        
    Returns:
        List of table names, or None if error
    """
    config = get_bytehouse_config()
    
    try:
        # Connect to Bytehouse
        print(f"🔌 Connecting to Bytehouse ({config['host']}:{config['port']})...")
        client = Client(
            host=config["host"],
            port=config["port"],
            user=config["user"],
            password=config["password"],
            database=database_name,
        )
        
        # Execute SHOW TABLES
        print(f"📋 Querying tables in database: {database_name}")
        result = client.execute(f"SHOW TABLES FROM {database_name}")
        
        # Extract table names
        tables = [row[0] for row in result]
        
        return tables
        
    except Exception as e:
        print(f"❌ Error: {e}")
        return None


def save_tables_to_file(database_name, tables):
    """
    Save table list to a text file.
    
    Args:
        database_name: Name of the database
        tables: List of table names
    """
    output_file = f"/tmp/{database_name}_tables.txt"
    
    try:
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(f"# Tables in database: {database_name}\n")
            f.write(f"# Generated: {datetime.now().isoformat()}\n")
            f.write(f"# Total: {len(tables)} tables\n")
            f.write("#\n")
            for table in tables:
                f.write(f"{table}\n")
        
        print(f"💾 Saved to: {output_file}")
        return output_file
        
    except Exception as e:
        print(f"❌ Error saving file: {e}")
        return None


def print_summary(database_name, tables):
    """Print a formatted summary of tables."""
    print("\n" + "=" * 60)
    print(f"📊 DATABASE: {database_name}")
    print(f"📈 TOTAL TABLES: {len(tables)}")
    print("=" * 60)
    
    # Categorize tables by naming pattern
    categories = {
        "Core": [],
        "Config": [],
        "Audit": [],
        "Log": [],
        "Mapping": [],
        "Other": [],
    }
    
    for table in tables:
        table_upper = table.upper()
        if any(kw in table_upper for kw in ["ORDER", "PAYMENT", "PRODUCT", "CUSTOMER", "RESERVATION"]):
            categories["Core"].append(table)
        elif any(kw in table_upper for kw in ["CONFIG", "SETTING", "PARAM", "TYPE"]):
            categories["Config"].append(table)
        elif any(kw in table_upper for kw in ["AUDIT", "LOG", "ACTIVITY", "HISTORY"]):
            categories["Audit"].append(table)
        elif any(kw in table_upper for kw in ["LOG", "EVENT", "TRACK"]):
            categories["Log"].append(table)
        elif any(kw in table_upper for kw in ["MAP", "LINK", "RELATION", "OUTLET"]):
            categories["Mapping"].append(table)
        else:
            categories["Other"].append(table)
    
    # Print categorized list
    for category, table_list in categories.items():
        if table_list:
            print(f"\n📁 {category} ({len(table_list)} tables):")
            for table in sorted(table_list):
                print(f"   - {table}")
    
    print("\n" + "=" * 60)


def generate_table_list_md(database_name, tables, output_dir=None):
    """
    Generate TABLE_LIST.md file with metadata.
    
    Args:
        database_name: Name of the database
        tables: List of table names
        output_dir: Directory to save the file (default: same directory as script)
    """
    # Auto-detect priority based on table name patterns
    table_priorities = []
    for i, table in enumerate(tables, 1):
        table_upper = table.upper()
        if any(kw in table_upper for kw in ["ORDER", "PAYMENT", "PRODUCT", "CUSTOMER"]):
            priority = 1
            category = "Core"
        elif any(kw in table_upper for kw in ["AUDIT", "LOG", "ACTIVITY"]):
            priority = 1
            category = "Audit"
        elif any(kw in table_upper for kw in ["CONFIG", "SETTING", "TYPE"]):
            priority = 3
            category = "Config"
        elif any(kw in table_upper for kw in ["MAP", "LINK", "RELATION"]):
            priority = 2
            category = "Mapping"
        else:
            priority = 2
            category = "Other"
        
        table_priorities.append({
            "#": i,
            "Table": table,
            "Priority": priority,
            "Category": category,
        })
    
    # Generate markdown content
    md_content = f"""# Danh Sách Tables: {database_name}

**Generated:** {datetime.now().isoformat()}  
**Total Tables:** {len(tables)}

---

## 📊 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| **Database** | `{database_name}` |
| **Tổng số tables** | {len(tables)} |
| **Core Tables** | {sum(1 for t in table_priorities if t['Category'] == 'Core')} |
| **Audit Tables** | {sum(1 for t in table_priorities if t['Category'] == 'Audit')} |
| **Config Tables** | {sum(1 for t in table_priorities if t['Category'] == 'Config')} |

---

## 📋 Chi Tiết Tables

| # | Table Name | Priority | Category | CSV Status | Doc Status |
|---|------------|----------|----------|------------|------------|
"""
    
    for tp in table_priorities:
        md_content += f"| {tp['#']} | {tp['Table']} | {tp['Priority']} | {tp['Category']} | ⏳ Pending | ⏳ Pending |\n"
    
    md_content += f"""
---

## 📝 Ghi Chú

- **Priority 1:** Core tables - ưu tiên document đầu tiên
- **Priority 2:** Secondary tables - document sau
- **Priority 3:** Config/Supporting tables - document cuối cùng

---

*Generated by list_tables.py script*
"""
    
    # Determine output path
    if output_dir:
        output_path = os.path.join(output_dir, "TABLE_LIST.md")
    else:
        output_path = f"/tmp/{database_name}_TABLE_LIST.md"
    
    try:
        with open(output_path, 'w', encoding='utf-8') as f:
            f.write(md_content)
        print(f"📄 Generated TABLE_LIST.md: {output_path}")
        return output_path
    except Exception as e:
        print(f"❌ Error generating TABLE_LIST.md: {e}")
        return None


def main():
    """Main entry point."""
    # Parse arguments
    if len(sys.argv) < 2:
        print("❌ Usage: python3 script/common/list_tables.py <database_name>")
        print("\nExample:")
        print("  python3 script/common/list_tables.py vp_prod_ops_activity_log")
        sys.exit(1)
    
    database_name = sys.argv[1]
    
    print("=" * 60)
    print("🔍 BYTEHOUSE TABLE LISTER")
    print("=" * 60)
    
    # List tables
    tables = list_tables(database_name)
    
    if tables is None:
        print(f"\n❌ Failed to list tables from database: {database_name}")
        print("Check:")
        print("  1. Database name is correct")
        print("  2. Bytehouse server is running")
        print("  3. Connection config (BYTEHOUSE_HOST, BYTEHOUSE_PORT, etc.)")
        sys.exit(1)
    
    if len(tables) == 0:
        print(f"\n⚠️  No tables found in database: {database_name}")
        sys.exit(0)
    
    # Print summary
    print_summary(database_name, tables)
    
    # Save to file
    save_tables_to_file(database_name, tables)
    
    # Generate TABLE_LIST.md
    generate_table_list_md(database_name, tables)
    
    print("\n✅ Done!")
    print(f"\nNext steps:")
    print(f"  1. Review /tmp/{database_name}_tables.txt")
    print(f"  2. Check /tmp/{database_name}_TABLE_LIST.md")
    print(f"  3. Run bytehouse_describe.py for each table")


if __name__ == "__main__":
    main()
