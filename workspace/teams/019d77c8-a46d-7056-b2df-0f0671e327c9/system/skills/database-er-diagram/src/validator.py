#!/usr/bin/env python3
import os
import json
from typing import List, Dict
from bytehouse_driver import Client
from dotenv import load_dotenv
try:
    from .relationship import Relationship
except ImportError:
    from relationship import Relationship

class RelationshipValidator:

    def __init__(self, database_name: str):
        self.database_name = database_name
        load_dotenv('script/common/.env')
        self.client = Client(
            host=os.getenv('BYTEHOUSE_HOST'),
            port=int(os.getenv('BYTEHOUSE_PORT')),
            user=os.getenv('BYTEHOUSE_USER'),
            password=os.getenv('BYTEHOUSE_PASSWORD'),
            secure=True,
            verify=False
        )

    def run_queries(self, queries: List[str]) -> List[Dict]:
        results = []
        for query in queries:
            try:
                rows = self.client.execute(query)
                for row in rows:
                    result = {
                        "relationship": row[0],
                        "total": row[1],
                        "matched": row[2],
                        "match_pct": row[3],
                        "orphans": row[4],
                        "status": "valid" if row[3] >= 95 else "warning" if row[3] >= 80 else "invalid"
                    }
                    results.append(result)
            except Exception as e:
                results.append({
                    "relationship": query.split('\n')[0].replace('-- Relationship: ', ''),
                    "error": str(e),
                    "status": "error"
                })
        return results

    def save_results(self, results: List[Dict], output_path: str):
        with open(output_path, 'w', encoding='utf-8') as f:
            json.dump(results, f, indent=2, ensure_ascii=False)

    def close(self):
        self.client.disconnect()
