
import pandas as pd
import mysql.connector
from mysql.connector import Error
import os
import re
from dotenv import load_dotenv

# Load .env
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT_DIR = os.path.dirname(BASE_DIR)
load_dotenv(os.path.join(ROOT_DIR, '.env'))

DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'user': os.getenv('DB_USER', 'root'),
    'password': os.getenv('DB_PASSWORD'),
    'database': os.getenv('DB_NAME', 'industrial_chain'),
    'charset': 'utf8mb4'
}

EXCEL_4800 = os.path.join(BASE_DIR, 'example', '前4800家企业数据汇总.xlsx')
EXCEL_100_TAGS = os.path.join(BASE_DIR, 'example', '100家打标结果.xlsx')

def clean_decimal(val):
    if pd.isna(val) or val == '-':
        return None
    # Extract number from string like "100.0万元"
    match = re.search(r'(\d+\.?\d*)', str(val))
    if match:
        return float(match.group(1))
    return None

def import_4800():
    print("Starting import of 4800 companies...")
    df = pd.read_excel(EXCEL_4800)
    cols = df.columns.tolist()
    
    conn = mysql.connector.connect(**DB_CONFIG)
    cursor = conn.cursor()
    
    # We'll batch insert to speed up
    batch_size = 500
    records = []
    
    for i, row in df.iterrows():
        # Mapping based on index
        company_name = str(row[cols[1]]) if not pd.isna(row[cols[1]]) else None
        credit_code = str(row[cols[2]]) if not pd.isna(row[cols[2]]) else None
        
        # Skip if no name
        if not company_name: continue
        
        establish_date_desc = str(row[cols[3]]) if not pd.isna(row[cols[3]]) else None
        register_capital = clean_decimal(row[cols[4]])
        paid_capital = clean_decimal(row[cols[5]])
        company_type = str(row[cols[6]]) if not pd.isna(row[cols[6]]) else None
        organization_type = str(row[cols[7]]) if not pd.isna(row[cols[7]]) else None
        investment_type = str(row[cols[8]]) if not pd.isna(row[cols[8]]) else None
        company_scale = str(row[cols[9]]) if not pd.isna(row[cols[9]]) else None
        branch_count = row[cols[10]] if not pd.isna(row[cols[10]]) else 0
        branch_name = str(row[cols[11]]) if not pd.isna(row[cols[11]]) else None
        register_address = str(row[cols[12]]) if not pd.isna(row[cols[12]]) else None
        financing_round = str(row[cols[13]]) if not pd.isna(row[cols[13]]) else None
        qualifications = str(row[cols[14]]) if not pd.isna(row[cols[14]]) else None
        legal_representative = str(row[cols[15]]) if not pd.isna(row[cols[15]]) else None
        register_number = str(row[cols[16]]) if not pd.isna(row[cols[16]]) else None
        org_code = str(row[cols[17]]) if not pd.isna(row[cols[17]]) else None
        industry_gs = str(row[cols[18]]) if not pd.isna(row[cols[18]]) else None
        business_scope = str(row[cols[19]]) if not pd.isna(row[cols[19]]) else None
        email_business = str(row[cols[20]]) if not pd.isna(row[cols[20]]) else None
        email_auth = str(row[cols[21]]) if not pd.isna(row[cols[21]]) else None
        shareholders = str(row[cols[22]]) if not pd.isna(row[cols[22]]) else None
        contact_phone = str(row[cols[23]]) if not pd.isna(row[cols[23]]) else None
        
        # Determine field_belong (rough heuristic)
        field_belong = 1 # Default to digital medical
        
        records.append((
            company_name, credit_code, legal_representative, register_number, org_code,
            business_scope, email_business, email_auth, contact_phone, shareholders,
            register_capital, paid_capital, company_type, organization_type, investment_type,
            company_scale, branch_name, register_address, financing_round, qualifications,
            industry_gs, field_belong
        ))
        
        if len(records) >= batch_size:
            cursor.executemany("""
                INSERT IGNORE INTO company_basic (
                    company_name, credit_code, legal_representative, register_number, org_code,
                    business_scope, email_business, email_auth, contact_phone, shareholders,
                    register_capital, paid_capital, company_type, organization_type, investment_type,
                    company_scale, branch_name, register_address, financing_round, qualifications,
                    industry_belong, field_belong
                ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """, records)
            conn.commit()
            print(f"Inserted {i+1} companies...")
            records = []
            
    # Final batch
    if records:
        cursor.executemany("""
            INSERT IGNORE INTO company_basic (
                company_name, credit_code, legal_representative, register_number, org_code,
                business_scope, email_business, email_auth, contact_phone, shareholders,
                register_capital, paid_capital, company_type, organization_type, investment_type,
                company_scale, branch_name, register_address, financing_round, qualifications,
                industry_belong, field_belong
            ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """, records)
        conn.commit()
        
    print("Import of 4800 companies completed.")
    cursor.close()
    conn.close()

def import_100_tags():
    print("Starting import of 100 tagged results...")
    # This excel usually has columns: 企业名称, 行业维度标签
    df = pd.read_excel(EXCEL_100_TAGS)
    cols = df.columns.tolist()
    
    conn = mysql.connector.connect(**DB_CONFIG)
    cursor = conn.cursor()
    
    # Get category map
    cursor.execute("SELECT category_name, category_id FROM category_industry")
    cat_map = {name: cid for name, cid in cursor.fetchall()}
    
    for i, row in df.iterrows():
        comp_name = row[cols[0]]
        tag_str = str(row[cols[1]]) if not pd.isna(row[cols[1]]) else ""
        
        # Get company_id
        cursor.execute("SELECT company_id FROM company_basic WHERE company_name = %s", (comp_name,))
        res = cursor.fetchone()
        if not res: continue
        comp_id = res[0]
        
        # Parse tags (comma separated or similar)
        tags = [t.strip() for t in re.split(r'[,，、\s]+', tag_str) if t.strip()]
        for tag in tags:
            if tag in cat_map:
                cat_id = cat_map[tag]
                cursor.execute("INSERT IGNORE INTO category_industry_company_map (category_id, company_id) VALUES (%s, %s)", (cat_id, comp_id))
    
    conn.commit()
    print("Import of 100 tagged results completed.")
    cursor.close()
    conn.close()

if __name__ == "__main__":
    import_4800()
    import_100_tags()
