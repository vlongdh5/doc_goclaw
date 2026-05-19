# Database ER Diagram Parser
import os
import sys

# Import parser module
from parser import DatabaseParser, TableInfo, ColumnInfo

def parse_all_markdown_files(database_path: str, database_name: str = None) -> list:
    """
    Parse all markdown files in database_path
    
    Args:
        database_path: Path to folder containing .md files
        database_name: Database name (optional, extracted from path if not provided)
    
    Returns:
        List[TableInfo]
    """
    if database_name is None:
        database_name = os.path.basename(database_path)
    
    parser = DatabaseParser(database_path, database_name)
    return parser.parse_all()

def parse_single_file(file_path: str, database_name: str = None) -> TableInfo:
    """Parse a single markdown file"""
    if database_name is None:
        database_name = os.path.basename(os.path.dirname(file_path))
    
    parser = DatabaseParser(os.path.dirname(file_path), database_name)
    return parser.parse_single_file(file_path)
