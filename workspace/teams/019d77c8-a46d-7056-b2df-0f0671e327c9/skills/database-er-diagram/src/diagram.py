#!/usr/bin/env python3
from typing import List
try:
    from .parser import TableInfo
    from .relationship import Relationship
except ImportError:
    from parser import TableInfo
    from relationship import Relationship

class DiagramGenerator:

    def generate_mermaid(self, tables: List[TableInfo], relationships: List[Relationship]) -> str:
        lines = ["erDiagram"]

        # Relationships
        for rel in relationships:
            line = f"    {rel.from_table.upper()} }}o--|| {rel.to_table.upper()} : \"has\""
            lines.append(line)

        lines.append("")

        # Tables
        for table in tables:
            lines.append(f"    {table.name.upper()} {{")
            for col in table.columns[:15]:
                pii_tag = " 🔴" if col.is_pii else ""
                pk_tag = " PK" if col.is_pk else ""
                lines.append(f"        {col.data_type} {col.name}{pk_tag}{pii_tag}")
            if len(table.columns) > 15:
                lines.append(f"        ... and {len(table.columns)-15} more columns")
            lines.append("    }")
            lines.append("")

        return "\n".join(lines)

    def write_er_diagram_md(self, output_path: str, database_name: str, tables: List[TableInfo], relationships: List[Relationship]):
        mermaid = self.generate_mermaid(tables, relationships)
        has_pii = any(len(t.pii_columns) > 0 for t in tables)
        
        content = f"""# ER Diagram: {database_name}

"""

        if has_pii:
            content += """## 🔴 CẢNH BÁO PII

Diagram này bao gồm tất cả các bảng trong database, bao gồm cả các bảng chứa dữ liệu nhạy cảm (PII).

**Lưu ý:** Chỉ sử dụng cho internal analysis. Tuân thủ các quy định về bảo mật dữ liệu.

"""

        content += f"""## 📊 Tổng Quan

| Thuộc tính | Giá trị |
|------------|---------|
| Database | {database_name} |
| Số bảng | {len(tables)} |
| Số quan hệ | {len(relationships)} |
| Ngày tạo | 2026-04-11 |

## 🔗 Danh Sách Quan Hệ

| # | From | To | Type | Confidence |
|---|------|----|------|------------|
"""

        for idx, rel in enumerate(relationships, 1):
            content += f"| {idx} | {rel.from_table}.{rel.from_column} | {rel.to_table}.{rel.to_column} | {rel.type} | {rel.confidence} |\n"

        content += f"""

## 📈 ER Diagram

```mermaid
{mermaid}
```
"""
        with open(output_path, 'w', encoding='utf-8') as f:
            f.write(content)
