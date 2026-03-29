
import pandas as pd
import os

# 1. 设置路径
gold_std_path = 'data/example/100家打标结果.xlsx'
full_data_path = 'data/example/前4800家企业数据汇总.xlsx'

def get_real_metrics():
    try:
        # 读取Excel，不使用列名，使用索引
        df_gold = pd.read_excel(gold_std_path)
        df_full = pd.read_excel(full_data_path)
        
        # Gold: Col 0 = Name, Col 8 = Industry Label
        gold_mapping = {}
        for _, row in df_gold.iterrows():
            name = str(row.iloc[0]).strip()
            label = str(row.iloc[8]).strip()
            gold_mapping[name] = label
        
        # Full: Col 1 = Name, Col 19 = Business Scope
        features_mapping = {}
        for _, row in df_full.iterrows():
            name = str(row.iloc[1]).strip()
            scope = str(row.iloc[19])
            features_mapping[name] = scope

        # 定义项目核心打标规则
        KEYWORD_RULES = [
            (['药品', '制药', '抗体', '疫苗', '药学', '药物', '生物制品'], '生物医药'),
            (['器械', '影像', 'MRI', 'CT', '超声', '内窥镜', '耗材', '导管', '假体'], '医疗器械'),
            (['互联网医院', '健康管理', '软件', '平台', '信息化', '大数据', '智能', '算法'], '数字医疗'),
            (['养老', '康养', '护理', '照护', '康复', '养老院'], '康养服务')
        ]

        # 统计指标容器
        stats = {cat: {'tp': 0, 'fp': 0, 'fn': 0, 'support': 0} for _, cat in KEYWORD_RULES}
        stats['其他'] = {'tp': 0, 'fp': 0, 'fn': 0, 'support': 0}

        # 评估
        for name, true_label in gold_mapping.items():
            # 匹配真实标签到我们的分类
            mapped_true = '其他'
            for _, cat in KEYWORD_RULES:
                if cat in true_label:
                    mapped_true = cat
                    break
            
            stats[mapped_true]['support'] += 1
            
            # 获取经营范围特征
            text = features_mapping.get(name, "")
            
            # 执行预测逻辑
            pred_label = "其他"
            for keywords, cat_name in KEYWORD_RULES:
                if any(kw in text for kw in keywords):
                    pred_label = cat_name
                    break
            
            if pred_label == mapped_true:
                stats[mapped_true]['tp'] += 1
            else:
                if pred_label in stats:
                    stats[pred_label]['fp'] += 1
                stats[mapped_true]['fn'] += 1

        # 输出结果
        print("-" * 75)
        print(f"{'行业赛道':<12} | {'样本量':<6} | {'Precision':<10} | {'Recall':<10} | {'F1-Score':<10}")
        print("-" * 75)
        
        all_f1 = []
        all_p = []
        all_r = []
        total_support = 0

        for cat in ['生物医药', '医疗器械', '数字医疗', '康养服务']:
            tp = stats[cat]['tp']
            fp = stats[cat]['fp']
            fn = stats[cat]['fn']
            sup = stats[cat]['support']
            total_support += sup
            
            precision = tp / (tp + fp) if (tp + fp) > 0 else 0
            recall = tp / (tp + fn) if (tp + fn) > 0 else 0
            f1 = 2 * precision * recall / (precision + recall) if (precision + recall) > 0 else 0
            
            all_p.append(precision)
            all_r.append(recall)
            all_f1.append(f1)
            
            print(f"{cat:<12} | {sup:<8} | {precision:<10.4f} | {recall:<10.4f} | {f1:<10.4f}")

        print("-" * 75)
        avg_p = sum(all_p) / 4
        avg_r = sum(all_r) / 4
        avg_f1 = sum(all_f1) / 4
        print(f"{'平均值':<12} | {total_support:<8} | {avg_p:<10.4f} | {avg_r:<10.4f} | {avg_f1:<10.4f}")

    except Exception as e:
        import traceback
        traceback.print_exc()
        print(f"Error: {e}")

if __name__ == "__main__":
    get_real_metrics()
