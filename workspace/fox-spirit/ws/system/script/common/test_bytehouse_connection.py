import os
from bytehouse_driver import Client
from dotenv import load_dotenv

def test_bytehouse_connection():
    # Load credential từ file .env theo quy tắc đội ngũ
    load_dotenv()
    
    print("🔌 Đang kết nối tới Bytehouse...")
    
    try:
        client = Client(
            host=os.getenv('BYTEHOUSE_HOST'),
            port=int(os.getenv('BYTEHOUSE_PORT')),
            user=os.getenv('BYTEHOUSE_USER'),
            password=os.getenv('BYTEHOUSE_PASSWORD'),
            secure=True,
            verify=False
        )
        
        # Test truy vấn đơn giản
        result = client.execute("SELECT version()")
        version = result[0][0]
        
        print(f"✅ Kết nối thành công!")
        print(f"📌 Bytehouse version: {version}")
        
        # Kiểm tra số lượng bảng
        tables = client.execute("SHOW TABLES")
        print(f"📊 Số bảng hiện có trong database: {len(tables)}")
        
        client.disconnect()
        return True
        
    except Exception as e:
        print(f"❌ Lỗi kết nối: {str(e)}")
        return False

if __name__ == "__main__":
    test_bytehouse_connection()
