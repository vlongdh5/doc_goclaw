#!/usr/bin/env python3
"""
Generate ER Diagram DOT file from relationship data
Usage: python generate_er_diagram.py --output er_diagram.dot
"""
import json
import argparse
from pathlib import Path

def generate_full_diagram(data, output_path):
    """Generate full ER diagram with all tables."""
    table_stats = data['table_stats']
    relationships = data['relationships']
    
    # Core tables to highlight
    CORE_TABLES = ['PmsProfile', 'Reservation', 'Room', 'RoomAssignment', 'CheckIn', 'Staying', 'Cancellation']
    SNAPSHOT_TABLES = ['ReservationSnapshot', 'StayingSnapshot']
    CONFIG_TABLES = ['AlertConfig', 'BlockReasonConfig', 'CancellationConfig', 'MoveRoomReason', 'PaymentMethodConfig', 'PurposeOfStay', 'ReservationOrigin']
    
    dot = '''digraph ERDiagram {
    rankdir=TB;
    bgcolor="white";
    fontname="Helvetica";
    label="Database: vp_prod_ops_front_office\\nByteHouse/ClickHouse - 25 Tables, 130M+ Records";
    labelloc=t;
    fontsize=16;
    
    node [shape=record, fontname="Helvetica", fontsize=10, style=filled];
    edge [fontname="Helvetica", fontsize=8, color="#666666"];
    
'''
    
    def get_color(table):
        if table in CORE_TABLES:
            return '#cce5ff'
        elif table in SNAPSHOT_TABLES:
            return '#fff3cd'
        elif table in CONFIG_TABLES:
            return '#e9ecef'
        else:
            return '#ffffff'
    
    # Create nodes
    for table in sorted(table_stats.keys()):
        rows = table_stats.get(table, 0)
        rows_fmt = f"{rows:,}" if rows >= 1000 else str(rows)
        color = get_color(table)
        dot += f'    {table} [label="{{ {table}\\n({rows_fmt} rows) }}", fillcolor="{color}"];\n'
    
    # Create edges
    for rel in relationships:
        src, tgt, col = rel['source'], rel['target'], rel['column']
        if src == tgt:
            continue
        
        col_label = col.replace('Id', '').replace('Id', '')
        color = '#0066cc' if tgt in CORE_TABLES else '#999999' if tgt in CONFIG_TABLES else '#666666'
        style = 'dashed' if tgt in CONFIG_TABLES else 'solid'
        
        dot += f'    {src} -> {tgt} [label="{col_label}", color="{color}", style={style}];\n'
    
    dot += '}\n'
    
    Path(output_path).write_text(dot)
    return output_path

def generate_core_diagram(output_path):
    """Generate simplified core ER diagram."""
    dot = '''digraph ERDiagram {
    rankdir=TB;
    bgcolor="white";
    fontname="Helvetica";
    label="Core Business Entities - vp_prod_ops_front_office";
    labelloc=t;
    fontsize=16;
    
    node [fontname="Helvetica", fontsize=11, style=filled];
    edge [fontname="Helvetica", fontsize=9, color="#333333", penwidth=1.5];
    
    // Core tables
    PmsProfile [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#ffcccc" COLSPAN="2"><B>PmsProfile</B> (24.1M)</TD></TR>
            <TR><TD ALIGN="LEFT">Id</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">FirstName</TD><TD ALIGN="LEFT">String</TD></TR>
            <TR><TD ALIGN="LEFT">LastName</TD><TD ALIGN="LEFT">String</TD></TR>
        </TABLE>
    >, fillcolor="#ffcccc", shape=none];
    
    Reservation [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#cce5ff" COLSPAN="2"><B>Reservation</B> (5.6M)</TD></TR>
            <TR><TD ALIGN="LEFT">ReservationId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">mainGuestProfileId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">ArrivalDate</TD><TD ALIGN="LEFT">Date</TD></TR>
        </TABLE>
    >, fillcolor="#cce5ff", shape=none];
    
    Room [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#ccffcc" COLSPAN="2"><B>Room</B> (50K)</TD></TR>
            <TR><TD ALIGN="LEFT">Id</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">RoomNumber</TD><TD ALIGN="LEFT">String</TD></TR>
        </TABLE>
    >, fillcolor="#ccffcc", shape=none];
    
    RoomAssignment [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#e5f0ff" COLSPAN="2"><B>RoomAssignment</B> (6.7M)</TD></TR>
            <TR><TD ALIGN="LEFT">Id</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">ReservationId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">RoomId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
        </TABLE>
    >, fillcolor="#e5f0ff", shape=none];
    
    CheckIn [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#ffe5cc" COLSPAN="2"><B>CheckIn</B> (4.4M)</TD></TR>
            <TR><TD ALIGN="LEFT">Id</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">ReservationId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
        </TABLE>
    >, fillcolor="#ffe5cc", shape=none];
    
    Staying [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#ffe5cc" COLSPAN="2"><B>Staying</B> (12M)</TD></TR>
            <TR><TD ALIGN="LEFT">Id</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">ReservationId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
        </TABLE>
    >, fillcolor="#ffe5cc", shape=none];
    
    Cancellation [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#ffcccc" COLSPAN="2"><B>Cancellation</B> (1.0M)</TD></TR>
            <TR><TD ALIGN="LEFT">Id</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
            <TR><TD ALIGN="LEFT">ReservationId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
        </TABLE>
    >, fillcolor="#ffcccc", shape=none];
    
    ReservationSnapshot [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#fff3cd" COLSPAN="2"><B>ReservationSnapshot</B> (17M)</TD></TR>
            <TR><TD ALIGN="LEFT">ReservationId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
        </TABLE>
    >, fillcolor="#fff3cd", shape=none];
    
    StayingSnapshot [label=<
        <TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="5">
            <TR><TD BGCOLOR="#fff3cd" COLSPAN="2"><B>StayingSnapshot</B> (38M)</TD></TR>
            <TR><TD ALIGN="LEFT">ReservationId</TD><TD ALIGN="LEFT">FixedString(16)</TD></TR>
        </TABLE>
    >, fillcolor="#fff3cd", shape=none];
    
    // Core relationships
    PmsProfile -> Reservation [label="1:N", color="#cc0000", penwidth=2.5];
    Reservation -> RoomAssignment [label="1:N", color="#0066cc", penwidth=2.5];
    Room -> RoomAssignment [label="1:N", color="#009900", penwidth=2.5];
    Reservation -> CheckIn [label="1:1", color="#cc0000", penwidth=2.5];
    CheckIn -> Staying [label="1:N", color="#cc6600", penwidth=2.0];
    Reservation -> Cancellation [label="1:1", color="#990000", penwidth=2.0];
    Reservation -> ReservationSnapshot [label="1:N", color="#999999", style=dotted];
    Staying -> StayingSnapshot [label="1:N", color="#999999", style=dotted];
}
'''
    Path(output_path).write_text(dot)
    return output_path

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Generate ER Diagram from relationship data')
    parser.add_argument('--input', '-i', default='full_map.json', help='Input JSON file')
    parser.add_argument('--output', '-o', default='er_diagram.dot', help='Output DOT file')
    parser.add_argument('--core', action='store_true', help='Generate core diagram only')
    args = parser.parse_args()
    
    if args.core:
        generate_core_diagram(args.output)
    else:
        with open(args.input) as f:
            data = json.load(f)
        generate_full_diagram(data, args.output)
    
    print(f"Generated: {args.output}")
    print(f"To create PNG: dot -Tpng {args.output} -o {args.output.replace('.dot', '.png')}")
