#!/usr/bin/env python3
"""
ByteHouse SQL Query Executor

Execute SQL queries against ByteHouse database and return results.
Used for validating table relationships by running JOIN queries.

Usage:
    python3 bytehouse_query.py "SELECT * FROM table LIMIT 10"
    python3 bytehouse_query.py --query "SELECT a.*, b.name FROM t1 a JOIN t2 b ON a.id = b.t1_id" --limit 2000
    python3 bytehouse_query.py --file query.sql --limit 2000

Output:
    - CSV format to stdout
    - Optional: Save to file with --output flag

Default:
    - Limit: 2000 rows
    - Output path: output/bytehouse-relationship/<database_name>/
"""

import argparse
import sys
import os
from pathlib import Path
from clickhouse_driver import Client
from datetime import datetime
import csv
import io

# Load environment variables from .env file
def load_env():
    """Load ByteHouse config from .env file."""
    # Find .env file - priority order:
    # 1. Same directory as script (script/common/.env)
    # 2. Team workspace root
    # 3. Current working directory
    # 4. User home ~/.goclaw/.env
    
    script_dir = Path(__file__).parent
    env_paths = [
        script_dir / '.env',  # script/common/.env
        script_dir.parent.parent.parent / '.env',  # team workspace root
        Path.cwd() / '.env',  # current directory
        Path.home() / '.goclaw' / '.env',  # user home
    ]
    
    config = {
        'host': 'localhost',
        'port': 9000,
        'database': 'default',
        'user': 'default',
        'password': '',
        'secure': 'false',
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

# ByteHouse connection config (loaded from .env)
BYTEHOUSE_CONFIG = load_env()


def execute_query(query: str, limit: int = None) -> dict:
    """
    Execute SQL query against ByteHouse.
    
    Args:
        query: SQL query string
        limit: Optional limit to apply to query
        
    Returns:
        dict with columns, rows, row_count, execution_time
    """
    client = None
    try:
        # Connect to ByteHouse
        # Handle secure connection if BYTEHOUSE_SECURE=true
        if BYTEHOUSE_CONFIG.get('secure', False):
            client = Client(
                host=BYTEHOUSE_CONFIG['host'],
                port=BYTEHOUSE_CONFIG['port'],
                user=BYTEHOUSE_CONFIG['user'],
                password=BYTEHOUSE_CONFIG['password'],
                secure=True,
                verify=False,  # Skip SSL certificate verification for internal use
            )
        else:
            client = Client(**BYTEHOUSE_CONFIG)
        
        # Apply limit if specified and not already in query
        if limit and 'LIMIT' not in query.upper():
            query = f"{query.rstrip(';')} LIMIT {limit}"
        
        # Execute query
        start_time = datetime.now()
        result = client.execute(query, with_column_types=True)
        end_time = datetime.now()
        
        # Parse result
        rows = result[0]
        column_types = result[1]
        columns = [col[0] for col in column_types]
        
        execution_time = (end_time - start_time).total_seconds()
        
        return {
            'success': True,
            'columns': columns,
            'rows': rows,
            'row_count': len(rows),
            'execution_time': execution_time,
            'query': query,
            'error': None
        }
        
    except Exception as e:
        return {
            'success': False,
            'columns': [],
            'rows': [],
            'row_count': 0,
            'execution_time': 0,
            'query': query,
            'error': str(e)
        }
    
    finally:
        if client:
            client.disconnect()


def save_to_csv(data: dict, output_path: str):
    """Save query results to CSV file."""
    # Ensure directory exists
    output_dir = os.path.dirname(output_path)
    if output_dir and not os.path.exists(output_dir):
        os.makedirs(output_dir, exist_ok=True)
    
    with open(output_path, 'w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f, quoting=csv.QUOTE_ALL, escapechar='\\')
        
        # Write header
        writer.writerow(data['columns'])
        
        # Write rows
        for row in data['rows']:
            # Handle None values and convert to string
            cleaned_row = [str(val) if val is not None else '' for val in row]
            writer.writerow(cleaned_row)


def format_output(data: dict, output_format: str = 'table') -> str:
    """Format query results for display."""
    if not data['success']:
        return f"❌ Query Error: {data['error']}"
    
    if output_format == 'csv':
        # CSV format
        output = io.StringIO()
        writer = csv.writer(output)
        writer.writerow(data['columns'])
        for row in data['rows']:
            cleaned_row = [str(val) if val is not None else '' for val in row]
            writer.writerow(cleaned_row)
        return output.getvalue()
    
    else:
        # Table format (default)
        lines = []
        
        # Header
        lines.append(" | ".join(f"{col:20}" for col in data['columns']))
        lines.append("-" * (21 * len(data['columns'])))
        
        # Rows (first 20 for display)
        display_rows = data['rows'][:20]
        for row in display_rows:
            cleaned_row = [str(val)[:20] if val is not None else 'NULL' for val in row]
            lines.append(" | ".join(f"{val:20}" for val in cleaned_row))
        
        # Summary
        if len(data['rows']) > 20:
            lines.append(f"... and {len(data['rows']) - 20} more rows")
        
        lines.append("")
        lines.append(f"Total rows: {data['row_count']}")
        lines.append(f"Execution time: {data['execution_time']:.3f}s")
        
        return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(
        description='Execute SQL queries against ByteHouse database'
    )
    
    parser.add_argument(
        'query',
        nargs='?',
        help='SQL query to execute'
    )
    
    parser.add_argument(
        '--query', '-q',
        dest='query_opt',
        help='SQL query (alternative to positional argument)'
    )
    
    parser.add_argument(
        '--file', '-f',
        help='Read SQL query from file'
    )
    
    parser.add_argument(
        '--limit', '-l',
        type=int,
        default=2000,
        help='Limit number of rows (default: 2000)'
    )
    
    parser.add_argument(
        '--output', '-o',
        help='Save results to CSV file'
    )
    
    parser.add_argument(
        '--database', '-d',
        help='Database name for default output path'
    )
    
    parser.add_argument(
        '--format',
        choices=['table', 'csv'],
        default='table',
        help='Output format (default: table)'
    )
    
    parser.add_argument(
        '--quiet',
        action='store_true',
        help='Only output data, no summary info'
    )
    
    args = parser.parse_args()
    
    # Get query from argument or file
    query = args.query or args.query_opt
    
    if args.file:
        with open(args.file, 'r') as f:
            query = f.read().strip()
    
    if not query:
        parser.print_help()
        print("\nError: Must provide query via argument, --query, or --file")
        sys.exit(1)
    
    # Execute query
    result = execute_query(query, limit=args.limit)
    
    # Handle error
    if not result['success']:
        print(f"❌ Query failed: {result['error']}", file=sys.stderr)
        sys.exit(1)
    
    # Output results
    if args.output:
        # Save to specified file
        save_to_csv(result, args.output)
        if not args.quiet:
            print(f"✅ Saved {result['row_count']} rows to {args.output}")
            print(f"Execution time: {result['execution_time']:.3f}s")
    
    elif args.database:
        # Save to default path: output/bytehouse-relationship/<database_name>/
        default_dir = f"output/bytehouse-relationship/{args.database}"
        os.makedirs(default_dir, exist_ok=True)
        
        # Generate filename from query
        filename = f"validation_{datetime.now().strftime('%Y%m%d_%H%M%S')}.csv"
        output_path = os.path.join(default_dir, filename)
        
        save_to_csv(result, output_path)
        if not args.quiet:
            print(f"✅ Saved {result['row_count']} rows to {output_path}")
            print(f"Execution time: {result['execution_time']:.3f}s")
    
    else:
        # Display results
        output = format_output(result, args.format)
        print(output)


if __name__ == '__main__':
    main()
