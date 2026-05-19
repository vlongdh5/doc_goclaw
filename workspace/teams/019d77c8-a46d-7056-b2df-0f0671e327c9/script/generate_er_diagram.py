#!/usr/bin/env python3
import os
import sys
import argparse

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '../skills/database-er-diagram/src'))

from parser import DatabaseParser
from relationship import RelationshipInferer
from query_generator import QueryGenerator
from diagram import DiagramGenerator

def main():
    parser = argparse.ArgumentParser(description="Generate ER Diagram from database documentation")
    parser.add_argument("--database-path", required=True, help="Path to database documentation directory")
    parser.add_argument("--database-name", required=True, help="Database name")
    parser.add_argument("--output-path", required=True, help="Output directory path")
    parser.add_argument("--limit", type=int, default=1000, help="Limit for validation queries")
    
    args = parser.parse_args()

    os.makedirs(args.output_path, exist_ok=True)

    print(f"📊 Bắt đầu tạo ER Diagram cho database: {args.database_name}")
    print(f"📂 Đường dẫn tài liệu: {args.database_path}")
    print("=" * 70)

    # Bước 1: Parse tất cả tài liệu markdown
    print("\n✅ BƯỚC 1: Đọc và parse tài liệu database")
    db_parser = DatabaseParser(args.database_path, args.database_name)
    tables = db_parser.parse_all()
    print(f"   ✅ Đã đọc thành công {len(tables)} bảng")

    # Bước 2: Suy luận quan hệ giữa các bảng
    print("\n✅ BƯỚC 2: Suy luận quan hệ giữa các bảng")
    rel_inferer = RelationshipInferer(tables)
    relationships = rel_inferer.infer_all()
    print(f"   ✅ Đã phát hiện {len(relationships)} quan hệ")

    # Bước 3: Tạo validation queries
    print("\n✅ BƯỚC 3: Tạo validation queries")
    query_gen = QueryGenerator(args.database_name, args.limit)
    queries = query_gen.generate_all(relationships)
    print(f"   ✅ Đã tạo {len(queries)} validation queries")

    # Bước 4: Lưu file validation queries
    queries_path = os.path.join(args.output_path, "validation_queries.sql")
    with open(queries_path, 'w', encoding='utf-8') as f:
        f.write("\n".join(queries))
    print(f"   ✅ Đã lưu validation queries tại: {queries_path}")

    # Bước 5: Tạo và lưu ER Diagram
    print("\n✅ BƯỚC 4: Tạo ER Diagram")
    diagram_gen = DiagramGenerator()
    er_path = os.path.join(args.output_path, "ER_DIAGRAM.md")
    diagram_gen.write_er_diagram_md(er_path, args.database_name, tables, relationships)
    print(f"   ✅ Đã lưu ER Diagram tại: {er_path}")

    print("\n✅ HOÀN THÀNH TẤT CẢ")
    print("=" * 70)

if __name__ == "__main__":
    main()
