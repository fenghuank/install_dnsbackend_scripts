/*
 Navicat Premium Dump SQL

 Source Server         : 13.5
 Source Server Type    : MySQL
 Source Server Version : 80043 (8.0.43-0ubuntu0.22.04.2)
 Source Host           : 192.168.13.5:3306
 Source Schema         : dnscloude

 Target Server Type    : MySQL
 Target Server Version : 80043 (8.0.43-0ubuntu0.22.04.2)
 File Encoding         : 65001

 Date: 15/10/2025 11:15:52
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for access_control_rules
-- ----------------------------
DROP TABLE IF EXISTS `access_control_rules`;
CREATE TABLE `access_control_rules`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '规则名称',
  `source_ip` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '源IP地址或CIDR',
  `target_domains` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '目标域名，多个用逗号分隔',
  `action` enum('allow','deny','redirect') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'allow' COMMENT '动作: allow-允许, deny-拒绝, redirect-重定向',
  `redirect_target` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '重定向目标（当action为redirect时）',
  `priority` int UNSIGNED NOT NULL DEFAULT 10 COMMENT '优先级，数值越小优先级越高',
  `schedule` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'always' COMMENT '生效时间: always, business_hours, non_business_hours, weekdays, weekends',
  `status` enum('active','inactive') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active' COMMENT '状态: active-启用, inactive-禁用',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '规则描述',
  `hit_count` bigint UNSIGNED NOT NULL DEFAULT 0 COMMENT '命中次数',
  `last_hit_at` timestamp NULL DEFAULT NULL COMMENT '最后命中时间',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NOT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_access_control_rules_priority`(`priority` ASC) USING BTREE,
  INDEX `idx_access_control_rules_status`(`status` ASC) USING BTREE,
  INDEX `idx_access_control_rules_action`(`action` ASC) USING BTREE,
  INDEX `idx_access_control_rules_created_by`(`created_by` ASC) USING BTREE,
  INDEX `idx_access_control_rules_updated_by`(`updated_by` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '访问控制规则表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of access_control_rules
-- ----------------------------

-- ----------------------------
-- Table structure for alert_histories
-- ----------------------------
DROP TABLE IF EXISTS `alert_histories`;
CREATE TABLE `alert_histories`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `rule_id` bigint UNSIGNED NOT NULL,
  `alert_level` enum('info','warning','critical') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `status` enum('firing','resolved','suppressed') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `title` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `metric_value` decimal(15, 4) NULL DEFAULT NULL,
  `threshold_value` decimal(15, 4) NULL DEFAULT NULL,
  `labels` json NULL,
  `annotations` json NULL,
  `started_at` datetime(3) NOT NULL,
  `resolved_at` datetime(3) NULL DEFAULT NULL,
  `duration` bigint NULL DEFAULT NULL,
  `fingerprint` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `created_at` datetime(3) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_alert_histories_rule`(`rule_id` ASC) USING BTREE,
  CONSTRAINT `fk_alert_histories_rule` FOREIGN KEY (`rule_id`) REFERENCES `alert_rules` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of alert_histories
-- ----------------------------

-- ----------------------------
-- Table structure for alert_notifications
-- ----------------------------
DROP TABLE IF EXISTS `alert_notifications`;
CREATE TABLE `alert_notifications`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `alert_id` bigint UNSIGNED NOT NULL,
  `notification_type` enum('email','robot','webhook') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `target` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `title` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `status` enum('pending','sent','failed','suppressed') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'pending',
  `sent_at` datetime(3) NULL DEFAULT NULL,
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `retry_count` bigint NULL DEFAULT 0,
  `created_at` datetime(3) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_alert_histories_notifications`(`alert_id` ASC) USING BTREE,
  CONSTRAINT `fk_alert_histories_notifications` FOREIGN KEY (`alert_id`) REFERENCES `alert_histories` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of alert_notifications
-- ----------------------------

-- ----------------------------
-- Table structure for alert_rules
-- ----------------------------
DROP TABLE IF EXISTS `alert_rules`;
CREATE TABLE `alert_rules`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `category` enum('system','dns','service','security','business') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `metric_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `metric_source` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `condition_type` enum('threshold','change','absence') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `warning_threshold` decimal(10, 2) NULL DEFAULT NULL,
  `critical_threshold` decimal(10, 2) NULL DEFAULT NULL,
  `comparison_operator` enum('>','<','>=','<=','==','!=') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '>',
  `evaluation_interval` bigint NULL DEFAULT 60,
  `duration` bigint NULL DEFAULT 300,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `expression` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL,
  `labels` json NULL,
  `notification_config` json NULL,
  `enabled` tinyint(1) NULL DEFAULT 1,
  `created_by` bigint UNSIGNED NOT NULL,
  `updated_by` bigint UNSIGNED NULL DEFAULT NULL,
  `created_at` datetime(3) NULL DEFAULT NULL,
  `updated_at` datetime(3) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_alert_rules_creator`(`created_by` ASC) USING BTREE,
  INDEX `fk_alert_rules_updater`(`updated_by` ASC) USING BTREE,
  CONSTRAINT `fk_alert_rules_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_alert_rules_updater` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 185 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of alert_rules
-- ----------------------------
INSERT INTO `alert_rules` VALUES (2, 'CPU使用率过高', 'system', 'cpu.usage_percent', 'system', 'threshold', 80.00, 90.00, '>', 60, 300, 'CPU使用率超过阈值告警', '', NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-12 11:38:25.263', '2025-09-22 10:31:40.038');
INSERT INTO `alert_rules` VALUES (3, '内存使用率过高', 'system', 'memory.usage_percent', 'system', 'threshold', 85.00, 95.00, '>', 60, 180, '内存使用率超过阈值告警', '', NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-12 11:38:25.266', '2025-09-22 10:31:40.022');
INSERT INTO `alert_rules` VALUES (4, '磁盘使用率过高', 'system', 'disk.usage_percent', 'system', 'threshold', 80.00, 90.00, '>', 300, 300, '磁盘使用率超过阈值告警', '', NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-12 11:38:25.269', '2025-09-22 10:31:40.004');
INSERT INTO `alert_rules` VALUES (7, 'DNS Backend服务异常', 'service', 'service.dnsbackend.status', 'service', 'threshold', NULL, 1.00, '<', 30, 60, 'DNS Backend服务状态异常告警', '', NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-12 11:38:25.275', '2025-09-22 10:31:39.939');
INSERT INTO `alert_rules` VALUES (8, 'BIND9服务异常', 'service', 'service.bind9.status', 'service', 'threshold', NULL, 1.00, '<', 30, 60, 'BIND9服务状态异常告警', '', NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-12 11:38:25.278', '2025-09-22 10:31:39.923');
INSERT INTO `alert_rules` VALUES (135, '网络发送流量异常', 'system', 'network.bytes_sent_mbps', 'system', 'threshold', 100.00, 500.00, '>', 60, 300, '网络发送流量异常，警告阈值100MB/s，严重阈值500MB/s', NULL, NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-15 11:32:17.000', '2025-09-22 10:31:39.741');
INSERT INTO `alert_rules` VALUES (136, '网络接收流量异常', 'system', 'network.bytes_recv_mbps', 'system', 'threshold', 100.00, 500.00, '>', 60, 300, '网络接收流量异常，警告阈值100MB/s，严重阈值500MB/s', NULL, NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-15 11:32:17.000', '2025-09-22 10:31:39.756');
INSERT INTO `alert_rules` VALUES (144, 'MySQL服务异常', 'service', 'service.mysql.status', 'service', 'threshold', NULL, 0.00, '==', 30, 30, 'MySQL数据库服务停止，系统将无法正常工作', NULL, NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-15 11:32:46.000', '2025-09-22 10:31:26.038');
INSERT INTO `alert_rules` VALUES (145, 'Redis服务异常', 'service', 'service.redis.status', 'service', 'threshold', 0.00, NULL, '==', 30, 60, 'Redis缓存服务停止，可能影响系统性能', NULL, NULL, '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-15 11:32:46.000', '2025-09-22 10:31:25.922');
INSERT INTO `alert_rules` VALUES (181, 'SmartDNS系统服务异常', 'service', 'service.smartdns.status', 'service_collector', 'threshold', NULL, 1.00, '<', 60, 300, 'SmartDNS系统服务状态异常，systemctl状态检查失败', '', '{}', '{\"email\": {\"enabled\": false, \"recipients\": []}, \"robot\": {\"enabled\": true, \"robot_ids\": [11, 10]}}', 1, 2, 2, '2025-09-18 18:07:53.000', '2025-09-22 10:31:25.642');

-- ----------------------------
-- Table structure for alert_statistics
-- ----------------------------
DROP TABLE IF EXISTS `alert_statistics`;
CREATE TABLE `alert_statistics`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `date` date NOT NULL,
  `category` enum('system','dns','service','security','business') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `alert_level` enum('info','warning','critical') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `total_count` bigint NULL DEFAULT 0,
  `resolved_count` bigint NULL DEFAULT 0,
  `avg_resolution_time` bigint NULL DEFAULT 0,
  `created_at` datetime(3) NULL DEFAULT NULL,
  `updated_at` datetime(3) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of alert_statistics
-- ----------------------------

-- ----------------------------
-- Table structure for alert_suppressions
-- ----------------------------
DROP TABLE IF EXISTS `alert_suppressions`;
CREATE TABLE `alert_suppressions`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `rule_pattern` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `label_matchers` json NULL,
  `reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL,
  `start_time` datetime(3) NOT NULL,
  `end_time` datetime(3) NOT NULL,
  `enabled` tinyint(1) NULL DEFAULT 1,
  `created_by` bigint UNSIGNED NOT NULL,
  `created_at` datetime(3) NULL DEFAULT NULL,
  `updated_at` datetime(3) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `fk_alert_suppressions_creator`(`created_by` ASC) USING BTREE,
  CONSTRAINT `fk_alert_suppressions_creator` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of alert_suppressions
-- ----------------------------

-- ----------------------------
-- Table structure for dns_forwarders
-- ----------------------------
DROP TABLE IF EXISTS `dns_forwarders`;
CREATE TABLE `dns_forwarders`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '转发器名称',
  `address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'DNS服务器地址',
  `port` int NOT NULL DEFAULT 53 COMMENT 'DNS服务器端口',
  `timeout` int NOT NULL DEFAULT 5000 COMMENT '超时时间(毫秒)',
  `retries` int NOT NULL DEFAULT 3 COMMENT '重试次数',
  `priority` int NOT NULL DEFAULT 1 COMMENT '优先级(数字越小优先级越高)',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态 0:禁用 1:启用',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '描述',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NOT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `idx_dns_forwarders_address_port`(`address` ASC, `port` ASC) USING BTREE,
  INDEX `idx_dns_forwarders_name`(`name` ASC) USING BTREE,
  INDEX `idx_dns_forwarders_address`(`address` ASC) USING BTREE,
  INDEX `idx_dns_forwarders_priority`(`priority` ASC) USING BTREE,
  INDEX `idx_dns_forwarders_status`(`status` ASC) USING BTREE,
  INDEX `idx_dns_forwarders_created_by`(`created_by` ASC) USING BTREE,
  INDEX `idx_dns_forwarders_updated_by`(`updated_by` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'DNS转发器表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of dns_forwarders
-- ----------------------------
INSERT INTO `dns_forwarders` VALUES (13, 'SmartDNS智能转发', '127.0.0.1', 54, 3000, 2, 1, 1, 'SmartDNS智能DNS转发服务，集成20+DNS服务器智能选择', 1, 1, '2025-09-16 05:46:52', '2025-09-16 05:46:52');

-- ----------------------------
-- Table structure for dns_monitor_config
-- ----------------------------
DROP TABLE IF EXISTS `dns_monitor_config`;
CREATE TABLE `dns_monitor_config`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `config_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置键',
  `config_value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置值',
  `config_type` enum('string','number','boolean','json') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'string' COMMENT '配置类型',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '配置描述',
  `is_active` tinyint(1) NULL DEFAULT 1 COMMENT '是否启用',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_config_key`(`config_key` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'DNS监控配置表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of dns_monitor_config
-- ----------------------------

-- ----------------------------
-- Table structure for dns_records
-- ----------------------------
DROP TABLE IF EXISTS `dns_records`;
CREATE TABLE `dns_records`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `zone_id` bigint UNSIGNED NOT NULL COMMENT 'DNS区域ID',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '记录名称',
  `type` enum('A','AAAA','CNAME','MX','TXT','NS','PTR','SRV') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '记录类型',
  `value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '记录值',
  `ttl` int NOT NULL DEFAULT 3600 COMMENT 'TTL值(秒)',
  `priority` int NULL DEFAULT NULL COMMENT '优先级(MX/SRV记录使用)',
  `weight` int NULL DEFAULT NULL COMMENT '权重(SRV记录使用)',
  `port` int NULL DEFAULT NULL COMMENT '端口(SRV记录使用)',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态: 0=禁用, 1=启用',
  `created_by` bigint UNSIGNED NULL DEFAULT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NULL DEFAULT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_zone_name_type`(`zone_id` ASC, `name` ASC, `type` ASC) USING BTREE,
  INDEX `idx_zone_id`(`zone_id` ASC) USING BTREE,
  INDEX `idx_name_type`(`name` ASC, `type` ASC) USING BTREE,
  INDEX `idx_type`(`type` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  CONSTRAINT `dns_records_ibfk_1` FOREIGN KEY (`zone_id`) REFERENCES `dns_zones` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'DNS记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of dns_records
-- ----------------------------

-- ----------------------------
-- Table structure for dns_settings
-- ----------------------------
DROP TABLE IF EXISTS `dns_settings`;
CREATE TABLE `dns_settings`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置键',
  `value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置值',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '配置描述',
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'string' COMMENT '配置类型: string, number, boolean, json',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'general' COMMENT '配置分类',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NOT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `idx_dns_settings_key`(`key` ASC) USING BTREE,
  INDEX `idx_dns_settings_category`(`category` ASC) USING BTREE,
  INDEX `idx_dns_settings_created_by`(`created_by` ASC) USING BTREE,
  INDEX `idx_dns_settings_updated_by`(`updated_by` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 8 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'DNS系统设置表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of dns_settings
-- ----------------------------
INSERT INTO `dns_settings` VALUES (1, 'dns_query_mode', 'recursive', 'DNS查询模式: recursive(递归查询), local(本地查询)', 'string', 'forwarder', 1, 2, '2025-09-04 05:50:52', '2025-09-11 06:34:03');
INSERT INTO `dns_settings` VALUES (2, 'dns_balance_mode', 'round_robin', 'DNS负载均衡模式: round_robin(轮询), primary_backup(主备)', 'string', 'forwarder', 1, 2, '2025-09-04 05:50:52', '2025-09-12 05:55:53');
INSERT INTO `dns_settings` VALUES (3, 'dns_cache_enabled', 'true', '是否启用DNS缓存', 'boolean', 'cache', 1, 1, '2025-09-04 05:50:52', '2025-09-04 05:50:52');
INSERT INTO `dns_settings` VALUES (4, 'dns_cache_ttl', '3600', 'DNS缓存TTL时间(秒)', 'number', 'cache', 1, 2, '2025-09-04 05:50:52', '2025-09-12 06:17:13');
INSERT INTO `dns_settings` VALUES (5, 'dns_max_concurrent_queries', '100', '最大并发查询数', 'number', 'performance', 1, 1, '2025-09-04 05:50:52', '2025-09-04 05:50:52');
INSERT INTO `dns_settings` VALUES (6, 'dns_default_timeout', '5000', '默认查询超时时间(毫秒)', 'number', 'performance', 1, 1, '2025-09-04 05:50:52', '2025-09-04 05:50:52');
INSERT INTO `dns_settings` VALUES (7, 'dnssec_validation', 'no', 'DNSSEC验证: auto(自动), yes(启用), no(禁用)', 'string', 'security', 2, 2, '2025-09-12 06:00:16', '2025-09-12 06:03:57');

-- ----------------------------
-- Table structure for dns_test_records
-- ----------------------------
DROP TABLE IF EXISTS `dns_test_records`;
CREATE TABLE `dns_test_records`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `query_domain` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '查询域名',
  `query_type` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '查询类型: A, AAAA, CNAME, MX, TXT, NS, PTR, SOA',
  `dns_server` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'DNS服务器地址',
  `success` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否成功: 0-失败, 1-成功',
  `response_time` int UNSIGNED NOT NULL DEFAULT 0 COMMENT '响应时间(毫秒)',
  `records` json NULL COMMENT '解析结果记录(JSON数组)',
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '错误信息',
  `client_ip` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '客户端IP',
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '用户代理',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_dns_test_records_query_domain`(`query_domain` ASC) USING BTREE,
  INDEX `idx_dns_test_records_query_type`(`query_type` ASC) USING BTREE,
  INDEX `idx_dns_test_records_dns_server`(`dns_server` ASC) USING BTREE,
  INDEX `idx_dns_test_records_success`(`success` ASC) USING BTREE,
  INDEX `idx_dns_test_records_created_by`(`created_by` ASC) USING BTREE,
  INDEX `idx_dns_test_records_created_at`(`created_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'DNS解析测试记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of dns_test_records
-- ----------------------------

-- ----------------------------
-- Table structure for dns_zones
-- ----------------------------
DROP TABLE IF EXISTS `dns_zones`;
CREATE TABLE `dns_zones`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '区域名称',
  `type` enum('forward','reverse') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'forward' COMMENT '区域类型：forward-正向解析，reverse-反向解析',
  `zone_type` enum('master','slave','stub','hint') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'master' COMMENT 'DNS区域类型：master-主区域，slave-辅助区域，stub-存根区域，hint-提示区域',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '区域描述',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：0-禁用，1-启用',
  `soa_record` json NULL COMMENT 'SOA记录信息',
  `ns_records` json NULL COMMENT 'NS记录信息',
  `serial` bigint UNSIGNED NOT NULL DEFAULT 1 COMMENT '序列号',
  `refresh_interval` int UNSIGNED NOT NULL DEFAULT 3600 COMMENT '刷新间隔（秒）',
  `retry_interval` int UNSIGNED NOT NULL DEFAULT 1800 COMMENT '重试间隔（秒）',
  `expire_time` int UNSIGNED NOT NULL DEFAULT 604800 COMMENT '过期时间（秒）',
  `minimum_ttl` int UNSIGNED NOT NULL DEFAULT 86400 COMMENT '最小TTL（秒）',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NULL DEFAULT NULL COMMENT '更新者ID',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted_at` timestamp NULL DEFAULT NULL COMMENT '删除时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_zone_name_type`(`name` ASC, `type` ASC, `deleted_at` ASC) USING BTREE,
  INDEX `idx_type`(`type` ASC) USING BTREE,
  INDEX `idx_zone_type`(`zone_type` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_created_by`(`created_by` ASC) USING BTREE,
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE,
  INDEX `idx_deleted_at`(`deleted_at` ASC) USING BTREE,
  INDEX `fk_dns_zones_updated_by`(`updated_by` ASC) USING BTREE,
  CONSTRAINT `fk_dns_zones_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_dns_zones_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 1 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'DNS区域管理表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of dns_zones
-- ----------------------------

-- ----------------------------
-- Table structure for email_configs
-- ----------------------------
DROP TABLE IF EXISTS `email_configs`;
CREATE TABLE `email_configs`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `smtp_host` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'SMTP服务器地址',
  `smtp_port` int NOT NULL COMMENT 'SMTP端口',
  `username` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '用户名',
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '密码',
  `sender_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '发件人昵称',
  `sender_email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '发件人邮箱',
  `enable_ssl` tinyint(1) NOT NULL DEFAULT 0 COMMENT '启用SSL',
  `enable_tls` tinyint(1) NOT NULL DEFAULT 1 COMMENT '启用TLS',
  `is_active` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否激活',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NOT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_email_configs_is_active`(`is_active` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 2 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '邮件配置表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of email_configs
-- ----------------------------
INSERT INTO `email_configs` VALUES (1, '', 465, '', '', '', '', 1, 0, 1, 2, 2, '2025-09-08 02:33:07', '2025-10-15 03:10:59');

-- ----------------------------
-- Table structure for email_logs
-- ----------------------------
DROP TABLE IF EXISTS `email_logs`;
CREATE TABLE `email_logs`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `to_email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '收件人邮箱',
  `from_email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '发件人邮箱',
  `subject` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '邮件主题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '邮件内容',
  `content_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'html' COMMENT '内容类型',
  `status` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '发送状态: pending, sent, failed',
  `error` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '错误信息',
  `sent_at` timestamp NULL DEFAULT NULL COMMENT '发送时间',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_email_logs_to_email`(`to_email` ASC) USING BTREE,
  INDEX `idx_email_logs_status`(`status` ASC) USING BTREE,
  INDEX `idx_email_logs_created_at`(`created_at` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '邮件发送日志表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of email_logs
-- ----------------------------

-- ----------------------------
-- Table structure for email_templates
-- ----------------------------
DROP TABLE IF EXISTS `email_templates`;
CREATE TABLE `email_templates`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '模板名称',
  `subject` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '邮件主题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '邮件内容',
  `content_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'html' COMMENT '内容类型',
  `variables` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '变量说明(JSON格式)',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '模板描述',
  `is_active` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否激活',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NOT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_email_templates_name`(`name` ASC) USING BTREE,
  INDEX `idx_email_templates_is_active`(`is_active` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '邮件模板表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of email_templates
-- ----------------------------
INSERT INTO `email_templates` VALUES (1, 'test_email', '测试邮件', '\n<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\">\n    <title>测试邮件</title>\n    <style>\n        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }\n        .container { max-width: 600px; margin: 0 auto; padding: 20px; }\n        .header { background: #007bff; color: white; padding: 20px; text-align: center; }\n        .content { padding: 20px; background: #f8f9fa; }\n        .footer { padding: 20px; text-align: center; color: #666; font-size: 12px; }\n    </style>\n</head>\n<body>\n    <div class=\"container\">\n        <div class=\"header\">\n            <h1>{{.SystemName}}</h1>\n        </div>\n        <div class=\"content\">\n            <h2>邮件系统测试</h2>\n            <p>您好！</p>\n            <p>这是一封来自 <strong>{{.SystemName}}</strong> 的测试邮件。</p>\n            <p>如果您收到这封邮件，说明邮件系统配置正确，可以正常发送邮件。</p>\n            <p>发送时间：{{.SendTime}}</p>\n        </div>\n        <div class=\"footer\">\n            <p>此邮件由系统自动发送，请勿回复。</p>\n            <p>{{.CompanyName}}</p>\n        </div>\n    </div>\n</body>\n</html>\n', 'html', '{\"SystemName\": \"系统名称\", \"SendTime\": \"发送时间\", \"CompanyName\": \"公司名称\"}', '系统测试邮件模板', 1, 1, 1, '2025-09-08 02:32:34', '2025-09-08 02:32:34');
INSERT INTO `email_templates` VALUES (2, 'welcome_email', '欢迎使用{{.SystemName}}', '\n<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\">\n    <title>欢迎邮件</title>\n    <style>\n        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }\n        .container { max-width: 600px; margin: 0 auto; padding: 20px; }\n        .header { background: #28a745; color: white; padding: 20px; text-align: center; }\n        .content { padding: 20px; background: #f8f9fa; }\n        .footer { padding: 20px; text-align: center; color: #666; font-size: 12px; }\n        .button { display: inline-block; padding: 10px 20px; background: #007bff; color: white; text-decoration: none; border-radius: 5px; }\n    </style>\n</head>\n<body>\n    <div class=\"container\">\n        <div class=\"header\">\n            <h1>欢迎使用 {{.SystemName}}</h1>\n        </div>\n        <div class=\"content\">\n            <h2>欢迎，{{.UserName}}！</h2>\n            <p>感谢您注册 <strong>{{.SystemName}}</strong>！</p>\n            <p>您的账户已经创建成功，现在可以开始使用我们的服务了。</p>\n            <p>账户信息：</p>\n            <ul>\n                <li>用户名：{{.UserName}}</li>\n                <li>邮箱：{{.Email}}</li>\n                <li>注册时间：{{.RegisterTime}}</li>\n            </ul>\n            <p style=\"text-align: center; margin: 30px 0;\">\n                <a href=\"{{.LoginUrl}}\" class=\"button\">立即登录</a>\n            </p>\n        </div>\n        <div class=\"footer\">\n            <p>如有任何问题，请联系我们的客服团队。</p>\n            <p>{{.CompanyName}}</p>\n        </div>\n    </div>\n</body>\n</html>\n', 'html', '{\"SystemName\": \"系统名称\", \"UserName\": \"用户名\", \"Email\": \"邮箱地址\", \"RegisterTime\": \"注册时间\", \"LoginUrl\": \"登录链接\", \"CompanyName\": \"公司名称\"}', '用户注册欢迎邮件模板', 1, 1, 1, '2025-09-08 02:32:34', '2025-09-08 02:32:34');
INSERT INTO `email_templates` VALUES (3, 'password_reset', '重置您的{{.SystemName}}密码', '\n<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\">\n    <title>密码重置</title>\n    <style>\n        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }\n        .container { max-width: 600px; margin: 0 auto; padding: 20px; }\n        .header { background: #dc3545; color: white; padding: 20px; text-align: center; }\n        .content { padding: 20px; background: #f8f9fa; }\n        .footer { padding: 20px; text-align: center; color: #666; font-size: 12px; }\n        .button { display: inline-block; padding: 10px 20px; background: #dc3545; color: white; text-decoration: none; border-radius: 5px; }\n        .warning { background: #fff3cd; border: 1px solid #ffeaa7; padding: 15px; border-radius: 5px; margin: 20px 0; }\n    </style>\n</head>\n<body>\n    <div class=\"container\">\n        <div class=\"header\">\n            <h1>密码重置请求</h1>\n        </div>\n        <div class=\"content\">\n            <h2>您好，{{.UserName}}！</h2>\n            <p>我们收到了您重置 <strong>{{.SystemName}}</strong> 账户密码的请求。</p>\n            <div class=\"warning\">\n                <strong>安全提醒：</strong>如果这不是您本人的操作，请忽略此邮件。\n            </div>\n            <p>请点击下面的按钮重置您的密码：</p>\n            <p style=\"text-align: center; margin: 30px 0;\">\n                <a href=\"{{.ResetUrl}}\" class=\"button\">重置密码</a>\n            </p>\n            <p>或者复制以下链接到浏览器中打开：</p>\n            <p style=\"word-break: break-all; background: #e9ecef; padding: 10px; border-radius: 5px;\">{{.ResetUrl}}</p>\n            <p><strong>注意：</strong>此链接将在 {{.ExpireTime}} 小时后失效。</p>\n        </div>\n        <div class=\"footer\">\n            <p>如有任何问题，请联系我们的客服团队。</p>\n            <p>{{.CompanyName}}</p>\n        </div>\n    </div>\n</body>\n</html>\n', 'html', '{\"SystemName\": \"系统名称\", \"UserName\": \"用户名\", \"ResetUrl\": \"重置链接\", \"ExpireTime\": \"过期时间\", \"CompanyName\": \"公司名称\"}', '密码重置邮件模板', 1, 1, 1, '2025-09-08 02:32:34', '2025-09-08 02:32:34');
INSERT INTO `email_templates` VALUES (4, 'email_verification', '【{{.SystemName}}】邮箱验证码', '\n<!DOCTYPE html>\n<html>\n<head>\n    <meta charset=\"UTF-8\">\n    <title>邮箱验证码</title>\n    <style>\n        body { \n            font-family: \"Microsoft YaHei\", Arial, sans-serif; \n            line-height: 1.6; \n            color: #333; \n            margin: 0; \n            padding: 0; \n            background-color: #f5f5f5; \n        }\n        .container { \n            max-width: 600px; \n            margin: 20px auto; \n            background: white; \n            border-radius: 8px; \n            box-shadow: 0 2px 10px rgba(0,0,0,0.1); \n            overflow: hidden; \n        }\n        .header { \n            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); \n            color: white; \n            padding: 30px 20px; \n            text-align: center; \n        }\n        .header h1 { \n            margin: 0; \n            font-size: 24px; \n            font-weight: 300; \n        }\n        .content { \n            padding: 40px 30px; \n        }\n        .verification-code { \n            background: #f8f9fa; \n            border: 2px dashed #007bff; \n            border-radius: 8px; \n            padding: 20px; \n            text-align: center; \n            margin: 20px 0; \n        }\n        .code { \n            font-size: 32px; \n            font-weight: bold; \n            color: #007bff; \n            letter-spacing: 8px; \n            font-family: \"Courier New\", monospace; \n        }\n        .warning { \n            background: #fff3cd; \n            border: 1px solid #ffeaa7; \n            border-radius: 4px; \n            padding: 15px; \n            margin: 20px 0; \n            color: #856404; \n        }\n        .footer { \n            background: #f8f9fa; \n            padding: 20px; \n            text-align: center; \n            color: #666; \n            font-size: 14px; \n            border-top: 1px solid #e9ecef; \n        }\n        .info-item { \n            margin: 10px 0; \n            padding: 8px 0; \n            border-bottom: 1px solid #eee; \n        }\n        .info-label { \n            font-weight: bold; \n            color: #495057; \n        }\n    </style>\n</head>\n<body>\n    <div class=\"container\">\n        <div class=\"header\">\n            <h1>{{.SystemName}}</h1>\n            <p style=\"margin: 10px 0 0 0; opacity: 0.9;\">邮箱验证码</p>\n        </div>\n        <div class=\"content\">\n            <h2 style=\"color: #495057; margin-top: 0;\">您好！</h2>\n            <p>您正在使用邮箱验证码功能，请使用以下验证码完成验证：</p>\n            \n            <div class=\"verification-code\">\n                <p style=\"margin: 0 0 10px 0; color: #666; font-size: 14px;\">您的验证码是：</p>\n                <div class=\"code\">{{.Code}}</div>\n                <p style=\"margin: 10px 0 0 0; color: #666; font-size: 12px;\">请在{{.ExpireTime}}内使用</p>\n            </div>\n            \n            <div class=\"warning\">\n                <strong>安全提醒：</strong>\n                <ul style=\"margin: 10px 0; padding-left: 20px;\">\n                    <li>验证码仅用于本次验证，请勿泄露给他人</li>\n                    <li>如非本人操作，请忽略此邮件</li>\n                    <li>验证码有效期为{{.ExpireTime}}，过期后需重新获取</li>\n                </ul>\n            </div>\n            \n            <div style=\"margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee;\">\n                <div class=\"info-item\">\n                    <span class=\"info-label\">接收邮箱：</span>{{.Email}}\n                </div>\n                <div class=\"info-item\">\n                    <span class=\"info-label\">发送时间：</span>{{.SendTime}}\n                </div>\n                <div class=\"info-item\" style=\"border-bottom: none;\">\n                    <span class=\"info-label\">系统名称：</span>{{.SystemName}}\n                </div>\n            </div>\n        </div>\n        <div class=\"footer\">\n            <p>此邮件由系统自动发送，请勿回复。</p>\n            <p style=\"margin: 5px 0 0 0;\">{{.CompanyName}}</p>\n        </div>\n    </div>\n</body>\n</html>\n', 'html', '{\"SystemName\": \"系统名称\", \"CompanyName\": \"公司名称\", \"Email\": \"邮箱地址\", \"Code\": \"验证码\", \"ExpireTime\": \"过期时间\", \"SendTime\": \"发送时间\"}', '邮箱验证码模板，用于登录和密码重置', 1, 1, 1, '2025-09-23 05:40:34', '2025-09-23 05:40:34');

-- ----------------------------
-- Table structure for metric_data
-- ----------------------------
DROP TABLE IF EXISTS `metric_data`;
CREATE TABLE `metric_data`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `metric_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `metric_value` decimal(15, 4) NOT NULL,
  `labels` json NULL,
  `timestamp` datetime(3) NOT NULL,
  `created_at` datetime(3) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of metric_data
-- ----------------------------

-- ----------------------------
-- Table structure for notification_logs
-- ----------------------------
DROP TABLE IF EXISTS `notification_logs`;
CREATE TABLE `notification_logs`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `type` enum('email','robot') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '通知类型',
  `notification_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '通知分类',
  `target` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '通知目标',
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '通知标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '通知内容',
  `status` enum('pending','sent','failed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending' COMMENT '发送状态',
  `error_message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '错误信息',
  `sent_at` timestamp NULL DEFAULT NULL COMMENT '发送时间',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_type_status`(`type` ASC, `status` ASC) USING BTREE,
  INDEX `idx_notification_type`(`notification_type` ASC) USING BTREE,
  INDEX `idx_target`(`target` ASC) USING BTREE,
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE,
  INDEX `idx_created_by`(`created_by` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '通知日志表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of notification_logs
-- ----------------------------

-- ----------------------------
-- Table structure for notification_robots
-- ----------------------------
DROP TABLE IF EXISTS `notification_robots`;
CREATE TABLE `notification_robots`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '机器人名称',
  `type` enum('feishu','wechat','dingtalk','custom') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '机器人类型',
  `webhook_url` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Webhook地址',
  `secret` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '签名密钥',
  `enabled` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `notification_types` json NOT NULL COMMENT '支持的通知类型',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NOT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_type`(`type` ASC) USING BTREE,
  INDEX `idx_enabled`(`enabled` ASC) USING BTREE,
  INDEX `idx_created_by`(`created_by` ASC) USING BTREE,
  INDEX `idx_updated_by`(`updated_by` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '通知机器人表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of notification_robots
-- ----------------------------
INSERT INTO `notification_robots` VALUES (12, '机器人 2', 'feishu', '', '', 1, '[\"system\", \"dns\", \"service\", \"security\"]', 1, 1, '2025-10-15 03:09:18', '2025-10-15 03:09:18');

-- ----------------------------
-- Table structure for notification_settings
-- ----------------------------
DROP TABLE IF EXISTS `notification_settings`;
CREATE TABLE `notification_settings`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `type` enum('email','robot') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '通知类型',
  `enabled` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否启用',
  `notification_types` json NOT NULL COMMENT '通知类型列表',
  `config` json NOT NULL COMMENT '配置信息',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NOT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_type`(`type` ASC) USING BTREE,
  INDEX `idx_enabled`(`enabled` ASC) USING BTREE,
  INDEX `idx_created_by`(`created_by` ASC) USING BTREE,
  INDEX `idx_updated_by`(`updated_by` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 3 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '通知设置表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of notification_settings
-- ----------------------------
INSERT INTO `notification_settings` VALUES (1, 'email', 1, '[\"system\", \"dns\", \"service\", \"security\"]', '{\"recipients\": []}', 1, 1, '2025-09-08 03:50:44', '2025-10-15 03:09:18');
INSERT INTO `notification_settings` VALUES (2, 'robot', 1, '[\"system\", \"dns\"]', '{\"robots\": [{\"name\": \"机器人 2\", \"type\": \"feishu\", \"secret\": \"\", \"webhook\": \"\"}]}', 1, 1, '2025-09-08 03:50:44', '2025-10-15 03:09:18');

-- ----------------------------
-- Table structure for smartdns_address_rules
-- ----------------------------
DROP TABLE IF EXISTS `smartdns_address_rules`;
CREATE TABLE `smartdns_address_rules`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `rule_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '规则名称',
  `domain_pattern` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '域名匹配模式',
  `target_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '目标地址，#表示屏蔽',
  `rule_type` enum('block','redirect','custom') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'block' COMMENT '规则类型',
  `category` enum('ads','malware','adult','custom') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ads' COMMENT '规则分类',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '规则描述',
  `enabled` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `priority` int NOT NULL DEFAULT 100 COMMENT '优先级',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_domain_address`(`domain_pattern` ASC, `target_address` ASC) USING BTREE,
  INDEX `idx_rule_type`(`rule_type` ASC) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE,
  INDEX `idx_enabled`(`enabled` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'SmartDNS地址过滤规则表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of smartdns_address_rules
-- ----------------------------
INSERT INTO `smartdns_address_rules` VALUES (1, 'Google广告屏蔽', '/ads.google.com/', '#', 'block', 'ads', '屏蔽Google广告域名', 1, 10, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_address_rules` VALUES (2, 'DoubleClick广告屏蔽', '/doubleclick.net/', '#', 'block', 'ads', '屏蔽DoubleClick广告域名', 1, 11, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_address_rules` VALUES (3, 'Google广告服务屏蔽', '/googleadservices.com/', '#', 'block', 'ads', '屏蔽Google广告服务域名', 1, 12, '2025-09-16 03:45:01', '2025-09-16 03:45:01');

-- ----------------------------
-- Table structure for smartdns_config
-- ----------------------------
DROP TABLE IF EXISTS `smartdns_config`;
CREATE TABLE `smartdns_config`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `config_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置键',
  `config_value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置值',
  `config_type` enum('string','int','bool','json','array') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'string' COMMENT '配置类型',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置分类',
  `display_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '显示名称',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '配置描述',
  `default_value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '默认值',
  `validation_rule` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '验证规则',
  `ui_component` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'UI组件类型',
  `ui_options` json NULL COMMENT 'UI组件选项',
  `enabled` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_config_key`(`config_key` ASC) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE,
  INDEX `idx_enabled`(`enabled` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 26 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'SmartDNS基础配置表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of smartdns_config
-- ----------------------------
INSERT INTO `smartdns_config` VALUES (1, 'bind_address', '[::]:54', 'string', 'basic', '绑定地址', 'SmartDNS监听的IP地址和端口', '[::]:53', NULL, 'input', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (2, 'server_name', 'smartdns', 'string', 'basic', '服务器名称', 'SmartDNS服务器标识名称', 'smartdns', NULL, 'input', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (3, 'user', 'root', 'string', 'basic', '运行用户', 'SmartDNS运行的系统用户', 'root', NULL, 'input', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (4, 'cache_size', '4096', 'int', 'cache', '缓存大小', 'DNS缓存条目数量', '4096', NULL, 'number', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (5, 'cache_persist', 'yes', 'bool', 'cache', '持久化缓存', '是否启用缓存持久化', 'yes', NULL, 'switch', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (6, 'cache_file', '/var/cache/smartdns/smartdns.cache', 'string', 'cache', '缓存文件路径', '缓存持久化文件路径', '/var/cache/smartdns/smartdns.cache', NULL, 'input', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (7, 'log_level', 'debug', 'string', 'logging', '日志级别', '日志记录级别', 'info', NULL, 'select', NULL, 1, '2025-09-16 03:45:01', '2025-09-17 03:52:07');
INSERT INTO `smartdns_config` VALUES (8, 'log_file', '/var/log/smartdns/smartdns.log', 'string', 'logging', '日志文件', '日志文件路径', '/var/log/smartdns/smartdns.log', NULL, 'input', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (9, 'log_size', '128k', 'string', 'logging', '日志文件大小', '单个日志文件最大大小', '128k', NULL, 'input', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (10, 'log_num', '2', 'int', 'logging', '日志文件数量', '保留的日志文件数量', '2', NULL, 'number', NULL, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_config` VALUES (11, 'audit_enable', 'yes', 'bool', 'audit', '启用审计', '是否启用查询审计功能', 'yes', NULL, 'switch', NULL, 1, '2025-09-16 03:45:01', '2025-09-17 07:40:43');
INSERT INTO `smartdns_config` VALUES (12, 'audit_file', '/var/log/smartdns/smartdns-audit.log', 'string', 'audit', '审计文件', '审计日志文件路径', '/var/log/smartdns/smartdns-audit.log', NULL, 'input', NULL, 1, '2025-09-16 03:45:01', '2025-09-17 07:40:43');
INSERT INTO `smartdns_config` VALUES (13, 'audit_size', '128k', 'string', 'audit', '审计文件大小', '单个审计文件最大大小', '128k', NULL, 'input', NULL, 0, '2025-09-16 03:45:01', '2025-09-17 07:48:01');
INSERT INTO `smartdns_config` VALUES (14, 'audit_num', '2', 'int', 'audit', '审计文件数量', '保留的审计文件数量', '2', NULL, 'number', NULL, 0, '2025-09-16 03:45:01', '2025-09-17 07:48:01');
INSERT INTO `smartdns_config` VALUES (15, 'speed_check_mode', 'ping,tcp:80', 'string', 'performance', '速度检测模式', 'IP地址速度检测方式', 'ping,tcp:80,tcp:443', NULL, 'input', NULL, 1, '2025-09-16 03:45:01', '2025-09-17 07:40:43');
INSERT INTO `smartdns_config` VALUES (16, 'response_mode', 'fastest-response', 'string', 'performance', '响应模式', 'DNS响应选择模式', 'first-ping', NULL, 'select', NULL, 1, '2025-09-16 03:45:01', '2025-09-17 07:40:43');
INSERT INTO `smartdns_config` VALUES (17, 'server_timeout', '3', 'int', 'performance', '服务器超时', 'DNS查询超时时间(秒)', '5', NULL, 'number', NULL, 0, '2025-09-16 03:45:01', '2025-09-17 07:44:36');
INSERT INTO `smartdns_config` VALUES (18, 'serve_expired', 'yes', 'bool', 'performance', '过期服务', '是否返回过期的缓存记录', 'no', NULL, 'switch', NULL, 0, '2025-09-16 03:45:01', '2025-09-17 07:44:36');
INSERT INTO `smartdns_config` VALUES (19, 'serve_expired_ttl', '3600', 'int', 'performance', '过期TTL', '过期缓存记录的TTL值(秒)', '0', NULL, 'number', NULL, 0, '2025-09-16 03:45:01', '2025-09-17 07:44:36');
INSERT INTO `smartdns_config` VALUES (20, 'rr_ttl_min', '60', 'int', 'security', '最小TTL', '资源记录最小TTL值(秒)', '300', NULL, 'number', NULL, 1, '2025-09-16 03:45:01', '2025-09-17 07:40:43');
INSERT INTO `smartdns_config` VALUES (21, 'rr_ttl_max', '3600', 'int', 'security', '最大TTL', '资源记录最大TTL值(秒)', '86400', NULL, 'number', NULL, 1, '2025-09-16 03:45:01', '2025-09-17 07:40:43');
INSERT INTO `smartdns_config` VALUES (22, 'max_reply_ip_num', '2', 'int', 'security', '最大回复IP数', '单次查询返回的最大IP数量', '1', NULL, 'number', NULL, 1, '2025-09-16 03:45:01', '2025-09-17 07:40:43');
INSERT INTO `smartdns_config` VALUES (23, 'force-qtype-SOA', '65', 'string', 'basic', '强制SOA查询类型', '强制返回SOA的查询类型', NULL, NULL, NULL, NULL, 1, '2025-09-17 07:32:20', '2025-09-17 07:32:20');
INSERT INTO `smartdns_config` VALUES (24, 'tcp_idle_time', '120', 'string', 'performance', 'TCP空闲时间', 'TCP连接空闲超时时间', NULL, NULL, NULL, NULL, 1, '2025-09-17 07:40:43', '2025-09-17 07:40:43');

-- ----------------------------
-- Table structure for smartdns_domain_rules
-- ----------------------------
DROP TABLE IF EXISTS `smartdns_domain_rules`;
CREATE TABLE `smartdns_domain_rules`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `rule_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '规则名称',
  `domain_pattern` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '域名匹配模式',
  `nameserver_group` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '指定的DNS服务器组',
  `rule_type` enum('exact','wildcard','regex','suffix') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'wildcard' COMMENT '匹配类型',
  `category` enum('china','foreign','custom','security') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'custom' COMMENT '规则分类',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '规则描述',
  `enabled` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `priority` int NOT NULL DEFAULT 100 COMMENT '优先级，数字越小优先级越高',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_domain_pattern`(`domain_pattern` ASC) USING BTREE,
  INDEX `idx_nameserver_group`(`nameserver_group` ASC) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE,
  INDEX `idx_enabled`(`enabled` ASC) USING BTREE,
  INDEX `idx_priority`(`priority` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 31 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'SmartDNS域名分流规则表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of smartdns_domain_rules
-- ----------------------------
INSERT INTO `smartdns_domain_rules` VALUES (1, '中国顶级域名', '/cn/', 'china', 'wildcard', 'china', '所有.cn域名使用国内DNS', 1, 10, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (2, '中国商业域名', '/com.cn/', 'china', 'wildcard', 'china', '所有.com.cn域名使用国内DNS', 1, 11, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (3, '百度域名', '/baidu.com/', 'china', 'wildcard', 'china', '百度相关域名使用国内DNS', 1, 20, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (4, '腾讯QQ域名', '/qq.com/', 'china', 'wildcard', 'china', '腾讯QQ相关域名使用国内DNS', 1, 21, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (5, '淘宝域名', '/taobao.com/', 'china', 'wildcard', 'china', '淘宝相关域名使用国内DNS', 1, 22, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (6, '天猫域名', '/tmall.com/', 'china', 'wildcard', 'china', '天猫相关域名使用国内DNS', 1, 23, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (7, '京东域名', '/jd.com/', 'china', 'wildcard', 'china', '京东相关域名使用国内DNS', 1, 24, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (8, '微博域名', '/weibo.com/', 'china', 'wildcard', 'china', '微博相关域名使用国内DNS', 1, 25, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (9, '哔哩哔哩域名', '/bilibili.com/', 'china', 'wildcard', 'china', 'B站相关域名使用国内DNS', 1, 26, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (10, '知乎域名', '/zhihu.com/', 'china', 'wildcard', 'china', '知乎相关域名使用国内DNS', 1, 27, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (11, '支付宝域名', '/alipay.com/', 'china', 'wildcard', 'china', '支付宝相关域名使用国内DNS', 1, 28, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (12, '阿里云域名', '/aliyun.com/', 'china', 'wildcard', 'china', '阿里云相关域名使用国内DNS', 1, 29, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (13, '腾讯域名', '/tencent.com/', 'china', 'wildcard', 'china', '腾讯相关域名使用国内DNS', 1, 30, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (14, '网易域名', '/163.com/', 'china', 'wildcard', 'china', '网易相关域名使用国内DNS', 1, 31, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (15, '搜狐域名', '/sohu.com/', 'china', 'wildcard', 'china', '搜狐相关域名使用国内DNS', 1, 32, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (16, 'Google域名', '/google.com/', 'foreign', 'wildcard', 'foreign', 'Google相关域名使用国外DNS', 1, 40, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (17, 'YouTube域名', '/youtube.com/', 'foreign', 'wildcard', 'foreign', 'YouTube相关域名使用国外DNS', 1, 41, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (18, 'GitHub域名', '/github.com/', 'foreign', 'wildcard', 'foreign', 'GitHub相关域名使用国外DNS', 1, 42, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (19, '微软域名', '/microsoft.com/', 'foreign', 'wildcard', 'foreign', '微软相关域名使用国外DNS', 1, 43, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (20, '苹果域名', '/apple.com/', 'foreign', 'wildcard', 'foreign', '苹果相关域名使用国外DNS', 1, 44, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (21, 'Facebook域名', '/facebook.com/', 'foreign', 'wildcard', 'foreign', 'Facebook相关域名使用国外DNS', 1, 45, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (22, 'Twitter域名', '/twitter.com/', 'foreign', 'wildcard', 'foreign', 'Twitter相关域名使用国外DNS', 1, 46, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (23, '亚马逊域名', '/amazon.com/', 'foreign', 'wildcard', 'foreign', '亚马逊相关域名使用国外DNS', 1, 47, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (24, 'Netflix域名', '/netflix.com/', 'foreign', 'wildcard', 'foreign', 'Netflix相关域名使用国外DNS', 1, 48, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (25, 'Reddit域名', '/reddit.com/', 'foreign', 'wildcard', 'foreign', 'Reddit相关域名使用国外DNS', 1, 49, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_domain_rules` VALUES (26, '维基百科域名', '/wikipedia.org/', 'foreign', 'wildcard', 'foreign', '维基百科相关域名使用国外DNS', 1, 50, '2025-09-16 03:45:01', '2025-09-16 03:45:01');

-- ----------------------------
-- Table structure for smartdns_groups
-- ----------------------------
DROP TABLE IF EXISTS `smartdns_groups`;
CREATE TABLE `smartdns_groups`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '分组名称',
  `display_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '显示名称',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '分组描述',
  `type` enum('china','foreign','secure','ipv6','custom') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'custom' COMMENT '分组类型',
  `priority` int NOT NULL DEFAULT 100 COMMENT '优先级，数字越小优先级越高',
  `enabled` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_name`(`name` ASC) USING BTREE,
  INDEX `idx_type`(`type` ASC) USING BTREE,
  INDEX `idx_enabled`(`enabled` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'SmartDNS服务器分组表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of smartdns_groups
-- ----------------------------
INSERT INTO `smartdns_groups` VALUES (1, 'china', '国内DNS', '测试更新描述', 'china', 10, 1, '2025-09-16 03:45:01', '2025-09-19 09:49:48');
INSERT INTO `smartdns_groups` VALUES (2, 'china-safe', '国内安全DNS', '114DNS安全版，屏蔽恶意网站', 'secure', 20, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_groups` VALUES (3, 'china-secure', '国内安全DNS', 'OneDNS等安全DNS服务器', 'secure', 25, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_groups` VALUES (4, 'china-360', '360安全DNS', '360提供的安全DNS服务', 'secure', 30, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_groups` VALUES (5, 'china-ipv6', '国内IPv6 DNS', '支持IPv6的国内DNS服务器', 'ipv6', 15, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_groups` VALUES (6, 'foreign', '国外DNS', '国外主流DNS服务器，适合国外域名解析', 'foreign', 40, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_groups` VALUES (7, 'foreign-tls', '国外TLS DNS', '支持TLS加密的国外DNS服务器', 'secure', 45, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_groups` VALUES (8, 'foreign-secure', '国外安全DNS', 'Quad9等安全防护DNS服务器', 'secure', 50, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_groups` VALUES (9, 'foreign-ipv6', '国外IPv6 DNS', '支持IPv6的国外DNS服务器', 'ipv6', 55, 1, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_groups` VALUES (14, 'wuhan-telecom', '武汉电信DNS', '武汉电信DNS服务器分组', 'custom', 35, 1, '2025-09-17 06:18:57', '2025-09-17 08:07:59');

-- ----------------------------
-- Table structure for smartdns_servers
-- ----------------------------
DROP TABLE IF EXISTS `smartdns_servers`;
CREATE TABLE `smartdns_servers`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `group_id` bigint UNSIGNED NOT NULL COMMENT '所属分组ID',
  `server_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'DNS服务器地址',
  `server_port` int NOT NULL DEFAULT 53 COMMENT 'DNS服务器端口',
  `server_type` enum('udp','tcp','tls','https') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'udp' COMMENT '服务器类型',
  `provider_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '提供商名称',
  `provider_description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '提供商描述',
  `country` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CN' COMMENT '国家代码',
  `region` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '地区',
  `ipv6_support` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否支持IPv6',
  `security_features` json NULL COMMENT '安全特性配置',
  `performance_config` json NULL COMMENT '性能配置',
  `enabled` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否启用',
  `priority` int NOT NULL DEFAULT 100 COMMENT '优先级',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_server_group`(`server_address` ASC, `server_port` ASC, `group_id` ASC) USING BTREE,
  INDEX `idx_group_id`(`group_id` ASC) USING BTREE,
  INDEX `idx_enabled`(`enabled` ASC) USING BTREE,
  INDEX `idx_country`(`country` ASC) USING BTREE,
  INDEX `idx_server_type`(`server_type` ASC) USING BTREE,
  CONSTRAINT `fk_smartdns_servers_group` FOREIGN KEY (`group_id`) REFERENCES `smartdns_groups` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB AUTO_INCREMENT = 30 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = 'SmartDNS服务器配置表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of smartdns_servers
-- ----------------------------
INSERT INTO `smartdns_servers` VALUES (1, 1, '223.5.5.5', 53, 'udp', '阿里DNS', '阿里云提供的公共DNS服务，稳定快速', 'CN', '全国', 0, NULL, NULL, 0, 10, '2025-09-16 03:45:01', '2025-09-19 09:49:27');
INSERT INTO `smartdns_servers` VALUES (2, 1, '223.6.6.6', 53, 'udp', '阿里DNS', '阿里云提供的公共DNS服务，稳定快速', 'CN', '全国', 0, NULL, NULL, 1, 11, '2025-09-16 03:45:01', '2025-09-19 09:44:02');
INSERT INTO `smartdns_servers` VALUES (3, 1, '119.29.29.29', 53, 'udp', '腾讯DNSPod', '腾讯DNSPod公共DNS，智能解析', 'CN', '全国', 0, NULL, NULL, 1, 20, '2025-09-16 03:45:01', '2025-09-19 09:44:02');
INSERT INTO `smartdns_servers` VALUES (4, 1, '182.254.116.116', 53, 'udp', '腾讯DNSPod', '腾讯DNSPod公共DNS，智能解析', 'CN', '全国', 0, NULL, NULL, 1, 21, '2025-09-16 03:45:01', '2025-09-19 09:44:02');
INSERT INTO `smartdns_servers` VALUES (5, 1, '180.76.76.76', 53, 'udp', '百度DNS', '百度提供的公共DNS服务', 'CN', '全国', 0, NULL, NULL, 1, 30, '2025-09-16 03:45:01', '2025-09-19 09:44:02');
INSERT INTO `smartdns_servers` VALUES (6, 1, '114.114.114.114', 53, 'udp', '114DNS', '最早的国内公共DNS，兼容性强', 'CN', '全国', 0, NULL, NULL, 1, 40, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_servers` VALUES (7, 1, '114.114.115.115', 53, 'udp', '114DNS', '最早的国内公共DNS，兼容性强', 'CN', '全国', 0, NULL, NULL, 1, 41, '2025-09-16 03:45:01', '2025-09-19 09:44:08');
INSERT INTO `smartdns_servers` VALUES (8, 1, '1.2.4.8', 53, 'udp', 'CNNIC SDNS', '中国互联网络信息中心提供', 'CN', '全国', 0, NULL, NULL, 1, 50, '2025-09-16 03:45:01', '2025-09-19 09:44:08');
INSERT INTO `smartdns_servers` VALUES (9, 1, '210.2.4.8', 53, 'udp', 'CNNIC SDNS', '中国互联网络信息中心提供', 'CN', '全国', 0, NULL, NULL, 1, 51, '2025-09-16 03:45:01', '2025-09-19 09:44:08');
INSERT INTO `smartdns_servers` VALUES (10, 2, '114.114.114.119', 53, 'udp', '114DNS安全版', '114DNS安全版，屏蔽恶意网站', 'CN', '全国', 0, NULL, NULL, 1, 10, '2025-09-16 03:45:01', '2025-09-19 09:44:08');
INSERT INTO `smartdns_servers` VALUES (11, 3, '117.50.10.10', 53, 'udp', 'OneDNS', 'OneDNS安全DNS，主打无劫持', 'CN', '全国', 0, NULL, NULL, 1, 10, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_servers` VALUES (12, 4, '101.226.4.6', 53, 'udp', '360安全DNS', '360提供的安全DNS服务', 'CN', '全国', 0, NULL, NULL, 1, 10, '2025-09-16 03:45:01', '2025-09-19 09:44:11');
INSERT INTO `smartdns_servers` VALUES (13, 5, '2400:3200::1', 53, 'udp', '阿里DNS IPv6', '阿里云IPv6 DNS服务', 'CN', '全国', 1, NULL, NULL, 1, 10, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_servers` VALUES (14, 5, '2400:3200:baba::1', 53, 'udp', '阿里DNS IPv6', '阿里云IPv6 DNS服务', 'CN', '全国', 1, NULL, NULL, 1, 11, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_servers` VALUES (15, 6, '8.8.8.8', 53, 'udp', 'Google DNS', 'Google提供的公共DNS服务', 'US', '全球', 0, NULL, NULL, 1, 10, '2025-09-16 03:45:01', '2025-09-19 09:44:15');
INSERT INTO `smartdns_servers` VALUES (16, 6, '8.8.4.4', 53, 'udp', 'Google DNS', 'Google提供的公共DNS服务', 'US', '全球', 0, NULL, NULL, 1, 11, '2025-09-16 03:45:01', '2025-09-19 09:44:15');
INSERT INTO `smartdns_servers` VALUES (17, 6, '1.1.1.1', 53, 'udp', 'Cloudflare DNS', 'Cloudflare提供的快速DNS服务', 'US', '全球', 0, NULL, NULL, 1, 20, '2025-09-16 03:45:01', '2025-09-19 09:43:15');
INSERT INTO `smartdns_servers` VALUES (18, 6, '1.0.0.1', 53, 'udp', 'Cloudflare DNS', 'Cloudflare提供的快速DNS服务', 'US', '全球', 0, NULL, NULL, 1, 21, '2025-09-16 03:45:01', '2025-09-19 09:43:15');
INSERT INTO `smartdns_servers` VALUES (19, 6, '208.67.222.222', 53, 'udp', 'OpenDNS', 'OpenDNS公共DNS服务', 'US', '全球', 0, NULL, NULL, 1, 30, '2025-09-16 03:45:01', '2025-09-19 09:43:15');
INSERT INTO `smartdns_servers` VALUES (20, 7, '8.8.8.8', 853, 'tls', 'Google DNS TLS', 'Google DNS over TLS', 'US', '全球', 0, NULL, NULL, 1, 10, '2025-09-16 03:45:01', '2025-09-19 09:43:16');
INSERT INTO `smartdns_servers` VALUES (21, 7, '1.1.1.1', 853, 'tls', 'Cloudflare DNS TLS', 'Cloudflare DNS over TLS', 'US', '全球', 0, NULL, NULL, 1, 20, '2025-09-16 03:45:01', '2025-09-19 09:43:16');
INSERT INTO `smartdns_servers` VALUES (22, 8, '9.9.9.9', 53, 'udp', 'Quad9', 'Quad9安全DNS，主打安全防护', 'US', '全球', 0, NULL, NULL, 1, 10, '2025-09-16 03:45:01', '2025-09-19 09:43:16');
INSERT INTO `smartdns_servers` VALUES (23, 9, '2001:4860:4860::8888', 53, 'udp', 'Google DNS IPv6', 'Google IPv6 DNS服务', 'US', '全球', 1, NULL, NULL, 1, 10, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_servers` VALUES (24, 9, '2606:4700:4700::1111', 53, 'udp', 'Cloudflare DNS IPv6', 'Cloudflare IPv6 DNS服务', 'US', '全球', 1, NULL, NULL, 1, 20, '2025-09-16 03:45:01', '2025-09-16 03:45:01');
INSERT INTO `smartdns_servers` VALUES (25, 14, '202.103.24.68', 53, 'udp', '武汉电信', '电信', 'CN', '武汉', 0, NULL, NULL, 1, 10, '2025-09-17 06:20:24', '2025-09-19 09:43:22');
INSERT INTO `smartdns_servers` VALUES (26, 14, '202.103.44.150', 53, 'udp', '武汉电信DNS备用', '武汉电信DNS备用', 'CN', '武汉', 0, NULL, NULL, 1, 10, '2025-09-17 08:07:07', '2025-09-19 09:43:22');
INSERT INTO `smartdns_servers` VALUES (27, 1, '218.104.111.114', 53, 'udp', '武汉联通', '', 'CN', '', 0, NULL, NULL, 1, 10, '2025-10-10 07:48:37', '2025-10-10 07:48:37');
INSERT INTO `smartdns_servers` VALUES (28, 1, '218.104.111.122', 53, 'udp', '武汉联通', '', 'CN', '', 0, NULL, NULL, 1, 10, '2025-10-10 07:48:51', '2025-10-10 07:48:51');

-- ----------------------------
-- Table structure for sync_records
-- ----------------------------
DROP TABLE IF EXISTS `sync_records`;
CREATE TABLE `sync_records`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `task_id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务ID',
  `task_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '任务类型(bind9/smartdns)',
  `action` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL COMMENT '操作类型(create/update/delete)',
  `entity_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT NULL COMMENT '实体类型(zone/record/server等)',
  `entity_id` bigint UNSIGNED NULL DEFAULT NULL COMMENT '实体ID',
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'pending' COMMENT '状态(pending/processing/completed/failed)',
  `message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '消息',
  `start_time` datetime(3) NULL DEFAULT NULL COMMENT '开始时间',
  `end_time` datetime(3) NULL DEFAULT NULL COMMENT '结束时间',
  `duration` bigint NULL DEFAULT NULL COMMENT '耗时(毫秒)',
  `retry_count` bigint NULL DEFAULT 0 COMMENT '重试次数',
  `last_error` text CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL COMMENT '最后错误信息',
  `created_at` datetime(3) NULL DEFAULT NULL,
  `updated_at` datetime(3) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_sync_records_entity_id`(`entity_id` ASC) USING BTREE,
  INDEX `idx_sync_records_status`(`status` ASC) USING BTREE,
  INDEX `idx_sync_records_start_time`(`start_time` ASC) USING BTREE,
  INDEX `idx_sync_records_task_id`(`task_id` ASC) USING BTREE,
  INDEX `idx_sync_records_task_type`(`task_type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of sync_records
-- ----------------------------
INSERT INTO `sync_records` VALUES (1, 'forwarder_delete_13_1760497432555514629', 'bind9', 'delete', 'forwarder', 13, 'completed', '处理成功', '2025-10-15 03:03:52.556', '2025-10-15 03:03:52.623', 67, 0, '', '2025-10-15 03:03:52.557', '2025-10-15 03:03:52.625');
INSERT INTO `sync_records` VALUES (2, 'forwarder_delete_13_1760497432560155423', 'bind9', 'delete', 'forwarder', 13, 'completed', '处理成功', '2025-10-15 03:03:52.560', '2025-10-15 03:03:52.673', 49, 0, '', '2025-10-15 03:03:52.625', '2025-10-15 03:03:52.674');
INSERT INTO `sync_records` VALUES (3, 'forwarder_delete_13_1760497757856119917', 'bind9', 'delete', 'forwarder', 13, 'completed', '处理成功', '2025-10-15 03:09:17.856', '2025-10-15 03:09:17.919', 62, 0, '', '2025-10-15 03:09:17.859', '2025-10-15 03:09:17.921');
INSERT INTO `sync_records` VALUES (4, 'forwarder_delete_13_1760497757863409465', 'bind9', 'delete', 'forwarder', 13, 'completed', '处理成功', '2025-10-15 03:09:17.863', '2025-10-15 03:09:17.970', 50, 0, '', '2025-10-15 03:09:17.921', '2025-10-15 03:09:17.971');

-- ----------------------------
-- Table structure for system_monitor_stats
-- ----------------------------
DROP TABLE IF EXISTS `system_monitor_stats`;
CREATE TABLE `system_monitor_stats`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `stat_time` datetime NOT NULL COMMENT '统计时间',
  `cpu_usage` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT 'CPU使用率(%)',
  `memory_usage` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '内存使用率(%)',
  `disk_usage` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '磁盘使用率(%)',
  `disk_read_bytes` bigint NOT NULL DEFAULT 0 COMMENT '磁盘读取字节数',
  `disk_write_bytes` bigint NOT NULL DEFAULT 0 COMMENT '磁盘写入字节数',
  `network_in` bigint NOT NULL DEFAULT 0 COMMENT '网络入流量(bytes)',
  `network_out` bigint NOT NULL DEFAULT 0 COMMENT '网络出流量(bytes)',
  `load_avg_1` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '1分钟平均负载',
  `load_avg_5` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '5分钟平均负载',
  `load_avg_15` decimal(5, 2) NOT NULL DEFAULT 0.00 COMMENT '15分钟平均负载',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_stat_time`(`stat_time` ASC) USING BTREE,
  INDEX `idx_created_at`(`created_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 13 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统监控统计表（简化版）' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of system_monitor_stats
-- ----------------------------

-- ----------------------------
-- Table structure for system_services
-- ----------------------------
DROP TABLE IF EXISTS `system_services`;
CREATE TABLE `system_services`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `service_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '服务名称',
  `display_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '显示名称',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '服务描述',
  `port` int NULL DEFAULT NULL COMMENT '服务端口',
  `status` enum('running','stopped','failed','unknown') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'unknown' COMMENT '服务状态',
  `pid` int NULL DEFAULT NULL COMMENT '进程ID',
  `memory_usage` bigint NULL DEFAULT 0 COMMENT '内存使用量(字节)',
  `cpu_percent` decimal(5, 2) NULL DEFAULT 0.00 COMMENT 'CPU使用率',
  `uptime_seconds` bigint NULL DEFAULT 0 COMMENT '运行时长(秒)',
  `last_start_time` timestamp NULL DEFAULT NULL COMMENT '最后启动时间',
  `auto_restart` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否自动重启',
  `last_checked_at` timestamp NULL DEFAULT NULL COMMENT '最后检查时间',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_service_name`(`service_name` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_last_checked`(`last_checked_at` ASC) USING BTREE,
  INDEX `idx_port`(`port` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 12 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统服务监控表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of system_services
-- ----------------------------
INSERT INTO `system_services` VALUES (7, 'dnsbackend.service', 'DNS管理服务', 'DNS管理系统统一服务(前后端一体化)', 3000, 'unknown', NULL, 0, 0.00, 0, NULL, 1, NULL, '2025-09-05 03:13:26', '2025-09-22 03:27:14');
INSERT INTO `system_services` VALUES (8, 'mysql.service', 'MySQL数据库', 'MySQL数据库服务', 3306, 'unknown', NULL, 0, 0.00, 0, NULL, 1, NULL, '2025-09-05 03:13:26', '2025-09-05 03:13:26');
INSERT INTO `system_services` VALUES (9, 'redis-server.service', 'Redis缓存', 'Redis缓存服务', 6379, 'running', 68931, 11513856, 3.32, 2, '2025-09-05 03:15:40', 1, '2025-09-05 03:15:42', '2025-09-05 03:13:26', '2025-09-05 03:15:42');
INSERT INTO `system_services` VALUES (10, 'bind9.service', 'BIND9 DNS服务', 'BIND9 DNS解析服务', 53, 'unknown', NULL, 0, 0.00, 0, NULL, 1, NULL, '2025-09-05 03:13:26', '2025-09-05 03:13:26');
INSERT INTO `system_services` VALUES (11, 'smartdns.service', 'SmartDNS服务', 'SmartDNS智能DNS解析服务', 53, 'unknown', NULL, 0, 0.00, 0, NULL, 1, NULL, '2025-10-10 02:18:15', '2025-10-10 02:18:15');

-- ----------------------------
-- Table structure for system_settings
-- ----------------------------
DROP TABLE IF EXISTS `system_settings`;
CREATE TABLE `system_settings`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '设置键',
  `value` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '设置值',
  `description` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '设置描述',
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'string' COMMENT '值类型: string, number, boolean, json',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'basic' COMMENT '设置分类: basic, login, security',
  `created_by` bigint UNSIGNED NOT NULL COMMENT '创建者ID',
  `updated_by` bigint UNSIGNED NOT NULL COMMENT '更新者ID',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_system_settings_key`(`setting_key` ASC) USING BTREE,
  INDEX `idx_system_settings_category`(`category` ASC) USING BTREE,
  INDEX `idx_system_settings_type`(`type` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 24 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '系统设置表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of system_settings
-- ----------------------------
INSERT INTO `system_settings` VALUES (1, 'system_name', 'DNS管理系统', '系统名称', 'string', 'basic', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (2, 'system_description', '企业级DNS服务管理平台', '系统描述', 'string', 'basic', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (3, 'system_version', '1.0.0', '系统版本', 'string', 'basic', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (4, 'company_name', '风华科技', '公司名称', 'string', 'basic', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (6, 'icp_number', '鄂ICP备XXXX号', 'ICP备案号', 'string', 'basic', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (7, 'admin_title', 'DNS管理后台', '后台标题', 'string', 'basic', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (8, 'sidebar_logo', 'https://www.xxjsjl.cn/uploads/favicon.ico', '侧边栏Logo', 'string', 'basic', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (9, 'favicon', 'https://www.xxjsjl.cn/uploads/favicon.ico', '网站图标', 'string', 'basic', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (10, 'login_title', 'DNS管理系统', '登录页标题', 'string', 'login', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (11, 'login_subtitle', '企业级DNS服务管理平台', '登录页副标题', 'string', 'login', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (12, 'login_logo', 'https://image.xxjsjl.cn/image/fenghuank.png', '登录页Logo', 'string', 'login', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (13, 'login_background', '', '登录页背景', 'string', 'login', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (14, 'enable_captcha', 'true', '启用验证码', 'boolean', 'login', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (15, 'enable_remember_me', 'true', '启用记住我', 'boolean', 'login', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (16, 'session_timeout', '120', '会话超时时间(分钟)', 'number', 'security', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (17, 'min_password_length', '8', '最小密码长度', 'number', 'security', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (18, 'password_complexity', '[\"lowercase\",\"number\"]', '密码复杂度要求', 'json', 'security', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (19, 'enable_login_lock', 'false', '启用登录锁定', 'boolean', 'security', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (20, 'max_login_attempts', '5', '最大登录尝试次数', 'number', 'security', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (21, 'lock_duration', '15', '锁定时长(分钟)', 'number', 'security', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (22, 'enable_operation_log', 'true', '启用操作日志', 'boolean', 'security', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');
INSERT INTO `system_settings` VALUES (23, 'log_retention_days', '30', '日志保留天数', 'number', 'security', 1, 2, '2025-09-05 03:58:36', '2025-10-10 06:58:10');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `real_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT '',
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `role` enum('super_admin','admin','user') CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NULL DEFAULT 'user',
  `status` bigint NULL DEFAULT 1 COMMENT '状态 0:禁用 1:启用',
  `last_login_time` datetime(3) NULL DEFAULT NULL,
  `created_at` datetime(3) NULL DEFAULT NULL,
  `updated_at` datetime(3) NULL DEFAULT NULL,
  `deleted_at` datetime(3) NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `idx_users_email`(`email` ASC) USING BTREE,
  UNIQUE INDEX `idx_users_username`(`username` ASC) USING BTREE,
  INDEX `idx_users_deleted_at`(`deleted_at` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 4 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_0900_ai_ci ROW_FORMAT = Dynamic;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` VALUES (1, 'admin', '系统管理员', 'admin@example.com', '13800138000', '/uploads/avatars/avatar_1_1760497901.jpg', '$2a$10$hwPuCs0pKRs4CTvRBHzlrOuo1pai/cu.1JiprRbiMCP5D3r.4028i', 'super_admin', 1, NULL, '2025-10-15 03:03:16.000', '2025-10-15 03:11:41.296', NULL);

SET FOREIGN_KEY_CHECKS = 1;
