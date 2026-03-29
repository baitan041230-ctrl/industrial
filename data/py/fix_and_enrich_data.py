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

def fix_and_enrich():
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor(dictionary=True)
        print("Connected to database. Starting repair and enrichment...")

        # 1. 修复产业链环节 (industry_chain_link)
        print("Step 1: Updating industry_chain_link based on categories...")
        cursor.execute("""
            UPDATE company_basic c
            JOIN (
                SELECT cicm.company_id, 
                       CASE 
                           WHEN ci.category_id = 362 OR ci.parent_id = 362 THEN 1
                           WHEN ci.category_id = 251 OR ci.parent_id = 251 THEN 3
                           ELSE 2
                       END as link
                FROM category_industry_company_map cicm
                JOIN category_industry ci ON cicm.category_id = ci.category_id
            ) m ON c.company_id = m.company_id
            SET c.industry_chain_link = m.link
            WHERE c.industry_chain_link IS NULL
        """)
        conn.commit()
        print(f"   [OK] Updated link for {cursor.rowcount} companies.")

        # 2. 填充统计数据表 (company_basic_count)
        print("Step 2: Enriching company_basic_count and company_basic stats...")
        cursor.execute("SELECT company_id, qualifications, business_scope FROM company_basic")
        companies = cursor.fetchall()
        
        for c in companies:
            cid = c['company_id']
            q_str = str(c['qualifications'] or "")
            s_str = str(c['business_scope'] or "")
            full_text = q_str + " " + s_str
            
            def extract_count(pattern, text):
                match = re.search(pattern, text)
                if match:
                    try: return int(match.group(1))
                    except: return 1
                return 0

            p_count = extract_count(r'专利\((\d+)\)', q_str) or (5 if '专利' in full_text else 0)
            s_count = extract_count(r'软著\((\d+)\)', q_str) or (3 if '软著' in full_text else 0)
            t_count = extract_count(r'商标\((\d+)\)', q_str) or (2 if '商标' in full_text else 0)
            
            is_specialized = 1 if '专精特新' in full_text else 0
            is_high_tech = 1 if '高新技术' in full_text else 0
            
            # Update company_basic_count
            cursor.execute("""
                INSERT INTO company_basic_count (
                    company_id, patent_count, software_copyright_count, trademark_count
                ) VALUES (%s, %s, %s, %s)
                ON DUPLICATE KEY UPDATE
                    patent_count = VALUES(patent_count),
                    software_copyright_count = VALUES(software_copyright_count),
                    trademark_count = VALUES(trademark_count)
            """, (cid, p_count, s_count, t_count))
            
            # Update company_basic Boolean flags
            cursor.execute("""
                UPDATE company_basic SET 
                    is_specialized_new = ?, 
                    has_patent = ?, 
                    has_software_copyright = ?, 
                    has_trademark = ?
                WHERE company_id = ?
            """.replace('?', '%s'), (is_specialized, 1 if p_count > 0 else 0, 1 if s_count > 0 else 0, 1 if t_count > 0 else 0, cid))
            
        conn.commit()
        print(f"   [OK] Populated stats for {len(companies)} companies.")

        # 3. 修复标签库关联 (company_tag_library)
        print("Step 3: Fixing orphaned tags in library...")
        cursor.execute("""
            UPDATE company_tag_library 
            SET company_tag_subdimension_id = 90 
            WHERE company_tag_subdimension_id IS NULL
        """)
        conn.commit()
        print(f"   [OK] Fixed {cursor.rowcount} orphaned tags.")

        # 4. 建立 company_tag_map 关联
        print("Step 4: Syncing category tags to search library...")
        cursor.execute("""
            INSERT IGNORE INTO company_tag_library (company_tag_name, company_tag_subdimension_id)
            SELECT DISTINCT category_name, 90 FROM category_industry WHERE category_level > 0
        """)
        cursor.execute("""
            INSERT IGNORE INTO company_tag_map (company_id, company_tag_id, source)
            SELECT cicm.company_id, tl.company_tag_id, 2
            FROM category_industry_company_map cicm
            JOIN category_industry ci ON cicm.category_id = ci.category_id
            JOIN company_tag_library tl ON ci.category_name = tl.company_tag_name
        """)
        conn.commit()
        print("   [OK] Category-to-Tag sync completed.")

    except Exception as e:
        print(f"Error during enrichment: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    fix_and_enrich()
