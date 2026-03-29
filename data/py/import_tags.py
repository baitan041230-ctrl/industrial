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

TAGS_EXCEL = os.path.join(BASE_DIR, 'example', '100家打标结果.xlsx')
ENT_EXCEL = os.path.join(BASE_DIR, 'example', '前4800家企业数据汇总.xlsx')

def import_tags_and_categories():
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        
        # 1. 获取 企业 credit_code -> company_id 的映射
        cursor.execute("SELECT credit_code, company_id FROM company_basic")
        credit_to_id = {str(cc): cid for (cc, cid) in cursor.fetchall() if cc}
        
        # 2. 获取 行业名称 -> category_id 的映射
        cursor.execute("SELECT category_name, category_id FROM category_industry")
        name_to_cat = {str(name): cid for (name, cid) in cursor.fetchall()}
        
        # --- A. 导入行业分类关联 (模糊匹配) ---
        print("A. 导入行业分类关联 (4800)...")
        df_ent = pd.read_excel(ENT_EXCEL)
        ent_cols = df_ent.columns.tolist()
        
        cat_map_records = []
        for _, row in df_ent.iterrows():
            credit = str(row[ent_cols[2]])
            cat_name_raw = str(row[ent_cols[18]]) # 第 18 列是行业
            
            if credit not in credit_to_id or not cat_name_raw or cat_name_raw == 'nan':
                continue
                
            cid = credit_to_id[credit]
            matched_cat_id = None
            
            # 1. 精确匹配
            if cat_name_raw in name_to_cat:
                matched_cat_id = name_to_cat[cat_name_raw]
            else:
                # 2. 模糊匹配：如果 Excel 里的行业名包含在数据库里，或反之
                for db_name, db_id in name_to_cat.items():
                    if cat_name_raw in db_name or db_name in cat_name_raw:
                        matched_cat_id = db_id
                        break
            
            if matched_cat_id:
                cat_map_records.append((matched_cat_id, cid))
        
        if cat_map_records:
            cursor.execute("TRUNCATE TABLE category_industry_company_map")
            # 去重插入
            cursor.executemany(
                "INSERT IGNORE INTO category_industry_company_map (category_id, company_id) VALUES (%s, %s)",
                list(set(cat_map_records))
            )
            conn.commit()
            print(f"   [OK] 优化后导入了 {len(set(cat_map_records))} 条行业关联记录。")

        # --- B. 导入企业标签 (基于 100 家打标结果) ---
        print("B. 导入企业标签 (100)...")
        df_tags = pd.read_excel(TAGS_EXCEL)
        tag_cols = df_tags.columns.tolist()
        
        # 获取现有标签
        cursor.execute("SELECT company_tag_name, company_tag_id FROM company_tag_library")
        tag_to_id = {name: tid for (name, tid) in cursor.fetchall()}
        
        tag_map_records = []
        tag_indices = [3, 4, 5, 6, 7, 8, 9]
        
        # 标签列索引: 3, 4, 5, 6, 7, 8, 9 (基本、经营、科技、市场、风险、行业、场景)
        # 对应子维度映射 (基于 SQL 中的 ID)
        column_to_subid = {
            3: 4,  # 基本 -> 企业类型
            4: 14, # 经营 -> 经营状态
            5: 56, # 科技 -> 企业科技属性
            6: 1,  # 市场 -> 上游 (产业链环节)
            7: 99, # 风险 -> 经营异常
            8: 90, # 行业 -> 药品 (行业分类)
            9: 19  # 场景 -> 健康管理
        }
        
        for _, row in df_tags.iterrows():
            credit = str(row[tag_cols[1]])
            if credit not in credit_to_id:
                continue
            
            cid = credit_to_id[credit]
            
            for idx in tag_indices:
                raw_tags = str(row[tag_cols[idx]])
                if pd.isna(row[tag_cols[idx]]) or raw_tags == 'nan' or raw_tags == '-':
                    continue
                
                sub_id = column_to_subid.get(idx, 90)
                
                # 假设标签是以逗号或分号分隔的
                tags = [t.strip() for t in raw_tags.replace('；', ';').replace('，', ',').split(';') if t.strip()]
                for tname in tags:
                    if tname not in tag_to_id:
                        # 插入新标签，带上维度
                        cursor.execute("INSERT INTO company_tag_library (company_tag_name, company_tag_subdimension_id) VALUES (%s, %s)", (tname, sub_id))
                        conn.commit()
                        tag_to_id[tname] = cursor.lastrowid
                    
                    tag_map_records.append((cid, tag_to_id[tname], 2)) # source=2 (自动)

        if tag_map_records:
            cursor.execute("TRUNCATE TABLE company_tag_map")
            cursor.executemany(
                "INSERT INTO company_tag_map (company_id, company_tag_id, source) VALUES (%s, %s, %s)",
                list(set(tag_map_records)) # 去重
            )
            conn.commit()
            print(f"   [OK] 导入了 {len(tag_map_records)} 条标签关联记录。")

    except Exception as e:
        print(f"数据库错误: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    import_tags_and_categories()
