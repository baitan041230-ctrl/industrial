import xml.etree.ElementTree as ET

def extract_industries():
    tree = ET.parse('data/example/数据原型 V1.xml')
    root = tree.getroot()
    
    # The root node in the XML seems to be the first <node> under <map>
    root_node = root.find('.//node[@TEXT="数据原型 V1"]')
    if not root_node:
        print("Root node not found")
        return

    # Find "企业数据原型" -> "行业分类"
    industry_node = None
    for node in root_node.findall('.//node'):
        if node.get('TEXT') == '行业分类为四级标签分类':
            industry_node = node
            break
            
    if not industry_node:
        # Try another way
        for node in root_node.findall('.//node'):
            if node.get('TEXT') == '行业标签':
                industry_node = node
                break
    
    if not industry_node:
        # Fallback: look for 0 级 nodes
        for node in root_node.findall('.//node'):
            if node.get('TEXT') in ['数字医疗', '前沿技术', '医疗器械', '医疗服务', '药品', 'AI 药物研发']:
                print(f"Found root level node: {node.get('TEXT')}")

    def traverse(node, level=0, parent_code=None, index=1):
        text = node.get('TEXT')
        code = f"{parent_code}{index:02}" if parent_code else f"{index:02}"
        print(f"{level}|{code}|{parent_code}|{text}")
        
        children = node.findall('node')
        for i, child in enumerate(children, 1):
            traverse(child, level + 1, code, i)

    # In the provided XML snippet, the root industries seem to be under "企业数据原型"
    ent_proto = None
    for node in root_node.findall('node'):
        if '企业数据原型' in node.get('TEXT'):
            ent_proto = node
            break
    
    if ent_proto:
        # Look for the industry nodes
        # Based on the snippet, they might be direct children or under another node
        pass

if __name__ == "__main__":
    # Just list some nodes to see the structure
    tree = ET.parse('data/example/数据原型 V1.xml')
    for node in tree.findall('.//node')[:50]:
        print(node.get('TEXT'))
