import re
import os
from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml.ns import qn

def set_font(run, font_name, east_asia_font='宋体', size=Pt(12), bold=False):
    run.font.name = font_name
    run._element.rPr.rFonts.set(qn('w:eastAsia'), east_asia_font)
    run.font.size = size
    run.font.bold = bold

def create_thesis_docx(md_path, docx_path):
    doc = Document()
    
    # --- Page Setup ---
    section = doc.sections[0]
    section.page_width = Cm(21.0)
    section.page_height = Cm(29.7)
    section.top_margin = Cm(3)
    section.bottom_margin = Cm(2)
    section.left_margin = Cm(3)
    section.right_margin = Cm(2)
    section.header_distance = Cm(2)
    section.footer_distance = Cm(1)

    with open(md_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Split content into parts
    lines = content.split('\n')
    
    in_abstract_cn = False
    in_abstract_en = False
    
    for line in lines:
        line = line.strip()
        if not line:
            continue
            
        # Headers
        if line.startswith('# '):
            title = line[2:].strip()
            p = doc.add_paragraph()
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            run = p.add_run(title)
            set_font(run, '宋体', '宋体', size=Pt(18), bold=True) # 小二
            p.paragraph_format.space_before = Pt(12)
            p.paragraph_format.space_after = Pt(12)
            p.paragraph_format.line_spacing = 1.5
            
        elif line.startswith('## '):
            title = line[3:].strip()
            p = doc.add_paragraph()
            run = p.add_run(title)
            set_font(run, '宋体', '宋体', size=Pt(14), bold=True) # 四号
            p.paragraph_format.space_before = Pt(6)
            p.paragraph_format.space_after = Pt(6)
            p.paragraph_format.line_spacing = 1.5
            
        elif line.startswith('### '):
            title = line[4:].strip()
            p = doc.add_paragraph()
            run = p.add_run(title)
            set_font(run, '宋体', '宋体', size=Pt(12), bold=True) # 小四
            p.paragraph_format.space_before = Pt(6)
            p.paragraph_format.space_after = Pt(6)
            p.paragraph_format.line_spacing = 1.5
            
        elif line.startswith('**关键词**') or line.startswith('关键词：'):
            p = doc.add_paragraph()
            run = p.add_run("关键词：")
            set_font(run, '宋体', '宋体', size=Pt(12), bold=True)
            kw_content = line.split('：')[-1] if '：' in line else line.split('关键词')[-1]
            run2 = p.add_run(kw_content)
            set_font(run2, '宋体', '宋体', size=Pt(12))
            p.paragraph_format.line_spacing = 1.5
            
        elif line.startswith('KEY WORDS'):
            p = doc.add_paragraph()
            run = p.add_run("KEY WORDS: ")
            set_font(run, 'Times New Roman', '宋体', size=Pt(12), bold=True)
            kw_content = line.split(':')[-1]
            run2 = p.add_run(kw_content)
            set_font(run2, 'Times New Roman', '宋体', size=Pt(12))
            p.paragraph_format.line_spacing = 1.5

        else:
            # Body text
            p = doc.add_paragraph()
            p.paragraph_format.first_line_indent = Pt(24) # 2 characters indent for 小四 (12pt)
            p.paragraph_format.line_spacing = 1.5
            p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
            
            # Simple markdown bold/italic/formula parsing (optional, but good for accuracy)
            # For now, let's treat as plain text for stability unless we find $ or **
            run = p.add_run(line)
            
            # Detect English Abstract parts for Times New Roman
            is_english = any(char.isalpha() for char in line) and not any('\u4e00' <= char <= '\u9fff' for char in line)
            if is_english or "ABSTRACT" in line:
                set_font(run, 'Times New Roman', '宋体', size=Pt(12))
            else:
                set_font(run, '宋体', '宋体', size=Pt(12)) # 小四

    # Save
    doc.save(docx_path)
    print(f"Successfully generated {docx_path}")

if __name__ == "__main__":
    md_file = r'论文/毕业论文_初稿_全文.md'
    output_file = r'论文/毕业论文_基于规范格式_最终版.docx'
    create_thesis_docx(md_file, output_file)
