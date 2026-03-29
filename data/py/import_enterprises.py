import pandas as pd
import mysql.connector
import os
from dotenv import load_dotenv

# 加载配置
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
load_dotenv(os.path.join(os.path.dirname(BASE_DIR), '.env'))

DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'user': os.getenv('DB_USER', 'root'),
    'password': os.getenv('DB_PASSWORD'),
    'database': os.getenv('DB_NAME', 'industrial_chain'),
    'charset': 'utf8mb4'
}

EXCEL_PATH = os.path.join(BASE_DIR, 'example', '前4800家企业数据汇总.xlsx')

def import_enterprise_data():
    if not os.path.exists(EXCEL_PATH):
        print(f"Error: {EXCEL_PATH} not found.")
        return

    print("1. 读取 Excel 数据...")
    df = pd.read_excel(EXCEL_PATH)
    cols = df.columns.tolist()
    # 映射 (基于之前对乱码列名的索引分析)
    # 0:序号, 1:企业名称, 2:信用代码, 3:成立年限, 4:注册资本, 5:实缴资本, 6:企业类型, 7:组织类型, 8:投资类型, 9:企业规模, 
    # 10:分支机构数量, 11:分支机构名称, 12:地址信息, 13:融资轮次, 14:企业资质, 15:法人, 16:注册号, 17:组织代码, 18:所属行业, 19:范围, 
    # 20:邮箱x, 21:邮箱auth, 22:股东, 23:电话
    
    print(f"2. 准备导入 {len(df)} 条企业基础信息...")
    
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        
        # 清理旧数据
        cursor.execute("SET FOREIGN_KEY_CHECKS = 0")
        cursor.execute("TRUNCATE TABLE company_basic")
        
        # 核心字段映射
        sql = """INSERT INTO company_basic 
                 (company_name, credit_code, legal_representative, register_number, org_code, 
                  register_address, business_scope, email_business, email_auth, company_status) 
                 VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)"""
        
        records = []
        for _, row in df.iterrows():
            records.append((
                str(row[cols[1]]) if not pd.isna(row[cols[1]]) else None,
                str(row[cols[2]]) if not pd.isna(row[cols[2]]) else None,
                str(row[cols[15]]) if not pd.isna(row[cols[15]]) else None,
                str(row[cols[16]]) if not pd.isna(row[cols[16]]) else None,
                str(row[cols[17]]) if not pd.isna(row[cols[17]]) else None,
                str(row[cols[12]]) if not pd.isna(row[cols[12]]) else None,
                str(row[cols[19]]) if not pd.isna(row[cols[19]]) else None,
                str(row[cols[20]]) if not pd.isna(row[cols[20]]) else None,
                str(row[cols[21]]) if not pd.isna(row[cols[21]]) else None,
                '存续' # 默认值
            ))

        # 分批导入以提高效率并避免内存/SQL 长度限制
        batch_size = 500
        for i in range(0, len(records), batch_size):
            cursor.executemany(sql, records[i:i+batch_size])
            conn.commit()
            print(f"   已导入前 {min(i+batch_size, len(records))} 条记录。")

        print("[OK] 企业基础信息导入完成。")
        cursor.execute("SET FOREIGN_KEY_CHECKS = 1")
    except Exception as e:
        print(f"数据库错误: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    import_enterprise_data()
