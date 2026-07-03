-- =====================================================================
-- AI-Powered Leave Management System
-- MySQL 8.4 LTS Schema + Seed Data
-- Generated from the approved database architecture.
-- Engine: InnoDB | Charset: utf8mb4 | Collation: utf8mb4_0900_ai_ci
-- Executes top-to-bottom without FK errors (dependency-ordered).
-- Fix note: approval_workflow_steps had a dangling table definition
-- (missing closing parenthesis) left over after a CHECK constraint
-- was removed; that table has been corrected below.
-- =====================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 1;
SET default_storage_engine = INNODB;

-- =====================================================================
-- SECTION 1: IDENTITY & ACCESS
-- =====================================================================

-- roles: canonical RBAC role definitions (Employee/HR/Manager/Director/Admin)
CREATE TABLE roles (
    id              CHAR(36)     NOT NULL DEFAULT (UUID()),
    name            VARCHAR(50)  NOT NULL,
    description     TEXT         NULL,
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_roles_name (name)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- permissions: atomic action rights (resource:action pairs)
CREATE TABLE permissions (
    id              CHAR(36)     NOT NULL DEFAULT (UUID()),
    code            VARCHAR(100) NOT NULL,
    resource        VARCHAR(50)  NOT NULL,
    action          VARCHAR(50)  NOT NULL,
    description     TEXT         NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_permissions_code (code)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- role_permissions: M:N junction between roles and permissions
CREATE TABLE role_permissions (
    role_id         CHAR(36) NOT NULL,
    permission_id   CHAR(36) NOT NULL,
    PRIMARY KEY (role_id, permission_id),
    KEY idx_role_permissions_permission (permission_id),
    CONSTRAINT fk_role_permissions_role
        FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_role_permissions_permission
        FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- departments: org unit hierarchy (self-referencing). department_head_user_id
-- FK is added later via ALTER TABLE to resolve the departments<->users circular dependency.
CREATE TABLE departments (
    id                       CHAR(36)     NOT NULL DEFAULT (UUID()),
    name                     VARCHAR(150) NOT NULL,
    code                     VARCHAR(20)  NOT NULL,
    parent_department_id     CHAR(36)     NULL,
    department_head_user_id  CHAR(36)     NULL,
    is_active                BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at               DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_departments_name (name),
    UNIQUE KEY uq_departments_code (code),
    KEY idx_departments_parent (parent_department_id),
    CONSTRAINT fk_departments_parent
        FOREIGN KEY (parent_department_id) REFERENCES departments(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- designations: job titles / grades
CREATE TABLE designations (
    id              CHAR(36)     NOT NULL DEFAULT (UUID()),
    title           VARCHAR(100) NOT NULL,
    grade_level     SMALLINT     NULL,
    department_id   CHAR(36)     NULL,
    PRIMARY KEY (id),
    KEY idx_designations_department (department_id),
    CONSTRAINT fk_designations_department
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- users: core account + org placement record (sensitive PII lives separately in employee_profiles)
CREATE TABLE users (
    id                      CHAR(36)     NOT NULL DEFAULT (UUID()),
    employee_code           VARCHAR(20)  NOT NULL,
    email                   VARCHAR(255) NOT NULL,
    password_hash           VARCHAR(255) NOT NULL,
    first_name              VARCHAR(100) NOT NULL,
    last_name               VARCHAR(100) NOT NULL,
    department_id           CHAR(36)     NOT NULL,
    designation_id          CHAR(36)     NULL,
    reporting_manager_id    CHAR(36)     NULL,
    date_of_joining         DATE         NOT NULL,
    employment_status       ENUM('ACTIVE','ON_LEAVE','SUSPENDED','TERMINATED') NOT NULL DEFAULT 'ACTIVE',
    is_active               BOOLEAN      NOT NULL DEFAULT TRUE,
    last_login_at           DATETIME     NULL,
    created_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at              DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_employee_code (employee_code),
    UNIQUE KEY uq_users_email (email),
    KEY idx_users_department (department_id),
    KEY idx_users_reporting_manager (reporting_manager_id),
    KEY idx_users_employment_status (employment_status),
    CONSTRAINT fk_users_department
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_users_designation
        FOREIGN KEY (designation_id) REFERENCES designations(id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_users_reporting_manager
        FOREIGN KEY (reporting_manager_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Resolve departments -> users circular dependency now that users exists.
ALTER TABLE departments
    ADD CONSTRAINT fk_departments_head_user
        FOREIGN KEY (department_head_user_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
    ADD KEY idx_departments_head_user (department_head_user_id);

-- user_roles: M:N — a user can hold multiple roles (e.g. Manager who is also an Employee)
CREATE TABLE user_roles (
    user_id         CHAR(36)  NOT NULL,
    role_id         CHAR(36)  NOT NULL,
    is_primary      BOOLEAN   NOT NULL DEFAULT FALSE,
    assigned_at     DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id),
    KEY idx_user_roles_role (role_id),
    CONSTRAINT fk_user_roles_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_user_roles_role
        FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- employee_profiles: 1:1 sensitive PII, segregated from users for access control
CREATE TABLE employee_profiles (
    user_id                     CHAR(36)     NOT NULL,
    date_of_birth               DATE         NULL,
    gender                      VARCHAR(20)  NULL,
    phone                       VARCHAR(20)  NULL,
    address                     TEXT         NULL,
    emergency_contact_name      VARCHAR(150) NULL,
    emergency_contact_phone     VARCHAR(20)  NULL,
    blood_group                 VARCHAR(5)   NULL,
    marital_status               VARCHAR(20)  NULL,
    profile_photo_url           VARCHAR(500) NULL,
    PRIMARY KEY (user_id),
    CONSTRAINT fk_employee_profiles_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- refresh_tokens: JWT refresh token store (only hashes are ever stored)
CREATE TABLE refresh_tokens (
    id              CHAR(36)     NOT NULL DEFAULT (UUID()),
    user_id         CHAR(36)     NOT NULL,
    token_hash      VARCHAR(255) NOT NULL,
    issued_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at      DATETIME     NOT NULL,
    revoked_at      DATETIME     NULL,
    device_info     VARCHAR(255) NULL,
    ip_address      VARCHAR(45)  NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_refresh_tokens_hash (token_hash),
    KEY idx_refresh_tokens_user_expiry (user_id, expires_at),
    CONSTRAINT fk_refresh_tokens_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- password_reset_tokens: one-time password reset tokens (hashes only)
CREATE TABLE password_reset_tokens (
    id              CHAR(36)     NOT NULL DEFAULT (UUID()),
    user_id         CHAR(36)     NOT NULL,
    token_hash      VARCHAR(255) NOT NULL,
    expires_at      DATETIME     NOT NULL,
    used_at         DATETIME     NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_password_reset_tokens_hash (token_hash),
    KEY idx_password_reset_tokens_user (user_id),
    CONSTRAINT fk_password_reset_tokens_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- =====================================================================
-- SECTION 2: LEAVE CONFIGURATION
-- =====================================================================

-- leave_types: Casual/Sick/Earned/Maternity etc.
CREATE TABLE leave_types (
    id                      CHAR(36)     NOT NULL DEFAULT (UUID()),
    name                    VARCHAR(100) NOT NULL,
    code                    VARCHAR(20)  NOT NULL,
    description             TEXT         NULL,
    is_paid                 BOOLEAN      NOT NULL DEFAULT TRUE,
    requires_document       BOOLEAN      NOT NULL DEFAULT FALSE,
    max_consecutive_days    SMALLINT     NULL,
    min_notice_days         SMALLINT     NOT NULL DEFAULT 0,
    is_active               BOOLEAN      NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_leave_types_name (name),
    UNIQUE KEY uq_leave_types_code (code)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- leave_policies: configurable rules per leave type / department / gender / tenure
CREATE TABLE leave_policies (
    id                          CHAR(36)       NOT NULL DEFAULT (UUID()),
    leave_type_id               CHAR(36)       NOT NULL,
    department_id               CHAR(36)       NULL,
    applicable_gender           VARCHAR(20)    NULL,
    min_tenure_months           SMALLINT       NOT NULL DEFAULT 0,
    annual_quota                DECIMAL(5,2)   NOT NULL,
    max_carry_forward_days      DECIMAL(5,2)   NOT NULL DEFAULT 0,
    accrual_frequency           ENUM('MONTHLY','QUARTERLY','ANNUALLY','UPFRONT') NOT NULL DEFAULT 'UPFRONT',
    effective_from              DATE           NOT NULL,
    effective_to                DATE           NULL,
    is_active                   BOOLEAN        NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    KEY idx_leave_policies_type_dept_effective (leave_type_id, department_id, effective_from),
    CONSTRAINT fk_leave_policies_leave_type
        FOREIGN KEY (leave_type_id) REFERENCES leave_types(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_leave_policies_department
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_leave_policies_dates
        CHECK (effective_to IS NULL OR effective_to >= effective_from)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- holidays: company / regional holiday calendar
CREATE TABLE holidays (
    id              CHAR(36)     NOT NULL DEFAULT (UUID()),
    name            VARCHAR(150) NOT NULL,
    holiday_date    DATE         NOT NULL,
    holiday_type    ENUM('PUBLIC','OPTIONAL','RESTRICTED') NOT NULL DEFAULT 'PUBLIC',
    department_id   CHAR(36)     NULL,
    region          VARCHAR(50)  NULL,
    year            SMALLINT     NOT NULL,
    is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_holidays_date_dept_region (holiday_date, department_id, region),
    KEY idx_holidays_year (year),
    KEY idx_holidays_date (holiday_date),
    CONSTRAINT fk_holidays_department
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- optional_holiday_selections: employee picks for optional/restricted holidays
CREATE TABLE optional_holiday_selections (
    id              CHAR(36)  NOT NULL DEFAULT (UUID()),
    user_id         CHAR(36)  NOT NULL,
    holiday_id      CHAR(36)  NOT NULL,
    selected_at     DATETIME  NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_optional_holiday_user_holiday (user_id, holiday_id),
    KEY idx_optional_holiday_selections_holiday (holiday_id),
    CONSTRAINT fk_optional_holiday_selections_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_optional_holiday_selections_holiday
        FOREIGN KEY (holiday_id) REFERENCES holidays(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- =====================================================================
-- SECTION 3: LEAVE BALANCE TRACKING
-- =====================================================================

-- leave_balances: current maintained snapshot per user/leave type/year
CREATE TABLE leave_balances (
    id                      CHAR(36)      NOT NULL DEFAULT (UUID()),
    user_id                 CHAR(36)      NOT NULL,
    leave_type_id           CHAR(36)      NOT NULL,
    year                    SMALLINT      NOT NULL,
    allocated_days          DECIMAL(5,2)  NOT NULL DEFAULT 0,
    carried_forward_days    DECIMAL(5,2)  NOT NULL DEFAULT 0,
    used_days               DECIMAL(5,2)  NOT NULL DEFAULT 0,
    available_days          DECIMAL(5,2)  NOT NULL DEFAULT 0,
    last_updated_at         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_leave_balances_user_type_year (user_id, leave_type_id, year),
    KEY idx_leave_balances_user_year (user_id, year),
    CONSTRAINT fk_leave_balances_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_leave_balances_leave_type
        FOREIGN KEY (leave_type_id) REFERENCES leave_types(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_leave_balances_non_negative
        CHECK (allocated_days >= 0 AND carried_forward_days >= 0 AND used_days >= 0)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- =====================================================================
-- SECTION 4: LEAVE REQUESTS & APPROVAL WORKFLOW
-- =====================================================================

-- leave_requests: the core ticket. current_approval_instance_id FK is added later
-- via ALTER TABLE to resolve the leave_requests<->leave_approval_instances circular dependency.
CREATE TABLE leave_requests (
    id                              CHAR(36)      NOT NULL DEFAULT (UUID()),
    ticket_number                   VARCHAR(20)   NOT NULL,
    user_id                         CHAR(36)      NOT NULL,
    leave_type_id                   CHAR(36)      NOT NULL,
    start_date                      DATE          NOT NULL,
    end_date                        DATE          NOT NULL,
    is_half_day                     BOOLEAN       NOT NULL DEFAULT FALSE,
    half_day_session                ENUM('MORNING','AFTERNOON') NULL,
    total_days                      DECIMAL(5,2)  NOT NULL,
    reason                          TEXT          NOT NULL,
    status                          ENUM('DRAFT','SUBMITTED','IN_REVIEW','APPROVED','REJECTED','CANCELLED','ESCALATED') NOT NULL DEFAULT 'DRAFT',
    current_approval_instance_id    CHAR(36)      NULL,
    submitted_at                    DATETIME      NULL,
    decided_at                      DATETIME      NULL,
    cancelled_at                    DATETIME      NULL,
    cancellation_reason             TEXT          NULL,
    created_at                      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at                      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_leave_requests_ticket_number (ticket_number),
    KEY idx_leave_requests_user_status (user_id, status),
    KEY idx_leave_requests_status_submitted (status, submitted_at),
    KEY idx_leave_requests_date_range (start_date, end_date),
    CONSTRAINT fk_leave_requests_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_leave_requests_leave_type
        FOREIGN KEY (leave_type_id) REFERENCES leave_types(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_leave_requests_dates
        CHECK (end_date >= start_date)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- leave_balance_transactions: immutable ledger backing leave_balances
CREATE TABLE leave_balance_transactions (
    id                              CHAR(36)      NOT NULL DEFAULT (UUID()),
    leave_balance_id                CHAR(36)      NOT NULL,
    transaction_type                ENUM('ACCRUAL','DEDUCTION','CARRY_FORWARD','ADJUSTMENT','ENCASHMENT','REVERSAL') NOT NULL,
    amount                          DECIMAL(5,2)  NOT NULL,
    reference_leave_request_id      CHAR(36)      NULL,
    reason                          TEXT          NULL,
    created_by                      CHAR(36)      NULL,
    created_at                      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_leave_balance_transactions_balance_date (leave_balance_id, created_at),
    CONSTRAINT fk_leave_balance_transactions_balance
        FOREIGN KEY (leave_balance_id) REFERENCES leave_balances(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_leave_balance_transactions_request
        FOREIGN KEY (reference_leave_request_id) REFERENCES leave_requests(id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_leave_balance_transactions_created_by
        FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- approval_workflow_templates: named, reusable approval chain definitions
CREATE TABLE approval_workflow_templates (
    id                          CHAR(36)     NOT NULL DEFAULT (UUID()),
    name                        VARCHAR(150) NOT NULL,
    applicable_leave_type_id    CHAR(36)     NULL,
    applicable_department_id    CHAR(36)     NULL,
    is_active                   BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at                  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_approval_workflow_templates_name (name),
    CONSTRAINT fk_approval_workflow_templates_leave_type
        FOREIGN KEY (applicable_leave_type_id) REFERENCES leave_types(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_approval_workflow_templates_department
        FOREIGN KEY (applicable_department_id) REFERENCES departments(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- approval_workflow_steps: ordered steps within a template (the dynamic chain itself)
CREATE TABLE approval_workflow_steps (
    id                          CHAR(36)   NOT NULL DEFAULT (UUID()),
    workflow_template_id        CHAR(36)   NOT NULL,
    step_order                  SMALLINT   NOT NULL,
    approver_type                ENUM('ROLE','SPECIFIC_USER','REPORTING_MANAGER','DEPARTMENT_HEAD') NOT NULL,
    approver_role_id            CHAR(36)   NULL,
    approver_user_id            CHAR(36)   NULL,
    is_mandatory                BOOLEAN    NOT NULL DEFAULT TRUE,
    escalation_after_hours      SMALLINT   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_approval_workflow_steps_template_order (workflow_template_id, step_order),
    KEY idx_approval_workflow_steps_role (approver_role_id),
    KEY idx_approval_workflow_steps_user (approver_user_id),
    CONSTRAINT fk_approval_workflow_steps_template
        FOREIGN KEY (workflow_template_id) REFERENCES approval_workflow_templates(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_approval_workflow_steps_role
        FOREIGN KEY (approver_role_id) REFERENCES roles(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_approval_workflow_steps_user
        FOREIGN KEY (approver_user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- approval_authority_limits: data-driven escalation rules ("HR can approve <= N days")
-- max_days_approvable is nullable: NULL means unlimited authority for that role.
CREATE TABLE approval_authority_limits (
    id                      CHAR(36)      NOT NULL DEFAULT (UUID()),
    role_id                 CHAR(36)      NOT NULL,
    leave_type_id           CHAR(36)      NULL,
    department_id           CHAR(36)      NULL,
    max_days_approvable     DECIMAL(5,2)  NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_approval_authority_limits_scope (role_id, leave_type_id, department_id),
    CONSTRAINT fk_approval_authority_limits_role
        FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_approval_authority_limits_leave_type
        FOREIGN KEY (leave_type_id) REFERENCES leave_types(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_approval_authority_limits_department
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- leave_approval_instances: one live workflow run per leave request
CREATE TABLE leave_approval_instances (
    id                          CHAR(36)   NOT NULL DEFAULT (UUID()),
    leave_request_id            CHAR(36)   NOT NULL,
    workflow_template_id        CHAR(36)   NOT NULL,
    current_step_order          SMALLINT   NOT NULL DEFAULT 1,
    status                      ENUM('IN_PROGRESS','APPROVED','REJECTED','CANCELLED') NOT NULL DEFAULT 'IN_PROGRESS',
    started_at                  DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at                DATETIME   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_leave_approval_instances_request (leave_request_id),
    KEY idx_leave_approval_instances_template (workflow_template_id),
    CONSTRAINT fk_leave_approval_instances_request
        FOREIGN KEY (leave_request_id) REFERENCES leave_requests(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_leave_approval_instances_template
        FOREIGN KEY (workflow_template_id) REFERENCES approval_workflow_templates(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Resolve leave_requests -> leave_approval_instances circular dependency.
ALTER TABLE leave_requests
    ADD CONSTRAINT fk_leave_requests_current_approval_instance
        FOREIGN KEY (current_approval_instance_id) REFERENCES leave_approval_instances(id) ON DELETE SET NULL ON UPDATE CASCADE;

-- leave_approval_step_instances: per-step approval history for a workflow run
CREATE TABLE leave_approval_step_instances (
    id                              CHAR(36)   NOT NULL DEFAULT (UUID()),
    approval_instance_id            CHAR(36)   NOT NULL,
    step_order                      SMALLINT   NOT NULL,
    assigned_approver_user_id       CHAR(36)   NULL,
    status                           ENUM('PENDING','APPROVED','REJECTED','ESCALATED','SKIPPED') NOT NULL DEFAULT 'PENDING',
    comments                        TEXT       NULL,
    acted_at                        DATETIME   NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_leave_approval_step_instances_instance_order (approval_instance_id, step_order),
    KEY idx_leave_approval_step_instances_approver_status (assigned_approver_user_id, status),
    CONSTRAINT fk_leave_approval_step_instances_instance
        FOREIGN KEY (approval_instance_id) REFERENCES leave_approval_instances(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_leave_approval_step_instances_approver
        FOREIGN KEY (assigned_approver_user_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- =====================================================================
-- SECTION 5: GENERIC / REUSABLE CROSS-CUTTING TABLES
-- =====================================================================

-- attachments: polymorphic file storage, reused by any future module
CREATE TABLE attachments (
    id                  CHAR(36)      NOT NULL DEFAULT (UUID()),
    entity_type         VARCHAR(50)   NOT NULL,
    entity_id           CHAR(36)      NOT NULL,
    file_name           VARCHAR(255)  NOT NULL,
    storage_key         VARCHAR(500)  NOT NULL,
    file_type           VARCHAR(50)   NULL,
    file_size_bytes     BIGINT        NULL,
    uploaded_by         CHAR(36)      NULL,
    uploaded_at         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_attachments_entity (entity_type, entity_id),
    CONSTRAINT fk_attachments_uploaded_by
        FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- comments: polymorphic discussion thread, reused by any future module
CREATE TABLE comments (
    id              CHAR(36)     NOT NULL DEFAULT (UUID()),
    entity_type     VARCHAR(50)  NOT NULL,
    entity_id       CHAR(36)     NOT NULL,
    user_id         CHAR(36)     NULL,
    comment_text    TEXT         NOT NULL,
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_comments_entity_created (entity_type, entity_id, created_at),
    CONSTRAINT fk_comments_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- notification_templates: reusable message templates per event type
CREATE TABLE notification_templates (
    id                  CHAR(36)      NOT NULL DEFAULT (UUID()),
    event_type          VARCHAR(100)  NOT NULL,
    channel             ENUM('EMAIL','IN_APP','SMS') NOT NULL,
    subject_template    TEXT          NULL,
    body_template       TEXT          NOT NULL,
    is_active           BOOLEAN       NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_notification_templates_event_type (event_type)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- notifications: per-user notification / delivery record
CREATE TABLE notifications (
    id                          CHAR(36)     NOT NULL DEFAULT (UUID()),
    user_id                     CHAR(36)     NOT NULL,
    template_id                 CHAR(36)     NULL,
    title                       VARCHAR(200) NOT NULL,
    message                     TEXT         NOT NULL,
    reference_entity_type       VARCHAR(50)  NULL,
    reference_entity_id         CHAR(36)     NULL,
    channel                     ENUM('EMAIL','IN_APP','SMS') NOT NULL DEFAULT 'IN_APP',
    is_read                     BOOLEAN      NOT NULL DEFAULT FALSE,
    status                      ENUM('PENDING','SENT','FAILED') NOT NULL DEFAULT 'PENDING',
    sent_at                     DATETIME     NULL,
    created_at                  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_notifications_user_read (user_id, is_read),
    KEY idx_notifications_reference (reference_entity_type, reference_entity_id),
    CONSTRAINT fk_notifications_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_notifications_template
        FOREIGN KEY (template_id) REFERENCES notification_templates(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- audit_logs: polymorphic, append-only action log (no UPDATE/DELETE grants at app layer)
CREATE TABLE audit_logs (
    id              CHAR(36)     NOT NULL DEFAULT (UUID()),
    entity_type     VARCHAR(50)  NOT NULL,
    entity_id       CHAR(36)     NOT NULL,
    action          ENUM('CREATE','UPDATE','DELETE','APPROVE','REJECT','ESCALATE','CANCEL','LOGIN','LOGOUT') NOT NULL,
    performed_by    CHAR(36)     NULL,
    performed_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    old_value       JSON         NULL,
    new_value       JSON         NULL,
    ip_address      VARCHAR(45)  NULL,
    user_agent      VARCHAR(255) NULL,
    PRIMARY KEY (id),
    KEY idx_audit_logs_entity (entity_type, entity_id),
    KEY idx_audit_logs_performed_by_at (performed_by, performed_at),
    CONSTRAINT fk_audit_logs_performed_by
        FOREIGN KEY (performed_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- =====================================================================
-- SECTION 6: AI DATA LAYER
-- =====================================================================

-- ai_model_versions: central registry of model/prompt versions used by all AI features
CREATE TABLE ai_model_versions (
    id                  CHAR(36)     NOT NULL DEFAULT (UUID()),
    model_name          VARCHAR(100) NOT NULL,
    version_label       VARCHAR(50)  NOT NULL,
    provider            VARCHAR(50)  NULL,
    prompt_version      VARCHAR(50)  NULL,
    released_at         DATETIME     NULL,
    is_active           BOOLEAN      NOT NULL DEFAULT TRUE,
    notes               TEXT         NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_ai_model_versions_name_version (model_name, version_label)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ai_leave_summaries: stored AI-generated leave request summaries (versioned, never overwritten)
CREATE TABLE ai_leave_summaries (
    id                  CHAR(36)      NOT NULL DEFAULT (UUID()),
    leave_request_id    CHAR(36)      NOT NULL,
    model_version_id    CHAR(36)      NOT NULL,
    summary_text        TEXT          NOT NULL,
    confidence_score     DECIMAL(4,3)  NULL,
    generated_at         DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_ai_leave_summaries_request_generated (leave_request_id, generated_at),
    CONSTRAINT fk_ai_leave_summaries_request
        FOREIGN KEY (leave_request_id) REFERENCES leave_requests(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ai_leave_summaries_model_version
        FOREIGN KEY (model_version_id) REFERENCES ai_model_versions(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ai_leave_summaries_confidence
        CHECK (confidence_score IS NULL OR (confidence_score >= 0 AND confidence_score <= 1))
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ai_leave_category_predictions: stored AI leave-category suggestions
CREATE TABLE ai_leave_category_predictions (
    id                          CHAR(36)      NOT NULL DEFAULT (UUID()),
    leave_request_id            CHAR(36)      NOT NULL,
    model_version_id            CHAR(36)      NOT NULL,
    predicted_leave_type_id     CHAR(36)      NOT NULL,
    confidence_score            DECIMAL(4,3)  NULL,
    reasoning_text              TEXT          NULL,
    is_accepted                 BOOLEAN       NULL,
    generated_at                DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_ai_leave_category_predictions_request (leave_request_id),
    CONSTRAINT fk_ai_leave_category_predictions_request
        FOREIGN KEY (leave_request_id) REFERENCES leave_requests(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ai_leave_category_predictions_model_version
        FOREIGN KEY (model_version_id) REFERENCES ai_model_versions(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ai_leave_category_predictions_leave_type
        FOREIGN KEY (predicted_leave_type_id) REFERENCES leave_types(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ai_leave_category_predictions_confidence
        CHECK (confidence_score IS NULL OR (confidence_score >= 0 AND confidence_score <= 1))
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ai_policy_compliance_checks: stored AI policy compliance verdicts
CREATE TABLE ai_policy_compliance_checks (
    id                  CHAR(36)      NOT NULL DEFAULT (UUID()),
    leave_request_id    CHAR(36)      NOT NULL,
    model_version_id    CHAR(36)      NOT NULL,
    is_compliant        BOOLEAN       NOT NULL,
    explanation_text    TEXT          NULL,
    confidence_score     DECIMAL(4,3)  NULL,
    checked_at           DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_ai_policy_compliance_checks_request (leave_request_id),
    CONSTRAINT fk_ai_policy_compliance_checks_request
        FOREIGN KEY (leave_request_id) REFERENCES leave_requests(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ai_policy_compliance_checks_model_version
        FOREIGN KEY (model_version_id) REFERENCES ai_model_versions(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_ai_policy_compliance_checks_confidence
        CHECK (confidence_score IS NULL OR (confidence_score >= 0 AND confidence_score <= 1))
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ai_policy_compliance_violations: M:N — which policies a given check flagged
CREATE TABLE ai_policy_compliance_violations (
    id                          CHAR(36)  NOT NULL DEFAULT (UUID()),
    compliance_check_id         CHAR(36)  NOT NULL,
    policy_id                   CHAR(36)  NOT NULL,
    violation_description       TEXT      NOT NULL,
    PRIMARY KEY (id),
    KEY idx_ai_policy_compliance_violations_check (compliance_check_id),
    KEY idx_ai_policy_compliance_violations_policy (policy_id),
    CONSTRAINT fk_ai_policy_compliance_violations_check
        FOREIGN KEY (compliance_check_id) REFERENCES ai_policy_compliance_checks(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ai_policy_compliance_violations_policy
        FOREIGN KEY (policy_id) REFERENCES leave_policies(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ai_hr_search_queries: log of natural-language HR search queries (audit + cache)
CREATE TABLE ai_hr_search_queries (
    id                  CHAR(36)     NOT NULL DEFAULT (UUID()),
    user_id              CHAR(36)     NULL,
    query_text          TEXT         NOT NULL,
    model_version_id    CHAR(36)     NOT NULL,
    results_returned    JSON         NULL,
    result_count        SMALLINT     NULL,
    created_at          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_ai_hr_search_queries_user_created (user_id, created_at),
    CONSTRAINT fk_ai_hr_search_queries_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_ai_hr_search_queries_model_version
        FOREIGN KEY (model_version_id) REFERENCES ai_model_versions(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ai_daily_hr_digest: stored daily HR digest content (generated once, read many times)
CREATE TABLE ai_daily_hr_digest (
    id                  CHAR(36)     NOT NULL DEFAULT (UUID()),
    digest_date         DATE         NOT NULL,
    department_id       CHAR(36)     NULL,
    model_version_id    CHAR(36)     NOT NULL,
    content_text        TEXT         NOT NULL,
    summary_json        JSON         NULL,
    generated_at         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_ai_daily_hr_digest_date_department (digest_date, department_id),
    CONSTRAINT fk_ai_daily_hr_digest_department
        FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ai_daily_hr_digest_model_version
        FOREIGN KEY (model_version_id) REFERENCES ai_model_versions(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ai_daily_hr_digest_recipients: M:N — who received / read a given digest
CREATE TABLE ai_daily_hr_digest_recipients (
    id              CHAR(36)  NOT NULL DEFAULT (UUID()),
    digest_id       CHAR(36)  NOT NULL,
    user_id         CHAR(36)  NOT NULL,
    delivered_at    DATETIME  NULL,
    read_at         DATETIME  NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_ai_daily_hr_digest_recipients_digest_user (digest_id, user_id),
    KEY idx_ai_daily_hr_digest_recipients_user (user_id),
    CONSTRAINT fk_ai_daily_hr_digest_recipients_digest
        FOREIGN KEY (digest_id) REFERENCES ai_daily_hr_digest(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_ai_daily_hr_digest_recipients_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- =====================================================================
-- SEED DATA
-- =====================================================================

-- ---------------------------------------------------------------
-- Roles
-- ---------------------------------------------------------------
INSERT INTO roles (id, name, description) VALUES
    ('11111111-1111-1111-1111-111111111101', 'EMPLOYEE', 'Standard employee — can submit and track own leave requests'),
    ('11111111-1111-1111-1111-111111111102', 'HR',       'Human Resources — first-level reviewer of leave requests'),
    ('11111111-1111-1111-1111-111111111103', 'MANAGER',  'Reporting manager — second-level approver'),
    ('11111111-1111-1111-1111-111111111104', 'DIRECTOR', 'Senior management — final-level approver, unlimited authority'),
    ('11111111-1111-1111-1111-111111111105', 'ADMIN',    'System administrator — full configuration access');

-- ---------------------------------------------------------------
-- Permissions
-- ---------------------------------------------------------------
INSERT INTO permissions (id, code, resource, action, description) VALUES
    ('22222222-2222-2222-2222-222222222201', 'leave_request:create',   'leave_request', 'create',   'Submit a new leave request'),
    ('22222222-2222-2222-2222-222222222202', 'leave_request:view_own', 'leave_request', 'view_own', 'View own leave requests'),
    ('22222222-2222-2222-2222-222222222203', 'leave_request:view_all', 'leave_request', 'view_all', 'View all leave requests'),
    ('22222222-2222-2222-2222-222222222204', 'leave_request:cancel',   'leave_request', 'cancel',   'Cancel a leave request'),
    ('22222222-2222-2222-2222-222222222205', 'leave_request:approve',  'leave_request', 'approve',  'Approve a leave request step'),
    ('22222222-2222-2222-2222-222222222206', 'leave_request:reject',   'leave_request', 'reject',   'Reject a leave request step'),
    ('22222222-2222-2222-2222-222222222207', 'leave_balance:view_own', 'leave_balance', 'view_own', 'View own leave balance'),
    ('22222222-2222-2222-2222-222222222208', 'leave_balance:adjust',   'leave_balance', 'adjust',   'Manually adjust an employee leave balance'),
    ('22222222-2222-2222-2222-222222222209', 'hr_digest:view',         'hr_digest',     'view',     'View AI-generated daily HR digest'),
    ('22222222-2222-2222-2222-222222222210', 'audit_log:view',         'audit_log',     'view',     'View system audit logs'),
    ('22222222-2222-2222-2222-222222222211', 'system_config:manage',   'system_config', 'manage',   'Manage roles, policies, workflow templates');

-- ---------------------------------------------------------------
-- Role-Permission mappings
-- ---------------------------------------------------------------
INSERT INTO role_permissions (role_id, permission_id) VALUES
    -- EMPLOYEE
    ('11111111-1111-1111-1111-111111111101', '22222222-2222-2222-2222-222222222201'),
    ('11111111-1111-1111-1111-111111111101', '22222222-2222-2222-2222-222222222202'),
    ('11111111-1111-1111-1111-111111111101', '22222222-2222-2222-2222-222222222204'),
    ('11111111-1111-1111-1111-111111111101', '22222222-2222-2222-2222-222222222207'),
    -- HR
    ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222201'),
    ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222202'),
    ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222203'),
    ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222205'),
    ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222206'),
    ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222207'),
    ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222208'),
    ('11111111-1111-1111-1111-111111111102', '22222222-2222-2222-2222-222222222209'),
    -- MANAGER
    ('11111111-1111-1111-1111-111111111103', '22222222-2222-2222-2222-222222222201'),
    ('11111111-1111-1111-1111-111111111103', '22222222-2222-2222-2222-222222222202'),
    ('11111111-1111-1111-1111-111111111103', '22222222-2222-2222-2222-222222222205'),
    ('11111111-1111-1111-1111-111111111103', '22222222-2222-2222-2222-222222222206'),
    ('11111111-1111-1111-1111-111111111103', '22222222-2222-2222-2222-222222222207'),
    -- DIRECTOR
    ('11111111-1111-1111-1111-111111111104', '22222222-2222-2222-2222-222222222203'),
    ('11111111-1111-1111-1111-111111111104', '22222222-2222-2222-2222-222222222205'),
    ('11111111-1111-1111-1111-111111111104', '22222222-2222-2222-2222-222222222206'),
    ('11111111-1111-1111-1111-111111111104', '22222222-2222-2222-2222-222222222209'),
    -- ADMIN (all permissions)
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222201'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222202'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222203'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222204'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222205'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222206'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222207'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222208'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222209'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222210'),
    ('11111111-1111-1111-1111-111111111105', '22222222-2222-2222-2222-222222222211');

-- ---------------------------------------------------------------
-- Leave Types
-- ---------------------------------------------------------------
INSERT INTO leave_types (id, name, code, description, is_paid, requires_document, max_consecutive_days, min_notice_days, is_active) VALUES
    ('33333333-3333-3333-3333-333333333301', 'Casual Leave',    'CL',   'Short-notice personal leave',                      TRUE,  FALSE, 3,   0, TRUE),
    ('33333333-3333-3333-3333-333333333302', 'Sick Leave',      'SL',   'Leave for illness or medical needs',               TRUE,  TRUE,  NULL, 0, TRUE),
    ('33333333-3333-3333-3333-333333333303', 'Earned Leave',    'EL',   'Accrued annual leave, plannable in advance',       TRUE,  FALSE, 15,  7, TRUE),
    ('33333333-3333-3333-3333-333333333304', 'Maternity Leave', 'ML',   'Statutory maternity leave',                        TRUE,  TRUE,  182, 30, TRUE),
    ('33333333-3333-3333-3333-333333333305', 'Paternity Leave', 'PL',   'Statutory paternity leave',                        TRUE,  FALSE, 15,  7, TRUE),
    ('33333333-3333-3333-3333-333333333306', 'Leave Without Pay','LWP', 'Unpaid leave beyond available balance',            FALSE, FALSE, NULL, 3, TRUE);

-- ---------------------------------------------------------------
-- One default Department
-- ---------------------------------------------------------------
INSERT INTO departments (id, name, code, parent_department_id, department_head_user_id, is_active) VALUES
    ('44444444-4444-4444-4444-444444444401', 'General', 'GEN', NULL, NULL, TRUE);

-- ---------------------------------------------------------------
-- One default Approval Workflow Template (applies to all leave types / departments)
-- ---------------------------------------------------------------
INSERT INTO approval_workflow_templates (id, name, applicable_leave_type_id, applicable_department_id, is_active) VALUES
    ('55555555-5555-5555-5555-555555555501', 'Standard Leave Chain', NULL, NULL, TRUE);

-- ---------------------------------------------------------------
-- Default Approval Workflow Steps: HR -> Manager -> Director
-- ---------------------------------------------------------------
INSERT INTO approval_workflow_steps (id, workflow_template_id, step_order, approver_type, approver_role_id, approver_user_id, is_mandatory, escalation_after_hours) VALUES
    ('66666666-6666-6666-6666-666666666601', '55555555-5555-5555-5555-555555555501', 1, 'ROLE', '11111111-1111-1111-1111-111111111102', NULL, TRUE, 24),
    ('66666666-6666-6666-6666-666666666602', '55555555-5555-5555-5555-555555555501', 2, 'ROLE', '11111111-1111-1111-1111-111111111103', NULL, TRUE, 24),
    ('66666666-6666-6666-6666-666666666603', '55555555-5555-5555-5555-555555555501', 3, 'ROLE', '11111111-1111-1111-1111-111111111104', NULL, FALSE, 48);

-- ---------------------------------------------------------------
-- Approval Authority Limits (NULL max_days_approvable = unlimited authority)
-- ---------------------------------------------------------------
INSERT INTO approval_authority_limits (id, role_id, leave_type_id, department_id, max_days_approvable) VALUES
    ('77777777-7777-7777-7777-777777777701', '11111111-1111-1111-1111-111111111102', NULL, NULL, 3.00),
    ('77777777-7777-7777-7777-777777777702', '11111111-1111-1111-1111-111111111103', NULL, NULL, 10.00),
    ('77777777-7777-7777-7777-777777777703', '11111111-1111-1111-1111-111111111104', NULL, NULL, NULL);


-- =====================================================================
-- SAMPLE DATA TO VERIFY THE SCHEMA
-- =====================================================================

-- Sample designation
INSERT INTO designations (id, title, grade_level, department_id) VALUES
    ('88888888-8888-8888-8888-888888888801', 'Software Engineer', 3, '44444444-4444-4444-4444-444444444401');

-- Sample users: one HR, one Manager, one Employee reporting to the Manager
INSERT INTO users (id, employee_code, email, password_hash, first_name, last_name, department_id, designation_id, reporting_manager_id, date_of_joining, employment_status, is_active) VALUES
    ('99999999-9999-9999-9999-999999999901', 'EMP-1001', 'hr.user@example.com',      '$2b$12$examplehashhr0000000000000000000000000000000000000000', 'Asha',  'Rao',    '44444444-4444-4444-4444-444444444401', '88888888-8888-8888-8888-888888888801', NULL, '2021-01-15', 'ACTIVE', TRUE),
    ('99999999-9999-9999-9999-999999999902', 'EMP-1002', 'manager.user@example.com','$2b$12$examplehashmgr0000000000000000000000000000000000000000', 'Vikram','Shah',   '44444444-4444-4444-4444-444444444401', '88888888-8888-8888-8888-888888888801', NULL, '2019-06-01', 'ACTIVE', TRUE),
    ('99999999-9999-9999-9999-999999999903', 'EMP-1003', 'employee.user@example.com','$2b$12$examplehashemp0000000000000000000000000000000000000000', 'Shreshta','Iyer', '44444444-4444-4444-4444-444444444401', '88888888-8888-8888-8888-888888888801', '99999999-9999-9999-9999-999999999902', '2023-08-01', 'ACTIVE', TRUE);

-- Assign roles
INSERT INTO user_roles (user_id, role_id, is_primary) VALUES
    ('99999999-9999-9999-9999-999999999901', '11111111-1111-1111-1111-111111111102', TRUE),
    ('99999999-9999-9999-9999-999999999902', '11111111-1111-1111-1111-111111111103', TRUE),
    ('99999999-9999-9999-9999-999999999902', '11111111-1111-1111-1111-111111111101', FALSE),
    ('99999999-9999-9999-9999-999999999903', '11111111-1111-1111-1111-111111111101', TRUE);

-- Set the department head now that a user exists
UPDATE departments
    SET department_head_user_id = '99999999-9999-9999-9999-999999999902'
    WHERE id = '44444444-4444-4444-4444-444444444401';

-- Sample leave balance for the employee (Earned Leave, current year)
INSERT INTO leave_balances (id, user_id, leave_type_id, year, allocated_days, carried_forward_days, used_days, available_days) VALUES
    ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaa01', '99999999-9999-9999-9999-999999999903', '33333333-3333-3333-3333-333333333303', 2026, 18.00, 2.00, 0.00, 20.00);

-- Sample leave request submitted by the employee
INSERT INTO leave_requests (id, ticket_number, user_id, leave_type_id, start_date, end_date, is_half_day, total_days, reason, status, submitted_at) VALUES
    ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01', 'LR-2026-000001', '99999999-9999-9999-9999-999999999903', '33333333-3333-3333-3333-333333333303', '2026-08-10', '2026-08-12', FALSE, 3.00, 'Family function out of town', 'IN_REVIEW', NOW());

-- Spawn the approval workflow instance for that request
INSERT INTO leave_approval_instances (id, leave_request_id, workflow_template_id, current_step_order, status) VALUES
    ('cccccccc-cccc-cccc-cccc-cccccccccc01', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01', '55555555-5555-5555-5555-555555555501', 1, 'IN_PROGRESS');

UPDATE leave_requests
    SET current_approval_instance_id = 'cccccccc-cccc-cccc-cccc-cccccccccc01'
    WHERE id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01';

-- Step instances for that workflow run, HR assigned first
INSERT INTO leave_approval_step_instances (id, approval_instance_id, step_order, assigned_approver_user_id, status) VALUES
    ('dddddddd-dddd-dddd-dddd-dddddddddd01', 'cccccccc-cccc-cccc-cccc-cccccccccc01', 1, '99999999-9999-9999-9999-999999999901', 'PENDING'),
    ('dddddddd-dddd-dddd-dddd-dddddddddd02', 'cccccccc-cccc-cccc-cccc-cccccccccc01', 2, '99999999-9999-9999-9999-999999999902', 'PENDING'),
    ('dddddddd-dddd-dddd-dddd-dddddddddd03', 'cccccccc-cccc-cccc-cccc-cccccccccc01', 3, NULL, 'PENDING');

-- Sample attachment (medical/support document) on the request
INSERT INTO attachments (id, entity_type, entity_id, file_name, storage_key, file_type, file_size_bytes, uploaded_by) VALUES
    ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeee01', 'LEAVE_REQUEST', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01', 'invitation.pdf', 's3://lms-attachments/2026/08/invitation.pdf', 'application/pdf', 204800, '99999999-9999-9999-9999-999999999903');

-- Sample AI model version + AI-generated summary and category prediction for verification
INSERT INTO ai_model_versions (id, model_name, version_label, provider, prompt_version, is_active) VALUES
    ('ffffffff-ffff-ffff-ffff-ffffffffff01', 'claude-sonnet-5', 'v1', 'anthropic', 'leave-summary-v1', TRUE);

INSERT INTO ai_leave_summaries (id, leave_request_id, model_version_id, summary_text, confidence_score) VALUES
    ('11111111-2222-3333-4444-555555555501', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01', 'ffffffff-ffff-ffff-ffff-ffffffffff01', 'Employee requests 3 days of Earned Leave for a family event, well within available balance.', 0.930);

INSERT INTO ai_leave_category_predictions (id, leave_request_id, model_version_id, predicted_leave_type_id, confidence_score, reasoning_text, is_accepted) VALUES
    ('11111111-2222-3333-4444-555555555502', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbb01', 'ffffffff-ffff-ffff-ffff-ffffffffff01', '33333333-3333-3333-3333-333333333303', 0.910, 'Planned, non-medical, advance-notice request matches Earned Leave pattern.', TRUE);

-- Verification queries (read-only; safe to run after seeding)
-- SELECT * FROM leave_requests WHERE ticket_number = 'LR-2026-000001';
-- SELECT s.step_order, u.first_name, s.status FROM leave_approval_step_instances s
--   LEFT JOIN users u ON u.id = s.assigned_approver_user_id
--   WHERE s.approval_instance_id = 'cccccccc-cccc-cccc-cccc-cccccccccc01'
--   ORDER BY s.step_order;
