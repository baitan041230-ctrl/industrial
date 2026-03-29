import pandas as pd
import re

def clean_type(t):
    if pd.isna(t): return "TEXT"
    t = str(t).upper().strip()
    if 'DEMICAL' in t:
        t = t.replace('DEMICAL', 'DECIMAL')
    if '/' in t:
        t = t.split('/')[0] # Take first one
    if 'CHAR(15)' in t or 'CHAR(18)' in t or 'CHAR(9)' in t:
        t = 'VARCHAR(100)'
    if t == 'VARCHAR':
        t = 'VARCHAR(255)'
    if t == 'CHAR()':
        t = 'CHAR(20)'
    if not t:
        return "TEXT"
    return t

def generate_sql():
    df = pd.read_csv('data/example/区域产业链洞察平台数据库设计_数据表_表格.csv', encoding='utf-8')
    df.columns = ['table', 'column', 'type', 'is_acquired', 'desc', 'pk', 'not_null', 'unique', 'default', 'fk', 'check', 'remark']
    
    # Filter rows that have a table name and column name
    df = df[df['table'].notna() & df['column'].notna()]
    # Remove columns that look like comments or placeholders
    df = df[~df['column'].str.contains('（|）|……|…')]
    
    sql = """-- ==============================================================
-- 朝阳区产业链洞察平台 - 数据库初始化脚本 (根据 CSV 自动生成)
-- ==============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS industrial_chain DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE industrial_chain;

"""
    
    tables = df['table'].unique()
    for table in tables:
        table_df = df[df['table'] == table]
        sql += f"DROP TABLE IF EXISTS `{table}`;\n"
        sql += f"CREATE TABLE `{table}` (\n"
        
        cols_sql = []
        pks = []
        for _, row in table_df.iterrows():
            col_name = row['column'].strip()
            col_type = clean_type(row['type'])
            col_sql = f"  `{col_name}` {col_type}"
            
            if row['not_null'] == 1 or row['pk'] == 1:
                col_sql += " NOT NULL"
            
            if not pd.isna(row['default']):
                if isinstance(row['default'], (int, float)):
                    col_sql += f" DEFAULT {row['default']}"
                else:
                    col_sql += f" DEFAULT '{row['default']}'"
            
            if not pd.isna(row['desc']):
                desc = str(row['desc']).replace("'", "''")
                col_sql += f" COMMENT '{desc}'"
            
            if row['pk'] == 1:
                pks.append(f"`{col_name}`")
                if 'INT' in col_type:
                    col_sql += " AUTO_INCREMENT"
            
            cols_sql.append(col_sql)
        
        if pks:
            cols_sql.append(f"  PRIMARY KEY ({', '.join(pks)})")
            
        sql += ",\n".join(cols_sql)
        sql += "\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;\n\n"

    # Add back the users table (adapted to user_basic in CSV)
    # The CSV has user_basic, so it's already generated.
    # But we need an initial admin.
    sql += "-- 初始管理员账号 (密码: admin123)\n"
    sql += "INSERT INTO `user_basic` (`user_name`, `user_password`, `user_email`, `is_superuser`, `user_status`) VALUES \n"
    sql += "('admin', 'admin123', 'admin@example.com', 1, 1);\n\n"

    sql += "SET FOREIGN_KEY_CHECKS = 1;\n"
    
    with open('data/sql/init.sql', 'w', encoding='utf-8') as f:
        f.write(sql)
    print("Successfully generated data/sql/init.sql")

if __name__ == "__main__":
    generate_sql()
