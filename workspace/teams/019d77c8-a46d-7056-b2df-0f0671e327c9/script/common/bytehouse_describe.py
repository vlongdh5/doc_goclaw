#!/usr/bin/env python3
import os
import sys
import csv
import pandas as pd
from bytehouse_driver import Client
from dotenv import load_dotenv

def describe_table(full_table_name):
    """
    Phân tích đầy đủ 1 bảng trên Bytehouse với mẫu dữ liệu thực tế
    Usage: python3 script/common/bytehouse_describe.py schema.table_name
    """
    load_dotenv()
    temp_file = f"output/bytehouse-doc/{full_table_name.split('.')[0]}/tmp/{full_table_name.replace('.', '_')}_sample.csv"

    # Tạo thư mục nếu chưa tồn tại
    os.makedirs(os.path.dirname(temp_file), exist_ok=True)
    
    print(f"📊 Bắt đầu phân tích bảng: {full_table_name}")
    print("=" * 70)
    
    try:
        client = Client(
            host=os.getenv('BYTEHOUSE_HOST'),
            port=int(os.getenv('BYTEHOUSE_PORT')),
            user=os.getenv('BYTEHOUSE_USER'),
            password=os.getenv('BYTEHOUSE_PASSWORD'),
            database=full_table_name.split('.')[0],
            secure=True,
            verify=False
        )

        # ==========================================
        # BƯỚC 1: Lấy thông tin cấu trúc bảng
        # ==========================================
        print("\n✅ BƯỚC 1: Lấy cấu trúc bảng")
        print(f"{'Tên trường':<30} {'Kiểu dữ liệu':<20}")
        print("-" * 50)
        
        structure = client.execute(f"DESCRIBE TABLE {full_table_name}")
        columns = [col[0] for col in structure]
        
        for col in structure:
            print(f"{col[0]:<30} {col[1]:<20}")

        # ==========================================
        # BƯỚC 2: Lấy mẫu dữ liệu 10.000 dòng
        # Xử lý đặc biệt cho Time(3) columns bằng toString()
        # ==========================================
        print("\n✅ BƯỚC 2: Lấy mẫu 10.000 bản ghi")
        
        # Lấy danh sách cột và kiểm tra Time(3) columns
        desc_result = client.execute(f"DESCRIBE TABLE {full_table_name}")
        columns = [col[0] for col in desc_result]
        col_types = {col[0]: col[1] for col in desc_result}
        
        # Xác định Time(3) và Bool columns cần CAST - tự động phát hiện
        select_cols = []
        time_cols_to_cast = []
        bool_cols_to_cast = []
        for col_name in columns:
            col_type = col_types.get(col_name, '')
            # CAST tất cả Time(3) và Time columns
            if 'Time(' in col_type or col_type == 'Time':
                select_cols.append(f"toString({col_name}) AS {col_name}")
                time_cols_to_cast.append(f"{col_name} ({col_type})")
            # CAST Bool columns thành String (bao gồm Nullable(Bool))
            elif 'Bool' in col_type:
                select_cols.append(f"toString({col_name}) AS {col_name}")
                bool_cols_to_cast.append(f"{col_name} ({col_type})")
            else:
                select_cols.append(col_name)
        
        if time_cols_to_cast:
            print(f"  ⚠️  CAST {len(time_cols_to_cast)} Time columns -> String:")
            for tc in time_cols_to_cast:
                print(f"      - {tc}")
        if bool_cols_to_cast:
            print(f"  ⚠️  CAST {len(bool_cols_to_cast)} Bool columns -> String:")
            for bc in bool_cols_to_cast:
                print(f"      - {bc}")
        
        # Build query
        query = f"SELECT {', '.join(select_cols)} FROM {full_table_name} LIMIT 10000"
        
        with open(temp_file, 'w', newline='', encoding='utf-8') as f:
            writer = csv.writer(f, escapechar='\\', quoting=csv.QUOTE_MINIMAL)
            writer.writerow(columns)
            rows = client.execute(query)
            writer.writerows(rows)
            
        print(f"✅ Đã tải {len(rows)} dòng vào file tạm")
        print(f"📊 Số cột: {len(columns)} (đã xử lý Time(3) columns)")

        # ==========================================
        # BƯỚC 3: Phân tích dữ liệu thực tế
        # ==========================================
        print("\n✅ BƯỚC 3: Phân tích dữ liệu mẫu")
        df = pd.read_csv(temp_file, low_memory=False)
        
        print(f"\n📈 Thống kê tổng quan:")
        print(f"  - Tổng số cột: {len(df.columns)}")
        print(f"  - Tổng số dòng mẫu: {len(df)}")
        print(f"  - Tỷ lệ NULL trung bình: {round(df.isnull().mean().mean() * 100, 2)}%")
        
        print("\n🔍 Phân tích từng cột:")
        for col in df.columns:
            dtype = df[col].dtype
            unique = df[col].nunique()
            null_pct = round(df[col].isnull().mean() * 100, 1)
            
            print(f"  {col}:")
            print(f"    ├ Kiểu dữ liệu: {dtype}")
            print(f"    ├ Giá trị duy nhất: {unique}")
            print(f"    └ Tỷ lệ NULL: {null_pct}%")
            
            if unique <= 15 and null_pct < 90:
                print(f"    └ Top giá trị phổ biến:")
                top = df[col].value_counts().head(5)
                for val, cnt in top.items():
                    print(f"        {val}: {cnt}")

        # ==========================================
        # BƯỚC 4: Giữ lại file mẫu dữ liệu để phân tích sâu hơn
        # ==========================================
        print("\n✅ BƯỚC 4: Lưu file mẫu dữ liệu")
        print(f"✅ File mẫu 10.000 dòng được lưu tại: {temp_file}")
        print("⚠️  File này sẽ được tự động xóa sau 24 giờ")

        client.disconnect()
        print("\n✅ HOÀN THÀNH PHÂN TÍCH BẢNG")
        return True

    except Exception as e:
        print(f"\n❌ Lỗi: {str(e)}")
        return False

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("❌ Sai cú pháp")
        print("✅ Cách dùng: python3 script/common/bytehouse_describe.py schema.table_name")
        print("✅ Ví dụ: python3 script/common/bytehouse_describe.py vp_prod_ops_front_office.Staying")
        sys.exit(1)
    
    table_name = sys.argv[1]
    describe_table(table_name)
