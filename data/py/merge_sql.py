
import os

META_FILE = r'data\sql\meta_data.sql'
FINAL_FILE = r'data\sql\init.sql'

def merge():
    schema_content = """-- ==============================================================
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
"""
    with open(FINAL_FILE, 'w', encoding='utf-8') as f:
        f.write(schema_content)
        f.write("\n")
        if os.path.exists(META_FILE):
            with open(META_FILE, 'r', encoding='utf-8') as mf:
                f.write(mf.read())
        print(f"Successfully merged into {FINAL_FILE}")

if __name__ == "__main__":
    merge()
