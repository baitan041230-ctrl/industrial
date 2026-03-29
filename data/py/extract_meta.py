
import xml.etree.ElementTree as ET
import os
import sys

def parse_industry(node, level=0, parent_code="", field_belong=1, parent_id=None):
    text = node.get('TEXT', '').strip()
    if not hasattr(parse_industry, 'counters'):
        parse_industry.counters = {}
    
    if level not in parse_industry.counters:
        parse_industry.counters[level] = 0
    
    parse_industry.counters[level] += 1
    current_code = f"{parent_code}{parse_industry.counters[level]:02d}"
    
    # We'll use a temporary ID for parent mapping
    if not hasattr(parse_industry, 'id_counter'):
        parse_industry.id_counter = 0
    parse_industry.id_counter += 1
    my_id = parse_industry.id_counter
    
    results = []
    
    if level == 0:
        if "数字医疗" in text: field_belong = 1
        elif "康养" in text or "医疗服务" in text: field_belong = 2
        else: field_belong = 1
        
    results.append({
        'id': my_id,
        'name': text,
        'level': level,
        'code': current_code,
        'parent_code': parent_code if parent_code else None,
        'parent_id': parent_id,
        'field_belong': field_belong
    })
    
    old_val = parse_industry.counters.get(level + 1, 0)
    parse_industry.counters[level + 1] = 0 
    
    for child in node.findall('node'):
        results.extend(parse_industry(child, level + 1, current_code, field_belong, my_id))
    
    parse_industry.counters[level + 1] = old_val 
    return results

def main():
    xml_path = r'data\example\数据原型 V1.xml'
    out_path = r'data\sql\meta_data.sql'
    
    try:
        tree = ET.parse(xml_path)
    except Exception as e:
        print(f"Error parsing XML: {e}")
        return
        
    root = tree.getroot()
    
    industry_node = None
    for node in root.findall('.//node'):
        if node.get('TEXT') == '行业分类':
            industry_node = node
            break
            
    all_industries = []
    if industry_node:
        parse_industry.counters = {0: 0}
        parse_industry.id_counter = 0
        for child in industry_node.findall('node'):
            all_industries.extend(parse_industry(child, 0))
    
    tags_node = None
    for node in root.findall('.//node'):
        if node.get('TEXT') == '企业数据原型':
            tags_node = node
            break
            
    all_tags = [] 
    if tags_node:
        for dim_node in tags_node.findall('node'):
            dim_name = dim_node.get('TEXT', '').split(' ')[0].strip()
            for sub_dim_node in dim_node.findall('node'):
                sub_dim_name = sub_dim_node.get('TEXT', '').split(' ')[0].strip()
                tag_nodes = sub_dim_node.findall('node')
                if not tag_nodes:
                    all_tags.append((dim_name, sub_dim_name, sub_dim_name))
                for tag_node in tag_nodes:
                    tag_name = tag_node.get('TEXT', '').strip()
                    all_tags.append((dim_name, sub_dim_name, tag_name))

    with open(out_path, 'w', encoding='utf-8') as f:
        f.write("-- Industry Categories\n")
        for idx, ind in enumerate(all_industries):
            pcode = f"'{ind['parent_code']}'" if ind['parent_code'] else "NULL"
            pid = ind['parent_id'] if ind['parent_id'] else "NULL"
            name_escaped = ind['name'].replace("'", "''")
            f.write(f"INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES ({ind['id']}, '{name_escaped}', {ind['level']}, '{ind['code']}', {pcode}, {pid}, {ind['field_belong']}, {idx*10 + 10});\n")
            
        f.write("\n-- Tag Dimensions\n")
        dims = sorted(list(set(t[0] for t in all_tags)))
        dim_map = {}
        for idx, dim in enumerate(dims):
            dim_escaped = dim.replace("'", "''")
            f.write(f"INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES ({idx+1}, '{dim_escaped}', {idx*10+10});\n")
            dim_map[dim] = idx + 1
            
        f.write("\n-- Tag Sub-dimensions\n")
        sub_dims = sorted(list(set((t[0], t[1]) for t in all_tags)))
        sub_dim_map = {}
        for idx, (dim, sub) in enumerate(sub_dims):
            sub_escaped = sub.replace("'", "''")
            f.write(f"INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES ({idx+1}, '{sub_escaped}', {dim_map[dim]}, {idx*10+10});\n")
            sub_dim_map[(dim, sub)] = idx + 1
            
        f.write("\n-- Tag Library\n")
        for idx, (dim, sub, tag) in enumerate(all_tags):
            tag_escaped = tag.replace("'", "''")
            f.write(f"INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES ({idx+1}, '{tag_escaped}', {sub_dim_map[(dim, sub)]}, {idx*10+10});\n")

if __name__ == "__main__":
    main()
