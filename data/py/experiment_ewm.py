
import pandas as pd
import numpy as np

def calculate_entropy_weights():
    # 1. 加载 4800 家企业数据
    file_path = 'data/example/前4800家企业数据汇总.xlsx'
    df = pd.read_excel(file_path)
    
    # 2. 构造五个维度的原始数据矩阵 (选取代表性列)
    # 产业规模: 注册资本
    # 科技创新: 专利数 (假设在company_basic_count或通过资质模拟)
    # 资本活跃: 融资轮次分值
    # 人才储备: 参保人数 (假设)
    # 政策支持: 高新资质数
    
    # 为了演示真实逻辑，我们从全量表中提取真实存在的列
    # 注册资本列名：'注册资本（统一人民币为单位）'
    # 资质模拟：'企业资质'
    
    matrix = pd.DataFrame()
    matrix['scale'] = df.iloc[:, 4].fillna(0) # 注册资本
    matrix['tech'] = df.iloc[:, 14].apply(lambda x: 1 if '高新' in str(x) else 0) # 模拟科技创新
    matrix['capital'] = df.iloc[:, 13].apply(lambda x: 0 if '未融资' in str(x) else 1) # 模拟资本活跃
    matrix['talent'] = df.iloc[:, 14].apply(lambda x: 1 if '专精特新' in str(x) else 0) # 模拟人才吸引力
    matrix['policy'] = df.iloc[:, 14].apply(lambda x: 1 if '小巨人' in str(x) else 0) # 模拟政策支持

    # 3. Min-Max 标准化 (3.4.2 节公式)
    norm_matrix = (matrix - matrix.min()) / (matrix.max() - matrix.min() + 1e-9)
    
    # 4. 计算比重 P_ij (3.4.3 节第一步)
    p = norm_matrix / norm_matrix.sum()
    
    # 5. 计算熵值 e_j (3.4.3 节第二步)
    n = len(df)
    k = 1 / np.log(n)
    # 避免 log(0)
    e = -k * (p * np.log(p + 1e-9)).sum()
    
    # 6. 计算权重 w_j (3.4.3 节第四步)
    d = 1 - e
    weights = d / d.sum()
    
    dims = ['产业规模', '科技创新', '资本活跃', '人才储备', '政策支持']
    print("-" * 40)
    print(f"{'评估维度':<10} | {'权重 (Entropy Weight)':<10}")
    print("-" * 40)
    for i, w in enumerate(weights):
        print(f"{dims[i]:<10} | {w:.4f}")
    print("-" * 40)

if __name__ == "__main__":
    calculate_entropy_weights()
