-- ==============================================================
-- 朝阳区产业链洞察平台 - 数据库初始化脚本 (V2.0 严格 CSV 适配版)
-- ==============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 创建数据库
CREATE DATABASE IF NOT EXISTS industrial_chain DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE industrial_chain;

-- 1. 行业分类表
DROP TABLE IF EXISTS `category_industry`;
CREATE TABLE `category_industry` (
  `category_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '行业分类唯一标识',
  `category_name` VARCHAR(255) NOT NULL COMMENT '行业分类名称',
  `category_level` TINYINT NOT NULL COMMENT '行业分类层级（0-3 级）',
  `category_level_code` VARCHAR(255) DEFAULT NULL COMMENT '行业分类层级编码',
  `category_level_code_parent` VARCHAR(255) DEFAULT NULL COMMENT '行业分类层级编码（父级）',
  `parent_id` BIGINT DEFAULT NULL COMMENT '父级 ID',
  `field_belong` TINYINT DEFAULT 1 COMMENT '所属领域（1:数字医疗，2:康养）',
  `sort_order` INT DEFAULT 0 COMMENT '排序序号',
  PRIMARY KEY (`category_id`),
  UNIQUE KEY `uk_code` (`category_level_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. 产业链节点表
DROP TABLE IF EXISTS `chain_industry`;
CREATE TABLE `chain_industry` (
  `chain_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '产业链节点唯一标识',
  `chain_name` VARCHAR(255) NOT NULL COMMENT '产业链节点名称',
  `chain_des` VARCHAR(255) DEFAULT NULL COMMENT '产业链节点简述',
  PRIMARY KEY (`chain_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. 产业链与行业映射表
DROP TABLE IF EXISTS `chain_industry_category_industry_map`;
CREATE TABLE `chain_industry_category_industry_map` (
  `map_id` BIGINT NOT NULL AUTO_INCREMENT,
  `chain_id` BIGINT NOT NULL,
  `category_id` BIGINT NOT NULL,
  PRIMARY KEY (`map_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. 企业基础信息表
DROP TABLE IF EXISTS `company_basic`;
CREATE TABLE `company_basic` (
  `company_id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '企业唯一标识',
  `company_name` VARCHAR(255) NOT NULL COMMENT '企业名称',
  `company_name_en` VARCHAR(255) DEFAULT NULL COMMENT '企业英文名称',
  `credit_code` CHAR(18) DEFAULT NULL COMMENT '统一社会信用代码',
  `legal_representative` VARCHAR(255) DEFAULT NULL COMMENT '法定代表人',
  `register_number` CHAR(15) DEFAULT NULL COMMENT '注册号',
  `approve_date` DATE DEFAULT NULL COMMENT '核准日期',
  `org_code` CHAR(9) DEFAULT NULL COMMENT '组织机构代码',
  `establish_date` DATE DEFAULT NULL COMMENT '成立日期',
  `business_term` VARCHAR(255) DEFAULT NULL COMMENT '经营期限',
  `business_scope` TEXT DEFAULT NULL COMMENT '经营范围',
  `company_status` VARCHAR(255) DEFAULT NULL COMMENT '经营状态',
  `email_business` VARCHAR(255) DEFAULT NULL COMMENT '企业邮箱（工商）',
  `email_auth` VARCHAR(255) DEFAULT NULL COMMENT '企业邮箱（认证）',
  `website_url` VARCHAR(255) DEFAULT NULL COMMENT '企业网站',
  `contact_phone` VARCHAR(255) DEFAULT NULL COMMENT '联系电话',
  `contact_method` VARCHAR(255) DEFAULT NULL COMMENT '联系方式',
  `recommended_phone` VARCHAR(255) DEFAULT NULL COMMENT '推荐电话',
  `shareholders` TEXT DEFAULT NULL COMMENT '股东信息',
  `register_sheng` VARCHAR(255) DEFAULT NULL COMMENT '注册地（省）',
  `register_shi` VARCHAR(255) DEFAULT NULL COMMENT '注册地（市）',
  `register_xian` VARCHAR(255) DEFAULT NULL COMMENT '注册地（区县）',
  `subdistrict` VARCHAR(255) DEFAULT NULL COMMENT '所属街道/地区',
  `register_capital` DECIMAL(18,4) DEFAULT NULL COMMENT '注册资本（万元）',
  `paid_capital` DECIMAL(18,4) DEFAULT NULL COMMENT '实缴资本（万元）',
  `company_type` VARCHAR(255) DEFAULT NULL COMMENT '企业类型',
  `organization_type` VARCHAR(255) DEFAULT NULL COMMENT '组织类型',
  `investment_type` VARCHAR(255) DEFAULT NULL COMMENT '投资类型',
  `company_scale` VARCHAR(255) DEFAULT NULL COMMENT '企业规模',
  `staff_count` INT DEFAULT NULL COMMENT '员工人数',
  `insured_count` INT DEFAULT NULL COMMENT '参保人数',
  `industry_belong` VARCHAR(255) DEFAULT NULL COMMENT '所属行业（国标）',
  `industry_belong_code` VARCHAR(255) DEFAULT NULL COMMENT '所属行业代码',
  `is_branch` VARCHAR(255) DEFAULT NULL COMMENT '是否为分支机构',
  `branch_id` BIGINT DEFAULT NULL COMMENT '分支机构唯一标识',
  `branch_name` VARCHAR(255) DEFAULT NULL COMMENT '分支机构名称',
  `register_address` VARCHAR(255) DEFAULT NULL COMMENT '企业地址（工商）',
  `address_detail` VARCHAR(255) DEFAULT NULL COMMENT '企业地址（详细）',
  `qualifications` TEXT DEFAULT NULL COMMENT '企业资质/科技属性',
  `is_general_taxpayer` TINYINT DEFAULT NULL COMMENT '是否为一般纳税人',
  `taxpayer_qualifications` VARCHAR(255) DEFAULT NULL COMMENT '纳税人资质',
  `taxpayer_credit_rating` VARCHAR(10) DEFAULT NULL COMMENT '纳税人信用等级',
  `financing_round` VARCHAR(255) DEFAULT NULL COMMENT '投融资轮次',
  `financing_round_date` DATE DEFAULT NULL COMMENT '投融资轮次核准时间',
  `financing_info` TEXT DEFAULT NULL COMMENT '投融资轮次信息',
  `stock_code` VARCHAR(50) DEFAULT NULL COMMENT '股票代码',
  `field_belong` TINYINT DEFAULT NULL COMMENT '所属领域（1:数字医疗，2:康养）',
  `is_high_tech_enterprise` TINYINT DEFAULT NULL COMMENT '是否为高新技术企业',
  `high_tech_cert_date` DATE DEFAULT NULL COMMENT '认证日期',
  `is_micro_enterprise` TINYINT DEFAULT NULL COMMENT '是否为小微企业',
  `has_changed_info` TINYINT DEFAULT NULL COMMENT '是否有变更信息',
  `change_info` TEXT DEFAULT NULL COMMENT '变更信息',
  `has_bidding` TINYINT DEFAULT NULL COMMENT '是否有招投标信息',
  `bidding_info` TEXT DEFAULT NULL COMMENT '招投标信息',
  `has_recruitment` TINYINT DEFAULT NULL COMMENT '是否有招聘信息',
  `recruitment_info` TEXT DEFAULT NULL COMMENT '招聘信息',
  `industry_chain_link` TINYINT DEFAULT NULL COMMENT '产业链环节（1:上游，2:中游，3:下游）',
  `has_software_copyright` TINYINT DEFAULT NULL COMMENT '有无软件著作权',
  `has_work_copyright` TINYINT DEFAULT NULL COMMENT '有无作品著作权',
  `listing_status` TINYINT DEFAULT NULL COMMENT '上市状态',
  `is_specialized_new` TINYINT DEFAULT 0 COMMENT '专精特新中小企业',
  `is_gazelle` TINYINT DEFAULT 0 COMMENT '瞪羚企业',
  `is_tech_small_medium` TINYINT DEFAULT 0 COMMENT '科技型中小企业',
  `is_young_eagle` TINYINT DEFAULT 0 COMMENT '雏鹰企业',
  `is_little_giant` TINYINT DEFAULT 0 COMMENT '专精特新小巨人',
  `is_innovative_small_medium` TINYINT DEFAULT 0 COMMENT '创新型中小企业',
  `has_patent` TINYINT DEFAULT 0 COMMENT '有无专利',
  `has_trademark` TINYINT DEFAULT 0 COMMENT '有无商标',
  `has_legal_instrument` TINYINT DEFAULT 0 COMMENT '有无法律文书',
  `has_dishonest_executor` TINYINT DEFAULT 0 COMMENT '有无失信被执行',
  `has_chattel_mortgage` TINYINT DEFAULT 0 COMMENT '有无动产抵押',
  `has_operating_abnormal` TINYINT DEFAULT 0 COMMENT '有无经营异常',
  `has_admin_penalty` TINYINT DEFAULT 0 COMMENT '有无行政处罚',
  `has_bankruptcy_overlap` TINYINT DEFAULT 0 COMMENT '有无破产重叠',
  `has_liquidation_info` TINYINT DEFAULT 0 COMMENT '有无清算信息',
  `has_env_penalty` TINYINT DEFAULT 0 COMMENT '有无环保处罚',
  `has_equity_freeze` TINYINT DEFAULT 0 COMMENT '有无股权冻结',
  `has_executor` TINYINT DEFAULT 0 COMMENT '有无被执行人',
  `has_limit_consumption` TINYINT DEFAULT 0 COMMENT '有无限制高消费',
  `is_chaoyang_company` TINYINT DEFAULT 0 COMMENT '是否为朝阳区企业',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`company_id`),
  INDEX `idx_company_name` (`company_name`),
  INDEX `idx_credit_code` (`credit_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. 企业统计数据表
DROP TABLE IF EXISTS `company_basic_count`;
CREATE TABLE `company_basic_count` (
  `company_id` BIGINT NOT NULL,
  `branch_count` INT DEFAULT 0,
  `recruit_count` INT DEFAULT 0,
  `software_copyright_count` INT DEFAULT 0,
  `work_copyright_count` INT DEFAULT 0,
  `patent_count` INT DEFAULT 0,
  `trademark_count` INT DEFAULT 0,
  `judicial_cases_count` INT DEFAULT 0,
  `judicial_docs_count` INT DEFAULT 0,
  `judicial_total_count` INT DEFAULT 0,
  `dishonest_executor_count` INT DEFAULT 0,
  `chattel_mortgage_count` INT DEFAULT 0,
  `operating_abnormal_count` INT DEFAULT 0,
  `admin_penalty_count` INT DEFAULT 0,
  `bankruptcy_overlap_count` INT DEFAULT 0,
  `liquidation_info_count` INT DEFAULT 0,
  `env_penalty_count` INT DEFAULT 0,
  `equity_freeze_count` INT DEFAULT 0,
  `executor_count` INT DEFAULT 0,
  PRIMARY KEY (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. 行业分类与企业映射表
DROP TABLE IF EXISTS `category_industry_company_map`;
CREATE TABLE `category_industry_company_map` (
  `map_id` BIGINT NOT NULL AUTO_INCREMENT,
  `category_id` BIGINT NOT NULL,
  `company_id` BIGINT NOT NULL,
  PRIMARY KEY (`map_id`),
  INDEX `idx_cat_id` (`category_id`),
  INDEX `idx_comp_id` (`company_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. 标签维度表
DROP TABLE IF EXISTS `company_tag_dimension`;
CREATE TABLE `company_tag_dimension` (
  `company_tag_dimension_id` BIGINT NOT NULL AUTO_INCREMENT,
  `company_tag_dimension_name` VARCHAR(255) NOT NULL,
  `company_tag_dimension_color` VARCHAR(255) DEFAULT NULL,
  `company_tag_dimension_icon` VARCHAR(255) DEFAULT NULL,
  `company_tag_dimension_des` VARCHAR(255) DEFAULT NULL,
  `sort_order` INT DEFAULT 0,
  PRIMARY KEY (`company_tag_dimension_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. 标签子维度表
DROP TABLE IF EXISTS `company_tag_subdimension`;
CREATE TABLE `company_tag_subdimension` (
  `company_tag_subdimension_id` BIGINT NOT NULL AUTO_INCREMENT,
  `company_tag_subdimension_name` VARCHAR(255) NOT NULL,
  `company_tag_dimension_id` BIGINT NOT NULL,
  `sort_order` INT DEFAULT 0,
  PRIMARY KEY (`company_tag_subdimension_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. 标签库表
DROP TABLE IF EXISTS `company_tag_library`;
CREATE TABLE `company_tag_library` (
  `company_tag_id` BIGINT NOT NULL AUTO_INCREMENT,
  `company_tag_name` VARCHAR(255) NOT NULL,
  `company_tag_subdimension_id` BIGINT NOT NULL,
  `company_tag_level` TINYINT DEFAULT NULL COMMENT '1:国家级, 2:省级, 3:市级',
  `sort_order` INT DEFAULT 0,
  PRIMARY KEY (`company_tag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. 企业标签映射表
DROP TABLE IF EXISTS `company_tag_map`;
CREATE TABLE `company_tag_map` (
  `company_tag_map_id` BIGINT NOT NULL AUTO_INCREMENT,
  `company_id` BIGINT NOT NULL,
  `company_tag_id` BIGINT NOT NULL,
  `source` TINYINT DEFAULT 1 COMMENT '1:手动, 2:自动',
  `confidence` DECIMAL(3,2) DEFAULT 1.00,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `user_id` BIGINT DEFAULT NULL,
  PRIMARY KEY (`company_tag_map_id`),
  INDEX `idx_comp_id` (`company_id`),
  INDEX `idx_tag_id` (`company_tag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. 用户表
DROP TABLE IF EXISTS `user_basic`;
CREATE TABLE `user_basic` (
  `user_id` BIGINT NOT NULL AUTO_INCREMENT,
  `user_name` VARCHAR(255) NOT NULL,
  `user_password` VARCHAR(255) NOT NULL,
  `user_email` VARCHAR(254) DEFAULT NULL,
  `user_phone` CHAR(11) DEFAULT NULL,
  `user_nickname` VARCHAR(255) DEFAULT NULL,
  `user_real_name` VARCHAR(255) DEFAULT NULL,
  `user_avatar` VARCHAR(255) DEFAULT NULL,
  `user_type` VARCHAR(255) DEFAULT NULL COMMENT '所属领域',
  `org_name` VARCHAR(255) DEFAULT NULL,
  `org_id` VARCHAR(255) DEFAULT NULL,
  `dept_name` VARCHAR(255) DEFAULT NULL,
  `dept_id` VARCHAR(255) DEFAULT NULL,
  `is_superuser` TINYINT DEFAULT 0,
  `user_role` VARCHAR(50) DEFAULT 'USER',
  `date_joined` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `last_login_time` DATETIME DEFAULT NULL,
  `user_status` TINYINT DEFAULT 1 COMMENT '0:禁用, 1:正常, 2:待审核',
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_username` (`user_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 初始管理员 (密码: admin123)
INSERT INTO `user_basic` (`user_name`, `user_password`, `user_role`, `is_superuser`) VALUES ('admin', 'admin123', 'ADMIN', 1);

-- 12. 智能诊断对话表 (保留功能)
DROP TABLE IF EXISTS `chat_sessions`;
CREATE TABLE `chat_sessions` (
  `session_id` VARCHAR(50) NOT NULL,
  `title` VARCHAR(255) DEFAULT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`session_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `chat_messages`;
CREATE TABLE `chat_messages` (
  `message_id` INT NOT NULL AUTO_INCREMENT,
  `session_id` VARCHAR(50) NOT NULL,
  `role` ENUM('user', 'assistant') NOT NULL,
  `content` TEXT NOT NULL,
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`message_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SET FOREIGN_KEY_CHECKS = 1;

-- Industry Categories
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (1, '数字医疗', 0, '01', NULL, NULL, 1, 10);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (2, '智慧医疗', 1, '0101', '01', 1, 1, 20);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (3, '智慧CDSS', 2, '010101', '0101', 2, 1, 30);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (4, '主动干预：临床诊断与治疗', 3, '01010101', '010101', 3, 1, 40);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (5, '合理用药管理', 3, '01010102', '010101', 3, 1, 50);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (6, '被动检索：知识库', 3, '01010103', '010101', 3, 1, 60);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (7, '智慧电子病历', 2, '010102', '0101', 2, 1, 70);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (8, '信息化企业', 3, '01010201', '010102', 7, 1, 80);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (9, '云服务提供商', 3, '01010202', '010102', 7, 1, 90);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (10, '健康医疗大数据', 2, '010103', '0101', 2, 1, 100);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (11, '信息化厂商', 3, '01010301', '010103', 10, 1, 110);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (12, '数据处理服务商', 3, '01010302', '010103', 10, 1, 120);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (13, '数据安全服务提供商', 3, '01010303', '010103', 10, 1, 130);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (14, '智能硬件厂商', 3, '01010304', '010103', 10, 1, 140);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (15, '物联网厂商', 3, '01010305', '010103', 10, 1, 150);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (16, '智慧病理', 2, '010104', '0101', 2, 1, 160);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (17, '全切片成像系统与设备', 3, '01010401', '010104', 16, 1, 170);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (18, '独立病理中心', 3, '01010402', '010104', 16, 1, 180);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (19, '辅助病理诊断', 3, '01010403', '010104', 16, 1, 190);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (20, '远程医疗', 2, '010105', '0101', 2, 1, 200);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (21, '信息化系统厂商', 3, '01010501', '010105', 20, 1, 210);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (22, '硬件设备生产商', 3, '01010502', '010105', 20, 1, 220);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (23, '通信服务商', 3, '01010503', '010105', 20, 1, 230);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (24, '智慧医学影像', 2, '010106', '0101', 2, 1, 240);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (25, '人工智能辅助/线上诊断分析平台', 3, '01010601', '010106', 24, 1, 250);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (26, '医学影像存储系统PACS供应商', 3, '01010602', '010106', 24, 1, 260);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (27, '智慧CT', 3, '01010603', '010106', 24, 1, 270);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (28, '智慧DR', 3, '01010604', '010106', 24, 1, 280);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (29, '智慧MRI', 3, '01010605', '010106', 24, 1, 290);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (30, '智慧OCT', 3, '01010606', '010106', 24, 1, 300);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (31, '智慧内窥镜', 3, '01010607', '010106', 24, 1, 310);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (32, '智慧超声', 3, '01010608', '010106', 24, 1, 320);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (33, '独立医学影像中心', 3, '01010609', '010106', 24, 1, 330);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (34, '智慧护理', 2, '010107', '0101', 2, 1, 340);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (35, '专项护理-养老', 3, '01010701', '010107', 34, 1, 350);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (36, '专项护理-慢病管理', 3, '01010702', '010107', 34, 1, 360);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (37, '专项护理-母婴', 3, '01010703', '010107', 34, 1, 370);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (38, '护理资源调配平台', 3, '01010704', '010107', 34, 1, 380);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (39, '智能硬件+护理服务', 3, '01010705', '010107', 34, 1, 390);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (40, '综合家庭护理', 3, '01010706', '010107', 34, 1, 400);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (41, '智慧区域卫生', 2, '010108', '0101', 2, 1, 410);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (42, '区域医疗数据信息中心', 3, '01010801', '010108', 41, 1, 420);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (43, '医疗大数据共享与交换平台', 3, '01010802', '010108', 41, 1, 430);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (44, '医疗线上平台应用系统', 3, '01010803', '010108', 41, 1, 440);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (45, '综合卫生监管平台', 3, '01010804', '010108', 41, 1, 450);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (46, '互联网+健康', 1, '0102', '01', 1, 1, 460);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (47, '互联网医院', 2, '010201', '0102', 46, 1, 470);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (48, '信息化服务商', 3, '01020101', '010201', 47, 1, 480);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (49, '处方流转平台', 3, '01020102', '010201', 47, 1, 490);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (50, '患者管理平台', 3, '01020103', '010201', 47, 1, 500);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (51, '药品流通商', 3, '01020104', '010201', 47, 1, 510);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (52, '互联网保险', 2, '010202', '0102', 46, 1, 520);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (53, 'IOT', 3, '01020201', '010202', 52, 1, 530);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (54, '企业团险', 3, '01020202', '010202', 52, 1, 540);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (55, '保单和理赔服务', 3, '01020203', '010202', 52, 1, 550);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (56, '健康险企', 3, '01020204', '010202', 52, 1, 560);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (57, '比价/线上销售平台', 3, '01020205', '010202', 52, 1, 570);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (58, '网络互助保险平台', 3, '01020206', '010202', 52, 1, 580);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (59, '公共卫生服务', 2, '010203', '0102', 46, 1, 590);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (60, '公卫服务相关智能设备', 3, '01020301', '010203', 59, 1, 600);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (61, '大数据与公卫服务', 3, '01020302', '010203', 59, 1, 610);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (62, '疾病知识科普', 3, '01020303', '010203', 59, 1, 620);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (63, '检验检测', 2, '010204', '0102', 46, 1, 630);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (64, '互联网公司', 3, '01020401', '010204', 63, 1, 640);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (65, '医院内检验机构', 3, '01020402', '010204', 63, 1, 650);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (66, '第三方检验中心', 3, '01020403', '010204', 63, 1, 660);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (67, '医药电商', 2, '010205', '0102', 46, 1, 670);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (68, 'B2B', 3, '01020501', '010205', 67, 1, 680);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (69, 'B2C', 3, '01020502', '010205', 67, 1, 690);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (70, 'O2O', 3, '01020503', '010205', 67, 1, 700);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (71, '患者教育', 2, '010206', '0102', 46, 1, 710);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (72, '其他疾病患教', 3, '01020601', '010206', 71, 1, 720);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (73, '图文在线健康科普', 3, '01020602', '010206', 71, 1, 730);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (74, '患者社区', 3, '01020603', '010206', 71, 1, 740);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (75, '用药指导', 3, '01020604', '010206', 71, 1, 750);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (76, '糖尿病患教', 3, '01020605', '010206', 71, 1, 760);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (77, '肿瘤患教', 3, '01020606', '010206', 71, 1, 770);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (78, '视/音频健康科普', 3, '01020607', '010206', 71, 1, 780);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (79, '家庭医生', 2, '010207', '0102', 46, 1, 790);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (80, '医生在线预约平台', 3, '01020701', '010207', 79, 1, 800);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (81, '家庭医生信息化厂商和签约服务平台', 3, '01020702', '010207', 79, 1, 810);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (82, '诊所与家庭医生', 3, '01020703', '010207', 79, 1, 820);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (83, '数字营销', 2, '010208', '0102', 46, 1, 830);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (84, '医药企业', 3, '01020801', '010208', 83, 1, 840);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (85, '数字营销-以医生为导向', 3, '01020802', '010208', 83, 1, 850);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (86, '数字营销-以患者和消费者为导向', 3, '01020803', '010208', 83, 1, 860);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (87, '硬件和云服务', 3, '01020804', '010208', 83, 1, 870);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (88, '数字疗法', 1, '0103', '01', 1, 1, 880);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (89, '可穿戴设备', 2, '010301', '0103', 88, 1, 890);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (90, '其他可穿戴设备', 3, '01030101', '010301', 89, 1, 900);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (91, '头戴式设备', 3, '01030102', '010301', 89, 1, 910);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (92, '智能手环', 3, '01030103', '010301', 89, 1, 920);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (93, '智能手表', 3, '01030104', '010301', 89, 1, 930);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (94, '智能服饰', 3, '01030105', '010301', 89, 1, 940);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (95, '智能眼镜', 3, '01030106', '010301', 89, 1, 950);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (96, '耳戴式设备', 3, '01030107', '010301', 89, 1, 960);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (97, '胸贴式设备', 3, '01030108', '010301', 89, 1, 970);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (98, '臂戴式设备', 3, '01030109', '010301', 89, 1, 980);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (99, '糖尿病', 2, '010302', '0103', 88, 1, 990);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (100, '其他黑科技', 3, '01030201', '010302', 99, 1, 1000);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (101, '智能胰岛素泵', 3, '01030202', '010302', 99, 1, 1010);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (102, '糖尿病患者服务平台', 3, '01030203', '010302', 99, 1, 1020);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (103, '糖尿病管理App', 3, '01030204', '010302', 99, 1, 1030);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (104, '血糖监测系统', 3, '01030205', '010302', 99, 1, 1040);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (105, '肥胖症', 2, '010303', '0103', 88, 1, 1050);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (106, '体重管理App及管理平台', 3, '01030301', '010303', 105, 1, 1060);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (107, '智能可穿戴设备及其他智能减肥设备', 3, '01030302', '010303', 105, 1, 1070);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (108, '肥胖症治疗器械', 3, '01030303', '010303', 105, 1, 1080);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (109, '哮喘/COPD', 2, '010304', '0103', 88, 1, 1090);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (110, '呼吸监测设备', 3, '01030401', '010304', 109, 1, 1100);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (111, '哮喘/COPD吸入器传感器', 3, '01030402', '010304', 109, 1, 1110);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (112, '哮喘/COPD相关App、线上平台', 3, '01030403', '010304', 109, 1, 1120);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (113, '抑郁症', 2, '010305', '0103', 88, 1, 1130);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (114, '抑郁症诊断和分析', 3, '01030501', '010305', 113, 1, 1140);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (115, '线上轻量级咨询', 3, '01030502', '010305', 113, 1, 1150);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (116, '黑科技数字疗法', 3, '01030503', '010305', 113, 1, 1160);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (117, '高血压', 2, '010306', '0103', 88, 1, 1170);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (118, 'App、线上服务', 3, '01030601', '010306', 117, 1, 1180);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (119, '血压监测分析系统', 3, '01030602', '010306', 117, 1, 1190);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (120, '智能血压计', 3, '01030603', '010306', 117, 1, 1200);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (121, '自闭症', 2, '010307', '0103', 88, 1, 1210);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (122, 'AI及VR/AR治疗', 3, '01030701', '010307', 121, 1, 1220);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (123, '自闭症APP管理', 3, '01030702', '010307', 121, 1, 1230);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (124, '自闭症患者社区', 3, '01030703', '010307', 121, 1, 1240);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (125, '语言/行为康复治疗', 3, '01030704', '010307', 121, 1, 1250);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (126, '前沿技术', 0, '02', NULL, NULL, 1, 1260);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (127, '前沿技术融合', 1, '0201', '02', 126, 1, 1270);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (128, '脑机接口(BCI)', 2, '020101', '0201', 127, 1, 1280);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (129, '侵入式脑机接口', 3, '02010101', '020101', 128, 1, 1290);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (130, '半侵入式/介入式脑机接口', 3, '02010102', '020101', 128, 1, 1300);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (131, '非侵入式脑机接口', 3, '02010103', '020101', 128, 1, 1310);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (132, '人工智能', 2, '020102', '0201', 127, 1, 1320);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (133, 'AI临床试验解决方案', 3, '02010201', '020102', 132, 1, 1330);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (134, 'AI健康管理平台', 3, '02010202', '020102', 132, 1, 1340);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (135, '医疗垂直大模型', 3, '02010203', '020102', 132, 1, 1350);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (136, '价值导向型医疗生态系统构建', 3, '02010204', '020102', 132, 1, 1360);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (137, '医疗器械', 0, '03', NULL, NULL, 1, 1370);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (138, '体外诊断 (IVD)', 1, '0301', '03', 137, 1, 1380);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (139, '生化', 2, '030101', '0301', 138, 1, 1390);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (140, '生化分析仪、试剂等', 3, '03010101', '030101', 139, 1, 1400);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (141, '免疫', 2, '030102', '0301', 138, 1, 1410);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (142, '免疫分析仪、试剂等', 3, '03010201', '030102', 141, 1, 1420);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (143, '分子', 2, '030103', '0301', 138, 1, 1430);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (144, 'PCR仪、基因测序设备等', 3, '03010301', '030103', 143, 1, 1440);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (145, '微生物', 2, '030104', '0301', 138, 1, 1450);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (146, '微生物检测系统、培养箱等', 3, '03010401', '030104', 145, 1, 1460);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (147, '血液、体液', 2, '030105', '0301', 138, 1, 1470);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (148, '血球仪、尿液分析仪等', 3, '03010501', '030105', 147, 1, 1480);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (149, 'POCT', 2, '030106', '0301', 138, 1, 1490);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (150, '便携式血糖仪、快速检测卡等', 3, '03010601', '030106', 149, 1, 1500);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (151, '影像设备', 1, '0302', '03', 137, 1, 1510);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (152, 'X射线成像设备', 2, '030201', '0302', 151, 1, 1520);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (153, 'CT、DR', 3, '03020101', '030201', 152, 1, 1530);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (154, 'DSA', 3, '03020102', '030201', 152, 1, 1540);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (155, '超声诊断设备', 2, '030202', '0302', 151, 1, 1550);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (156, '超声影像诊断设备', 3, '03020201', '030202', 155, 1, 1560);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (157, '超声血管流量计', 3, '03020202', '030202', 155, 1, 1570);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (158, '核磁共振设备', 2, '030203', '0302', 151, 1, 1580);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (159, 'MRI', 3, '03020301', '030203', 158, 1, 1590);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (160, '核医学检查设备', 2, '030204', '0302', 151, 1, 1600);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (161, 'PET-CT', 3, '03020401', '030204', 160, 1, 1610);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (162, '内窥镜检查设备', 2, '030205', '0302', 151, 1, 1620);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (163, '医用内窥镜', 3, '03020501', '030205', 162, 1, 1630);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (164, '血管内超声诊断设备', 3, '03020502', '030205', 162, 1, 1640);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (165, '电凝切割内窥镜', 3, '03020503', '030205', 162, 1, 1650);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (166, '治疗设备', 1, '0303', '03', 137, 1, 1660);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (167, '手术机器人', 2, '030301', '0303', 166, 1, 1670);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (168, '腔镜手术机器人', 3, '03030101', '030301', 167, 1, 1680);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (169, '骨科手术机器人', 3, '03030102', '030301', 167, 1, 1690);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (170, '泛血管介入手术机器人', 3, '03030103', '030301', 167, 1, 1700);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (171, '经自然腔道手术机器人', 3, '03030104', '030301', 167, 1, 1710);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (172, '经皮穿刺手术机器人', 3, '03030105', '030301', 167, 1, 1720);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (173, '能量源设备', 2, '030302', '0303', 166, 1, 1730);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (174, '高频手术设备', 3, '03030201', '030302', 173, 1, 1740);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (175, '激光治疗设备', 3, '03030202', '030302', 173, 1, 1750);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (176, '射频治疗设备', 3, '03030203', '030302', 173, 1, 1760);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (177, '脉冲电场消融设备', 3, '03030204', '030302', 173, 1, 1770);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (178, '超声波治疗设备', 3, '03030205', '030302', 173, 1, 1780);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (179, '放射设备', 2, '030303', '0303', 166, 1, 1790);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (180, '放疗设备', 3, '03030301', '030303', 179, 1, 1800);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (181, '生命信息支持设备', 1, '0304', '03', 137, 1, 1810);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (182, '监护仪', 2, '030401', '0304', 181, 1, 1820);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (183, '监护设备', 3, '03040101', '030401', 182, 1, 1830);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (184, '呼吸机', 2, '030402', '0304', 181, 1, 1840);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (185, '呼吸机', 3, '03040201', '030402', 184, 1, 1850);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (186, '麻醉机', 2, '030403', '0304', 181, 1, 1860);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (187, '麻醉机', 3, '03040301', '030403', 186, 1, 1870);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (188, 'ECMO', 2, '030404', '0304', 181, 1, 1880);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (189, '体外膜肺氧合设备', 3, '03040401', '030404', 188, 1, 1890);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (190, '康复设备', 1, '0305', '03', 137, 1, 1900);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (191, '康复机器人', 2, '030501', '0305', 190, 1, 1910);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (192, '运动康复、视听障碍康复', 3, '03050101', '030501', 191, 1, 1920);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (193, '物理治疗设备', 2, '030502', '0305', 190, 1, 1930);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (194, '声、光、电、磁疗', 3, '03050201', '030502', 193, 1, 1940);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (195, '辅助设备', 1, '0306', '03', 137, 1, 1950);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (196, '诊断辅助软件', 2, '030601', '0306', 195, 1, 1960);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (197, 'AI影像处理软件', 3, '03060101', '030601', 196, 1, 1970);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (198, 'AI决策支持软件', 3, '03060102', '030601', 196, 1, 1980);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (199, 'AI手术计划软件', 3, '03060103', '030601', 196, 1, 1990);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (200, '采用脑机接口技术的医疗器械', 3, '03060104', '030601', 196, 1, 2000);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (201, '应用纳米材料的医疗器械', 3, '03060105', '030601', 196, 1, 2010);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (202, '医疗器械软件（SaMD）', 3, '03060106', '030601', 196, 1, 2020);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (203, '家用医疗设备', 1, '0307', '03', 137, 1, 2030);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (204, '呼吸治疗', 2, '030701', '0307', 203, 1, 2040);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (205, '制氧机、呼吸机', 3, '03070101', '030701', 204, 1, 2050);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (206, '血糖监测', 2, '030702', '0307', 203, 1, 2060);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (207, '血糖仪', 3, '03070201', '030702', 206, 1, 2070);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (208, '健康检测', 2, '030703', '0307', 203, 1, 2080);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (209, '电子血压计', 3, '03070301', '030703', 208, 1, 2090);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (210, '助听设备', 2, '030704', '0307', 203, 1, 2100);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (211, '助听器', 3, '03070401', '030704', 210, 1, 2110);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (212, '高值医用耗材', 1, '0308', '03', 137, 1, 2120);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (213, '血管介入类', 2, '030801', '0308', 212, 1, 2130);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (214, '冠脉介入球囊/支架', 3, '03080101', '030801', 213, 1, 2140);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (215, '外周血管介入', 3, '03080102', '030801', 213, 1, 2150);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (216, '神经血管介入', 3, '03080103', '030801', 213, 1, 2160);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (217, '肺动脉血栓取出系统', 3, '03080104', '030801', 213, 1, 2170);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (218, '非血管介入类', 2, '030802', '0308', 212, 1, 2180);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (219, '内窥镜下耗材', 3, '03080201', '030802', 218, 1, 2190);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (220, '其他介入耗材', 3, '03080202', '030802', 218, 1, 2200);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (221, '植入器械/材料', 1, '0309', '03', 137, 1, 2210);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (222, '有源植入物', 2, '030901', '0309', 221, 1, 2220);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (223, '心脏起搏器', 3, '03090101', '030901', 222, 1, 2230);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (224, '植入式心律转复除颤器', 3, '03090102', '030901', 222, 1, 2240);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (225, '心室辅助装置', 3, '03090103', '030901', 222, 1, 2250);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (226, '脑深部电刺激器', 3, '03090104', '030901', 222, 1, 2260);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (227, '脊髓刺激器', 3, '03090105', '030901', 222, 1, 2270);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (228, '听觉植入物', 3, '03090106', '030901', 222, 1, 2280);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (229, '无源植入物', 2, '030902', '0309', 221, 1, 2290);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (230, '心脏瓣膜', 3, '03090201', '030902', 229, 1, 2300);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (231, '封堵器', 3, '03090202', '030902', 229, 1, 2310);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (232, '关节植入物', 3, '03090203', '030902', 229, 1, 2320);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (233, '脊柱植入物', 3, '03090204', '030902', 229, 1, 2330);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (234, '创伤植入物', 3, '03090205', '030902', 229, 1, 2340);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (235, '运动医学植入器械', 3, '03090206', '030902', 229, 1, 2350);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (236, '整形外科植入物', 3, '03090207', '030902', 229, 1, 2360);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (237, '眼科植入物', 3, '03090208', '030902', 229, 1, 2370);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (238, '其他植入物', 3, '03090209', '030902', 229, 1, 2380);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (239, '低值医用耗材', 1, '0310', '03', 137, 1, 2390);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (240, '注射穿刺类', 2, '031001', '0310', 239, 1, 2400);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (241, '注射器、输液器', 3, '03100101', '031001', 240, 1, 2410);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (242, '医用卫生材料', 2, '031002', '0310', 239, 1, 2420);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (243, '敷料、口罩', 3, '03100201', '031002', 242, 1, 2430);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (244, '医用高分子制品', 2, '031003', '0310', 239, 1, 2440);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (245, '导管、引流袋', 3, '03100301', '031003', 244, 1, 2450);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (246, '装备制造', 1, '0311', '03', 137, 1, 2460);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (247, '制药装备', 2, '031101', '0311', 246, 1, 2470);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (248, '生物反应器/系统', 3, '03110101', '031101', 247, 1, 2480);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (249, '实验室自动化', 3, '03110102', '031101', 247, 1, 2490);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (250, '智慧工厂方案', 3, '03110103', '031101', 247, 1, 2500);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (251, '医疗服务', 0, '04', NULL, NULL, 2, 2510);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (252, '医药商业 / 流通', 1, '0401', '04', 251, 2, 2520);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (253, '医药配送企业', 2, '040101', '0401', 252, 2, 2530);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (254, '医药即时零售', 2, '040102', '0401', 252, 2, 2540);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (255, '平台型', 3, '04010201', '040102', 254, 2, 2550);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (256, '连锁药店 O2O', 3, '04010202', '040102', 254, 2, 2560);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (257, '药企线上渠道 / 合作', 2, '040103', '0401', 252, 2, 2570);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (258, '新品首发 / 旗舰店 / 营销', 3, '04010301', '040103', 257, 2, 2580);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (259, '医药跨境供应链', 2, '040104', '0401', 252, 2, 2590);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (260, '医疗零售', 1, '0402', '04', 251, 2, 2600);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (261, '实体药店', 2, '040201', '0402', 260, 2, 2610);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (262, '连锁药店', 3, '04020101', '040201', 261, 2, 2620);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (263, 'DTP 药房 / 特药房', 3, '04020102', '040201', 261, 2, 2630);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (264, '医药电商', 2, '040202', '0402', 260, 2, 2640);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (265, 'B2B', 3, '04020201', '040202', 264, 2, 2650);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (266, 'B2C', 3, '04020202', '040202', 264, 2, 2660);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (267, 'O2O', 3, '04020203', '040202', 264, 2, 2670);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (268, '药店业务拓展', 2, '040203', '0402', 260, 2, 2680);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (269, '医美服务', 3, '04020301', '040203', 268, 2, 2690);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (270, '中医诊所', 3, '04020302', '040203', 268, 2, 2700);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (271, '严肃医疗', 1, '0403', '04', 251, 2, 2710);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (272, '公立三级', 2, '040301', '0403', 271, 2, 2720);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (273, '公立二级', 2, '040302', '0403', 271, 2, 2730);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (274, '基层公卫', 2, '040303', '0403', 271, 2, 2740);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (275, '民营医院', 2, '040304', '0403', 271, 2, 2750);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (276, '综合医院', 3, '04030401', '040304', 275, 2, 2760);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (277, '专科医院（肿瘤）', 3, '04030402', '040304', 275, 2, 2770);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (278, '专科医院（辅助生殖）', 3, '04030403', '040304', 275, 2, 2780);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (279, '消费医疗', 1, '0404', '04', 251, 2, 2790);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (280, '口腔诊所 / 连锁', 2, '040401', '0404', 279, 2, 2800);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (281, '体检中心 / 健康管理', 2, '040402', '0404', 279, 2, 2810);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (282, '眼科诊所 / 连锁', 2, '040403', '0404', 279, 2, 2820);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (283, '综合眼科集团', 3, '04040301', '040403', 282, 2, 2830);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (284, '垂直眼视光 / 少儿眼科', 3, '04040302', '040403', 282, 2, 2840);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (285, '产后中心 / 母婴护理', 2, '040404', '0404', 279, 2, 2850);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (286, '生殖中心 / 门诊', 2, '040405', '0404', 279, 2, 2860);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (287, '中医诊所 / 连锁', 2, '040406', '0404', 279, 2, 2870);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (288, '医美诊所 / 服务', 2, '040407', '0404', 279, 2, 2880);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (289, '专科诊所 / 连锁（其他）', 2, '040408', '0404', 279, 2, 2890);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (290, '骨科与肌肉健康（数字疗法）', 3, '04040801', '040408', 289, 2, 2900);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (291, '互联网医疗', 1, '0405', '04', 251, 2, 2910);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (292, '综合平台 / 在线诊疗', 2, '040501', '0405', 291, 2, 2920);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (293, '互联网医院', 3, '04050101', '040501', 292, 2, 2930);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (294, 'AI 医疗应用', 3, '04050102', '040501', 292, 2, 2940);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (295, '垂直服务平台', 2, '040502', '0405', 291, 2, 2950);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (296, '互联网 + 护理服务', 3, '04050201', '040502', 295, 2, 2960);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (297, '数字慢病 / 专病管理', 3, '04050202', '040502', 295, 2, 2970);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (298, '第三方中心', 1, '0406', '04', 251, 2, 2980);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (299, '检验中心', 2, '040601', '0406', 298, 2, 2990);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (300, '影像中心', 2, '040602', '0406', 298, 2, 3000);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (301, '病理中心', 2, '040603', '0406', 298, 2, 3010);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (302, '消毒中心', 2, '040604', '0406', 298, 2, 3020);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (303, '第三方消毒供应', 3, '04060401', '040604', 302, 2, 3030);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (304, '血透中心', 2, '040605', '0406', 298, 2, 3040);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (305, '其他第三方服务', 2, '040606', '0406', 298, 2, 3050);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (306, '居家护理 / 上门检测', 3, '04060601', '040606', 305, 2, 3060);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (307, '保险支付', 1, '0407', '04', 251, 2, 3070);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (308, '商业保险', 2, '040701', '0407', 307, 2, 3080);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (309, '健康险产品 / 公司', 3, '04070101', '040701', 308, 2, 3090);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (310, 'TPA / 保险科技', 2, '040702', '0407', 307, 2, 3100);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (311, '保险科技平台 / 服务', 3, '04070201', '040702', 310, 2, 3110);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (312, '药品', 0, '05', NULL, NULL, 1, 3120);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (313, '化学制药', 1, '0501', '05', 312, 1, 3130);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (314, '化学制剂', 2, '050101', '0501', 313, 1, 3140);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (315, '创新小分子药', 3, '05010101', '050101', 314, 1, 3150);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (316, '改良型新药', 3, '05010102', '050101', 314, 1, 3160);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (317, '仿制药', 3, '05010103', '050101', 314, 1, 3170);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (318, '减重领域小分子药', 3, '05010104', '050101', 314, 1, 3180);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (319, '肿瘤靶向小分子药', 3, '05010105', '050101', 314, 1, 3190);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (320, '自免领域小分子药', 3, '05010106', '050101', 314, 1, 3200);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (321, '原料药', 2, '050102', '0501', 313, 1, 3210);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (322, '高端原料药', 3, '05010201', '050102', 321, 1, 3220);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (323, '特色原料药', 3, '05010202', '050102', 321, 1, 3230);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (324, '大宗原料药', 3, '05010203', '050102', 321, 1, 3240);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (325, '多肽原料药', 3, '05010204', '050102', 321, 1, 3250);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (326, '生物制品', 1, '0502', '05', 312, 1, 3260);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (327, '血液制品', 2, '050201', '0502', 326, 1, 3270);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (328, '人血白蛋白', 3, '05020101', '050201', 327, 1, 3280);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (329, '免疫球蛋白', 3, '05020102', '050201', 327, 1, 3290);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (330, '凝血因子', 3, '05020103', '050201', 327, 1, 3300);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (331, '疫苗', 2, '050202', '0502', 326, 1, 3310);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (332, '预防性疫苗（HPV、PCV13）', 3, '05020201', '050202', 331, 1, 3320);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (333, '治疗性疫苗', 3, '05020202', '050202', 331, 1, 3330);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (334, 'mRNA 疫苗', 3, '05020203', '050202', 331, 1, 3340);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (335, '乙肝治疗性疫苗', 3, '05020204', '050202', 331, 1, 3350);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (336, '抗体药物', 2, '050203', '0502', 326, 1, 3360);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (337, '双特异性抗体', 3, '05020301', '050203', 336, 1, 3370);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (338, 'ADC（抗体偶联药物）', 3, '05020302', '050203', 336, 1, 3380);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (339, '双抗 ADC', 3, '05020303', '050203', 336, 1, 3390);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (340, '双载荷 ADC', 3, '05020304', '050203', 336, 1, 3400);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (341, '单克隆抗体', 3, '05020305', '050203', 336, 1, 3410);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (342, '髓系细胞衔接器（MCE）', 3, '05020306', '050203', 336, 1, 3420);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (343, '蛋白药物', 2, '050204', '0502', 326, 1, 3430);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (344, '重组蛋白药物', 3, '05020401', '050204', 343, 1, 3440);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (345, '酶替代疗法', 3, '05020402', '050204', 343, 1, 3450);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (346, '细胞因子', 3, '05020403', '050204', 343, 1, 3460);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (347, '基因治疗', 2, '050205', '0502', 326, 1, 3470);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (348, 'CAR-T（自体 / 通用型 / 体内 CAR-T）', 3, '05020501', '050205', 347, 1, 3480);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (349, 'TIL 疗法', 3, '05020502', '050205', 347, 1, 3490);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (350, '核酸药物（siRNA、mRNA 等）', 3, '05020503', '050205', 347, 1, 3500);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (351, '基因编辑疗法', 3, '05020504', '050205', 347, 1, 3510);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (352, '现货型细胞疗法', 3, '05020505', '050205', 347, 1, 3520);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (353, '中药', 1, '0503', '05', 312, 1, 3530);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (354, '中药饮片', 2, '050301', '0503', 353, 1, 3540);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (355, '传统饮片', 3, '05030101', '050301', 354, 1, 3550);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (356, '配方颗粒', 3, '05030102', '050301', 354, 1, 3560);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (357, '破壁饮片', 3, '05030103', '050301', 354, 1, 3570);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (358, '中成药', 2, '050302', '0503', 353, 1, 3580);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (359, '心脑血管类', 3, '05030201', '050302', 358, 1, 3590);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (360, '呼吸系统类', 3, '05030202', '050302', 358, 1, 3600);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (361, '抗肿瘤辅助类', 3, '05030203', '050302', 358, 1, 3610);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (362, 'AI 药物研', 0, '06', NULL, NULL, 1, 3620);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (363, 'AI 药物研发平台', 1, '0601', '06', 362, 1, 3630);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (364, '小分子 / AI 药物研发平台等', 2, '060101', '0601', 363, 1, 3640);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (365, '小分子 / AI 药物研发平台（如晶泰科技 XtalFold™）', 3, '06010101', '060101', 364, 1, 3650);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (366, 'DNA 编码化合物库技术', 3, '06010102', '060101', 364, 1, 3660);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (367, '一站式 AI 赋能新药研发平台（如腾迈医药 TandemViz™）', 3, '06010103', '060101', 364, 1, 3670);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (368, '计算设计平台（如深势科技 Hermite®）', 3, '06010104', '060101', 364, 1, 3680);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (369, 'AI + 疫苗研发平台', 3, '06010105', '060101', 364, 1, 3690);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (370, 'AI CRO / 技术服务商', 1, '0602', '06', 362, 1, 3700);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (371, 'AI 驱动的口服小分子药物等', 2, '060201', '0602', 370, 1, 3710);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (372, 'AI 驱动的口服小分子药物', 3, '06020101', '060201', 371, 1, 3720);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (373, '代谢增强型细胞疗法（如莱芒生物 MetaOC 平台）', 3, '06020102', '060201', 371, 1, 3730);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (374, 'AI 驱动的大分子药物（如倍华生物抗体平台）', 3, '06020103', '060201', 371, 1, 3740);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (375, 'AI 设计的减重 / 代谢类药物', 3, '06020104', '060201', 371, 1, 3750);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (376, 'AI 辅助临床试验设计', 3, '06020105', '060201', 371, 1, 3760);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (377, '数字化 CRO 服务', 3, '06020106', '060201', 371, 1, 3770);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (378, 'AI 自研管线企业', 1, '0603', '06', 362, 1, 3780);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (379, 'AI 药物研发 SaaS 平台等', 2, '060301', '0603', 378, 1, 3790);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (380, 'AI 药物研发 SaaS 平台（覆盖药物设计、虚拟筛选、成药性预测）', 3, '06030101', '060301', 379, 1, 3800);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (381, 'AI 智能体（如衍因科技在 RNA 药物、IND 申报等场景的嵌入）', 3, '06030102', '060301', 379, 1, 3810);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (382, 'AI 蛋白质设计平台', 3, '06030103', '060301', 379, 1, 3820);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (383, 'AI 设计的抗肿瘤药物', 3, '06030104', '060301', 379, 1, 3830);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (384, 'AI 优化的代谢类药物', 3, '06030105', '060301', 379, 1, 3840);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (385, 'AI 驱动的神经免疫疗法', 3, '06030106', '060301', 379, 1, 3850);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (386, 'AI 软件 / 工具平台', 1, '0604', '06', 362, 1, 3860);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (387, 'AI + 神经免疫疗法等', 2, '060401', '0604', 386, 1, 3870);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (388, 'AI + 神经免疫疗法（如埃格林医药 EG-501）', 3, '06040101', '060401', 387, 1, 3880);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (389, 'AI + 疫苗研发（如智峪生科与沃森生物合作）', 3, '06040102', '060401', 387, 1, 3890);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (390, 'AI + 多肽药物发现平台', 3, '06040103', '060401', 387, 1, 3900);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (391, 'AI + 新型 ADC 化合物库开发', 3, '06040104', '060401', 387, 1, 3910);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (392, 'AI 药物发现平台', 3, '06040105', '060401', 387, 1, 3920);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (393, 'AI 蛋白质设计平台', 3, '06040106', '060401', 387, 1, 3930);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (394, 'AI 临床试验优化平台', 3, '06040107', '060401', 387, 1, 3940);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (395, 'AI 智能体平台', 3, '06040108', '060401', 387, 1, 3950);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (396, 'AI + 特定领域研发', 1, '0605', '06', 362, 1, 3960);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (397, '小分子及抗体类新药研发平台授权等', 2, '060501', '0605', 396, 1, 3970);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (398, '小分子及抗体类新药研发平台授权', 3, '06050101', '060501', 397, 1, 3980);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (399, 'AI 驱动的药物选择平台授权', 3, '06050102', '060501', 397, 1, 3990);
INSERT INTO category_industry (category_id, category_name, category_level, category_level_code, category_level_code_parent, parent_id, field_belong, sort_order) VALUES (400, 'AI 平台用于大分子药物研发', 3, '06050103', '060501', 397, 1, 4000);

-- Tag Dimensions
INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES (1, '产业链环节', 10);
INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES (2, '基本信息', 20);
INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES (3, '应用场景', 30);
INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES (4, '知识产权', 40);
INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES (5, '经营状况', 50);
INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES (6, '行业分类', 60);
INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES (7, '街道地区', 70);
INSERT INTO company_tag_dimension (company_tag_dimension_id, company_tag_dimension_name, sort_order) VALUES (8, '风险信息', 80);

-- Tag Sub-dimensions
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (1, '上游', 1, 10);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (2, '下游', 1, 20);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (3, '中游', 1, 30);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (4, '企业类型', 2, 40);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (5, '企业规模', 2, 50);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (6, '分支机构', 2, 60);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (7, '名称', 2, 70);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (8, '地址信息', 2, 80);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (9, '实缴资本', 2, 90);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (10, '成立年限', 2, 100);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (11, '投融资轮次', 2, 110);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (12, '注册', 2, 120);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (13, '组织类型', 2, 130);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (14, '经营状态', 2, 140);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (15, '统一社会信用代码', 2, 150);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (16, '中医科', 3, 160);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (17, '代谢性疾病', 3, 170);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (18, '健康和疾病咨询', 3, 180);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (19, '健康管理', 3, 190);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (20, '内分泌系统疾病', 3, 200);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (21, '口腔科', 3, 210);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (22, '后勤支持', 3, 220);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (23, '呼吸系统疾病', 3, 230);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (24, '就诊挂号', 3, 240);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (25, '就诊服务', 3, 250);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (26, '康复治疗', 3, 260);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (27, '心血管疾病', 3, 270);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (28, '患者社区', 3, 280);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (29, '感染性疾病', 3, 290);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (30, '慢性病', 3, 300);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (31, '泌尿系统疾病', 3, 310);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (32, '消化系统疾病', 3, 320);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (33, '生殖系统疾病', 3, 330);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (34, '疼痛科', 3, 340);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (35, '疾病治疗', 3, 350);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (36, '疾病诊断', 3, 360);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (37, '疾病预防', 3, 370);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (38, '皮肤疾病', 3, 380);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (39, '眼科', 3, 390);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (40, '眼部疾病', 3, 400);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (41, '神经系统疾病', 3, 410);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (42, '精神科', 3, 420);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (43, '精神类疾病', 3, 430);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (44, '罕见病', 3, 440);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (45, '肿瘤', 3, 450);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (46, '脑部疾病', 3, 460);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (47, '血液系统疾病', 3, 470);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (48, '行政管理', 3, 480);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (49, '诊后服务', 3, 490);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (50, '转诊服务', 3, 500);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (51, '辅助科室', 3, 510);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (52, '运动系统疾病', 3, 520);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (53, '骨科', 3, 530);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (54, '专利信息', 4, 540);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (55, '专利类型（这部分应该在专利详细界面里面-马烨）', 4, 550);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (56, '企业科技属性', 4, 560);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (57, '作品著作权', 4, 570);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (58, '商业特许经营', 4, 580);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (59, '商标信息√', 4, 590);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (60, '备案网站检测', 4, 600);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (61, '建筑资质', 4, 610);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (62, '微信公众号', 4, 620);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (63, '标准制定', 4, 630);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (64, '网址信息', 4, 640);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (65, '资质证书', 4, 650);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (66, '软件著作权', 4, 660);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (67, '集成电路布图', 4, 670);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (68, '高新技术企业', 4, 680);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (69, '一般纳税人', 5, 690);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (70, '上市状态（无）', 5, 700);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (71, '参保人数', 5, 710);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (72, '变更信息', 5, 720);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (73, '员工人数', 5, 730);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (74, '小微企业', 5, 740);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (75, '开户行', 5, 750);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (76, '招投标', 5, 760);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (77, '招聘', 5, 770);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (78, '税务评级', 5, 780);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (79, '空号过滤（替换为同电话企业）', 5, 790);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (80, '联系方式', 5, 800);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (81, '联系邮箱', 5, 810);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (82, '融资信息', 5, 820);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (83, '规上企业（替换为国标行业）', 5, 830);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (84, '进出口信息', 5, 840);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (85, 'AI', 6, 850);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (86, '前沿技术', 6, 860);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (87, '医疗器械', 6, 870);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (88, '医疗服务', 6, 880);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (89, '数字医疗', 6, 890);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (90, '药品', 6, 900);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (91, '地区', 7, 910);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (92, '街道', 7, 920);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (93, '动产抵押', 8, 930);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (94, '失信被执行', 8, 940);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (95, '法律文书', 8, 950);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (96, '清算信息', 8, 960);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (97, '环保处罚', 8, 970);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (98, '破产重叠', 8, 980);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (99, '经营异常', 8, 990);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (100, '股权冻结', 8, 1000);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (101, '行政处罚', 8, 1010);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (102, '被执行人', 8, 1020);
INSERT INTO company_tag_subdimension (company_tag_subdimension_id, company_tag_subdimension_name, company_tag_dimension_id, sort_order) VALUES (103, '限制高消费', 8, 1030);

-- Tag Library
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (1, '名称', 7, 10);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (2, '统一社会信用代码', 15, 20);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (3, '1 年内', 10, 30);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (4, '1-5 年', 10, 40);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (5, '5-10 年', 10, 50);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (6, '10-15 年', 10, 60);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (7, '15 年以上', 10, 70);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (8, '0 万-100 万', 12, 80);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (9, '100 万-200 万', 12, 90);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (10, '200 万- 500 万', 12, 100);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (11, '500 万- 1000 万', 12, 110);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (12, '1000 万以上', 12, 120);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (13, '有实缴资本', 9, 130);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (14, '无实缴资本', 9, 140);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (15, '0 万-100 万', 9, 150);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (16, '100 万-200 万', 9, 160);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (17, '200 万-500 万', 9, 170);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (18, '500 万-1000 万', 9, 180);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (19, '1000 万-5000 万', 9, 190);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (20, '5000 万以上', 9, 200);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (21, '自定义', 9, 210);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (22, '存续', 14, 220);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (23, '国有企业', 4, 230);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (24, '集体所有制企业', 4, 240);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (25, '股份合作企业', 4, 250);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (26, '联营企业', 4, 260);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (27, '有限责任公司', 4, 270);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (28, '普通合伙', 4, 280);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (29, '有限合伙', 4, 290);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (30, '股份有限公司', 4, 300);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (31, '私营企业', 4, 310);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (32, '民营企业', 4, 320);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (33, '个体工商户', 4, 330);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (34, '港澳台投资', 4, 340);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (35, '外商投资', 4, 350);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (36, '全民所有制', 4, 360);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (37, '个人独资企业', 4, 370);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (38, '农民专业合作社（联合社）', 4, 380);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (39, '其他', 4, 390);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (40, '新三板', 13, 400);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (41, '上市公司', 13, 410);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (42, '社会组织', 13, 420);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (43, '律师事务所', 13, 430);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (44, '香港企业', 13, 440);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (45, '台湾企业', 13, 450);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (46, '机关单位', 13, 460);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (47, '事业单位', 13, 470);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (48, '学校', 13, 480);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (49, '不限', 5, 490);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (50, '大型', 5, 500);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (51, '中型', 5, 510);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (52, '小型', 5, 520);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (53, '微型', 5, 530);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (54, '不限', 6, 540);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (55, '是分支机构', 6, 550);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (56, '非分支机构', 6, 560);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (57, '不限', 8, 570);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (58, '有企业地址', 8, 580);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (59, '无企业地址', 8, 590);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (60, '投融资轮次', 11, 600);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (61, '小于 50 人', 73, 610);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (62, '50-99 人', 73, 620);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (63, '100-499 人', 73, 630);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (64, '500 人以上', 73, 640);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (65, '未披露', 73, 650);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (66, '自定义', 73, 660);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (67, '小于 50 人', 71, 670);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (68, '50-99 人', 71, 680);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (69, '100-499 人', 71, 690);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (70, '500 人以上', 71, 700);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (71, '自定义', 71, 710);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (72, 'A 股', 70, 720);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (73, '中概股', 70, 730);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (74, '港股', 70, 740);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (75, '科创板', 70, 750);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (76, '新三板', 70, 760);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (77, '有资质的建筑业', 83, 770);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (78, '规模以上服务业', 83, 780);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (79, '规模以上工业', 83, 790);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (80, '限额以上批发和零售业', 83, 800);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (81, '房地产开发经营业', 83, 810);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (82, '限额以上住宿和餐饮业', 83, 820);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (83, '不限', 80, 830);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (84, '有联系电话', 80, 840);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (85, '有固定电话', 80, 850);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (86, '有手机号', 80, 860);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (87, '不限', 79, 870);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (88, '正常号码', 79, 880);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (89, '不可用或无号码', 79, 890);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (90, '同电话', 79, 900);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (91, '不限', 81, 910);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (92, '有联系邮箱', 81, 920);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (93, '无联系邮箱', 81, 930);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (94, '不限', 74, 940);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (95, '是小微企业', 74, 950);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (96, '非小微企业', 74, 960);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (97, '不限', 72, 970);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (98, '有变更信息', 72, 980);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (99, '无变更信息', 72, 990);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (100, '不限', 69, 1000);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (101, '一般纳税人', 69, 1010);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (102, '非一般纳税人', 69, 1020);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (103, '不限', 82, 1030);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (104, '有融资', 82, 1040);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (105, '无融资', 82, 1050);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (106, '不限', 76, 1060);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (107, '有招投标', 76, 1070);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (108, '无招投标', 76, 1080);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (109, '不限', 77, 1090);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (110, '有招聘', 77, 1100);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (111, '无招聘', 77, 1110);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (112, '不限', 78, 1120);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (113, 'A 级', 78, 1130);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (114, '不限', 84, 1140);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (115, '有进出口信息', 84, 1150);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (116, '无进出口信息', 84, 1160);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (117, '国有大型企业', 75, 1170);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (118, '股份制商业银行', 75, 1180);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (119, '城市商业银行', 75, 1190);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (120, '农业商业银行', 75, 1200);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (121, '发明公布', 55, 1210);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (122, '发明授权', 55, 1220);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (123, '实用新型', 55, 1230);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (124, '外观设计', 55, 1240);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (125, '高新企业', 56, 1250);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (126, '科技型中小企业', 56, 1260);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (127, '瞪羚企业', 56, 1270);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (128, '国家级技术创新示范企业', 56, 1280);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (129, '省级技术创新示范企业', 56, 1290);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (130, '国家级企业技术中心', 56, 1300);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (131, '省级企业技术中心', 56, 1310);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (132, '国家备案众创空间', 56, 1320);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (133, '国家级科技企业孵化器', 56, 1330);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (134, '省级科技企业孵化器', 56, 1340);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (135, '国家火炬计划项目', 56, 1350);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (136, '技术先进型服务企业', 56, 1360);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (137, '民营科技企业', 56, 1370);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (138, '专精特新企业', 56, 1380);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (139, '科技小巨人企业', 56, 1390);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (140, '专精特新小巨人', 56, 1400);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (141, '创新型企业', 56, 1410);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (142, '创新型试点企业', 56, 1420);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (143, '创新型领军企业', 56, 1430);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (144, '雏鹰企业', 56, 1440);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (145, '隐形冠军', 56, 1450);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (146, '牛羚企业', 56, 1460);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (147, '独角兽企业', 56, 1470);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (148, '未来独角兽企业', 56, 1480);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (149, '潜在独角兽企业', 56, 1490);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (150, '种子独角兽企业', 56, 1500);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (151, '进网许可证', 65, 1510);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (152, '排污许可证', 65, 1520);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (153, '采矿权许可证', 65, 1530);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (154, '金融许可证', 65, 1540);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (155, '食品生产许可证', 65, 1550);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (156, '食品经营许可证', 65, 1560);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (157, '不限', 59, 1570);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (158, '有商标', 59, 1580);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (159, '无商标', 59, 1590);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (160, '不限', 54, 1600);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (161, '有专利', 54, 1610);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (162, '无专利', 54, 1620);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (163, '不限', 57, 1630);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (164, '有作品著作权', 57, 1640);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (165, '无作品著作权', 57, 1650);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (166, '不限', 66, 1660);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (167, '有软件著作权', 66, 1670);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (168, '无软件著作权', 66, 1680);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (169, '不限', 68, 1690);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (170, '是高新技术企业', 68, 1700);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (171, '不是高新技术企业', 68, 1710);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (172, '不限', 62, 1720);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (173, '有微信公众号', 62, 1730);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (174, '无微信公众号', 62, 1740);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (175, '不限', 63, 1750);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (176, '有制定标准', 63, 1760);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (177, '无制定标准', 63, 1770);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (178, '有集成电路布图', 67, 1780);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (179, '无集成电路布图', 67, 1790);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (180, '不限', 61, 1800);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (181, '有建筑资质', 61, 1810);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (182, '无建筑资质', 61, 1820);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (183, '不限', 64, 1830);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (184, '有网址信息', 64, 1840);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (185, '无网址信息', 64, 1850);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (186, '不限', 60, 1860);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (187, '有 ICP 备案', 60, 1870);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (188, '无 ICP 备案', 60, 1880);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (189, '不限', 58, 1890);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (190, '有商业特许经营', 58, 1900);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (191, '无商业特许经营', 58, 1910);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (192, '不限', 94, 1920);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (193, '有失信被执行', 94, 1930);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (194, '无失信被执行', 94, 1940);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (195, '不限', 93, 1950);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (196, '有动产抵押', 93, 1960);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (197, '无动产抵押', 93, 1970);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (198, '不限', 99, 1980);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (199, '有经营异常', 99, 1990);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (200, '无经营异常', 99, 2000);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (201, '不限', 95, 2010);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (202, '有法律文书', 95, 2020);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (203, '无法律文书', 95, 2030);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (204, '不限', 101, 2040);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (205, '有行政处罚', 101, 2050);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (206, '无行政处罚', 101, 2060);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (207, '不限', 98, 2070);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (208, '有破产重叠', 98, 2080);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (209, '无破产重叠', 98, 2090);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (210, '不限', 96, 2100);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (211, '有清算信息', 96, 2110);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (212, '无清算信息', 96, 2120);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (213, '不限', 97, 2130);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (214, '有环保处罚', 97, 2140);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (215, '无环保处罚', 97, 2150);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (216, '不限', 100, 2160);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (217, '有股权冻结', 100, 2170);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (218, '无股权冻结', 100, 2180);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (219, '不限', 102, 2190);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (220, '有被执行人', 102, 2200);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (221, '无被执行人', 102, 2210);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (222, '不限', 103, 2220);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (223, '有限制高消费', 103, 2230);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (224, '无限制高消费', 103, 2240);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (225, '朝外街道', 92, 2250);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (226, '劲松街道', 92, 2260);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (227, '建外街道', 92, 2270);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (228, '呼家楼街道', 92, 2280);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (229, '八里庄街道', 92, 2290);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (230, '三里屯街道', 92, 2300);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (231, '团结湖街道', 92, 2310);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (232, '双井街道', 92, 2320);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (233, '垡头街道', 92, 2330);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (234, '左家庄街道', 92, 2340);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (235, '小关街道', 92, 2350);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (236, '和平街街道', 92, 2360);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (237, '酒仙桥街道', 92, 2370);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (238, '首都机场街道', 92, 2380);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (239, '潘家园街道', 92, 2390);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (240, '六里屯街道', 92, 2400);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (241, '麦子店街道', 92, 2410);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (242, '香河园街道', 92, 2420);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (243, '亚运村街道', 92, 2430);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (244, '望京街道', 92, 2440);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (245, '安贞街道', 92, 2450);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (246, '大屯街道', 92, 2460);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (247, '奥运村街道', 92, 2470);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (248, '东湖街道', 92, 2480);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (249, '南磨房地区', 91, 2490);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (250, '高碑店地区', 91, 2500);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (251, '将台地区', 91, 2510);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (252, '太阳宫地区', 91, 2520);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (253, '小红门地区', 91, 2530);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (254, '十八里店地区', 91, 2540);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (255, '三间房地区', 91, 2550);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (256, '东风地区', 91, 2560);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (257, '常营地区', 91, 2570);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (258, '管庄地区', 91, 2580);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (259, '孙河地区', 91, 2590);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (260, '王四营地区', 91, 2600);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (261, '东坝地区', 91, 2610);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (262, '黑庄户地区', 91, 2620);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (263, '崔各庄地区', 91, 2630);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (264, '豆各庄地区', 91, 2640);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (265, '金盏地区', 91, 2650);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (266, '平房地区', 91, 2660);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (267, '来广营地区', 91, 2670);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (268, '智慧医疗', 89, 2680);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (269, '互联网+健康', 89, 2690);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (270, '数字疗法', 89, 2700);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (271, '前沿技术融合', 86, 2710);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (272, '体外诊断 (IVD)', 87, 2720);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (273, '影像设备', 87, 2730);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (274, '治疗设备', 87, 2740);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (275, '生命信息支持设备', 87, 2750);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (276, '康复设备', 87, 2760);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (277, '辅助设备', 87, 2770);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (278, '家用医疗设备', 87, 2780);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (279, '高值医用耗材', 87, 2790);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (280, '植入器械/材料', 87, 2800);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (281, '低值医用耗材', 87, 2810);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (282, '装备制造', 87, 2820);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (283, '医药商业 / 流通', 88, 2830);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (284, '医疗零售', 88, 2840);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (285, '严肃医疗', 88, 2850);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (286, '消费医疗', 88, 2860);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (287, '互联网医疗', 88, 2870);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (288, '第三方中心', 88, 2880);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (289, '保险支付', 88, 2890);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (290, '化学制药', 90, 2900);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (291, '生物制品', 90, 2910);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (292, '中药', 90, 2920);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (293, 'AI 药物研发平台', 85, 2930);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (294, 'AI CRO / 技术服务商', 85, 2940);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (295, 'AI 自研管线企业', 85, 2950);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (296, 'AI 软件 / 工具平台', 85, 2960);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (297, 'AI + 特定领域研发', 85, 2970);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (298, '健康管理', 19, 2980);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (299, '患者社区', 28, 2990);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (300, '健康和疾病咨询', 18, 3000);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (301, '就诊挂号', 24, 3010);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (302, '就诊服务', 25, 3020);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (303, '转诊服务', 50, 3030);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (304, '诊后服务', 49, 3040);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (305, '疾病诊断', 36, 3050);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (306, '疾病治疗', 35, 3060);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (307, '康复治疗', 26, 3070);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (308, '疾病预防', 37, 3080);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (309, '中医科', 16, 3090);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (310, '口腔科', 21, 3100);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (311, '眼科', 39, 3110);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (312, '疼痛科', 34, 3120);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (313, '辅助科室', 51, 3130);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (314, '精神科', 42, 3140);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (315, '行政管理', 48, 3150);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (316, '后勤支持', 22, 3160);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (317, '肿瘤', 45, 3170);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (318, '心血管疾病', 27, 3180);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (319, '感染性疾病', 29, 3190);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (320, '内分泌系统疾病', 20, 3200);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (321, '代谢性疾病', 17, 3210);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (322, '精神类疾病', 43, 3220);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (323, '神经系统疾病', 41, 3230);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (324, '呼吸系统疾病', 23, 3240);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (325, '血液系统疾病', 47, 3250);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (326, '消化系统疾病', 32, 3260);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (327, '眼部疾病', 40, 3270);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (328, '皮肤疾病', 38, 3280);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (329, '生殖系统疾病', 33, 3290);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (330, '罕见病', 44, 3300);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (331, '泌尿系统疾病', 31, 3310);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (332, '慢性病', 30, 3320);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (333, '脑部疾病', 46, 3330);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (334, '运动系统疾病', 52, 3340);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (335, '骨科', 53, 3350);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (336, '上游', 1, 3360);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (337, '中游', 3, 3370);
INSERT INTO company_tag_library (company_tag_id, company_tag_name, company_tag_subdimension_id, sort_order) VALUES (338, '下游', 2, 3380);
