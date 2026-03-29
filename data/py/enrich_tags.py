import mysql.connector
import os
import re
from dotenv import load_dotenv

load_dotenv()

DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'user': os.getenv('DB_USER', 'root'),
    'password': os.getenv('DB_PASSWORD'),
    'database': os.getenv('DB_NAME', 'industrial_chain'),
    'charset': 'utf8mb4'
}

# 关键词匹配规则 (关键词, 目标分类ID, 产业链环节)
# 10106, 10201 等是旧ID，我需要映射到 init.sql 中的新ID
# 基于 SQL: 
# 智慧医学影像 -> 201 (or similar)
# 互联网医院 -> 293
# 智慧CDSS -> 217
# 医药电商 -> 264
# 智慧护理 -> 296
# 体外诊断 -> 167
# 互联网保险 -> 308 (商业保险)
# 健康医疗大数据 -> 219

KEYWORD_RULES = [
    (['影像', 'MRI', 'CT', '超声', '内窥镜'], 201, 2), # 中游
    (['互联网医院', '在线诊疗', '远程医疗'], 293, 3), # 下游
    (['软件开发', '人工智能', '辅助诊断', '临床'], 217, 2),
    (['电商', 'B2B', 'B2C', '零售'], 264, 3),
    (['康复', '养老', '护理'], 296, 3),
    (['器械', '监护', '体外诊断'], 167, 2),
    (['保险', '理赔', '健康险'], 308, 3),
    (['大数据', '数据处理', '数据安全'], 219, 1), # 上游
]

def enrich_industry_tags():
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor(dictionary=True)
        
        # 1. 获取所有没有行业标签的企业
        # 排除已经有标签的企业
        cursor.execute("""
            SELECT company_id, company_name, business_scope, industry_belong 
            FROM company_basic 
            WHERE company_id NOT IN (SELECT company_id FROM category_industry_company_map)
        """)
        companies = cursor.fetchall()
        
        mapping_to_insert = []
        link_updates = []
        
        print(f"Analyzing {len(companies)} companies for industry categorization...")
        for c in companies:
            text = f"{c['business_scope']} {c['industry_belong']} {c['company_name']}"
            if not text: continue
            
            matched_id = None
            matched_link = None
            for keywords, target_id, link in KEYWORD_RULES:
                if any(kw in text for kw in keywords):
                    matched_id = target_id
                    matched_link = link
                    break
            
            if matched_id:
                mapping_to_insert.append((matched_id, c['company_id']))
                link_updates.append((matched_link, c['company_id']))
        
        if mapping_to_insert:
            # Batch insert category mappings
            cursor.executemany(
                "INSERT IGNORE INTO category_industry_company_map (category_id, company_id) VALUES (%s, %s)",
                mapping_to_insert
            )
            # Batch update industry links
            cursor.executemany(
                "UPDATE company_basic SET industry_chain_link = %s WHERE company_id = %s",
                link_updates
            )
            conn.commit()
            print(f"[OK] Successfully categorized {len(mapping_to_insert)} additional companies.")
        else:
            print("No new matches found.")

    except Exception as e:
        print(f"Error: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    enrich_industry_tags()
