#!/usr/bin/env python3
import os
from bytehouse_driver import Client
from dotenv import load_dotenv

load_dotenv('script/common/.env')

client = Client(
    host=os.getenv('BYTEHOUSE_HOST'),
    port=int(os.getenv('BYTEHOUSE_PORT')),
    user=os.getenv('BYTEHOUSE_USER'),
    password=os.getenv('BYTEHOUSE_PASSWORD'),
    secure=True,
    verify=False
)

print("📊 Danh sách databases vp_prod_:\n")

try:
    databases = client.execute("SHOW DATABASES")
    db_list = [db[0] for db in databases if db[0].startswith("vp_prod_")]
    db_list.sort()
    
    print(f"Tổng số databases: {len(db_list)}\n")
    print(f"{'Database':<50} {'Tables':<10}")
    print("-" * 65)
    
    for db_name in db_list:
        tables = client.execute(f'SHOW TABLES FROM {db_name}')
        table_count = len(tables)
        print(f"{db_name:<50} {table_count:<10}")
    
    print("-" * 65)
    print(f"\n✅ Đã liệt kê xong {len(db_list)} databases")
    
except Exception as e:
    print(f"❌ Lỗi: {e}")
finally:
    client.disconnect()
