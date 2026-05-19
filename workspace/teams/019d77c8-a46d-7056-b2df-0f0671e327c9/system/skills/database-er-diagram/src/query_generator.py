#!/usr/bin/env python3
from typing import List
try:
    from .relationship import Relationship
except ImportError:
    from relationship import Relationship

class QueryGenerator:

    def __init__(self, database_name: str, limit: int = 1000):
        self.database_name = database_name
        self.limit = limit

    def generate_all(self, relationships: List[Relationship]) -> List[str]:
        queries = []
        for rel in relationships:
            queries.append(self.generate_fk_validity_query(rel))
        return queries

    def generate_fk_validity_query(self, rel: Relationship) -> str:
        return f"""
-- Relationship: {rel.from_table}.{rel.from_column} → {rel.to_table}.{rel.to_column}
SELECT 
    '{rel.from_table}.{rel.from_column} → {rel.to_table}.{rel.to_column}' as relationship,
    COUNT(*) as total,
    COUNT(t2.{rel.to_column}) as matched,
    ROUND(matched * 100.0 / total, 2) as match_pct,
    COUNT(*) - COUNT(t2.{rel.to_column}) as orphans
FROM {self.database_name}.{rel.from_table} t1
LEFT JOIN {self.database_name}.{rel.to_table} t2 ON t1.{rel.from_column} = t2.{rel.to_column}
LIMIT {self.limit};
"""
