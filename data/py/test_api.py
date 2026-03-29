import requests
import json

BASE_URL = "http://localhost:3001/api"

def test_apis():
    print("--- 正在测试后端 API ---")
    
    # 1. 测试元数据接口
    try:
        r_meta = requests.get(f"{BASE_URL}/meta/all")
        meta_data = r_meta.json()
        if meta_data.get('success'):
            tree_nodes = len(meta_data['data']['industryTree'])
            print(f"[OK] 元数据接口正常。行业树一级节点数: {tree_nodes}")
        else:
            print(f"[!] 元数据接口返回失败: {meta_data.get('message')}")
    except Exception as e:
        print(f"[!] 元数据接口连接失败: {e}")

    # 2. 测试企业列表接口 (根据我们之前的匹配，10106 是智慧医学影像，应该有数据)
    try:
        # 我们之前在 enrich_tags.py 中将包含“影像”的企业关联到了 10106
        r_comp = requests.get(f"{BASE_URL}/industry/companies?tagId=10106")
        comp_data = r_comp.json()
        if comp_data.get('success'):
            count = len(comp_data['data'])
            print(f"[OK] 企业列表接口正常。'智慧医学影像' 下查得企业数: {count}")
            if count > 0:
                print(f"    示例企业: {comp_data['data'][0]['company_name']}")
        else:
            print(f"[!] 企业列表接口返回失败: {comp_data.get('message')}")
    except Exception as e:
        print(f"[!] 企业列表接口连接失败: {e}")

if __name__ == "__main__":
    test_apis()
