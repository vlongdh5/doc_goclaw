#!/usr/bin/env python3
"""
Batch validation script for NOT_VALIDATED relationships in ALL_DATABASES_RELATIONSHIP_MATRIX.csv.
Handles binToString conversion for PropertyId columns in vp_prod_pms_fnb and vp_prod_res_booking.
"""

import csv
import sys
import os
import re
import subprocess

CSV_PATH = "output/db-analyzer/ALL_DATABASES_RELATIONSHIP_MATRIX.csv"
BYTEHOUSE_SCRIPT = "script/common/bytehouse_query.py"
RESULTS_LOG = "output/db-analyzer/validation_results.log"

def build_query(row):
    """Build the orphan count query, handling binToString notes."""
    note = row.get('note', '').strip()
    
    # Check if note contains binToString instruction
    if 'binToString' in note.lower():
        db_src = row['Database']
        src_table = row['SourceTable']
        tgt_table = row['TargetTable']
        src_col = row['SourceColumn']
        tgt_col_actual = row['TargetColumn']
        
        query = (
            f"SELECT count(*) AS orphan_count "
            f"FROM {db_src}.{src_table} s "
            f"LEFT JOIN {tgt_table} t "
            f"ON binToString(s.{src_col}) = t.{tgt_col_actual} "
            f"WHERE t.{tgt_col_actual} IS NULL AND s.{src_col} IS NOT NULL"
        )
        return query
    
    # For non-binToString rows, use the SQLValidation as-is
    sql = row.get('SQLValidation', '').strip()
    if sql:
        # Clean up: remove any trailing comments
        sql = sql.split('--')[0].strip().rstrip(';')
        return sql
    
    # Fallback: build from scratch
    db_src = row['Database']
    src_table = row['SourceTable']
    tgt_table = row['TargetTable']
    src_col = row['SourceColumn']
    tgt_col = row['TargetColumn']
    
    query = (
        f"SELECT count(*) AS orphan_count "
        f"FROM {db_src}.{src_table} s "
        f"LEFT JOIN {tgt_table} t "
        f"ON s.{src_col} = t.{tgt_col} "
        f"WHERE t.{tgt_col} IS NULL AND s.{src_col} IS NOT NULL"
    )
    return query


def parse_table_output(output):
    """Parse the table-format output from bytehouse_query.py to extract the count value."""
    lines = output.strip().split('\n')
    if not lines:
        return None, "Empty output"
    
    # Skip header lines, find the separator line
    sep_idx = -1
    for i, line in enumerate(lines):
        if line.strip().startswith('---'):
            sep_idx = i
            break
    
    if sep_idx < 0 or sep_idx + 1 >= len(lines):
        # Try to parse first line as data
        data_line = lines[0].strip()
    else:
        data_line = lines[sep_idx + 1].strip()
    
    # Remove "Total rows:" and "Execution time:" lines
    if 'Total rows:' in data_line or 'Execution time:' in data_line:
        # Look for actual data before summary
        for i in range(sep_idx + 1, len(lines)):
            line = lines[i].strip()
            if line and 'Total rows:' not in line and 'Execution time:' not in line:
                data_line = line
                break
    
    # Extract number from the data line
    # Table format: "value                 "
    match = re.search(r'(\d+)', data_line)
    if match:
        return int(match.group(1)), None
    
    return None, f"Cannot parse: {data_line[:100]}"


def run_query(query, timeout=120):
    """Run a query via bytehouse_query.py and return the count."""
    try:
        result = subprocess.run(
            ['python3', BYTEHOUSE_SCRIPT, '--quiet', '--query', query],
            capture_output=True,
            text=True,
            timeout=timeout
        )
        
        if result.returncode != 0:
            error_msg = result.stderr.strip()[:300]
            return None, f"ERROR: {error_msg}"
        
        output = result.stdout.strip()
        if not output:
            return None, "ERROR: Empty response"
        
        count, error = parse_table_output(output)
        if error:
            return None, f"ERROR: {error}"
        
        return count, None
        
    except subprocess.TimeoutExpired:
        return None, "ERROR: Timeout"
    except Exception as e:
        return None, f"ERROR: {str(e)[:200]}"


def main():
    # Read CSV
    with open(CSV_PATH, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        fieldnames = reader.fieldnames
        rows = list(reader)
    
    # Filter NOT_VALIDATED
    nv_indices = []
    for i, row in enumerate(rows):
        if row.get('Status', '').strip() == 'NOT_VALIDATED':
            nv_indices.append(i)
    
    print(f"Total rows: {len(rows)}")
    print(f"NOT_VALIDATED rows: {len(nv_indices)}")
    
    if not nv_indices:
        print("No NOT_VALIDATED rows found.")
        return
    
    # Validate each
    results = []
    log_lines = []
    
    for idx_pos, row_idx in enumerate(nv_indices):
        row = rows[row_idx]
        db = row['Database']
        src = row['SourceTable']
        src_col = row['SourceColumn']
        tgt = row['TargetTable']
        tgt_col = row['TargetColumn']
        
        query = build_query(row)
        
        # Run query
        count, error = run_query(query)
        
        if error:
            status = error
            results.append(('ERROR', error))
        elif count == 0:
            status = 'VALID'
            results.append(('VALID', 0))
        else:
            status = f'FAIL ({count} orphans)'
            results.append(('FAIL', count))
        
        # Update row
        rows[row_idx]['Status'] = status
        
        # Log
        log_line = f"[{idx_pos+1}/{len(nv_indices)}] {db}: {src}.{src_col} -> {tgt}.{tgt_col} => {status}"
        print(log_line)
        log_lines.append(log_line)
    
    # Write updated CSV
    with open(CSV_PATH, 'w', encoding='utf-8', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)
    
    # Write log
    with open(RESULTS_LOG, 'w', encoding='utf-8') as f:
        f.write('\n'.join(log_lines))
    
    # Summary
    valid_count = sum(1 for s, _ in results if s == 'VALID')
    fail_count = sum(1 for s, _ in results if s == 'FAIL')
    error_count = sum(1 for s, _ in results if s == 'ERROR')
    
    print(f"\n=== SUMMARY ===")
    print(f"VALID: {valid_count}")
    print(f"FAIL: {fail_count}")
    print(f"ERROR: {error_count}")
    print(f"Total: {len(results)}")
    print(f"\nCSV updated: {CSV_PATH}")
    print(f"Log saved: {RESULTS_LOG}")


if __name__ == '__main__':
    main()
