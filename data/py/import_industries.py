import xml.etree.ElementTree as ET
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

def parse_and_import_industries():
    tree = ET.parse(os.path.join(BASE_DIR, 'example', '数据原型 V1.xml'))
    root = tree.getroot()
    
    # 目标顶级行业
    target_roots = ['数字医疗', '前沿技术', '医疗器械', '医疗服务', '药品', 'AI 药物研发']
    field_map = {'数字医疗': 1, '前沿技术': 1, '医疗器械': 1, '医疗服务': 1, '药品': 1, 'AI 药物研发': 1} # 示例暂设为 1

    industry_list = []
    
    def traverse(node, level, parent_code, field_id, index):
        name = node.get('TEXT')
        # 生成层级编码，例如 01, 0101, 010101
        current_code = f"{parent_code}{index:02}" if parent_code else f"{index:02}"
        
        # 这里的 category_id 我们用编码转整数，或者自增
        # 为了稳定映射，我们用 code 的整数形式作为 ID（如果不会溢出）
        try:
            cid = int(current_code)
        except:
            cid = None # 让数据库自增

        industry_list.append({
            'name': name,
            'level': level,
            'code': current_code,
            'pcode': parent_code,
            'field': field_id
        })
        
        children = node.findall('node')
        for i, child in enumerate(children, 1):
            traverse(child, level + 1, current_code, field_id, i)

    # 在 XML 中寻找这些节点
    for i, root_name in enumerate(target_roots, 1):
        nodes = root.findall(f".//node[@TEXT='{root_name}']")
        for node in nodes:
            if node.findall('node'): # 确保是带子节点的那个行业根
                traverse(node, 0, "", field_map.get(root_name, 1), i)
                break

    print(f"解析到 {len(industry_list)} 个行业分类。")

    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        
        # 清理旧数据
        cursor.execute("SET FOREIGN_KEY_CHECKS = 0")
        cursor.execute("TRUNCATE TABLE category_industry")
        
        sql = """INSERT INTO category_industry 
                 (category_name, category_level, category_level_code, category_level_code_parent, field_belong, sort_order) 
                 VALUES (%s, %s, %s, %s, %s, %s)"""
        
        data = []
        for i, item in enumerate(industry_list):
            data.append((
                item['name'],
                item['level'],
                item['code'],
                item['pcode'],
                item['field'],
                (i + 1) * 10
            ))
            
        cursor.executemany(sql, data)
        conn.commit()
        print(f"成功导入 {cursor.rowcount} 条行业分类数据。")
        cursor.execute("SET FOREIGN_KEY_CHECKS = 1")
    except Exception as e:
        print(f"数据库错误: {e}")
    finally:
        if 'conn' in locals() and conn.is_connected():
            cursor.close()
            conn.close()

if __name__ == "__main__":
    parse_and_import_industries()
