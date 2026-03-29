import xml.etree.ElementTree as ET

def extract():
    tree = ET.parse('data/example/数据原型 V1.xml')
    root = tree.getroot()
    
    # 查找所有顶级行业节点
    target_industries = ['数字医疗', '前沿技术', '医疗器械', '医疗服务', '药品', 'AI 药物研发']
    
    results = []
    
    def traverse(node, level=0, parent_id=None, current_id_base=0):
        text = node.get('TEXT')
        # Generate an ID based on level and index
        # This is a bit tricky, but we can try to follow the pattern in old init.sql
        # 1 -> 101 -> 10101
        
        # We'll just collect them first and then assign IDs
        results.append({
            'name': text,
            'level': level,
            'node': node,
            'parent_name': parent_id
        })
        
        for child in node.findall('node'):
            traverse(child, level + 1, text)

    for industry in target_industries:
        # Search for the node with this exact text
        nodes = root.findall(f".//node[@TEXT='{industry}']")
        for node in nodes:
            # Check if it's the right one (it should have children)
            if node.findall('node'):
                traverse(node, 0)
                break
                
    for r in results[:20]:
        print(f"{r['level']} | {r['name']} | parent: {r['parent_name']}")

if __name__ == "__main__":
    extract()
