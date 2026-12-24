-- AI营销之家 V1.0 MySQL 8.0 schema
-- Charset: utf8mb4. No fabricated seed metrics are included.
CREATE DATABASE IF NOT EXISTS ai_marketing_home CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE ai_marketing_home;

CREATE TABLE IF NOT EXISTS admin_users (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(80) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  display_name VARCHAR(120) NOT NULL,
  status ENUM('active','disabled') NOT NULL DEFAULT 'active',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS source_records (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  source_name VARCHAR(255) NOT NULL,
  source_url TEXT NOT NULL,
  source_type ENUM('official','media','research','user_submission','other') NOT NULL DEFAULT 'other',
  published_at DATETIME NULL,
  collected_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  verified_at DATETIME NULL,
  verification_status ENUM('pending','verified','rejected','expired') NOT NULL DEFAULT 'pending',
  verifier_id BIGINT UNSIGNED NULL,
  notes TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_source_status (verification_status),
  CONSTRAINT fk_source_verifier FOREIGN KEY (verifier_id) REFERENCES admin_users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS categories (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  parent_id BIGINT UNSIGNED NULL,
  entity_type ENUM('product','company','brand','case','article') NOT NULL,
  name VARCHAR(120) NOT NULL,
  slug VARCHAR(140) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  status ENUM('active','inactive') NOT NULL DEFAULT 'active',
  UNIQUE KEY uq_category_type_slug (entity_type, slug),
  CONSTRAINT fk_category_parent FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS products (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(180) NOT NULL UNIQUE,
  vendor_company_id BIGINT UNSIGNED NULL,
  summary VARCHAR(600) NULL,
  description LONGTEXT NULL,
  official_url VARCHAR(1000) NULL,
  pricing_model VARCHAR(120) NULL,
  price_description TEXT NULL,
  market_scope ENUM('china','global','both','unknown') NOT NULL DEFAULT 'unknown',
  status ENUM('draft','review','published','archived') NOT NULL DEFAULT 'draft',
  verification_status ENUM('pending','partially_verified','verified','expired') NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_product_status (status, verification_status),
  CONSTRAINT fk_product_vendor FOREIGN KEY (vendor_company_id) REFERENCES companies(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS companies (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(180) NOT NULL UNIQUE,
  website VARCHAR(1000) NULL,
  country_region VARCHAR(120) NULL,
  description LONGTEXT NULL,
  business_scope TEXT NULL,
  status ENUM('draft','review','published','archived') NOT NULL DEFAULT 'draft',
  verification_status ENUM('pending','partially_verified','verified','expired') NOT NULL DEFAULT 'pending',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_company_status (status, verification_status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS brands (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(180) NOT NULL UNIQUE,
  industry VARCHAR(160) NULL,
  website VARCHAR(1000) NULL,
  description LONGTEXT NULL,
  status ENUM('draft','review','published','archived') NOT NULL DEFAULT 'draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cases (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(300) NOT NULL,
  slug VARCHAR(180) NOT NULL UNIQUE,
  brand_id BIGINT UNSIGNED NULL,
  industry VARCHAR(160) NULL,
  objective TEXT NULL,
  approach LONGTEXT NULL,
  outcome LONGTEXT NULL,
  evidence_notes LONGTEXT NULL,
  permission_status ENUM('public_source','authorized','restricted','unknown') NOT NULL DEFAULT 'unknown',
  status ENUM('draft','review','published','archived') NOT NULL DEFAULT 'draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_case_brand FOREIGN KEY (brand_id) REFERENCES brands(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS evaluations (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  product_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(255) NOT NULL,
  methodology_version VARCHAR(40) NOT NULL,
  product_version VARCHAR(120) NULL,
  test_date DATE NOT NULL,
  test_conditions LONGTEXT NOT NULL,
  sample_size INT UNSIGNED NULL,
  raw_results LONGTEXT NULL,
  score DECIMAL(5,2) NULL,
  limitations LONGTEXT NULL,
  conflict_disclosure TEXT NULL,
  status ENUM('draft','review','published','withdrawn') NOT NULL DEFAULT 'draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_evaluation_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT,
  INDEX idx_evaluation_product_date (product_id, test_date)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS entity_sources (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  entity_type ENUM('product','company','brand','case','evaluation') NOT NULL,
  entity_id BIGINT UNSIGNED NOT NULL,
  source_id BIGINT UNSIGNED NOT NULL,
  relation_note VARCHAR(500) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_entity_source (entity_type, entity_id, source_id),
  CONSTRAINT fk_entity_source_source FOREIGN KEY (source_id) REFERENCES source_records(id) ON DELETE RESTRICT,
  INDEX idx_entity_lookup (entity_type, entity_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS articles (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(300) NOT NULL,
  slug VARCHAR(180) NOT NULL UNIQUE,
  article_type ENUM('news','analysis','interview','research','guide') NOT NULL,
  summary VARCHAR(800) NULL,
  body LONGTEXT NOT NULL,
  author_name VARCHAR(120) NULL,
  published_at DATETIME NULL,
  status ENUM('draft','review','published','archived') NOT NULL DEFAULT 'draft',
  seo_title VARCHAR(300) NULL,
  seo_description VARCHAR(600) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_article_type_status_date (article_type, status, published_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_logs (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  admin_user_id BIGINT UNSIGNED NULL,
  action VARCHAR(100) NOT NULL,
  entity_type VARCHAR(80) NOT NULL,
  entity_id BIGINT UNSIGNED NULL,
  before_json JSON NULL,
  after_json JSON NULL,
  ip_address VARCHAR(64) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_audit_admin FOREIGN KEY (admin_user_id) REFERENCES admin_users(id) ON DELETE SET NULL,
  INDEX idx_audit_entity (entity_type, entity_id, created_at)
) ENGINE=InnoDB;
