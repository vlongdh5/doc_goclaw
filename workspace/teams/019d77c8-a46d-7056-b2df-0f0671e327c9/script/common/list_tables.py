#!/usr/bin/env python3
"""
List all tables in a Bytehouse database.

Usage:
    python3 script/common/list_tables.py <database_name>

Example:
    python3 script/common/list_tables.py vp_prod_ops_activity_log

Output:
    - Prints table names to stdout (one table per line)
"""

import sys
import os
from dotenv import load_dotenv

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
    # Load .env file
    load_dotenv()
    config = get_bytehouse_config()
    
    try:
        client = Client(
            host=config["host"],
            port=config["port"],
            user=config["user"],
            password=config["password"],
            database=database_name,
            secure=True,
            verify=False,
        )
        
        result = client.execute(f"SHOW TABLES FROM {database_name}")
        tables = [row[0] for row in result]
        
        return tables
        
    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        return None


def main():
    """Main entry point."""
    if len(sys.argv) < 2:
        print("Usage: python3 script/common/list_tables.py <database_name>")
        print("Example: python3 script/common/list_tables.py vp_prod_ops_activity_log")
        sys.exit(1)
    
    database_name = sys.argv[1]
    
    # List tables
    tables = list_tables(database_name)
    
    if tables is None:
        print(f"Failed to list tables from database: {database_name}")
        sys.exit(1)
    
    if len(tables) == 0:
        print(f"No tables found in database: {database_name}")
        sys.exit(0)
    
    # Print table names (one per line) - ONLY stdout, no file
    for table in tables:
        print(table)


if __name__ == "__main__":
    main()
