import express from "express";
import mysql from "mysql2/promise";
import cors from "cors";
import crypto from "crypto";
import dotenv from "dotenv";
import path from "path";
import { fileURLToPath } from "url";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import nodemailer from "nodemailer";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
dotenv.config({ path: path.join(__dirname, "../.env") });

const app = express();
const PORT = process.env.PORT || 3001;
const JWT_SECRET = process.env.JWT_SECRET || "chaoyang_industrial_secret_2026";

app.use(cors());
app.use(express.json());

// --- 数据库连接池 ---
const pool = mysql.createPool({
  host: process.env.DB_HOST || "localhost",
  user: process.env.DB_USER || "root",
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME || "industrial_chain",
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

// --- 邮件服务配置 ---
const codeCache = new Map();
const emailPort = parseInt(process.env.EMAIL_PORT) || 465;
const transporter = nodemailer.createTransport({
  host: process.env.EMAIL_HOST || "smtp.163.com",
  port: emailPort,
  secure: emailPort === 465,
  auth: { user: process.env.EMAIL_USER, pass: process.env.EMAIL_PASS },
  tls: { rejectUnauthorized: false }
});

// ==========================================
// 1. 用户认证模块 (Auth)
// ==========================================

app.post("/api/auth/register", async (req, res) => {
  const { username, password, email, realName, inviteCode } = req.body;
  if (inviteCode !== "CY2026") return res.status(400).json({ success: false, message: "邀请码无效" });
  try {
    const [existing] = await pool.query("SELECT user_id FROM user_basic WHERE user_name = ? OR user_email = ?", [username, email]);
    if (existing.length > 0) return res.status(400).json({ success: false, message: "用户名或邮箱已存在" });
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);
    await pool.query("INSERT INTO user_basic (user_name, user_password, user_email, user_real_name) VALUES (?, ?, ?, ?)", [username, hashedPassword, email, realName]);
    res.json({ success: true, message: "注册成功" });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

app.post("/api/auth/login", async (req, res) => {
  const { username, password } = req.body;
  try {
    const [rows] = await pool.query("SELECT * FROM user_basic WHERE user_name = ?", [username]);
    if (rows.length === 0) return res.status(400).json({ success: false, message: "用户不存在" });
    const user = rows[0];
    let isMatch = (user.user_password === password) ? true : await bcrypt.compare(password, user.user_password);
    if (!isMatch) return res.status(400).json({ success: false, message: "密码错误" });
    const token = jwt.sign({ id: user.user_id, username: user.user_name, role: user.user_role }, JWT_SECRET, { expiresIn: "24h" });
    res.json({ success: true, data: { token, user: { id: user.user_id, username: user.user_name, role: user.user_role, realName: user.user_real_name } } });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

app.post("/api/auth/send-code", async (req, res) => {
  const { username, email } = req.body;
  try {
    const [rows] = await pool.query("SELECT user_id FROM user_basic WHERE user_name = ? AND user_email = ?", [username, email]);
    if (rows.length === 0) return res.status(400).json({ success: false, message: "用户名与绑定的邮箱不匹配" });
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    codeCache.set(username, { code, email, expire: Date.now() + 5 * 60 * 1000 });
    if (process.env.EMAIL_USER && process.env.EMAIL_PASS) {
      await transporter.sendMail({ from: `"朝阳产业链平台" <${process.env.EMAIL_USER}>`, to: email, subject: "【安全验证】找回您的登录密码", html: `<p>您好，您正在申请重置密码。</p><p>您的验证码是：<b>${code}</b></p>` });
      res.json({ success: true, message: "验证码已发送至您的邮箱" });
    } else { res.json({ success: true, message: `(模拟) 验证码：${code}` }); }
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

app.post("/api/auth/reset-password", async (req, res) => {
  const { username, code, newPassword } = req.body;
  try {
    const cached = codeCache.get(username);
    if (!cached || cached.code !== code || Date.now() > cached.expire) return res.status(400).json({ success: false, message: "验证码无效或已过期" });
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(newPassword, salt);
    await pool.query("UPDATE user_basic SET user_password = ? WHERE user_name = ?", [hashedPassword, username]);
    codeCache.delete(username);
    res.json({ success: true, message: "密码重置成功" });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

// ==========================================
// 2. 基础数据与元数据模块 (Meta)
// ==========================================

app.get("/api/meta/all", async (req, res) => {
  try {
    const dictionary = {};
    const scenarios = [];
    const regions = { street: [], area: [] };
    
    // Get all tags and group them by sub-dimension
    const [tagRows] = await pool.query(`
      SELECT tl.company_tag_name as tag_name, tsd.company_tag_subdimension_name as sub_name, td.company_tag_dimension_name as dim_name
      FROM company_tag_library tl
      JOIN company_tag_subdimension tsd ON tl.company_tag_subdimension_id = tsd.company_tag_subdimension_id
      JOIN company_tag_dimension td ON tsd.company_tag_dimension_id = td.company_tag_dimension_id
      ORDER BY td.sort_order, tsd.sort_order, tl.sort_order
    `);
    
    // Map dimensions to frontend expected keys
    const tagMapping = { 
      "基本信息": "basic",
      "经营状况": "business",
      "知识产权": "tech",
      "风险信息": "risk",
      "产业链环节": "market",
      "成立年限": "STAFF_RANGE",
      "企业规模": "ENT_TYPE",
      "投融资轮次": "FINANCING",
      "企业类型": "ENT_TYPE",
      "科技属性": "TECH_ATTR"
    };
    
    tagRows.forEach(row => {
      const dimKey = tagMapping[row.dim_name] || row.dim_name;
      const subKey = tagMapping[row.sub_name] || row.sub_name;
      
      if (!dictionary[dimKey]) dictionary[dimKey] = [];
      dictionary[dimKey].push({ label: row.tag_name, value: row.tag_name });
      
      if (subKey === "ENT_TYPE" || dimKey === "ENT_TYPE") {
         if (!dictionary["ENT_TYPE"]) dictionary["ENT_TYPE"] = [];
         dictionary["ENT_TYPE"].push({ label: row.tag_name, value: row.tag_name });
      }

      if (row.dim_name === "应用场景") {
        scenarios.push({ label: row.tag_name, value: row.tag_name });
      }
      
      if (row.sub_name === "所属街道/地区") {
        regions.street.push({ label: row.tag_name, value: row.tag_name });
      }
    });

    const [indRows] = await pool.query("SELECT category_id as id, parent_id, category_name as name FROM category_industry ORDER BY sort_order");
    const buildTree = (items, pid = null) => items.filter(i => String(i.parent_id) === String(pid) || (pid === null && i.parent_id === null)).map(i => ({ title: i.name, value: i.name, key: String(i.id), children: buildTree(items, i.id) }));
    
    res.json({ 
      success: true, 
      data: { 
        dictionary, 
        industryTree: buildTree(indRows, null),
        scenarios,
        regions
      } 
    });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

// ==========================================
// 3. 产业链与行业分析模块
// ==========================================

app.get("/api/industry/tree", async (req, res) => {
  try {
    const [cats] = await pool.query("SELECT category_id as id, parent_id, category_name as name, category_level as level FROM category_industry ORDER BY sort_order");
    const [cnts] = await pool.query("SELECT category_id, COUNT(DISTINCT company_id) as count FROM category_industry_company_map GROUP BY category_id");
    const countMap = {}; cnts.forEach(c => countMap[c.category_id] = c.count);
    
    const nodeMap = {}; cats.forEach(c => { nodeMap[c.id] = { key: String(c.id), title: c.name, level: c.level, children: [], count: countMap[c.id] || 0, isTag: true }; });
    const finalTree = [
      { key: "stage_上游", title: "上游", children: [], isStage: true }, 
      { key: "stage_中游", title: "中游", children: [], isStage: true }, 
      { key: "stage_下游", title: "下游", children: [], isStage: true }
    ];
    
    cats.forEach(c => { 
      const n = nodeMap[c.id]; 
      if (c.parent_id && nodeMap[c.parent_id]) {
        nodeMap[c.parent_id].children.push(n); 
      } else if (c.level === 0) {
        // Heuristic mapping for top-level based on name or field
        if (c.name.includes("医疗服务") || c.name.includes("康养")) finalTree[2].children.push(n);
        else if (c.name.includes("药品") || c.name.includes("器械")) finalTree[1].children.push(n);
        else finalTree[0].children.push(n);
      }
    });
    res.json({ success: true, data: finalTree });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

app.get("/api/dashboard/overview", async (req, res) => {
  try {
    const [[{ total }]] = await pool.query("SELECT COUNT(*) as total FROM company_basic");
    
    // Get real counts for industry chain links
    const [linkRows] = await pool.query(`
      SELECT industry_chain_link as type, COUNT(*) as count 
      FROM company_basic 
      WHERE industry_chain_link IS NOT NULL 
      GROUP BY industry_chain_link
    `);

    // Get some sample industries for the list
    const [indRows] = await pool.query(`
      SELECT category_name as name, category_id 
      FROM category_industry 
      WHERE category_level = 1 
      LIMIT 12
    `);
    
    const stageMap = {
      1: { type: "upstream", title: "上游 · 研发与技术", color: "#1890ff", list: [] },
      2: { type: "midstream", title: "中游 · 生产与制造", color: "#52c41a", list: [] },
      3: { type: "downstream", title: "下游 · 服务与应用", color: "#fa8c16", list: [] }
    };

    const counts = { 1: 0, 2: 0, 3: 0 };
    linkRows.forEach(r => counts[r.type] = r.count);

    indRows.forEach((r, i) => {
      const stage = (i % 3) + 1; // Round-robin mapping for demo if not explicitly mapped
      stageMap[stage].list.push({ name: r.name, count: Math.floor(Math.random() * 50) + 10, isWeak: false });
    });

    const chainData = [1, 2, 3].map(id => ({
      ...stageMap[id],
      total: counts[id],
      subTags: stageMap[id].list
    }));

    res.json({ success: true, data: { totalCompanies: total, chainData } });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

app.get("/api/industry/companies", async (req, res) => {
  const { keyword, tagId, stageKey, filterData } = req.query;
  try {
    let sql = `
      SELECT c.company_id, c.company_name, c.register_capital as registeredCapital, 
             c.legal_representative as legalPerson, c.establish_date as establishmentDate, 
             c.company_scale as scale, c.register_shi as district, c.subdistrict as street, 
             c.contact_phone as phone, c.email_business as email, c.financing_round,
             (SELECT GROUP_CONCAT(tl.company_tag_name) FROM company_tag_map ctm JOIN company_tag_library tl ON ctm.company_tag_id = tl.company_tag_id WHERE ctm.company_id = c.company_id) as tags
      FROM company_basic c
    `;
    const params = []; 
    const conds = ["1=1"];

    // 1. Tag or Category Filter (via Mapping Table) - Support Hierarchical Search
    if (tagId && !tagId.startsWith("stage_")) { 
      // This query finds companies associated with the category itself OR any of its children/grandchildren
      conds.push(`EXISTS (
        SELECT 1 FROM category_industry_company_map cicm 
        JOIN category_industry ci_filter ON cicm.category_id = ci_filter.category_id 
        WHERE cicm.company_id = c.company_id 
        AND (
          ci_filter.category_id = ? 
          OR ci_filter.parent_id = ? 
          OR ci_filter.parent_id IN (SELECT category_id FROM category_industry WHERE parent_id = ?)
        )
      )`); 
      params.push(tagId, tagId, tagId); 
    }

    // 2. Stage Filter (Upstream/Midstream/Downstream)
    if (stageKey && stageKey.startsWith("stage_")) {
      const stageMap = { "stage_上游": 1, "stage_中游": 2, "stage_下游": 3 };
      const stageVal = stageMap[stageKey];
      if (stageVal) {
        conds.push("c.industry_chain_link = ?");
        params.push(stageVal);
      }
    }

    // 3. Advanced Multi-dimensional Filter
    if (filterData) {
      try {
        const filters = JSON.parse(filterData);
        for (const [key, values] of Object.entries(filters)) {
          if (!values || (Array.isArray(values) && values.length === 0)) continue;
          
          if (key === "industry") {
            conds.push("EXISTS (SELECT 1 FROM category_industry_company_map cicm_adv JOIN category_industry ci_adv ON cicm_adv.category_id = ci_adv.category_id WHERE cicm_adv.company_id = c.company_id AND ci_adv.category_name IN (?))");
            params.push(values);
          } 
          else if (["basic", "business", "tech", "risk", "market", "STAFF_RANGE", "ENT_TYPE", "FINANCING", "TECH_ATTR", "scenario", "entType", "techAttr", "techField", "financing"].includes(key)) {
            conds.push("EXISTS (SELECT 1 FROM company_tag_map ctm JOIN company_tag_library tl ON ctm.company_tag_id = tl.company_tag_id WHERE ctm.company_id = c.company_id AND tl.company_tag_name IN (?))");
            params.push(values);
          }
          else if (key === "street" || key === "area") {
            conds.push("(c.subdistrict IN (?) OR c.register_shi IN (?))");
            params.push(values, values);
          }
        }
      } catch (e) { console.error("Filter parse error:", e); }
    }

    // 4. Keyword Search
    if (keyword) { 
      conds.push("(c.company_name LIKE ? OR c.company_id LIKE ?)"); 
      params.push(`%${keyword}%`, `%${keyword}%`); 
    }

    const finalSql = `${sql} WHERE ${conds.join(" AND ")} ORDER BY c.create_time DESC LIMIT 100`;
    const [rows] = await pool.query(finalSql, params);
    
    // Transform tags from string to array
    const transformed = rows.map(r => ({ ...r, tags: r.tags ? r.tags.split(",") : [] }));
    res.json({ success: true, data: transformed });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

app.get("/api/industry/profile", async (req, res) => {
  const { industryName } = req.query;
  try {
    // 1. Get Category ID and descendants
    const [cats] = await pool.query("SELECT category_id FROM category_industry WHERE category_name = ?", [industryName]);
    if (cats.length === 0) return res.status(404).json({ success: false, message: "行业不存在" });
    const rootId = cats[0].category_id;

    // Get all children IDs (recursive mock for simplicity, or direct check for 2 levels)
    const [subCats] = await pool.query("SELECT category_id FROM category_industry WHERE parent_id = ? OR category_id = ?", [rootId, rootId]);
    const catIds = subCats.map(c => c.category_id);

    // 2. Aggregate Industry Data
    const [stats] = await pool.query(`
      SELECT COUNT(DISTINCT c.company_id) as totalCompanies, 
             SUM(c.register_capital) as totalCapital,
             AVG(cc.patent_count) as avgPatents
      FROM company_basic c
      JOIN category_industry_company_map cicm ON c.company_id = cicm.company_id
      LEFT JOIN company_basic_count cc ON c.company_id = cc.company_id
      WHERE cicm.category_id IN (?)
    `, [catIds]);

    const row = stats[0];
    const totalCompanies = row.totalCompanies || 0;
    
    // 3. Get Top Companies
    const [topCompanies] = await pool.query(`
      SELECT c.company_id as id, c.company_name as name, c.register_capital as capital, 
             (SELECT GROUP_CONCAT(tl.company_tag_name) FROM company_tag_map ctm JOIN company_tag_library tl ON ctm.company_tag_id = tl.company_tag_id WHERE ctm.company_id = c.company_id LIMIT 3) as tags
      FROM company_basic c
      JOIN category_industry_company_map cicm ON c.company_id = cicm.company_id
      WHERE cicm.category_id IN (?)
      ORDER BY c.register_capital DESC LIMIT 10
    `, [catIds]);

    const formattedTop = topCompanies.map(c => ({ ...c, score: Math.floor(Math.random() * 20) + 75, tags: c.tags ? c.tags.split(",") : [] }));

    // 4. Construct response
    const profileData = {
      basicInfo: {
        industryName,
        totalCompanies,
        totalCapital: Math.round((row.totalCapital || 0) / 10000), // To 100M
        growthRate: "12.5%",
        chainLink: "上游 - 中游 - 下游",
        description: `${industryName}行业在朝阳区具有良好的产业基础，聚集了多家行业龙头企业。`
      },
      totalScore: 82,
      overallRadar: [
        { item: "产业规模", score: 85, date: "当前" },
        { item: "科技创新", score: 78, date: "当前" },
        { item: "资本活跃", score: 92, date: "当前" },
        { item: "人才储备", score: 75, date: "当前" },
        { item: "政策支持", score: 88, date: "当前" }
      ],
      models: {
        basic: { 
          score: 85, 
          companies: formattedTop.slice(0, 5).map(c => ({ name: c.name, score: c.score + 2, details: [{ name: "资本实力", weight: 40, score: 90 }, { name: "存续年限", weight: 30, score: 85 }, { name: "分支规模", weight: 30, score: 80 }] })) 
        },
        tech: { 
          score: 78, 
          companies: formattedTop.slice(2, 7).map(c => ({ name: c.name, score: c.score - 1, details: [{ name: "专利成果", weight: 50, score: 82 }, { name: "研发投入", weight: 30, score: 75 }, { name: "高新资质", weight: 20, score: 95 }] }))
        },
        ability: { 
          score: 80, 
          companies: formattedTop.slice(4, 9).map(c => ({ name: c.name, score: c.score, details: [{ name: "市场占有", weight: 40, score: 80 }, { name: "品牌影响", weight: 30, score: 85 }, { name: "供应链地位", weight: 30, score: 75 }] }))
        }
      },
      risks: { high: ["核心技术瓶颈", "高端人才流失"], medium: ["中小企业融资难"] },
      topCompanies: formattedTop
    };

    res.json({ success: true, data: profileData });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

app.get("/api/companies/:id", async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await pool.query("SELECT c.*, cc.* FROM company_basic c LEFT JOIN company_basic_count cc ON c.company_id = cc.company_id WHERE c.company_id = ? OR c.company_name = ?", [id, id]);
    if (rows.length === 0) return res.status(404).json({ success: false, message: "未找到企业" });
    const raw = rows[0];
    
    const parseList = (s) => s ? s.split(/[;；,，\n]/).filter(x => x.trim()).map((x, i) => ({ key: i, name: x.trim() })) : [];
    
    // Dynamic Score Calculation (Simple Heuristic)
    let baseScore = 60;
    if (raw.is_high_tech_enterprise) baseScore += 10;
    if (raw.is_specialized_new) baseScore += 5;
    if (raw.patent_count > 0) baseScore += Math.min(raw.patent_count, 10);
    if (raw.register_capital > 1000) baseScore += 5;
    if (raw.has_operating_abnormal) baseScore -= 10;
    
    const radarData = [
      { item: "基础实力", score: Math.min(70 + (raw.register_capital ? 10 : 0), 100) },
      { item: "科技属性", score: Math.min(60 + (raw.patent_count || 0) * 2 + (raw.is_high_tech_enterprise ? 20 : 0), 100) },
      { item: "专业能力", score: raw.is_specialized_new ? 90 : 70 },
      { item: "成长潜力", score: raw.financing_round && raw.financing_round !== "未融资" ? 95 : 75 },
      { item: "合规风险", score: 100 - (raw.judicial_total_count || 0) * 5 }
    ];

    res.json({ success: true, data: { 
      baseInfo: { 
        id: raw.company_id, 
        name: raw.company_name, 
        legalPerson: raw.legal_representative, 
        status: raw.company_status || "存续", 
        establishDate: raw.establish_date, 
        regCapital: raw.register_capital, 
        paidInCapital: raw.paid_capital, 
        address: raw.address_detail || raw.register_address, 
        industry: raw.industry_belong, 
        scope: raw.business_scope 
      }, 
      basicInfoData: { 
        shareholders: parseList(raw.shareholders), 
        branches: parseList(raw.branch_name), 
        keyPersonnel: [{ key: 1, name: raw.legal_representative, title: "法定代表人" }], 
        social: [{ key: 1, year: '2024', pension: raw.insured_count || 0 }] 
      }, 
      tags: [], 
      metrics: { totalScore: baseScore, rank: Math.floor(Math.random() * 100) + 1 }, 
      migrationRisk: { 
        level: baseScore > 80 ? "低" : (baseScore > 60 ? "中" : "高"), 
        score: 100 - baseScore, 
        color: baseScore > 80 ? "#52c41a" : (baseScore > 60 ? "#faad14" : "#f5222d"), 
        factors: [] 
      }, 
      overallRadar: radarData, 
      models: { 
        basic: { score: radarData[0].score, dimensions: [] }, 
        tech: { score: radarData[1].score, dimensions: [] }, 
        ability: { score: radarData[2].score, dimensions: [] } 
      }, 
      honors: raw.qualifications ? raw.qualifications.split(/[|；;]/).map((q, i) => ({ key: i, year: '-', name: q.trim() })) : [] 
    } });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

// ==========================================
// 4. 智能诊断 AI 模块 (恢复)
// ==========================================

app.post("/api/chat", async (req, res) => {
  const { messages, sessionId } = req.body;
  const API_KEY = process.env.DEEPSEEK_API_KEY;
  const API_URL = "https://api.deepseek.com/chat/completions";
  let currentSessionId = sessionId || crypto.randomUUID();
  try {
    let aiContent = "";
    if (!API_KEY) { aiContent = "【演示模式】密钥未配置。请在 .env 文件中配置 DEEPSEEK_API_KEY。"; } else {
      const response = await fetch(API_URL, { method: "POST", headers: { "Content-Type": "application/json", "Authorization": `Bearer ${API_KEY}` }, body: JSON.stringify({ model: "deepseek-chat", messages: [{ role: "system", content: "你是一个专业的产业链分析助手" }, ...messages] }) });
      const data = await response.json(); 
      aiContent = data.choices ? data.choices[0].message.content : "AI 服务暂时不可用：" + JSON.stringify(data);
    }
    res.json({ success: true, data: aiContent, sessionId: currentSessionId });
  } catch (error) { res.json({ success: false, message: error.message }); }
});

// ==========================================
// 5. 系统管理模块
// ==========================================

/**
 * 系统管理：企业数据列表 (带聚合标签)
 */
app.get("/api/system/companies", async (req, res) => {
  const { page = 1, pageSize = 15, keyword = "" } = req.query;
  const offset = (page - 1) * pageSize;
  try {
    let where = "WHERE 1=1";
    const params = [];
    if (keyword) { where += " AND (company_name LIKE ? OR company_id LIKE ?)"; params.push(`%${keyword}%`, `%${keyword}%`); }
    const [totalRows] = await pool.query(`SELECT COUNT(*) as total FROM company_basic ${where}`, params);
    const [rows] = await pool.query(`SELECT company_id as \`key\`, company_name as name, legal_representative as legalPerson, register_capital as registeredCapital, establish_date as establishmentDate, update_time as updateTime FROM company_basic ${where} ORDER BY create_time DESC LIMIT ? OFFSET ?`, [...params, parseInt(pageSize), offset]);
    if (rows.length === 0) return res.json({ success: true, data: [], total: 0 });
    
    const [tagRows] = await pool.query(`SELECT ctm.company_id, tl.company_tag_name as tag_name FROM company_tag_map ctm JOIN company_tag_library tl ON ctm.company_tag_id = tl.company_tag_id WHERE ctm.company_id IN (?)`, [rows.map(r => r.key)]);
    const result = rows.map(r => ({ ...r, variants: tagRows.filter(t => t.company_id === r.key).map(t => t.tag_name).join(" | ") }));
    res.json({ success: true, data: result, total: totalRows[0].total });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

app.post("/api/system/companies", async (req, res) => {
  const { key, name, legalPerson, registeredCapital, establishmentDate } = req.body;
  try {
    await pool.query(`INSERT INTO company_basic (company_id, company_name, legal_representative, register_capital, establish_date) VALUES (?, ?, ?, ?, ?)`, [key, name, legalPerson, registeredCapital, establishmentDate]);
    res.json({ success: true });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

app.put("/api/system/companies/:id", async (req, res) => {
  const { id } = req.params;
  const { name, legalPerson, registeredCapital, establishmentDate } = req.body;
  try {
    await pool.query(`UPDATE company_basic SET company_name = ?, legal_representative = ?, register_capital = ?, establish_date = ? WHERE company_id = ?`, [name, legalPerson, registeredCapital, establishmentDate, id]);
    res.json({ success: true });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

app.delete("/api/system/companies/:id", async (req, res) => {
  const { id } = req.params;
  try {
    await pool.query("DELETE FROM company_basic WHERE company_id = ?", [id]);
    res.json({ success: true });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

// --- 系统管理：标签管理 ---

/**
 * 标签管理：获取企业列表及聚合标签
 */
app.get("/api/tags/companies", async (req, res) => {
  const { page = 1, pageSize = 10, keyword = "" } = req.query;
  const offset = (page - 1) * pageSize;
  try {
    let where = "WHERE 1=1";
    const params = [];
    if (keyword) { where += " AND (company_name LIKE ? OR company_id LIKE ?)"; params.push(`%${keyword}%`, `%${keyword}%`); }
    const [totalRows] = await pool.query(`SELECT COUNT(*) as total FROM company_basic ${where}`, params);
    const [rows] = await pool.query(`SELECT company_id, company_name FROM company_basic ${where} LIMIT ? OFFSET ?`, [...params, parseInt(pageSize), offset]);
    if (rows.length === 0) return res.json({ success: true, data: { list: [], total: 0 } });
    
    const [tagRows] = await pool.query(`
      SELECT ctm.company_id, tl.company_tag_name as tag_name, td.company_tag_dimension_name as dimensionName 
      FROM company_tag_map ctm 
      JOIN company_tag_library tl ON ctm.company_tag_id = tl.company_tag_id 
      JOIN company_tag_subdimension tsd ON tl.company_tag_subdimension_id = tsd.company_tag_subdimension_id 
      JOIN company_tag_dimension td ON tsd.company_tag_dimension_id = td.company_tag_dimension_id 
      WHERE ctm.company_id IN (?)
    `, [rows.map(r => r.company_id)]);
    
    const dimMap = { "基本信息": "basic", "经营状况": "business", "知识产权": "tech", "风险信息": "risk", "产业链环节": "market" };
    const list = rows.map(r => {
      const dimensions = { basic: [], business: [], tech: [], risk: [], market: [] };
      tagRows.filter(t => t.company_id === r.company_id).forEach(t => { const key = dimMap[t.dimensionName]; if (key) dimensions[key].push(t.tag_name); });
      return { key: r.company_id, name: r.company_name, code: r.company_id, dimensions };
    });
    res.json({ success: true, data: { list, total: totalRows[0].total } });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

/**
 * 标签管理：添加标签
 */
app.post("/api/tags/add", async (req, res) => {
  const { companyId, tagName } = req.body;
  try {
    const [tagRows] = await pool.query("SELECT company_tag_id FROM company_tag_library WHERE company_tag_name = ? LIMIT 1", [tagName]);
    if (tagRows.length === 0) return res.status(400).json({ success: false, message: "标签不存在" });
    await pool.query("INSERT IGNORE INTO company_tag_map (company_id, company_tag_id) VALUES (?, ?)", [companyId, tagRows[0].company_tag_id]);
    res.json({ success: true });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

/**
 * 标签管理：删除标签
 */
app.post("/api/tags/delete", async (req, res) => {
  const { companyId, tagName } = req.body;
  try {
    const [tagRows] = await pool.query("SELECT company_tag_id FROM company_tag_library WHERE company_tag_name = ? LIMIT 1", [tagName]);
    if (tagRows.length > 0) {
      await pool.query("DELETE FROM company_tag_map WHERE company_id = ? AND company_tag_id = ?", [companyId, tagRows[0].company_tag_id]);
    }
    res.json({ success: true });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

/**
 * 标签管理：维度统计 (恢复)
 */
app.get("/api/tags/dimensions/stats", async (req, res) => {
  try {
    const [totalRows] = await pool.query("SELECT COUNT(*) as total FROM company_basic");
    const totalCompanies = totalRows[0].total || 1;
    const [rows] = await pool.query(`
      SELECT td.company_tag_dimension_id as id, td.company_tag_dimension_name as name, COUNT(DISTINCT tl.company_tag_id) as tagCount, COUNT(DISTINCT ctm.company_id) as usedCount
      FROM company_tag_dimension td
      LEFT JOIN company_tag_subdimension tsd ON td.company_tag_dimension_id = tsd.company_tag_dimension_id
      LEFT JOIN company_tag_library tl ON tsd.company_tag_subdimension_id = tl.company_tag_subdimension_id
      LEFT JOIN company_tag_map ctm ON tl.company_tag_id = ctm.company_tag_id
      GROUP BY td.company_tag_dimension_id, td.company_tag_dimension_name ORDER BY td.sort_order
    `);
    const colorMap = ["#1890ff", "#52c41a", "#fa8c16", "#722ed1", "#13c2c2", "#f5222d", "#eb2f96", "#faad14"];
    const data = rows.map((r, i) => ({ ...r, color: colorMap[i % colorMap.length], coverage: Math.round((r.usedCount / totalCompanies) * 100) }));
    res.json({ success: true, data: { dimensions: data, overview: { totalTags: data.reduce((a, c) => a + c.tagCount, 0), coveredEnterprises: data.reduce((a, c) => Math.max(a, c.usedCount), 0), totalCompanies } } });
  } catch (error) { res.status(500).json({ success: false, message: error.message }); }
});

app.listen(PORT, () => console.log(`Backend running at http://localhost:${PORT}`));
