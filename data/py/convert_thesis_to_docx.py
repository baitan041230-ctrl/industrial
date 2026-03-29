
import re
import os
from docx import Document
from docx.shared import Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

def set_font(run, name='SimSun', size=12, bold=False):
    run.font.name = name
    run._element.rPr.rFonts.set(qn('w:eastAsia'), name)
    run.font.size = Pt(size)
    run.bold = bold

def add_paragraph_with_style(doc, text, level=0):
    p = doc.add_paragraph()
    # Apply spacing
    p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.ONE_POINT_FIVE
    
    if level == 1: # Chapter Title
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_before = Pt(24)
        p.paragraph_format.space_after = Pt(18)
        run = p.add_run(text)
        set_font(run, 'SimSun', 18, True) # 小二号 (approx 18pt in word-standard spacing)
    elif level == 2: # Section Title
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        p.paragraph_format.space_before = Pt(12)
        p.paragraph_format.space_after = Pt(6)
        run = p.add_run(text)
        set_font(run, 'SimSun', 14, True) # 四号
    elif level == 3: # Subsection Title
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        p.paragraph_format.space_before = Pt(6)
        p.paragraph_format.space_after = Pt(6)
        run = p.add_run(text)
        set_font(run, 'SimSun', 12, True) # 小四号
    else: # Body
        p.alignment = WD_ALIGN_PARAGRAPH.LEFT
        p.paragraph_format.first_line_indent = Pt(24) # 2 character indent
        # Clean text from basic markdown (bold/italic) for simple conversion
        clean_text = re.sub(r'\*\*(.*?)\*\*', r'\1', text)
        run = p.add_run(clean_text)
        set_font(run, 'SimSun', 12) # 小四号

def add_table(doc, table_data):
    # Very basic table conversion
    if not table_data: return
    rows = len(table_data)
    cols = len(table_data[0])
    table = doc.add_table(rows=rows, cols=cols)
    table.style = 'Table Grid'
    for i, row_data in enumerate(table_data):
        for j, cell_text in enumerate(row_data):
            cell = table.cell(i, j)
            p = cell.paragraphs[0]
            run = p.add_run(cell_text.strip())
            set_font(run, 'SimSun', 10.5) # 五号

def run_conversion():
    input_md = '论文/毕业论文_初稿_全文.md'
    output_docx = '论文/毕业论文_最终精修定稿.docx'
    
    if not os.path.exists(input_md):
        print("Input file not found.")
        return

    with open(input_md, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    doc = Document()
    
    # Global Style: SimSun for default
    style = doc.styles['Normal']
    style.font.name = 'SimSun'
    style.element.rPr.rFonts.set(qn('w:eastAsia'), 'SimSun')

    in_table = False
    table_buffer = []

    for line in lines:
        line = line.strip()
        if not line:
            if in_table:
                add_table(doc, table_buffer)
                table_buffer = []
                in_table = False
            continue

        # Detect Tables
        if '|' in line and '-' in line and not table_buffer and not in_table:
             # Skip the separator row
             continue
        if '|' in line:
            in_table = True
            cells = [c.strip() for c in line.split('|') if c.strip()]
            if cells:
                table_buffer.append(cells)
            continue
        elif in_table:
            add_table(doc, table_buffer)
            table_buffer = []
            in_table = False

        # Detect Headings
        match_h1 = re.match(r'^# (.*)', line)
        match_h2 = re.match(r'^## (.*)', line)
        match_h3 = re.match(r'^### (.*)', line)

        if match_h1:
            add_paragraph_with_style(doc, match_h1.group(1), 1)
        elif match_h2:
            add_paragraph_with_style(doc, match_h2.group(1), 2)
        elif match_h3:
            add_paragraph_with_style(doc, match_h3.group(1), 3)
        else:
            add_paragraph_with_style(doc, line, 0)

    # Final table flush
    if in_table:
        add_table(doc, table_buffer)

    doc.save(output_docx)
    print(f"Conversion complete: {output_docx}")

if __name__ == "__main__":
    run_conversion()
