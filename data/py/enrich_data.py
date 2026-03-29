import mysql.connector
import random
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

def enrich_enterprise_data():
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        
        # 1. 获取所有企业 ID
        cursor.execute("SELECT company_id FROM company_basic")
        cids = [row[0] for row in cursor.fetchall()]
        
        print(f"正在为 {len(cids)} 家企业生成模拟画像数据...")
        
        # 2. 为企业生成随机分值 (暂存在 score_count_company 表或直接更新 basic 表，
        # 考虑到 CSV 设计中有 score 表，我们先填充 score 表)
        
        score_records = []
        for cid in cids:
            # 生成 5 个维度的分值
            # 维度 ID 假设为 1-5
            for dim_id in range(1, 6):
                score = random.uniform(60, 98)
                score_records.append((1, dim_id, cid, score)) # model_id=1
        
        cursor.execute("TRUNCATE TABLE score_count_company")
        batch_size = 1000
        for i in range(0, len(score_records), batch_size):
            cursor.executemany(
                "INSERT INTO score_count_company (score_model_company_id, score_model_company_dimension_id, company_id, score_count_company_score) VALUES (%s, %s, %s, %s)",
                score_records[i:i+batch_size]
            )
            conn.commit()

        # 3. 填充基础统计表 company_basic_count
        print("填充基础统计表...")
        count_records = []
        for cid in cids:
            count_records.append((
                cid,
                random.randint(0, 5), # branch
                random.randint(0, 20), # recruit
                random.randint(0, 10), # software
                random.randint(0, 10), # work
                random.randint(0, 30), # patent
                random.randint(0, 50)  # trademark
            ))
        
        cursor.execute("TRUNCATE TABLE company_basic_count")
        for i in range(0, len(count_records), batch_size):
            cursor.executemany(
                "INSERT INTO company_basic_count (company_id, branch_count, recruit_count, software_copyright_count, work_copyright_count, patent_count, trademark_count) VALUES (%s, %s, %s, %s, %s, %s, %s)",
                count_records[i:i+batch_size]
            )
            conn.commit()

        print("[OK] 数据富化完成。")

    except Exception as e:
        print(f"Error: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    enrich_enterprise_data()
