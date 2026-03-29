export interface FilterGroup {
  key: string;
  name: string;
  component: "checkbox" | "treeSelect";
  options?: string[];
  sourceType: "static" | "dictionary" | "list" | "region";
  sourceKey?: string;
}

export interface FilterCategory {
  title: string;
  groups: FilterGroup[];
}

export const FILTER_CONFIG: FilterCategory[] = [
  {
    title: "基本信息",
    groups: [
      {
        key: "industry",
        name: "行业分类",
        component: "treeSelect",
        sourceType: "dictionary",
        sourceKey: "industry",
      },
      {
        key: "establishYears",
        name: "成立年限",
        component: "checkbox",
        sourceType: "static",
        options: ["1年内", "1-5年", "5-10年", "10-15年", "15年以上"],
      },
      {
        key: "entType",
        name: "企业类型",
        component: "checkbox",
        sourceType: "static",
        options: ["国有企业", "集体所有制企业", "股份合作企业", "联营企业", "有限责任公司", "普通合伙", "有限合伙", "股份有限公司", "私营企业", "民营企业", "个体工商户", "港澳台投资", "外商投资", "个人独资企业", "其他"],
      },
      {
        key: "orgType",
        name: "组织类型",
        component: "checkbox",
        sourceType: "static",
        options: ["新三板", "上市公司", "社会组织", "律师事务所", "机关单位", "事业单位", "学校"],
      },
      {
        key: "registerCapital",
        name: "注册资本",
        component: "checkbox",
        sourceType: "static",
        options: ["0-100万", "100-200万", "200-500万", "500-1000万", "1000万以上"],
      },
      {
        key: "paidCapital",
        name: "实缴资本",
        component: "checkbox",
        sourceType: "static",
        options: ["有实缴资本", "无实缴资本", "0-100万", "100-500万", "500-1000万", "1000-5000万", "5000万以上"],
      },
      {
        key: "entScale",
        name: "企业规模",
        component: "checkbox",
        sourceType: "static",
        options: ["大型", "中型", "小型", "微型"],
      },
      {
        key: "isBranch",
        name: "分支机构",
        component: "checkbox",
        sourceType: "static",
        options: ["是分支机构", "非分支机构"],
      },
    ],
  },
  {
    title: "经营状况",
    groups: [
      {
        key: "staffRange",
        name: "员工人数",
        component: "checkbox",
        sourceType: "static",
        options: ["小于50人", "50-99人", "100-499人", "500人以上"],
      },
      {
        key: "insuredRange",
        name: "参保人数",
        component: "checkbox",
        sourceType: "static",
        options: ["小于50人", "50-99人", "100-499人", "500人以上"],
      },
      {
        key: "listingStatus",
        name: "上市状态",
        component: "checkbox",
        sourceType: "static",
        options: ["A股", "中概股", "港股", "科创板", "新三板"],
      },
      {
        key: "aboveScale",
        name: "规上企业",
        component: "checkbox",
        sourceType: "static",
        options: ["规模以上服务业", "规模以上工业", "限额以上批发和零售业", "房地产开发经营业"],
      },
      {
        key: "contactType",
        name: "联系方式",
        component: "checkbox",
        sourceType: "static",
        options: ["有联系电话", "有固定电话", "有手机号", "有联系邮箱"],
      },
      {
        key: "isSmallMicro",
        name: "小微企业",
        component: "checkbox",
        sourceType: "static",
        options: ["是小微企业", "非小微企业"],
      },
      {
        key: "taxpayerType",
        name: "纳税人属性",
        component: "checkbox",
        sourceType: "static",
        options: ["一般纳税人", "非一般纳税人"],
      },
      {
        key: "businessAction",
        name: "经营行为",
        component: "checkbox",
        sourceType: "static",
        options: ["有融资", "有招投标", "有招聘", "有进出口信息"],
      },
    ],
  },
  {
    title: "科技属性",
    groups: [
      {
        key: "techAttr",
        name: "荣誉资质",
        component: "checkbox",
        sourceType: "static",
        options: ["高新企业", "科技型中小企业", "瞪羚企业", "专精特新企业", "专精特新小巨人", "独角兽企业", "潜在独角兽企业", "雏鹰企业", "隐形冠军", "国家级技术创新示范企业", "国家级企业技术中心"],
      },
      {
        key: "intellectual",
        name: "知识产权",
        component: "checkbox",
        sourceType: "static",
        options: ["有专利", "有商标", "有软件著作权", "有作品著作权"],
      },
      {
        key: "otherTech",
        name: "其他能力",
        component: "checkbox",
        sourceType: "static",
        options: ["有制定标准", "有集成电路布图", "有建筑资质", "有微信公众号", "有网址信息", "有ICP备案"],
      },
    ],
  },
  {
    title: "风险监控",
    groups: [
      {
        key: "risk",
        name: "风险过滤",
        component: "checkbox",
        sourceType: "static",
        options: ["无风险", "有经营异常", "有行政处罚", "有法律文书", "有失信被执行", "有动产抵押", "有破产重叠", "有清算信息", "有环保处罚", "有股权冻结", "有被执行人", "有限制高消费"],
      },
    ],
  },
  {
    title: "位置与环节",
    groups: [
      {
        key: "market",
        name: "产业链环节",
        component: "checkbox",
        sourceType: "static",
        options: ["上游", "中游", "下游"],
      },
      {
        key: "street",
        name: "所属街道",
        component: "checkbox",
        sourceType: "static",
        options: ["望京街道", "朝外街道", "劲松街道", "建外街道", "呼家楼街道", "八里庄街道", "三里屯街道", "团结湖街道", "双井街道", "垡头街道", "左家庄街道", "小关街道", "和平街街道", "酒仙桥街道", "首都机场街道", "潘家园街道", "六里屯街道", "麦子店街道", "香河园街道", "亚运村街道", "安贞街道", "大屯街道", "奥运村街道", "东湖街道"],
      },
      {
        key: "area",
        name: "所属地区",
        component: "checkbox",
        sourceType: "static",
        options: ["南磨房地区", "高碑店地区", "将台地区", "太阳宫地区", "小红门地区", "十八里店地区", "三间房地区", "东风地区", "常营地区", "管庄地区", "孙河地区", "王四营地区", "东坝地区", "黑庄户地区", "崔各庄地区", "豆各庄地区", "金盏地区", "平房地区", "来广营地区"],
      },
    ],
  },
  {
    title: "业务场景",
    groups: [
      {
        key: "scenario",
        name: "应用场景",
        component: "checkbox",
        sourceType: "static",
        options: ["健康管理", "患者社区", "健康和疾病咨询", "就诊挂号", "就诊服务", "转诊服务", "诊后服务", "疾病诊断", "疾病治疗", "康复治疗", "疾病预防", "中医科", "口腔科", "眼科", "疼痛科", "辅助科室", "精神科", "行政管理", "后勤支持", "肿瘤", "心血管疾病", "感染性疾病", "内分泌系统疾病", "代谢性疾病", "精神类疾病", "神经系统疾病", "呼吸系统疾病", "血液系统疾病", "消化系统疾病", "眼部疾病", "皮肤疾病", "生殖系统疾病", "罕见病", "泌尿系统疾病", "慢性病", "脑部疾病", "运动系统疾病", "骨科"],
      },
    ],
  },
];
