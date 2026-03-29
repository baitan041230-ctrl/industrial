import mysql.connector
import os
from dotenv import load_dotenv
import re

# 定位脚本所在目录：data/py/
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
# 定位项目根目录：data/py/ -> data/ -> 项目/
PROJECT_ROOT = os.path.dirname(os.path.dirname(BASE_DIR))
# 加载项目根目录下的 .env
load_dotenv(os.path.join(PROJECT_ROOT, '.env'))

DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'user': os.getenv('DB_USER', 'root'),
    'password': os.getenv('DB_PASSWORD'),
    'charset': 'utf8mb4'
}

# SQL 文件路径：data/sql/init.sql
SQL_FILE = os.path.join(PROJECT_ROOT, 'data', 'sql', 'init.sql')

def run_init_sql():
    if not DB_CONFIG['password']:
        print("错误: 未在 .env 文件中发现 DB_PASSWORD，请检查配置。")
        return
        
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        
        with open(SQL_FILE, 'r', encoding='utf-8') as f:
            sql_script = f.read()

        # 按语句执行
        # 为了处理包含分号的复杂 SQL，这里简单按行分割可能不稳健，但 init.sql 结构比较规范
        # 移除注释
        sql_script = re.sub(r'--.*?\n', '', sql_script)
        # 移除多行注释
        sql_script = re.sub(r'/\*.*?\*/', '', sql_script, flags=re.DOTALL)
        
        statements = sql_script.split(';')
        
        print(f"1. 开始执行 SQL 重构脚本: {SQL_FILE}")
        for statement in statements:
            stmt = statement.strip()
            if stmt:
                try:
                    cursor.execute(stmt)
                    conn.commit()
                except mysql.connector.Error as err:
                    # 记录错误但不中断
                    print(f"   [!] 执行语句时出错: {err}")
        
        print("[OK] 数据库重构与初始化完成。")
    except Exception as e:
        print(f"Error: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    run_init_sql()
