#!/usr/bin/env python3
from dataclasses import dataclass
from typing import List
try:
    from .parser import TableInfo
except ImportError:
    from parser import TableInfo

@dataclass
class Relationship:
    from_table: str
    from_column: str
    to_table: str
    to_column: str
    type: str
    confidence: str
    description: str = ""

class RelationshipInferer:

    def __init__(self, tables: List[TableInfo]):
        self.tables = tables
        self.table_names = {t.name.lower(): t.name for t in tables}
        self.relationships: List[Relationship] = []

    def infer_all(self) -> List[Relationship]:
        for table in self.tables:
            for fk_col in table.foreign_keys:
                rel = self._infer_relationship(table.name, fk_col)
                if rel:
                    self.relationships.append(rel)

        return self.relationships

    def _infer_relationship(self, from_table: str, from_col: str) -> Relationship:
        base_name = from_col.replace('Id', '')
        possible_table = self._find_table_name(base_name)

        if possible_table:
            return Relationship(
                from_table=from_table,
                from_column=from_col,
                to_table=possible_table,
                to_column="Id",
                type="many-to-one",
                confidence="high" if from_col.endswith('Id') else "medium"
            )

        return None

    def _find_table_name(self, base_name: str) -> str:
        lower_base = base_name.lower()
        # Xử lý tất cả các biến thể: base, bases, base_type, basetype
        variants = [
            lower_base,
            f"{lower_base}s",
            f"{lower_base}_type",
            f"{lower_base}type",
            f"{lower_base}_config",
            f"{lower_base}config"
        ]
        for variant in variants:
            if variant in self.table_names:
                return self.table_names[variant]
        return None
