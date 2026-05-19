#!/usr/bin/env python3
"""
ByteHouse SQL Query Executor

Execute SQL queries against ByteHouse database and return results.
Used for validating table relationships by running JOIN queries.

Usage:
    python3 bytehouse_query.py "SELECT * FROM table LIMIT 10"
    python3 bytehouse_query.py --query "SELECT a.*, b.name FROM t1 a JOIN t2 b ON a.id = b.t1_id" --limit 1000
    python3 bytehouse_query.py --file query.sql --limit 1000

Output:
    - CSV format to stdout
    - Optional: Save to file with --output flag
"""

import argparse
import sys
import os
from dotenv import load_dotenv
from bytehouse_driver import Client
from datetime import datetime
import csv
import io

# Load credentials from .env
load_dotenv()

# ByteHouse connection config
BYTEHOUSE_CONFIG = {
    'host': os.getenv('BYTEHOUSE_HOST'),
    'port': int(os.getenv('BYTEHOUSE_PORT', '9000')),
    'database': os.getenv('BYTEHOUSE_DATABASE', 'default'),
    'user': os.getenv('BYTEHOUSE_USER'),
    'password': os.getenv('BYTEHOUSE_PASSWORD', ''),
    'secure': True,
    'verify': False,
}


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
    with open(output_path, 'w', newline='', encoding='utf-8') as f:
        writer = csv.writer(f)
        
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
        default=1000,
        help='Limit number of rows (default: 1000)'
    )
    
    parser.add_argument(
        '--output', '-o',
        help='Save results to CSV file'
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
    result = execute_query(query, limit=args.limit if not args.file else None)
    
    # Handle error
    if not result['success']:
        print(f"❌ Query failed: {result['error']}", file=sys.stderr)
        sys.exit(1)
    
    # Output results
    if args.output:
        # Save to file
        save_to_csv(result, args.output)
        if not args.quiet:
            print(f"✅ Saved {result['row_count']} rows to {args.output}")
            print(f"Execution time: {result['execution_time']:.3f}s")
    else:
        # Display results
        output = format_output(result, args.format)
        print(output)


if __name__ == '__main__':
    main()
