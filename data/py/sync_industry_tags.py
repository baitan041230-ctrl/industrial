import mysql.connector
import os
from dotenv import load_dotenv

load_dotenv()

DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'user': os.getenv('DB_USER', 'root'),
    'password': os.getenv('DB_PASSWORD'),
    'database': os.getenv('DB_NAME', 'industrial_chain')
}

def sync_industry_to_tags():
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor(dictionary=True)
        
        # 1. 在 tag_sub_dimensions 中确保维度 6 (行业分类) 的子维度存在
        # init.sql 已经定义了 601 是行业分类的环节位置，我们新建一个 602 专门存具体行业名
        cursor.execute("INSERT IGNORE INTO tag_sub_dimensions (id, dimension_id, name) VALUES (602, 6, '具体行业')")
        
        # 2. 将 328 个行业分类名同步到 tag_library
        cursor.execute("SELECT name FROM industry_categories")
        industries = cursor.fetchall()
        
        tag_data = [(602, ind['name']) for ind in industries]
        cursor.executemany("INSERT IGNORE INTO tag_library (sub_dimension_id, tag_name) VALUES (%s, %s)", tag_data)
        conn.commit()
        print(f"[OK] 已同步 {len(industries)} 个行业名到标签库。")
        
        # 3. 重新获取标签映射 (tag_name -> tag_id)
        cursor.execute("SELECT id, tag_name FROM tag_library WHERE sub_dimension_id = 602")
        tag_map = {row['tag_name']: row['id'] for row in cursor.fetchall()}
        
        # 4. 根据经营范围再次匹配
        cursor.execute("SELECT company_id, business_scope, industry_gs FROM companies")
        companies = cursor.fetchall()
        
        # 关键词规则 (行业名 -> 关键词)
        # 这里简化：如果经营范围包含行业名，则匹配
        mapping_to_insert = []
        for c in companies:
            text = f"{c['business_scope']} {c['industry_gs']}"
            for ind_name, tag_id in tag_map.items():
                if ind_name in text and len(ind_name) > 2: # 过滤太短的词
                    mapping_to_insert.append((c['company_id'], tag_id))
                    break # 一个企业只挂一个主行业标签

        if mapping_to_insert:
            cursor.executemany("INSERT IGNORE INTO company_tag_map (company_id, tag_id) VALUES (%s, %s)", mapping_to_insert)
            conn.commit()
            print(f"[OK] 成功匹配了 {len(mapping_to_insert)} 条行业标签关联。")

    except Exception as e:
        print(f"Error: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    sync_industry_to_tags()
