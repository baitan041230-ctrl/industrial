
import os
from docx import Document
from docx.shared import Pt, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml.ns import qn
from docx.oxml import OxmlElement

def set_font(run, name='SimSun', size=12, bold=False, color=None):
    run.font.name = name
    # Logic for east asia fonts
    r = run._element
    rPr = r.get_or_add_rPr()
    rFonts = OxmlElement('w:rFonts')
    rFonts.set(qn('w:ascii'), 'Times New Roman')
    rFonts.set(qn('w:hAnsi'), 'Times New Roman')
    rFonts.set(qn('w:eastAsia'), name)
    rPr.append(rFonts)
    run.font.size = Pt(size)
    run.bold = bold
    if color:
        run.font.color.rgb = color

def apply_university_styles(doc_path, output_path):
    doc = Document(doc_path)
    
    # Page setup
    sections = doc.sections
    for section in sections:
        section.top_margin = Inches(1.18) # 3cm
        section.bottom_margin = Inches(0.79) # 2cm
        section.left_margin = Inches(1.18) # 3cm
        section.right_margin = Inches(0.79) # 2cm

    black = RGBColor(0, 0, 0)

    for para in doc.paragraphs:
        # 1. Heading 1 (Chapters)
        if para.style.name.startswith('Heading 1'):
            para.alignment = WD_ALIGN_PARAGRAPH.CENTER
            para.paragraph_format.space_before = Pt(24)
            para.paragraph_format.space_after = Pt(18)
            para.paragraph_format.line_spacing = 1.5
            for run in para.runs:
                set_font(run, 'SimHei', 18, True, black) # 小二 黑体 黑色
        
        # 2. Heading 2 (Sections)
        elif para.style.name.startswith('Heading 2'):
            para.alignment = WD_ALIGN_PARAGRAPH.LEFT
            para.paragraph_format.space_before = Pt(12)
            para.paragraph_format.space_after = Pt(6)
            para.paragraph_format.line_spacing = 1.5
            for run in para.runs:
                set_font(run, 'SimSun', 14, True, black) # 四号 宋体加粗 黑色
        
        # 3. Heading 3 (Subsections)
        elif para.style.name.startswith('Heading 3'):
            para.alignment = WD_ALIGN_PARAGRAPH.LEFT
            para.paragraph_format.line_spacing = 1.5
            for run in para.runs:
                set_font(run, 'SimSun', 12, True, black) # 小四 宋体加粗 黑色
        
        # 4. Normal Text (Body)
        else:
            if not para.text.strip(): continue
            para.alignment = WD_ALIGN_PARAGRAPH.LEFT
            para.paragraph_format.line_spacing = 1.5
            para.paragraph_format.first_line_indent = Pt(24)
            for run in para.runs:
                # Math objects might not have colors, let's try to set black for all text runs
                set_font(run, 'SimSun', 12, False, black) # 小四 宋体 黑色

    # 5. Tables
    for table in doc.tables:
        for row in table.rows:
            for cell in row.cells:
                for paragraph in cell.paragraphs:
                    paragraph.paragraph_format.line_spacing = 1.0
                    for run in paragraph.runs:
                        set_font(run, 'SimSun', 10.5, False, black)

    doc.save(output_path)
    print(f"Professional university style (Pure Black) applied: {output_path}")

if __name__ == "__main__":
    temp_docx = '论文/temp_raw.docx'
    final_docx = '论文/毕业论文_最终实证定稿_V3.docx'
    if os.path.exists(temp_docx):
        apply_university_styles(temp_docx, final_docx)
    else:
        print("Temp docx not found.")
