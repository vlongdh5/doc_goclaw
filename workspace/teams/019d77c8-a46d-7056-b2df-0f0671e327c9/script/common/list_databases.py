#!/usr/bin/env python3
from bytehouse_driver import Client
from dotenv import load_dotenv
import os

load_dotenv('script/common/.env')

client = Client(
    host=os.getenv('BYTEHOUSE_HOST'),
    port=int(os.getenv('BYTEHOUSE_PORT')),
    user=os.getenv('BYTEHOUSE_USER'),
    password=os.getenv('BYTEHOUSE_PASSWORD'),
    secure=True,
    verify=False
)

result = client.execute('SHOW DATABASES')
vp_prod_dbs = [row[0] for row in result if row[0].startswith('vp_prod')]

print('Tất cả databases vp_prod:')
for db in sorted(vp_prod_dbs):
    print(f'  - {db}')
print(f'\nTổng: {len(vp_prod_dbs)} databases')
