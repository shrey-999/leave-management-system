CREATE DATABASE  IF NOT EXISTS `leave_management_system` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `leave_management_system`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: leave_management_system
-- ------------------------------------------------------
-- Server version	8.4.10

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `ai_daily_hr_digest`
--

DROP TABLE IF EXISTS `ai_daily_hr_digest`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_daily_hr_digest` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `digest_date` date NOT NULL,
  `department_id` char(36) DEFAULT NULL,
  `model_version_id` char(36) NOT NULL,
  `content_text` text NOT NULL,
  `summary_json` json DEFAULT NULL,
  `generated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ai_daily_hr_digest_date_department` (`digest_date`,`department_id`),
  KEY `fk_ai_daily_hr_digest_department` (`department_id`),
  KEY `fk_ai_daily_hr_digest_model_version` (`model_version_id`),
  CONSTRAINT `fk_ai_daily_hr_digest_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ai_daily_hr_digest_model_version` FOREIGN KEY (`model_version_id`) REFERENCES `ai_model_versions` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_daily_hr_digest`
--

LOCK TABLES `ai_daily_hr_digest` WRITE;
/*!40000 ALTER TABLE `ai_daily_hr_digest` DISABLE KEYS */;
/*!40000 ALTER TABLE `ai_daily_hr_digest` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ai_daily_hr_digest_recipients`
--

DROP TABLE IF EXISTS `ai_daily_hr_digest_recipients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_daily_hr_digest_recipients` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `digest_id` char(36) NOT NULL,
  `user_id` char(36) NOT NULL,
  `delivered_at` datetime DEFAULT NULL,
  `read_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ai_daily_hr_digest_recipients_digest_user` (`digest_id`,`user_id`),
  KEY `idx_ai_daily_hr_digest_recipients_user` (`user_id`),
  CONSTRAINT `fk_ai_daily_hr_digest_recipients_digest` FOREIGN KEY (`digest_id`) REFERENCES `ai_daily_hr_digest` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ai_daily_hr_digest_recipients_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_daily_hr_digest_recipients`
--

LOCK TABLES `ai_daily_hr_digest_recipients` WRITE;
/*!40000 ALTER TABLE `ai_daily_hr_digest_recipients` DISABLE KEYS */;
/*!40000 ALTER TABLE `ai_daily_hr_digest_recipients` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ai_hr_search_queries`
--

DROP TABLE IF EXISTS `ai_hr_search_queries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_hr_search_queries` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `user_id` char(36) DEFAULT NULL,
  `query_text` text NOT NULL,
  `model_version_id` char(36) NOT NULL,
  `results_returned` json DEFAULT NULL,
  `result_count` smallint DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ai_hr_search_queries_user_created` (`user_id`,`created_at`),
  KEY `fk_ai_hr_search_queries_model_version` (`model_version_id`),
  CONSTRAINT `fk_ai_hr_search_queries_model_version` FOREIGN KEY (`model_version_id`) REFERENCES `ai_model_versions` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_ai_hr_search_queries_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_hr_search_queries`
--

LOCK TABLES `ai_hr_search_queries` WRITE;
/*!40000 ALTER TABLE `ai_hr_search_queries` DISABLE KEYS */;
/*!40000 ALTER TABLE `ai_hr_search_queries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ai_leave_category_predictions`
--

DROP TABLE IF EXISTS `ai_leave_category_predictions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_leave_category_predictions` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `leave_request_id` char(36) NOT NULL,
  `model_version_id` char(36) NOT NULL,
  `predicted_leave_type_id` char(36) NOT NULL,
  `confidence_score` decimal(4,3) DEFAULT NULL,
  `reasoning_text` text,
  `is_accepted` tinyint(1) DEFAULT NULL,
  `generated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ai_leave_category_predictions_request` (`leave_request_id`),
  KEY `fk_ai_leave_category_predictions_model_version` (`model_version_id`),
  KEY `fk_ai_leave_category_predictions_leave_type` (`predicted_leave_type_id`),
  CONSTRAINT `fk_ai_leave_category_predictions_leave_type` FOREIGN KEY (`predicted_leave_type_id`) REFERENCES `leave_types` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_ai_leave_category_predictions_model_version` FOREIGN KEY (`model_version_id`) REFERENCES `ai_model_versions` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_ai_leave_category_predictions_request` FOREIGN KEY (`leave_request_id`) REFERENCES `leave_requests` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_ai_leave_category_predictions_confidence` CHECK (((`confidence_score` is null) or ((`confidence_score` >= 0) and (`confidence_score` <= 1))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_leave_category_predictions`
--

LOCK TABLES `ai_leave_category_predictions` WRITE;
/*!40000 ALTER TABLE `ai_leave_category_predictions` DISABLE KEYS */;
INSERT INTO `ai_leave_category_predictions` VALUES ('11111111-2222-3333-4444-555555555502','bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01','ffffffff-ffff-ffff-ffff-ffffffffff01','33333333-3333-3333-3333-333333333303',0.910,'Planned, non-medical, advance-notice request matches Earned Leave pattern.',1,'2026-07-02 14:28:57');
/*!40000 ALTER TABLE `ai_leave_category_predictions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ai_leave_summaries`
--

DROP TABLE IF EXISTS `ai_leave_summaries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_leave_summaries` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `leave_request_id` char(36) NOT NULL,
  `model_version_id` char(36) NOT NULL,
  `summary_text` text NOT NULL,
  `confidence_score` decimal(4,3) DEFAULT NULL,
  `generated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ai_leave_summaries_request_generated` (`leave_request_id`,`generated_at`),
  KEY `fk_ai_leave_summaries_model_version` (`model_version_id`),
  CONSTRAINT `fk_ai_leave_summaries_model_version` FOREIGN KEY (`model_version_id`) REFERENCES `ai_model_versions` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_ai_leave_summaries_request` FOREIGN KEY (`leave_request_id`) REFERENCES `leave_requests` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_ai_leave_summaries_confidence` CHECK (((`confidence_score` is null) or ((`confidence_score` >= 0) and (`confidence_score` <= 1))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_leave_summaries`
--

LOCK TABLES `ai_leave_summaries` WRITE;
/*!40000 ALTER TABLE `ai_leave_summaries` DISABLE KEYS */;
INSERT INTO `ai_leave_summaries` VALUES ('11111111-2222-3333-4444-555555555501','bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01','ffffffff-ffff-ffff-ffff-ffffffffff01','Employee requests 3 days of Earned Leave for a family event, well within available balance.',0.930,'2026-07-02 14:28:57');
/*!40000 ALTER TABLE `ai_leave_summaries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ai_model_versions`
--

DROP TABLE IF EXISTS `ai_model_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_model_versions` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `model_name` varchar(100) NOT NULL,
  `version_label` varchar(50) NOT NULL,
  `provider` varchar(50) DEFAULT NULL,
  `prompt_version` varchar(50) DEFAULT NULL,
  `released_at` datetime DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `notes` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ai_model_versions_name_version` (`model_name`,`version_label`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_model_versions`
--

LOCK TABLES `ai_model_versions` WRITE;
/*!40000 ALTER TABLE `ai_model_versions` DISABLE KEYS */;
INSERT INTO `ai_model_versions` VALUES ('ffffffff-ffff-ffff-ffff-ffffffffff01','claude-sonnet-5','v1','anthropic','leave-summary-v1',NULL,1,NULL);
/*!40000 ALTER TABLE `ai_model_versions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ai_policy_compliance_checks`
--

DROP TABLE IF EXISTS `ai_policy_compliance_checks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_policy_compliance_checks` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `leave_request_id` char(36) NOT NULL,
  `model_version_id` char(36) NOT NULL,
  `is_compliant` tinyint(1) NOT NULL,
  `explanation_text` text,
  `confidence_score` decimal(4,3) DEFAULT NULL,
  `checked_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ai_policy_compliance_checks_request` (`leave_request_id`),
  KEY `fk_ai_policy_compliance_checks_model_version` (`model_version_id`),
  CONSTRAINT `fk_ai_policy_compliance_checks_model_version` FOREIGN KEY (`model_version_id`) REFERENCES `ai_model_versions` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_ai_policy_compliance_checks_request` FOREIGN KEY (`leave_request_id`) REFERENCES `leave_requests` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_ai_policy_compliance_checks_confidence` CHECK (((`confidence_score` is null) or ((`confidence_score` >= 0) and (`confidence_score` <= 1))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_policy_compliance_checks`
--

LOCK TABLES `ai_policy_compliance_checks` WRITE;
/*!40000 ALTER TABLE `ai_policy_compliance_checks` DISABLE KEYS */;
/*!40000 ALTER TABLE `ai_policy_compliance_checks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ai_policy_compliance_violations`
--

DROP TABLE IF EXISTS `ai_policy_compliance_violations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ai_policy_compliance_violations` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `compliance_check_id` char(36) NOT NULL,
  `policy_id` char(36) NOT NULL,
  `violation_description` text NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_ai_policy_compliance_violations_check` (`compliance_check_id`),
  KEY `idx_ai_policy_compliance_violations_policy` (`policy_id`),
  CONSTRAINT `fk_ai_policy_compliance_violations_check` FOREIGN KEY (`compliance_check_id`) REFERENCES `ai_policy_compliance_checks` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_ai_policy_compliance_violations_policy` FOREIGN KEY (`policy_id`) REFERENCES `leave_policies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ai_policy_compliance_violations`
--

LOCK TABLES `ai_policy_compliance_violations` WRITE;
/*!40000 ALTER TABLE `ai_policy_compliance_violations` DISABLE KEYS */;
/*!40000 ALTER TABLE `ai_policy_compliance_violations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `approval_authority_limits`
--

DROP TABLE IF EXISTS `approval_authority_limits`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `approval_authority_limits` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `role_id` char(36) NOT NULL,
  `leave_type_id` char(36) DEFAULT NULL,
  `department_id` char(36) DEFAULT NULL,
  `max_days_approvable` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_approval_authority_limits_scope` (`role_id`,`leave_type_id`,`department_id`),
  KEY `fk_approval_authority_limits_leave_type` (`leave_type_id`),
  KEY `fk_approval_authority_limits_department` (`department_id`),
  CONSTRAINT `fk_approval_authority_limits_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_approval_authority_limits_leave_type` FOREIGN KEY (`leave_type_id`) REFERENCES `leave_types` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_approval_authority_limits_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `approval_authority_limits`
--

LOCK TABLES `approval_authority_limits` WRITE;
/*!40000 ALTER TABLE `approval_authority_limits` DISABLE KEYS */;
INSERT INTO `approval_authority_limits` VALUES ('77777777-7777-7777-7777-777777777701','11111111-1111-1111-1111-111111111102',NULL,NULL,3.00),('77777777-7777-7777-7777-777777777702','11111111-1111-1111-1111-111111111103',NULL,NULL,10.00),('77777777-7777-7777-7777-777777777703','11111111-1111-1111-1111-111111111104',NULL,NULL,NULL);
/*!40000 ALTER TABLE `approval_authority_limits` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `approval_workflow_steps`
--

DROP TABLE IF EXISTS `approval_workflow_steps`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `approval_workflow_steps` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `workflow_template_id` char(36) NOT NULL,
  `step_order` smallint NOT NULL,
  `approver_type` enum('ROLE','SPECIFIC_USER','REPORTING_MANAGER','DEPARTMENT_HEAD') NOT NULL,
  `approver_role_id` char(36) DEFAULT NULL,
  `approver_user_id` char(36) DEFAULT NULL,
  `is_mandatory` tinyint(1) NOT NULL DEFAULT '1',
  `escalation_after_hours` smallint DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_approval_workflow_steps_template_order` (`workflow_template_id`,`step_order`),
  KEY `idx_approval_workflow_steps_role` (`approver_role_id`),
  KEY `idx_approval_workflow_steps_user` (`approver_user_id`),
  CONSTRAINT `fk_approval_workflow_steps_role` FOREIGN KEY (`approver_role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_approval_workflow_steps_template` FOREIGN KEY (`workflow_template_id`) REFERENCES `approval_workflow_templates` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_approval_workflow_steps_user` FOREIGN KEY (`approver_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `approval_workflow_steps`
--

LOCK TABLES `approval_workflow_steps` WRITE;
/*!40000 ALTER TABLE `approval_workflow_steps` DISABLE KEYS */;
INSERT INTO `approval_workflow_steps` VALUES ('66666666-6666-6666-6666-666666666601','55555555-5555-5555-5555-555555555501',1,'ROLE','11111111-1111-1111-1111-111111111102',NULL,1,24),('66666666-6666-6666-6666-666666666602','55555555-5555-5555-5555-555555555501',2,'ROLE','11111111-1111-1111-1111-111111111103',NULL,1,24),('66666666-6666-6666-6666-666666666603','55555555-5555-5555-5555-555555555501',3,'ROLE','11111111-1111-1111-1111-111111111104',NULL,0,48);
/*!40000 ALTER TABLE `approval_workflow_steps` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `approval_workflow_templates`
--

DROP TABLE IF EXISTS `approval_workflow_templates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `approval_workflow_templates` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `name` varchar(150) NOT NULL,
  `applicable_leave_type_id` char(36) DEFAULT NULL,
  `applicable_department_id` char(36) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_approval_workflow_templates_name` (`name`),
  KEY `fk_approval_workflow_templates_leave_type` (`applicable_leave_type_id`),
  KEY `fk_approval_workflow_templates_department` (`applicable_department_id`),
  CONSTRAINT `fk_approval_workflow_templates_department` FOREIGN KEY (`applicable_department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_approval_workflow_templates_leave_type` FOREIGN KEY (`applicable_leave_type_id`) REFERENCES `leave_types` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `approval_workflow_templates`
--

LOCK TABLES `approval_workflow_templates` WRITE;
/*!40000 ALTER TABLE `approval_workflow_templates` DISABLE KEYS */;
INSERT INTO `approval_workflow_templates` VALUES ('55555555-5555-5555-5555-555555555501','Standard Leave Chain',NULL,NULL,1,'2026-07-02 14:28:57');
/*!40000 ALTER TABLE `approval_workflow_templates` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attachments`
--

DROP TABLE IF EXISTS `attachments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attachments` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `entity_type` varchar(50) NOT NULL,
  `entity_id` char(36) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `storage_key` varchar(500) NOT NULL,
  `file_type` varchar(50) DEFAULT NULL,
  `file_size_bytes` bigint DEFAULT NULL,
  `uploaded_by` char(36) DEFAULT NULL,
  `uploaded_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_attachments_entity` (`entity_type`,`entity_id`),
  KEY `fk_attachments_uploaded_by` (`uploaded_by`),
  CONSTRAINT `fk_attachments_uploaded_by` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attachments`
--

LOCK TABLES `attachments` WRITE;
/*!40000 ALTER TABLE `attachments` DISABLE KEYS */;
INSERT INTO `attachments` VALUES ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee01','LEAVE_REQUEST','bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01','invitation.pdf','s3://lms-attachments/2026/08/invitation.pdf','application/pdf',204800,'99999999-9999-9999-9999-999999999903','2026-07-02 14:28:57');
/*!40000 ALTER TABLE `attachments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `audit_logs` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `entity_type` varchar(50) NOT NULL,
  `entity_id` char(36) NOT NULL,
  `action` enum('CREATE','UPDATE','DELETE','APPROVE','REJECT','ESCALATE','CANCEL','LOGIN','LOGOUT') NOT NULL,
  `performed_by` char(36) DEFAULT NULL,
  `performed_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `old_value` json DEFAULT NULL,
  `new_value` json DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_audit_logs_entity` (`entity_type`,`entity_id`),
  KEY `idx_audit_logs_performed_by_at` (`performed_by`,`performed_at`),
  CONSTRAINT `fk_audit_logs_performed_by` FOREIGN KEY (`performed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `comments`
--

DROP TABLE IF EXISTS `comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `comments` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `entity_type` varchar(50) NOT NULL,
  `entity_id` char(36) NOT NULL,
  `user_id` char(36) DEFAULT NULL,
  `comment_text` text NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_comments_entity_created` (`entity_type`,`entity_id`,`created_at`),
  KEY `fk_comments_user` (`user_id`),
  CONSTRAINT `fk_comments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `comments`
--

LOCK TABLES `comments` WRITE;
/*!40000 ALTER TABLE `comments` DISABLE KEYS */;
/*!40000 ALTER TABLE `comments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `departments`
--

DROP TABLE IF EXISTS `departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `departments` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `name` varchar(150) NOT NULL,
  `code` varchar(20) NOT NULL,
  `parent_department_id` char(36) DEFAULT NULL,
  `department_head_user_id` char(36) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_departments_name` (`name`),
  UNIQUE KEY `uq_departments_code` (`code`),
  KEY `idx_departments_parent` (`parent_department_id`),
  KEY `idx_departments_head_user` (`department_head_user_id`),
  CONSTRAINT `fk_departments_head_user` FOREIGN KEY (`department_head_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_departments_parent` FOREIGN KEY (`parent_department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `departments`
--

LOCK TABLES `departments` WRITE;
/*!40000 ALTER TABLE `departments` DISABLE KEYS */;
INSERT INTO `departments` VALUES ('44444444-4444-4444-4444-444444444401','General','GEN',NULL,'99999999-9999-9999-9999-999999999902',1,'2026-07-02 14:28:57','2026-07-02 14:28:57');
/*!40000 ALTER TABLE `departments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `designations`
--

DROP TABLE IF EXISTS `designations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `designations` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `title` varchar(100) NOT NULL,
  `grade_level` smallint DEFAULT NULL,
  `department_id` char(36) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_designations_department` (`department_id`),
  CONSTRAINT `fk_designations_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `designations`
--

LOCK TABLES `designations` WRITE;
/*!40000 ALTER TABLE `designations` DISABLE KEYS */;
INSERT INTO `designations` VALUES ('88888888-8888-8888-8888-888888888801','Software Engineer',3,'44444444-4444-4444-4444-444444444401');
/*!40000 ALTER TABLE `designations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employee_profiles`
--

DROP TABLE IF EXISTS `employee_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `employee_profiles` (
  `user_id` char(36) NOT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` varchar(20) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `address` text,
  `emergency_contact_name` varchar(150) DEFAULT NULL,
  `emergency_contact_phone` varchar(20) DEFAULT NULL,
  `blood_group` varchar(5) DEFAULT NULL,
  `marital_status` varchar(20) DEFAULT NULL,
  `profile_photo_url` varchar(500) DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  CONSTRAINT `fk_employee_profiles_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee_profiles`
--

LOCK TABLES `employee_profiles` WRITE;
/*!40000 ALTER TABLE `employee_profiles` DISABLE KEYS */;
/*!40000 ALTER TABLE `employee_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `holidays`
--

DROP TABLE IF EXISTS `holidays`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `holidays` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `name` varchar(150) NOT NULL,
  `holiday_date` date NOT NULL,
  `holiday_type` enum('PUBLIC','OPTIONAL','RESTRICTED') NOT NULL DEFAULT 'PUBLIC',
  `department_id` char(36) DEFAULT NULL,
  `region` varchar(50) DEFAULT NULL,
  `year` smallint NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_holidays_date_dept_region` (`holiday_date`,`department_id`,`region`),
  KEY `idx_holidays_year` (`year`),
  KEY `idx_holidays_date` (`holiday_date`),
  KEY `fk_holidays_department` (`department_id`),
  CONSTRAINT `fk_holidays_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `holidays`
--

LOCK TABLES `holidays` WRITE;
/*!40000 ALTER TABLE `holidays` DISABLE KEYS */;
/*!40000 ALTER TABLE `holidays` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_approval_instances`
--

DROP TABLE IF EXISTS `leave_approval_instances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_approval_instances` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `leave_request_id` char(36) NOT NULL,
  `workflow_template_id` char(36) NOT NULL,
  `current_step_order` smallint NOT NULL DEFAULT '1',
  `status` enum('IN_PROGRESS','APPROVED','REJECTED','CANCELLED') NOT NULL DEFAULT 'IN_PROGRESS',
  `started_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `completed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_leave_approval_instances_request` (`leave_request_id`),
  KEY `idx_leave_approval_instances_template` (`workflow_template_id`),
  CONSTRAINT `fk_leave_approval_instances_request` FOREIGN KEY (`leave_request_id`) REFERENCES `leave_requests` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_approval_instances_template` FOREIGN KEY (`workflow_template_id`) REFERENCES `approval_workflow_templates` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_approval_instances`
--

LOCK TABLES `leave_approval_instances` WRITE;
/*!40000 ALTER TABLE `leave_approval_instances` DISABLE KEYS */;
INSERT INTO `leave_approval_instances` VALUES ('cccccccc-cccc-cccc-cccc-cccccccccc01','bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01','55555555-5555-5555-5555-555555555501',1,'IN_PROGRESS','2026-07-02 14:28:57',NULL);
/*!40000 ALTER TABLE `leave_approval_instances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_approval_step_instances`
--

DROP TABLE IF EXISTS `leave_approval_step_instances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_approval_step_instances` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `approval_instance_id` char(36) NOT NULL,
  `step_order` smallint NOT NULL,
  `assigned_approver_user_id` char(36) DEFAULT NULL,
  `status` enum('PENDING','APPROVED','REJECTED','ESCALATED','SKIPPED') NOT NULL DEFAULT 'PENDING',
  `comments` text,
  `acted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_leave_approval_step_instances_instance_order` (`approval_instance_id`,`step_order`),
  KEY `idx_leave_approval_step_instances_approver_status` (`assigned_approver_user_id`,`status`),
  CONSTRAINT `fk_leave_approval_step_instances_approver` FOREIGN KEY (`assigned_approver_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_approval_step_instances_instance` FOREIGN KEY (`approval_instance_id`) REFERENCES `leave_approval_instances` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_approval_step_instances`
--

LOCK TABLES `leave_approval_step_instances` WRITE;
/*!40000 ALTER TABLE `leave_approval_step_instances` DISABLE KEYS */;
INSERT INTO `leave_approval_step_instances` VALUES ('dddddddd-dddd-dddd-dddd-dddddddddd01','cccccccc-cccc-cccc-cccc-cccccccccc01',1,'99999999-9999-9999-9999-999999999901','PENDING',NULL,NULL),('dddddddd-dddd-dddd-dddd-dddddddddd02','cccccccc-cccc-cccc-cccc-cccccccccc01',2,'99999999-9999-9999-9999-999999999902','PENDING',NULL,NULL),('dddddddd-dddd-dddd-dddd-dddddddddd03','cccccccc-cccc-cccc-cccc-cccccccccc01',3,NULL,'PENDING',NULL,NULL);
/*!40000 ALTER TABLE `leave_approval_step_instances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_balance_transactions`
--

DROP TABLE IF EXISTS `leave_balance_transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_balance_transactions` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `leave_balance_id` char(36) NOT NULL,
  `transaction_type` enum('ACCRUAL','DEDUCTION','CARRY_FORWARD','ADJUSTMENT','ENCASHMENT','REVERSAL') NOT NULL,
  `amount` decimal(5,2) NOT NULL,
  `reference_leave_request_id` char(36) DEFAULT NULL,
  `reason` text,
  `created_by` char(36) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_leave_balance_transactions_balance_date` (`leave_balance_id`,`created_at`),
  KEY `fk_leave_balance_transactions_request` (`reference_leave_request_id`),
  KEY `fk_leave_balance_transactions_created_by` (`created_by`),
  CONSTRAINT `fk_leave_balance_transactions_balance` FOREIGN KEY (`leave_balance_id`) REFERENCES `leave_balances` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_balance_transactions_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_balance_transactions_request` FOREIGN KEY (`reference_leave_request_id`) REFERENCES `leave_requests` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_balance_transactions`
--

LOCK TABLES `leave_balance_transactions` WRITE;
/*!40000 ALTER TABLE `leave_balance_transactions` DISABLE KEYS */;
/*!40000 ALTER TABLE `leave_balance_transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_balances`
--

DROP TABLE IF EXISTS `leave_balances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_balances` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `user_id` char(36) NOT NULL,
  `leave_type_id` char(36) NOT NULL,
  `year` smallint NOT NULL,
  `allocated_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `carried_forward_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `used_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `available_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `last_updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_leave_balances_user_type_year` (`user_id`,`leave_type_id`,`year`),
  KEY `idx_leave_balances_user_year` (`user_id`,`year`),
  KEY `fk_leave_balances_leave_type` (`leave_type_id`),
  CONSTRAINT `fk_leave_balances_leave_type` FOREIGN KEY (`leave_type_id`) REFERENCES `leave_types` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_balances_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_leave_balances_non_negative` CHECK (((`allocated_days` >= 0) and (`carried_forward_days` >= 0) and (`used_days` >= 0)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_balances`
--

LOCK TABLES `leave_balances` WRITE;
/*!40000 ALTER TABLE `leave_balances` DISABLE KEYS */;
INSERT INTO `leave_balances` VALUES ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaa01','99999999-9999-9999-9999-999999999903','33333333-3333-3333-3333-333333333303',2026,18.00,2.00,0.00,20.00,'2026-07-02 14:28:57');
/*!40000 ALTER TABLE `leave_balances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_policies`
--

DROP TABLE IF EXISTS `leave_policies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_policies` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `leave_type_id` char(36) NOT NULL,
  `department_id` char(36) DEFAULT NULL,
  `applicable_gender` varchar(20) DEFAULT NULL,
  `min_tenure_months` smallint NOT NULL DEFAULT '0',
  `annual_quota` decimal(5,2) NOT NULL,
  `max_carry_forward_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `accrual_frequency` enum('MONTHLY','QUARTERLY','ANNUALLY','UPFRONT') NOT NULL DEFAULT 'UPFRONT',
  `effective_from` date NOT NULL,
  `effective_to` date DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `idx_leave_policies_type_dept_effective` (`leave_type_id`,`department_id`,`effective_from`),
  KEY `fk_leave_policies_department` (`department_id`),
  CONSTRAINT `fk_leave_policies_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_policies_leave_type` FOREIGN KEY (`leave_type_id`) REFERENCES `leave_types` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_leave_policies_dates` CHECK (((`effective_to` is null) or (`effective_to` >= `effective_from`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_policies`
--

LOCK TABLES `leave_policies` WRITE;
/*!40000 ALTER TABLE `leave_policies` DISABLE KEYS */;
/*!40000 ALTER TABLE `leave_policies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_requests`
--

DROP TABLE IF EXISTS `leave_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_requests` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `ticket_number` varchar(20) NOT NULL,
  `user_id` char(36) NOT NULL,
  `leave_type_id` char(36) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `is_half_day` tinyint(1) NOT NULL DEFAULT '0',
  `half_day_session` enum('MORNING','AFTERNOON') DEFAULT NULL,
  `total_days` decimal(5,2) NOT NULL,
  `reason` text NOT NULL,
  `status` enum('DRAFT','SUBMITTED','IN_REVIEW','APPROVED','REJECTED','CANCELLED','ESCALATED') NOT NULL DEFAULT 'DRAFT',
  `current_approval_instance_id` char(36) DEFAULT NULL,
  `submitted_at` datetime DEFAULT NULL,
  `decided_at` datetime DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  `cancellation_reason` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_leave_requests_ticket_number` (`ticket_number`),
  KEY `idx_leave_requests_user_status` (`user_id`,`status`),
  KEY `idx_leave_requests_status_submitted` (`status`,`submitted_at`),
  KEY `idx_leave_requests_date_range` (`start_date`,`end_date`),
  KEY `fk_leave_requests_leave_type` (`leave_type_id`),
  KEY `fk_leave_requests_current_approval_instance` (`current_approval_instance_id`),
  CONSTRAINT `fk_leave_requests_current_approval_instance` FOREIGN KEY (`current_approval_instance_id`) REFERENCES `leave_approval_instances` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_requests_leave_type` FOREIGN KEY (`leave_type_id`) REFERENCES `leave_types` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_leave_requests_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_leave_requests_dates` CHECK ((`end_date` >= `start_date`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_requests`
--

LOCK TABLES `leave_requests` WRITE;
/*!40000 ALTER TABLE `leave_requests` DISABLE KEYS */;
INSERT INTO `leave_requests` VALUES ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01','LR-2026-000001','99999999-9999-9999-9999-999999999903','33333333-3333-3333-3333-333333333303','2026-08-10','2026-08-12',0,NULL,3.00,'Family function out of town','IN_REVIEW','cccccccc-cccc-cccc-cccc-cccccccccc01','2026-07-02 14:28:57',NULL,NULL,NULL,'2026-07-02 14:28:57','2026-07-02 14:28:57');
/*!40000 ALTER TABLE `leave_requests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_types`
--

DROP TABLE IF EXISTS `leave_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_types` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `name` varchar(100) NOT NULL,
  `code` varchar(20) NOT NULL,
  `description` text,
  `is_paid` tinyint(1) NOT NULL DEFAULT '1',
  `requires_document` tinyint(1) NOT NULL DEFAULT '0',
  `max_consecutive_days` smallint DEFAULT NULL,
  `min_notice_days` smallint NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_leave_types_name` (`name`),
  UNIQUE KEY `uq_leave_types_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_types`
--

LOCK TABLES `leave_types` WRITE;
/*!40000 ALTER TABLE `leave_types` DISABLE KEYS */;
INSERT INTO `leave_types` VALUES ('33333333-3333-3333-3333-333333333301','Casual Leave','CL','Short-notice personal leave',1,0,3,0,1),('33333333-3333-3333-3333-333333333302','Sick Leave','SL','Leave for illness or medical needs',1,1,NULL,0,1),('33333333-3333-3333-3333-333333333303','Earned Leave','EL','Accrued annual leave, plannable in advance',1,0,15,7,1),('33333333-3333-3333-3333-333333333304','Maternity Leave','ML','Statutory maternity leave',1,1,182,30,1),('33333333-3333-3333-3333-333333333305','Paternity Leave','PL','Statutory paternity leave',1,0,15,7,1),('33333333-3333-3333-3333-333333333306','Leave Without Pay','LWP','Unpaid leave beyond available balance',0,0,NULL,3,1);
/*!40000 ALTER TABLE `leave_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notification_templates`
--

DROP TABLE IF EXISTS `notification_templates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notification_templates` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `event_type` varchar(100) NOT NULL,
  `channel` enum('EMAIL','IN_APP','SMS') NOT NULL,
  `subject_template` text,
  `body_template` text NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_notification_templates_event_type` (`event_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notification_templates`
--

LOCK TABLES `notification_templates` WRITE;
/*!40000 ALTER TABLE `notification_templates` DISABLE KEYS */;
/*!40000 ALTER TABLE `notification_templates` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `user_id` char(36) NOT NULL,
  `template_id` char(36) DEFAULT NULL,
  `title` varchar(200) NOT NULL,
  `message` text NOT NULL,
  `reference_entity_type` varchar(50) DEFAULT NULL,
  `reference_entity_id` char(36) DEFAULT NULL,
  `channel` enum('EMAIL','IN_APP','SMS') NOT NULL DEFAULT 'IN_APP',
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `status` enum('PENDING','SENT','FAILED') NOT NULL DEFAULT 'PENDING',
  `sent_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_notifications_user_read` (`user_id`,`is_read`),
  KEY `idx_notifications_reference` (`reference_entity_type`,`reference_entity_id`),
  KEY `fk_notifications_template` (`template_id`),
  CONSTRAINT `fk_notifications_template` FOREIGN KEY (`template_id`) REFERENCES `notification_templates` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `optional_holiday_selections`
--

DROP TABLE IF EXISTS `optional_holiday_selections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `optional_holiday_selections` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `user_id` char(36) NOT NULL,
  `holiday_id` char(36) NOT NULL,
  `selected_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_optional_holiday_user_holiday` (`user_id`,`holiday_id`),
  KEY `idx_optional_holiday_selections_holiday` (`holiday_id`),
  CONSTRAINT `fk_optional_holiday_selections_holiday` FOREIGN KEY (`holiday_id`) REFERENCES `holidays` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_optional_holiday_selections_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `optional_holiday_selections`
--

LOCK TABLES `optional_holiday_selections` WRITE;
/*!40000 ALTER TABLE `optional_holiday_selections` DISABLE KEYS */;
/*!40000 ALTER TABLE `optional_holiday_selections` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `user_id` char(36) NOT NULL,
  `token_hash` varchar(255) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_password_reset_tokens_hash` (`token_hash`),
  KEY `idx_password_reset_tokens_user` (`user_id`),
  CONSTRAINT `fk_password_reset_tokens_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `code` varchar(100) NOT NULL,
  `resource` varchar(50) NOT NULL,
  `action` varchar(50) NOT NULL,
  `description` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_permissions_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES ('22222222-2222-2222-2222-222222222201','leave_request:create','leave_request','create','Submit a new leave request'),('22222222-2222-2222-2222-222222222202','leave_request:view_own','leave_request','view_own','View own leave requests'),('22222222-2222-2222-2222-222222222203','leave_request:view_all','leave_request','view_all','View all leave requests'),('22222222-2222-2222-2222-222222222204','leave_request:cancel','leave_request','cancel','Cancel a leave request'),('22222222-2222-2222-2222-222222222205','leave_request:approve','leave_request','approve','Approve a leave request step'),('22222222-2222-2222-2222-222222222206','leave_request:reject','leave_request','reject','Reject a leave request step'),('22222222-2222-2222-2222-222222222207','leave_balance:view_own','leave_balance','view_own','View own leave balance'),('22222222-2222-2222-2222-222222222208','leave_balance:adjust','leave_balance','adjust','Manually adjust an employee leave balance'),('22222222-2222-2222-2222-222222222209','hr_digest:view','hr_digest','view','View AI-generated daily HR digest'),('22222222-2222-2222-2222-222222222210','audit_log:view','audit_log','view','View system audit logs'),('22222222-2222-2222-2222-222222222211','system_config:manage','system_config','manage','Manage roles, policies, workflow templates');
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `refresh_tokens`
--

DROP TABLE IF EXISTS `refresh_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `refresh_tokens` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `user_id` char(36) NOT NULL,
  `token_hash` varchar(255) NOT NULL,
  `issued_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` datetime NOT NULL,
  `revoked_at` datetime DEFAULT NULL,
  `device_info` varchar(255) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_refresh_tokens_hash` (`token_hash`),
  KEY `idx_refresh_tokens_user_expiry` (`user_id`,`expires_at`),
  CONSTRAINT `fk_refresh_tokens_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `refresh_tokens`
--

LOCK TABLES `refresh_tokens` WRITE;
/*!40000 ALTER TABLE `refresh_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `refresh_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permissions` (
  `role_id` char(36) NOT NULL,
  `permission_id` char(36) NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `idx_role_permissions_permission` (`permission_id`),
  CONSTRAINT `fk_role_permissions_permission` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_role_permissions_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` VALUES ('11111111-1111-1111-1111-111111111101','22222222-2222-2222-2222-222222222201'),('11111111-1111-1111-1111-111111111102','22222222-2222-2222-2222-222222222201'),('11111111-1111-1111-1111-111111111103','22222222-2222-2222-2222-222222222201'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222201'),('11111111-1111-1111-1111-111111111101','22222222-2222-2222-2222-222222222202'),('11111111-1111-1111-1111-111111111102','22222222-2222-2222-2222-222222222202'),('11111111-1111-1111-1111-111111111103','22222222-2222-2222-2222-222222222202'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222202'),('11111111-1111-1111-1111-111111111102','22222222-2222-2222-2222-222222222203'),('11111111-1111-1111-1111-111111111104','22222222-2222-2222-2222-222222222203'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222203'),('11111111-1111-1111-1111-111111111101','22222222-2222-2222-2222-222222222204'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222204'),('11111111-1111-1111-1111-111111111102','22222222-2222-2222-2222-222222222205'),('11111111-1111-1111-1111-111111111103','22222222-2222-2222-2222-222222222205'),('11111111-1111-1111-1111-111111111104','22222222-2222-2222-2222-222222222205'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222205'),('11111111-1111-1111-1111-111111111102','22222222-2222-2222-2222-222222222206'),('11111111-1111-1111-1111-111111111103','22222222-2222-2222-2222-222222222206'),('11111111-1111-1111-1111-111111111104','22222222-2222-2222-2222-222222222206'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222206'),('11111111-1111-1111-1111-111111111101','22222222-2222-2222-2222-222222222207'),('11111111-1111-1111-1111-111111111102','22222222-2222-2222-2222-222222222207'),('11111111-1111-1111-1111-111111111103','22222222-2222-2222-2222-222222222207'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222207'),('11111111-1111-1111-1111-111111111102','22222222-2222-2222-2222-222222222208'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222208'),('11111111-1111-1111-1111-111111111102','22222222-2222-2222-2222-222222222209'),('11111111-1111-1111-1111-111111111104','22222222-2222-2222-2222-222222222209'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222209'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222210'),('11111111-1111-1111-1111-111111111105','22222222-2222-2222-2222-222222222211');
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `name` varchar(50) NOT NULL,
  `description` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_roles_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES ('11111111-1111-1111-1111-111111111101','EMPLOYEE','Standard employee — can submit and track own leave requests','2026-07-02 14:28:57','2026-07-02 14:28:57'),('11111111-1111-1111-1111-111111111102','HR','Human Resources — first-level reviewer of leave requests','2026-07-02 14:28:57','2026-07-02 14:28:57'),('11111111-1111-1111-1111-111111111103','MANAGER','Reporting manager — second-level approver','2026-07-02 14:28:57','2026-07-02 14:28:57'),('11111111-1111-1111-1111-111111111104','DIRECTOR','Senior management — final-level approver, unlimited authority','2026-07-02 14:28:57','2026-07-02 14:28:57'),('11111111-1111-1111-1111-111111111105','ADMIN','System administrator — full configuration access','2026-07-02 14:28:57','2026-07-02 14:28:57');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_roles`
--

DROP TABLE IF EXISTS `user_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_roles` (
  `user_id` char(36) NOT NULL,
  `role_id` char(36) NOT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `assigned_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`,`role_id`),
  KEY `idx_user_roles_role` (`role_id`),
  CONSTRAINT `fk_user_roles_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_user_roles_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_roles`
--

LOCK TABLES `user_roles` WRITE;
/*!40000 ALTER TABLE `user_roles` DISABLE KEYS */;
INSERT INTO `user_roles` VALUES ('99999999-9999-9999-9999-999999999901','11111111-1111-1111-1111-111111111102',1,'2026-07-02 14:28:57'),('99999999-9999-9999-9999-999999999902','11111111-1111-1111-1111-111111111101',0,'2026-07-02 14:28:57'),('99999999-9999-9999-9999-999999999902','11111111-1111-1111-1111-111111111103',1,'2026-07-02 14:28:57'),('99999999-9999-9999-9999-999999999903','11111111-1111-1111-1111-111111111101',1,'2026-07-02 14:28:57');
/*!40000 ALTER TABLE `user_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` char(36) NOT NULL DEFAULT (uuid()),
  `employee_code` varchar(20) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `department_id` char(36) NOT NULL,
  `designation_id` char(36) DEFAULT NULL,
  `reporting_manager_id` char(36) DEFAULT NULL,
  `date_of_joining` date NOT NULL,
  `employment_status` enum('ACTIVE','ON_LEAVE','SUSPENDED','TERMINATED') NOT NULL DEFAULT 'ACTIVE',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `last_login_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_employee_code` (`employee_code`),
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `idx_users_department` (`department_id`),
  KEY `idx_users_reporting_manager` (`reporting_manager_id`),
  KEY `idx_users_employment_status` (`employment_status`),
  KEY `fk_users_designation` (`designation_id`),
  CONSTRAINT `fk_users_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_users_designation` FOREIGN KEY (`designation_id`) REFERENCES `designations` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_users_reporting_manager` FOREIGN KEY (`reporting_manager_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES ('99999999-9999-9999-9999-999999999901','EMP-1001','hr.user@example.com','$2b$12$examplehashhr0000000000000000000000000000000000000000','Asha','Rao','44444444-4444-4444-4444-444444444401','88888888-8888-8888-8888-888888888801',NULL,'2021-01-15','ACTIVE',1,NULL,'2026-07-02 14:28:57','2026-07-02 14:28:57'),('99999999-9999-9999-9999-999999999902','EMP-1002','manager.user@example.com','$2b$12$examplehashmgr0000000000000000000000000000000000000000','Vikram','Shah','44444444-4444-4444-4444-444444444401','88888888-8888-8888-8888-888888888801',NULL,'2019-06-01','ACTIVE',1,NULL,'2026-07-02 14:28:57','2026-07-02 14:28:57'),('99999999-9999-9999-9999-999999999903','EMP-1003','employee.user@example.com','$2b$12$examplehashemp0000000000000000000000000000000000000000','Shreshta','Iyer','44444444-4444-4444-4444-444444444401','88888888-8888-8888-8888-888888888801','99999999-9999-9999-9999-999999999902','2023-08-01','ACTIVE',1,NULL,'2026-07-02 14:28:57','2026-07-02 14:28:57');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-07-02 14:36:37
