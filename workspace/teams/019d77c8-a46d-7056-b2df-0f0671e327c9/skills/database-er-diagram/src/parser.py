#!/usr/bin/env python3
import os
import re
import glob
from dataclasses import dataclass
from typing import List, Optional

@dataclass
class ColumnInfo:
    name: str
    data_type: str
    nullable: bool
    is_pk: bool = False
    is_fk: bool = False
    is_pii: bool = False
    description: str = ""

@dataclass
class TableInfo:
    name: str
    database: str
    columns: List[ColumnInfo]
    primary_key: Optional[str] = None
    foreign_keys: List[str] = None
    record_count: int = 0
    pii_columns: List[str] = None
    description: str = ""

    def __post_init__(self):
        if self.foreign_keys is None:
            self.foreign_keys = []
        if self.pii_columns is None:
            self.pii_columns = []

class DatabaseParser:

    def __init__(self, database_path: str, database_name: str):
        self.database_path = database_path
        self.database_name = database_name
        self.tables: List[TableInfo] = []

    def parse_all(self) -> List[TableInfo]:
        md_files = glob.glob(os.path.join(self.database_path, "*.md"))
        for file_path in md_files:
            if os.path.basename(file_path).startswith("INDEX"):
                continue
            table = self.parse_single_file(file_path)
            if table:
                self.tables.append(table)
        return self.tables

    def parse_single_file(self, file_path: str) -> Optional[TableInfo]:
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()

            table_name = os.path.basename(file_path).replace('.md', '')
            table = TableInfo(name=table_name, database=self.database_name, columns=[])

            # Parse table structure section
            table_section = re.search(r'## 📊 Cấu Trúc Bảng Chi Tiết[\s\S]+?\n\n', content)
            if table_section:
                rows = re.findall(r'\| \d+ \| `([^`]+)` \| ([^|]+) \| ([^|]+) \| [^|]+ \| [^|]+ \| ([^|]+) \|', table_section.group(0))
                for row in rows:
                    col_name, data_type, nullable, pii_flag = row
                    col = ColumnInfo(
                        name=col_name,
                        data_type=data_type.strip(),
                        nullable='✅' in nullable,
                        is_pk='PK' in content and col_name in ('Id', 'id'),
                        is_pii='PII' in pii_flag or '🔴' in pii_flag
                    )
                    table.columns.append(col)
                    if col.is_pii:
                        table.pii_columns.append(col_name)

            # Parse record count
            count_match = re.search(r'Tổng số bản ghi[: ]+([\d,]+)', content)
            if count_match:
                table.record_count = int(count_match.group(1).replace(',', ''))

            # Parse foreign keys from relationships section
            fk_matches = re.findall(r'`([^`]+Id)` \|', content)
            table.foreign_keys = list(set(fk_matches))

            return table

        except Exception as e:
            print(f"Error parsing {file_path}: {e}")
            return None
