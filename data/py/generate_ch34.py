
from docx import Document
from docx.shared import Pt, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml.ns import qn
import os

def set_format(doc):
    section = doc.sections[0]
    section.top_margin = Cm(3.0)
    section.bottom_margin = Cm(2.0)
    section.left_margin = Cm(3.0)
    section.right_margin = Cm(2.0)

def add_heading(doc, text, level):
    p = doc.add_heading('', level=level)
    run = p.add_run(text)
    run.font.color.rgb = None # Black
    if level == 1:
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run.font.name = 'SimSun'
        run._element.rPr.rFonts.set(qn('w:eastAsia'), 'SimSun')
        run.font.size = Pt(22) # Xiao Er
        run.bold = True
    elif level == 2:
        run.font.name = 'SimSun'
        run._element.rPr.rFonts.set(qn('w:eastAsia'), 'SimSun')
        run.font.size = Pt(14) # Si Hao
        run.bold = True
    elif level == 3:
        run.font.name = 'SimSun'
        run._element.rPr.rFonts.set(qn('w:eastAsia'), 'SimSun')
        run.font.size = Pt(12) # Xiao Si
        run.bold = True

def add_body(doc, text):
    p = doc.add_paragraph()
    p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.ONE_POINT_FIVE
    p.paragraph_format.first_line_indent = Pt(24) # Approx 2 chars
    run = p.add_run(text)
    run.font.name = 'SimSun'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), 'SimSun')
    run.font.size = Pt(12) # Xiao Si

doc = Document()
set_format(doc)

# Chapter 3
add_heading(doc, '第三章 基于多标签分类的产业画像模型构建', 1)
add_heading(doc, '3.1 画像数据来源与预处理', 2)
add_heading(doc, '3.1.1 多维企业数据的采集与结构化', 3)
add_body(doc, '在构建区域产业画像模型的过程中，高质量的数据集成是模型泛化能力的基石。本研究以北京市朝阳区生命健康产业链为核心分析对象，构建了覆盖企业全生命周期的多源异构数据采集体系。数据源主要包含政务侧公开数据、市场侧商业数据以及科技创新专项数据。针对多源数据存在的异构性，本研究采用了元数据链接（Metadata Linking）架构。以统一社会信用代码为语义锚点，通过实体对齐算法，实现企业全息数据的逻辑聚合。')
add_heading(doc, '3.1.2 数据清洗与规范化处理', 3)
add_body(doc, '原始数据中不可避免地存在观测噪声、数据缺失与量纲不一等问题。为此，本研究设计了专门的数据预处理算子，包括缺失值智能插补、非结构化文本结构化算子以及特征归一化处理。通过对跨度极大的数值特征执行 Log 对数变换或 Min-Max 归一化，将其映射至 [0, 1] 空间，以消除特征间的量纲偏差。')

add_heading(doc, '3.2 多标签体系设计', 2)
add_heading(doc, '3.2.1 八大维度标签框架设计', 3)
add_body(doc, '本研究突破传统的单一行业归类范式，设计了包含工商基础、经营状况、知识产权、人才资源、资本活跃、创新能力、司法风险、行政处罚在内的八大维度标签框架。这八个维度被定义为刻画企业属性的正交向量，全面覆盖了企业的生命周期。')
add_heading(doc, '3.2.2 标签维度的层级划分', 3)
add_body(doc, '为了实现“宏观-中观-微观”的递归穿透分析，本研究将标签体系设计为“维度-子维度-具体标签”的三级或四级树状结构。例如在“数字医疗”赛道下，细分为“智慧医疗”、“智慧医学影像”等子赛道，支持产业数据的层层下钻。')

add_heading(doc, '3.3 企业微观画像构建及可视化', 2)
add_heading(doc, '3.3.1 基于标签映射的企业特征提取', 3)
add_body(doc, '企业画像的本质是将原始特征向量向语义空间的投影。本研究采用问题转化法中的二元相关法逻辑，针对结构化指标采用硬阈值匹配，针对非结构化文本采用余弦相似度匹配，最终将每个企业映射为一个多维标签特征向量。')
add_heading(doc, '3.3.2 企业全息画像的可视化呈现策略', 3)
add_body(doc, '可视化层采用多组件耦合策略：利用多维雷达图展示企业综合实力的均衡度，利用标签云图直观显示企业的核心优势，利用关系拓扑图展示企业在产业链中的上下游连接关系及投资图谱。')

add_heading(doc, '3.4 产业群体画像构建及可视化', 2)
add_heading(doc, '3.4.1 产业链树谱（328个行业节点）的构建', 3)
add_body(doc, '本研究自顶向下构建了包含 328 个细分行业节点的“全景产业链树谱”。通过递归穿透算法，系统实现了点击父行业即能自动聚合展示所有子行业企业数据的功能，量化了产业链各环节的健康程度。')
add_heading(doc, '3.4.2 产业链上下游环节的聚合与分析', 3)
add_body(doc, '基于产业链树谱的节点落位，本模型能够通过对比“上-中-下”游环节的企业密度与得分分布，自动识别产业集群的脆弱节点，从而为区域产业政策的“补链强链”提供客观的数据锚点。')
add_heading(doc, '3.5 本章小结', 2)
add_body(doc, '本章详细论述了产业画像模型的构建逻辑。通过建立基于元数据链接的多源数据集成架构，设计了八大维度标签体系，并阐述了从微观特征提取到宏观群体聚合的可视化策略，为后续的产业评估打分奠定了坚实的基础。')

# Chapter 4
add_heading(doc, '第四章 产业评估指标体系', 1)
add_heading(doc, '4.1 评估指标构建原则', 2)
add_body(doc, '为了确保评估结果的客观性，本体系遵循科技创新导向、动态性与时效性以及风险一票否决原则。特别针对生命健康产业高知识密集度的特性，提升了创新维度指标的权重占比。')
add_heading(doc, '4.2 基于画像数据的综合评估模型', 2)
add_heading(doc, '4.2.1 评分维度的选取与权重分配', 3)
add_body(doc, '本模型从画像标签库中提炼出创新指数、资本热度、经营潜力及健康程度四个核心评价维度。基于层次分析法，将权重分配为创新能力(0.4)、资本活跃度(0.3)、经营状况(0.2)和合规经营(0.1)。')
add_heading(doc, '4.2.2 基于企业多维数据的总分计算机制', 3)
add_body(doc, '综合得分计算采用线性加权模型结合非线性风险惩罚项：Score = Sum(Di * Wi) * (1 - Penalty)。当企业触发失信被执行或重大行政处罚等负面标签时，系统将通过惩罚系数对其总分进行大幅度衰减，体现评估的严谨性。')

add_heading(doc, '4.3 产业智能评估算法与分析', 2)
add_heading(doc, '4.3.1 多维度标签与评估结果的关联分析', 3)
add_body(doc, '在得出综合评分后，系统利用皮尔逊相关系数进行归因挖掘。分析发现发明专利授权量与融资轮次具有强正相关性，验证了“技术驱动型成长”是朝阳区生命健康产业的核心逻辑。')
add_heading(doc, '4.3.2 基于大模型的辅助诊断算法（AI 诊断）', 3)
add_body(doc, '本系统集成了 DeepSeek API 构建智能诊断模块。通过 RAG 技术，将聚合统计数据转化为结构化 Prompt，由大模型输出包含发展现状分析、短板诊断及靶向招商建议的深度诊断报告。')
add_heading(doc, '4.4 本章小结', 2)
add_body(doc, '本章构建了完整的产业评估指标体系，设计了加权评分模型与风险惩罚机制，并探索了基于大语言模型的智能诊断算法，实现了从数据统计向智能辅助决策的闭环转换。')

output_path = os.path.join('论文', '第三四章_精修规范版.docx')
doc.save(output_path)
