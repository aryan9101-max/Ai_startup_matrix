-- ============================================================
-- AI Startup Matrix: COMPLETE CODE, PHASES 2 - 4 (MySQL 8.0)
-- PART 1  Phase 2 schema + queries ........ COMMENTED OUT (superseded by Phase 3 schema)
-- PART 2  Phase 3 final schema + view ..... RUNS
-- PART 3  Phase 4 stored programs ......... RUNS
-- PART 4  Sample data (reset) ............. RUNS
-- PART 5  Phase 3 evidence queries ........ RUNS
-- PART 6  Phase 4 demo queries ............ RUNS (sections c,d,e change data)
-- ============================================================

-- ################ PART 1: PHASE 2 (reference only, commented out) ################
-- -- ============================================================
-- -- PHASE 2, Section 3: MySQL DDL script (tables, parents first)
-- -- ============================================================
-- CREATE DATABASE IF NOT EXISTS ai_startup_matrix;
-- USE ai_startup_matrix;
-- 
-- CREATE TABLE SUBSCRIPTION_PLAN (
--  Plan_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Plan_Name VARCHAR(50) NOT NULL UNIQUE,
--  Monthly_Deliverable_Limit INT NOT NULL,
--  Price DECIMAL(8,2) NOT NULL,
--  Plan_Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
--  CONSTRAINT chk_plan_limit CHECK (Monthly_Deliverable_Limit > 0),
--  CONSTRAINT chk_plan_price CHECK (Price >= 0)
-- );
-- 
-- CREATE TABLE USER_ACCOUNT (
--  Account_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Plan_ID INT NOT NULL,
--  Full_Name VARCHAR(100) NOT NULL,
--  Email VARCHAR(150) NOT NULL UNIQUE,
--  Password_Hash VARCHAR(255) NOT NULL,
--  Account_Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
--  CONSTRAINT fk_account_plan FOREIGN KEY (Plan_ID)
--  REFERENCES SUBSCRIPTION_PLAN(Plan_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT
-- );
-- 
-- CREATE TABLE BUSINESS_IDEA (
--  Idea_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Account_ID INT NOT NULL,
--  Idea_Title VARCHAR(150) NOT NULL,
--  Idea_Summary TEXT NOT NULL,
--  Industry VARCHAR(100) NOT NULL,
--  Target_Audience VARCHAR(255) NULL,
--  Created_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
--  Idea_Status ENUM('Draft', 'Submitted', 'Archived') NOT NULL DEFAULT 'Draft',
--  CONSTRAINT fk_idea_account FOREIGN KEY (Account_ID)
--  REFERENCES USER_ACCOUNT(Account_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT
-- );
-- 
-- CREATE TABLE PIPELINE_RUN (
--  Run_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Idea_ID INT NOT NULL,
--  Started_On DATETIME NULL,
--  Completed_On DATETIME NULL,
--  Run_Status ENUM('Queued', 'Running', 'Completed', 'Failed') NOT NULL DEFAULT 'Queued',
--  CONSTRAINT chk_run_times CHECK (
--  Completed_On IS NULL
--  OR (Started_On IS NOT NULL AND Completed_On >= Started_On)
--  ),
--  CONSTRAINT fk_run_idea FOREIGN KEY (Idea_ID)
--  REFERENCES BUSINESS_IDEA(Idea_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT
-- );
-- 
-- CREATE TABLE AGENT (
--  Agent_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Agent_Name VARCHAR(100) NOT NULL UNIQUE,
--  Agent_Type ENUM('Market_Research', 'Business_Plan', 'Financial_Model', 'Brand_Assets',
--  'Landing_Page', 'GTM_Plan', 'Legal_Checklist') NOT NULL,
--  Description TEXT NULL,
--  Agent_Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active'
-- );
-- 
-- -- Associative entity for PIPELINE_RUN M:N AGENT (executes)
-- CREATE TABLE AGENT_TASK (
--  Task_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Run_ID INT NOT NULL,
--  Agent_ID INT NOT NULL,
--  Task_Status ENUM('Pending', 'Running', 'Completed', 'Failed') NOT NULL DEFAULT 'Pending',
--  Started_On DATETIME NULL,
--  Completed_On DATETIME NULL,
--  CONSTRAINT uq_run_agent UNIQUE (Run_ID, Agent_ID),
--  CONSTRAINT chk_task_times CHECK (
--  Completed_On IS NULL
--  OR (Started_On IS NOT NULL AND Completed_On >= Started_On)
--  ),
--  CONSTRAINT fk_task_run FOREIGN KEY (Run_ID)
--  REFERENCES PIPELINE_RUN(Run_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT,
--  CONSTRAINT fk_task_agent FOREIGN KEY (Agent_ID)
--  REFERENCES AGENT(Agent_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT
-- );
-- 
-- CREATE TABLE DELIVERABLE_TYPE (
--  Type_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Type_Name VARCHAR(30) NOT NULL UNIQUE,
--  Description VARCHAR(255) NULL,
--  CONSTRAINT chk_type_name CHECK (Type_Name IN (
--  'Market_Research', 'Business_Plan', 'Financial_Model', 'Brand_Assets',
--  'Landing_Page', 'GTM_Plan', 'Legal_Checklist'))
-- );
-- 
-- CREATE TABLE DELIVERABLE (
--  Deliverable_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Task_ID INT NOT NULL UNIQUE, -- UNIQUE makes AGENT_TASK : DELIVERABLE one-to-one
--  Type_ID INT NOT NULL,
--  Content_Reference VARCHAR(500) NOT NULL,
--  Version_No INT NOT NULL DEFAULT 1,
--  Generated_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
--  CONSTRAINT chk_version CHECK (Version_No >= 1),
--  CONSTRAINT fk_deliverable_task FOREIGN KEY (Task_ID)
--  REFERENCES AGENT_TASK(Task_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT,
--  CONSTRAINT fk_deliverable_type FOREIGN KEY (Type_ID)
--  REFERENCES DELIVERABLE_TYPE(Type_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT
-- );
-- 
-- CREATE TABLE REVISION_REQUEST (
--  Revision_ID INT AUTO_INCREMENT PRIMARY KEY,
--  Deliverable_ID INT NOT NULL,
--  Account_ID INT NOT NULL,
--  Comment TEXT NOT NULL,
--  Requested_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
--  Revision_Status ENUM('Pending', 'In_Progress', 'Resolved', 'Rejected')
--  NOT NULL DEFAULT 'Pending',
--  CONSTRAINT fk_revision_deliverable FOREIGN KEY (Deliverable_ID)
--  REFERENCES DELIVERABLE(Deliverable_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT,
--  CONSTRAINT fk_revision_account FOREIGN KEY (Account_ID)
--  REFERENCES USER_ACCOUNT(Account_ID)
--  ON UPDATE CASCADE ON DELETE RESTRICT
-- );
-- 
-- -- Seed data for the fixed deliverable-type catalog (Rule 15)
-- INSERT INTO DELIVERABLE_TYPE (Type_Name, Description) VALUES
--  ('Market_Research', 'Market size, competitors and customer insights'),
--  ('Business_Plan', 'Structured plan covering model, goals and operations'),
--  ('Financial_Model', 'Revenue, cost and cash-flow projections'),
--  ('Brand_Assets', 'Name, tagline, voice and visual identity guidance'),
--  ('Landing_Page', 'Launch page content and structure'),
--  ('GTM_Plan', 'Go-to-market channels, pricing and launch timeline'),
--  ('Legal_Checklist', 'Registration, compliance and contract checklist');
-- -- (? = parameter supplied by the application)
-- -- ============================================================
-- USE ai_startup_matrix;
-- 
-- -- Quota remaining this month (derived attribute of USER_ACCOUNT)
-- SELECT a.Account_ID, a.Full_Name,
--  p.Monthly_Deliverable_Limit - COUNT(d.Deliverable_ID) AS Quota_Remaining
-- FROM USER_ACCOUNT a
-- JOIN SUBSCRIPTION_PLAN p ON p.Plan_ID = a.Plan_ID
-- LEFT JOIN BUSINESS_IDEA i ON i.Account_ID = a.Account_ID
-- LEFT JOIN PIPELINE_RUN r ON r.Idea_ID = i.Idea_ID
-- LEFT JOIN AGENT_TASK t ON t.Run_ID = r.Run_ID
-- LEFT JOIN DELIVERABLE d ON d.Task_ID = t.Task_ID
--  AND d.Generated_On >= DATE_FORMAT(CURDATE(), '%Y-%m-01')
--  AND d.Generated_On < DATE_FORMAT(CURDATE(), '%Y-%m-01') + INTERVAL 1 MONTH
-- GROUP BY a.Account_ID, a.Full_Name, p.Monthly_Deliverable_Limit;
-- 
-- -- Deliverables per idea (derived attribute of BUSINESS_IDEA)
-- SELECT i.Idea_ID, i.Idea_Title, COUNT(d.Deliverable_ID) AS Deliverable_Count
-- FROM BUSINESS_IDEA i
-- LEFT JOIN PIPELINE_RUN r ON r.Idea_ID = i.Idea_ID
-- LEFT JOIN AGENT_TASK t ON t.Run_ID = r.Run_ID
-- LEFT JOIN DELIVERABLE d ON d.Task_ID = t.Task_ID
-- GROUP BY i.Idea_ID, i.Idea_Title;
-- 
-- -- Run duration and average run time in minutes (derived from PIPELINE_RUN)
-- SELECT Run_ID, TIMESTAMPDIFF(MINUTE, Started_On, Completed_On) AS Run_Duration_Min
-- FROM PIPELINE_RUN
-- WHERE Run_Status = 'Completed';
-- 
-- SELECT AVG(TIMESTAMPDIFF(MINUTE, Started_On, Completed_On)) AS Avg_Run_Time_Min
-- FROM PIPELINE_RUN
-- WHERE Run_Status = 'Completed';
-- 
-- -- Rules 12 and 14: ownership check before inserting a revision request
-- -- (must return a row, otherwise the founder does not own the deliverable's idea)
-- SELECT 1
-- FROM DELIVERABLE d
-- JOIN AGENT_TASK t ON t.Task_ID = d.Task_ID
-- JOIN PIPELINE_RUN r ON r.Run_ID = t.Run_ID
-- JOIN BUSINESS_IDEA i ON i.Idea_ID = r.Idea_ID
-- WHERE d.Deliverable_ID = ? AND i.Account_ID = ?;
-- 
-- -- Rule 9: a run may be marked Completed only when this count is 0
-- SELECT COUNT(*) AS Open_Tasks
-- FROM AGENT_TASK
-- WHERE Run_ID = ? AND Task_Status NOT IN ('Completed', 'Failed');

-- ################ PART 2: PHASE 3 SCHEMA + VIEW ################
-- ============================================================
-- PHASE 3, Section 7: final normalized schema (MySQL 8.0, tables parents first)
-- ============================================================
CREATE DATABASE IF NOT EXISTS ai_startup_matrix;
USE ai_startup_matrix;

CREATE TABLE SUBSCRIPTION_PLAN (
 Plan_ID INT AUTO_INCREMENT PRIMARY KEY,
 Plan_Name VARCHAR(50) NOT NULL UNIQUE,
 Monthly_Deliverable_Limit INT NOT NULL,
 Price DECIMAL(8,2) NOT NULL,
 Plan_Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
 CONSTRAINT chk_plan_limit CHECK (Monthly_Deliverable_Limit > 0),
 CONSTRAINT chk_plan_price CHECK (Price >= 0)
);

CREATE TABLE USER_ACCOUNT (
 Account_ID INT AUTO_INCREMENT PRIMARY KEY,
 Plan_ID INT NOT NULL,
 Full_Name VARCHAR(100) NOT NULL,
 Email VARCHAR(150) NOT NULL UNIQUE,
 Password_Hash VARCHAR(255) NOT NULL,
 Account_Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
 CONSTRAINT fk_account_plan FOREIGN KEY (Plan_ID)
 REFERENCES SUBSCRIPTION_PLAN(Plan_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE BUSINESS_IDEA (
 Idea_ID INT AUTO_INCREMENT PRIMARY KEY,
 Account_ID INT NOT NULL,
 Idea_Title VARCHAR(150) NOT NULL,
 Idea_Summary TEXT NOT NULL,
 Industry VARCHAR(100) NOT NULL,
 Target_Audience VARCHAR(255) NULL,
 Created_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 Idea_Status ENUM('Draft', 'Submitted', 'Archived') NOT NULL DEFAULT 'Draft',
 CONSTRAINT fk_idea_account FOREIGN KEY (Account_ID)
 REFERENCES USER_ACCOUNT(Account_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE PIPELINE_RUN (
 Run_ID INT AUTO_INCREMENT PRIMARY KEY,
 Idea_ID INT NOT NULL,
 Started_On DATETIME NULL,
 Completed_On DATETIME NULL,
 Run_Status ENUM('Queued', 'Running', 'Completed', 'Failed') NOT NULL DEFAULT 'Queued',
 CONSTRAINT chk_run_times CHECK (
 Completed_On IS NULL
 OR (Started_On IS NOT NULL AND Completed_On >= Started_On)
 ),
 CONSTRAINT fk_run_idea FOREIGN KEY (Idea_ID)
 REFERENCES BUSINESS_IDEA(Idea_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE AGENT (
 Agent_ID INT AUTO_INCREMENT PRIMARY KEY,
 Agent_Name VARCHAR(100) NOT NULL UNIQUE,
 Agent_Type ENUM('Market_Research', 'Business_Plan', 'Financial_Model', 'Brand_Assets',
 'Landing_Page', 'GTM_Plan', 'Legal_Checklist') NOT NULL,
 Description TEXT NULL,
 Agent_Status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active'
);

-- Associative entity for PIPELINE_RUN M:N AGENT (executes)
CREATE TABLE AGENT_TASK (
 Task_ID INT AUTO_INCREMENT PRIMARY KEY,
 Run_ID INT NOT NULL,
 Agent_ID INT NOT NULL,
 Task_Status ENUM('Pending', 'Running', 'Completed', 'Failed') NOT NULL DEFAULT 'Pending',
 Started_On DATETIME NULL,
 Completed_On DATETIME NULL,
 CONSTRAINT uq_run_agent UNIQUE (Run_ID, Agent_ID),
 CONSTRAINT chk_task_times CHECK (
 Completed_On IS NULL
 OR (Started_On IS NOT NULL AND Completed_On >= Started_On)
 ),
 CONSTRAINT fk_task_run FOREIGN KEY (Run_ID)
 REFERENCES PIPELINE_RUN(Run_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 CONSTRAINT fk_task_agent FOREIGN KEY (Agent_ID)
 REFERENCES AGENT(Agent_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE DELIVERABLE_TYPE (
 Type_ID INT AUTO_INCREMENT PRIMARY KEY,
 Type_Name VARCHAR(30) NOT NULL UNIQUE,
 Description VARCHAR(255) NULL,
 CONSTRAINT chk_type_name CHECK (Type_Name IN (
 'Market_Research', 'Business_Plan', 'Financial_Model', 'Brand_Assets',
 'Landing_Page', 'GTM_Plan', 'Legal_Checklist'))
);

CREATE TABLE DELIVERABLE (
 Deliverable_ID INT AUTO_INCREMENT PRIMARY KEY,
 Task_ID INT NOT NULL UNIQUE, -- UNIQUE keeps AGENT_TASK : DELIVERABLE 1:1
 Type_ID INT NOT NULL,
 Content_Reference VARCHAR(500) NOT NULL,
 Version_No INT NOT NULL DEFAULT 1,
 Generated_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT chk_version CHECK (Version_No >= 1),
 CONSTRAINT fk_deliverable_task FOREIGN KEY (Task_ID)
 REFERENCES AGENT_TASK(Task_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT,
 CONSTRAINT fk_deliverable_type FOREIGN KEY (Type_ID)
 REFERENCES DELIVERABLE_TYPE(Type_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Account_ID is no longer stored here (it was transitively dependent, see Section 5)
CREATE TABLE REVISION_REQUEST (
 Revision_ID INT AUTO_INCREMENT PRIMARY KEY,
 Deliverable_ID INT NOT NULL,
 Comment TEXT NOT NULL,
 Requested_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 Revision_Status ENUM('Pending', 'In_Progress', 'Resolved', 'Rejected')
 NOT NULL DEFAULT 'Pending',
 CONSTRAINT fk_revision_deliverable FOREIGN KEY (Deliverable_ID)
 REFERENCES DELIVERABLE(Deliverable_ID)
 ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Relationship 10 (USER_ACCOUNT raises REVISION_REQUEST) is now derived through
-- DELIVERABLE -> AGENT_TASK -> PIPELINE_RUN -> BUSINESS_IDEA -> USER_ACCOUNT
DROP VIEW IF EXISTS vw_revision_requester;
CREATE VIEW vw_revision_requester AS
SELECT rr.Revision_ID, rr.Deliverable_ID,
 ua.Account_ID AS Requester_Account_ID, ua.Full_Name AS Requester_Name,
 rr.Comment, rr.Requested_On, rr.Revision_Status
FROM REVISION_REQUEST rr
JOIN DELIVERABLE d ON d.Deliverable_ID = rr.Deliverable_ID
JOIN AGENT_TASK t ON t.Task_ID = d.Task_ID
JOIN PIPELINE_RUN r ON r.Run_ID = t.Run_ID
JOIN BUSINESS_IDEA i ON i.Idea_ID = r.Idea_ID
JOIN USER_ACCOUNT ua ON ua.Account_ID = i.Account_ID;

-- ################ PART 3: PHASE 4 PROGRAMS (02_create_phase4_programs.sql) ################
USE ai_startup_matrix;
/* =====================================================================
   PART 3 : FUNCTIONS  (Phase 4, Section 4)
   ===================================================================== */
DELIMITER $$

DROP FUNCTION IF EXISTS fn_quota_remaining$$
CREATE FUNCTION fn_quota_remaining(p_account_id INT, p_month DATE)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_limit INT DEFAULT NULL;
    DECLARE v_used  INT DEFAULT 0;
    DECLARE v_start DATE;
    DECLARE v_end   DATE;

    IF p_account_id IS NULL OR p_month IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'fn_quota_remaining: account id and month must not be NULL';
    END IF;

    SELECT sp.Monthly_Deliverable_Limit INTO v_limit
    FROM USER_ACCOUNT ua
    JOIN SUBSCRIPTION_PLAN sp ON sp.Plan_ID = ua.Plan_ID
    WHERE ua.Account_ID = p_account_id;

    IF v_limit IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'fn_quota_remaining: account does not exist';
    END IF;

    SET v_start = DATE_SUB(p_month, INTERVAL DAYOFMONTH(p_month) - 1 DAY);
    SET v_end   = DATE_ADD(v_start, INTERVAL 1 MONTH);

    SELECT COUNT(d.Deliverable_ID) INTO v_used
    FROM BUSINESS_IDEA i
    JOIN PIPELINE_RUN r  ON r.Idea_ID = i.Idea_ID
    JOIN AGENT_TASK t    ON t.Run_ID  = r.Run_ID
    JOIN DELIVERABLE d   ON d.Task_ID = t.Task_ID
    WHERE i.Account_ID = p_account_id
      AND d.Generated_On >= v_start
      AND d.Generated_On <  v_end;

    RETURN GREATEST(v_limit - v_used, 0);
END$$

DROP FUNCTION IF EXISTS fn_run_duration_minutes$$
CREATE FUNCTION fn_run_duration_minutes(p_run_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_start DATETIME DEFAULT NULL;
    DECLARE v_end   DATETIME DEFAULT NULL;
    DECLARE v_found INT DEFAULT 0;

    IF p_run_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'fn_run_duration_minutes: run id must not be NULL';
    END IF;

    SELECT Started_On, Completed_On, 1 INTO v_start, v_end, v_found
    FROM PIPELINE_RUN
    WHERE Run_ID = p_run_id;

    IF v_found = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'fn_run_duration_minutes: pipeline run does not exist';
    END IF;

    IF v_start IS NULL OR v_end IS NULL THEN
        RETURN NULL;        -- run not finished yet: duration unknown
    END IF;

    RETURN TIMESTAMPDIFF(MINUTE, v_start, v_end);
END$$

DELIMITER ;

/* =====================================================================
   PART 4 : TRIGGERS  (Phase 4, Section 5)
   ===================================================================== */
DELIMITER $$

DROP TRIGGER IF EXISTS trg_deliverable_before_insert$$
CREATE TRIGGER trg_deliverable_before_insert
BEFORE INSERT ON DELIVERABLE
FOR EACH ROW
BEGIN
    DECLARE v_task_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_agent_type  VARCHAR(30) DEFAULT NULL;
    DECLARE v_type_name   VARCHAR(30) DEFAULT NULL;
    DECLARE v_idea_id     INT DEFAULT NULL;
    DECLARE v_max_version INT DEFAULT 0;

    SELECT t.Task_Status, ag.Agent_Type, r.Idea_ID
      INTO v_task_status, v_agent_type, v_idea_id
    FROM AGENT_TASK t
    JOIN AGENT ag        ON ag.Agent_ID = t.Agent_ID
    JOIN PIPELINE_RUN r  ON r.Run_ID    = t.Run_ID
    WHERE t.Task_ID = NEW.Task_ID;

    IF v_idea_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Deliverable rejected: the task does not exist';
    END IF;

    IF v_task_status <> 'Completed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Deliverable rejected: its task is not Completed';
    END IF;

    SELECT Type_Name INTO v_type_name
    FROM DELIVERABLE_TYPE WHERE Type_ID = NEW.Type_ID;

    IF v_type_name IS NULL OR v_type_name <> v_agent_type THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Deliverable rejected: type does not match the agent type of the task';
    END IF;

    -- Rule 11: Version_No = 1 + highest version for the same idea and type
    SELECT COALESCE(MAX(d.Version_No), 0) INTO v_max_version
    FROM DELIVERABLE d
    JOIN AGENT_TASK t    ON t.Task_ID = d.Task_ID
    JOIN PIPELINE_RUN r  ON r.Run_ID  = t.Run_ID
    WHERE r.Idea_ID = v_idea_id
      AND d.Type_ID = NEW.Type_ID;

    SET NEW.Version_No = v_max_version + 1;
END$$

DROP TRIGGER IF EXISTS trg_revision_before_update$$
CREATE TRIGGER trg_revision_before_update
BEFORE UPDATE ON REVISION_REQUEST
FOR EACH ROW
BEGIN
    IF NEW.Deliverable_ID <> OLD.Deliverable_ID THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Revision rejected: a request cannot be moved to another deliverable';
    END IF;

    IF NEW.Requested_On <> OLD.Requested_On THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Revision rejected: Requested_On is fixed once the request is created';
    END IF;

    IF OLD.Revision_Status IN ('Resolved', 'Rejected')
       AND (NEW.Revision_Status <> OLD.Revision_Status OR NEW.Comment <> OLD.Comment) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Revision rejected: a Resolved or Rejected request is closed';
    END IF;

    IF OLD.Revision_Status = 'Pending'
       AND NEW.Revision_Status NOT IN ('Pending', 'In_Progress', 'Rejected') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Revision rejected: Pending can only move to In_Progress or Rejected';
    END IF;

    IF OLD.Revision_Status = 'In_Progress'
       AND NEW.Revision_Status NOT IN ('In_Progress', 'Resolved', 'Rejected') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Revision rejected: In_Progress can only move to Resolved or Rejected';
    END IF;
END$$

DELIMITER ;

/* =====================================================================
   PART 5 : STORED PROCEDURES  (Phase 4, Section 3)
   ===================================================================== */
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_start_pipeline_run$$
CREATE PROCEDURE sp_start_pipeline_run(
    IN  p_account_id INT,
    IN  p_idea_id    INT,
    OUT p_run_id     INT,
    OUT p_message    VARCHAR(255))
BEGIN
    DECLARE v_owner     INT DEFAULT NULL;
    DECLARE v_idea_stat VARCHAR(20) DEFAULT NULL;
    DECLARE v_acc_stat  VARCHAR(20) DEFAULT NULL;
    DECLARE v_remaining INT DEFAULT 0;
    DECLARE v_tasks     INT DEFAULT 0;
    DECLARE v_err       VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_run_id  = NULL;
        SET p_message = CONCAT('FAILED: ', v_err);
    END;

    SET p_run_id = NULL;
    START TRANSACTION;

    SELECT Account_ID, Idea_Status INTO v_owner, v_idea_stat
    FROM BUSINESS_IDEA WHERE Idea_ID = p_idea_id FOR UPDATE;

    IF v_owner IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Business idea does not exist';
    END IF;
    IF v_owner <> p_account_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Idea belongs to another account';
    END IF;
    IF v_idea_stat = 'Archived' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Archived ideas cannot be run';
    END IF;

    SELECT Account_Status INTO v_acc_stat FROM USER_ACCOUNT WHERE Account_ID = p_account_id;
    IF v_acc_stat <> 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account is not Active';
    END IF;

    IF EXISTS (SELECT 1 FROM PIPELINE_RUN
               WHERE Idea_ID = p_idea_id AND Run_Status IN ('Queued', 'Running')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Idea already has a Queued or Running pipeline run';
    END IF;

    SET v_remaining = fn_quota_remaining(p_account_id, CURDATE());
    IF v_remaining <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Monthly deliverable quota of the plan is used up';
    END IF;

    UPDATE BUSINESS_IDEA SET Idea_Status = 'Submitted' WHERE Idea_ID = p_idea_id;

    INSERT INTO PIPELINE_RUN (Idea_ID, Run_Status) VALUES (p_idea_id, 'Queued');
    SET p_run_id = LAST_INSERT_ID();

    INSERT INTO AGENT_TASK (Run_ID, Agent_ID)
    SELECT p_run_id, Agent_ID FROM AGENT WHERE Agent_Status = 'Active';
    SET v_tasks = ROW_COUNT();

    COMMIT;
    SET p_message = CONCAT('OK: run ', p_run_id, ' queued with ', v_tasks,
                           ' agent tasks; quota left ', v_remaining);
END$$

DROP PROCEDURE IF EXISTS sp_register_deliverable$$
CREATE PROCEDURE sp_register_deliverable(
    IN  p_task_id           INT,
    IN  p_content_reference VARCHAR(500),
    OUT p_deliverable_id    INT,
    OUT p_version_no        INT,
    OUT p_message           VARCHAR(255))
BEGIN
    DECLARE v_status     VARCHAR(20) DEFAULT NULL;
    DECLARE v_agent_type VARCHAR(30) DEFAULT NULL;
    DECLARE v_type_id    INT DEFAULT NULL;
    DECLARE v_err        VARCHAR(255);

    DECLARE EXIT HANDLER FOR 1062          -- duplicate key: task already has a deliverable
    BEGIN
        ROLLBACK;
        SET p_deliverable_id = NULL; SET p_version_no = NULL;
        SET p_message = 'FAILED: this task already has a deliverable (one deliverable per task)';
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        ROLLBACK;
        SET p_deliverable_id = NULL; SET p_version_no = NULL;
        SET p_message = CONCAT('FAILED: ', v_err);
    END;

    SET p_deliverable_id = NULL; SET p_version_no = NULL;
    START TRANSACTION;

    IF p_content_reference IS NULL OR TRIM(p_content_reference) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Content reference must not be empty';
    END IF;

    SELECT t.Task_Status, ag.Agent_Type INTO v_status, v_agent_type
    FROM AGENT_TASK t JOIN AGENT ag ON ag.Agent_ID = t.Agent_ID
    WHERE t.Task_ID = p_task_id;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Task does not exist';
    END IF;

    SELECT Type_ID INTO v_type_id FROM DELIVERABLE_TYPE WHERE Type_Name = v_agent_type;
    IF v_type_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No deliverable type matches the agent type';
    END IF;

    -- Version_No is assigned by trigger trg_deliverable_before_insert
    INSERT INTO DELIVERABLE (Task_ID, Type_ID, Content_Reference)
    VALUES (p_task_id, v_type_id, p_content_reference);

    SET p_deliverable_id = LAST_INSERT_ID();
    SELECT Version_No INTO p_version_no FROM DELIVERABLE WHERE Deliverable_ID = p_deliverable_id;

    COMMIT;
    SET p_message = CONCAT('OK: deliverable ', p_deliverable_id, ' stored as version ', p_version_no);
END$$

DELIMITER ;

/* =====================================================================
   PART 6 : CURSOR PROGRAMS  (Phase 4, Section 2)
   ===================================================================== */
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_cur_monthly_quota_report$$
CREATE PROCEDURE sp_cur_monthly_quota_report(IN p_month DATE)
BEGIN
    DECLARE v_done      INT DEFAULT 0;
    DECLARE v_account   INT;
    DECLARE v_name      VARCHAR(100);
    DECLARE v_plan      VARCHAR(50);
    DECLARE v_limit     INT;
    DECLARE v_remaining INT;
    DECLARE v_used      INT;
    DECLARE v_flag      VARCHAR(15);
    DECLARE v_err       VARCHAR(255);

    DECLARE cur_accounts CURSOR FOR
        SELECT ua.Account_ID, ua.Full_Name, sp.Plan_Name, sp.Monthly_Deliverable_Limit
        FROM USER_ACCOUNT ua
        JOIN SUBSCRIPTION_PLAN sp ON sp.Plan_ID = ua.Plan_ID
        WHERE ua.Account_Status = 'Active'
        ORDER BY ua.Account_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        SELECT CONCAT('Quota report failed: ', v_err) AS error_message;
    END;

    IF p_month IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Month must not be NULL';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_quota_report;
    CREATE TEMPORARY TABLE tmp_quota_report (
        Account_ID INT, Full_Name VARCHAR(100), Plan_Name VARCHAR(50),
        Monthly_Limit INT, Used INT, Quota_Remaining INT, Status_Flag VARCHAR(15));

    OPEN cur_accounts;
    read_loop: LOOP
        FETCH cur_accounts INTO v_account, v_name, v_plan, v_limit;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET v_remaining = fn_quota_remaining(v_account, p_month);
        SET v_used      = v_limit - v_remaining;
        SET v_flag = CASE
                        WHEN v_remaining = 0          THEN 'LIMIT REACHED'
                        WHEN v_used >= 0.8 * v_limit  THEN 'NEAR LIMIT'
                        ELSE 'OK'
                     END;

        INSERT INTO tmp_quota_report
        VALUES (v_account, v_name, v_plan, v_limit, v_used, v_remaining, v_flag);
    END LOOP;
    CLOSE cur_accounts;

    SELECT * FROM tmp_quota_report ORDER BY Account_ID;
END$$

DROP PROCEDURE IF EXISTS sp_cur_finalize_runs$$
CREATE PROCEDURE sp_cur_finalize_runs(OUT p_updated INT, OUT p_message VARCHAR(255))
BEGIN
    DECLARE v_done     INT DEFAULT 0;
    DECLARE v_run      INT;
    DECLARE v_total    INT;
    DECLARE v_finished INT;
    DECLARE v_failed   INT;
    DECLARE v_last     DATETIME;
    DECLARE v_end      DATETIME;
    DECLARE v_err      VARCHAR(255);

    DECLARE cur_runs CURSOR FOR
        SELECT Run_ID FROM PIPELINE_RUN
        WHERE Run_Status IN ('Queued', 'Running')
        ORDER BY Run_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
        SET p_updated = -1;
        SET p_message = CONCAT('FAILED: ', v_err);
    END;

    SET p_updated = 0;

    OPEN cur_runs;
    run_loop: LOOP
        FETCH cur_runs INTO v_run;
        IF v_done = 1 THEN
            LEAVE run_loop;
        END IF;

        -- aggregate query always returns one row, so it never raises NOT FOUND
        SELECT COUNT(*),
               COALESCE(SUM(Task_Status IN ('Completed', 'Failed')), 0),
               COALESCE(SUM(Task_Status = 'Failed'), 0),
               MAX(Completed_On)
          INTO v_total, v_finished, v_failed, v_last
        FROM AGENT_TASK WHERE Run_ID = v_run;

        IF v_total > 0 AND v_finished = v_total THEN
            SET v_end = COALESCE(v_last, NOW());
            UPDATE PIPELINE_RUN
               SET Started_On   = COALESCE(Started_On, v_end),
                   Completed_On = GREATEST(v_end, COALESCE(Started_On, v_end)),
                   Run_Status   = IF(v_failed > 0, 'Failed', 'Completed')
             WHERE Run_ID = v_run;
            SET p_updated = p_updated + 1;
        END IF;
    END LOOP;
    CLOSE cur_runs;

    SET p_message = CONCAT('OK: ', p_updated, ' pipeline run(s) finalized');
END$$

DELIMITER ;


-- ################ PART 4: SAMPLE DATA (00_reset_data.sql) ################
-- Reloads ONLY the sample data (tables, view, functions, triggers, procedures stay).
-- Safe to run any time you want the Phase 3 Section 8 starting state back.
USE ai_startup_matrix;
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE REVISION_REQUEST;
TRUNCATE TABLE DELIVERABLE;
TRUNCATE TABLE AGENT_TASK;
TRUNCATE TABLE AGENT;
TRUNCATE TABLE PIPELINE_RUN;
TRUNCATE TABLE BUSINESS_IDEA;
TRUNCATE TABLE USER_ACCOUNT;
TRUNCATE TABLE SUBSCRIPTION_PLAN;
TRUNCATE TABLE DELIVERABLE_TYPE;
SET FOREIGN_KEY_CHECKS = 1;


-- 1. Fixed catalogue (Rule 15)
INSERT INTO DELIVERABLE_TYPE (Type_Name, Description) VALUES
 ('Market_Research', 'Market size, competitors and customer insights'),
 ('Business_Plan',   'Structured plan covering model, goals and operations'),
 ('Financial_Model', 'Revenue, cost and cash-flow projections'),
 ('Brand_Assets',    'Name, tagline, voice and visual identity guidance'),
 ('Landing_Page',    'Launch page content and structure'),
 ('GTM_Plan',        'Go-to-market channels, pricing and launch timeline'),
 ('Legal_Checklist', 'Registration, compliance and contract checklist');

-- 2. Plans and accounts
INSERT INTO SUBSCRIPTION_PLAN (Plan_Name, Monthly_Deliverable_Limit, Price, Plan_Status) VALUES
 ('Free',    3,  0.00, 'Active'),
 ('Starter', 10, 19.00, 'Active'),
 ('Pro',     40, 49.00, 'Active');

INSERT INTO USER_ACCOUNT (Plan_ID, Full_Name, Email, Password_Hash, Account_Status) VALUES
 (2, 'Aarav Sharma', 'aarav@example.com', 'hash_aarav_01', 'Active'),
 (3, 'Priya Singh',  'priya@example.com', 'hash_priya_02', 'Active'),
 (1, 'Rohan Mehta',  'rohan@example.com', 'hash_rohan_03', 'Active');

-- 3. Ideas
INSERT INTO BUSINESS_IDEA (Account_ID, Idea_Title, Idea_Summary, Industry,
                           Target_Audience, Created_On, Idea_Status) VALUES
 (1, 'FarmFresh Connect', 'Marketplace linking local farmers with city restaurants',
     'Agri-Tech', 'Restaurants and farmers', '2026-11-01 09:00:00', 'Submitted'),
 (2, 'StudyBuddy AI', 'Personalised exam preparation planner for students',
     'EdTech', 'College students', '2026-11-03 11:30:00', 'Submitted'),
 (2, 'GreenRoute', 'Route planner that minimises delivery emissions',
     'Logistics', NULL, '2026-11-05 14:15:00', 'Draft'),
 (3, 'FitTrack Lite', 'Simple habit and workout tracker',
     'Health and Fitness', 'Beginners', '2026-11-06 08:45:00', 'Draft');

-- 4. Runs and agents
INSERT INTO PIPELINE_RUN (Idea_ID, Started_On, Completed_On, Run_Status) VALUES
 (1, '2026-11-01 10:00:00', '2026-11-01 10:42:00', 'Completed'),
 (1, '2026-11-08 16:00:00', '2026-11-08 16:30:00', 'Completed'),
 (2, '2026-11-10 09:00:00', NULL, 'Running');

INSERT INTO AGENT (Agent_Name, Agent_Type, Description, Agent_Status) VALUES
 ('MarketScout',   'Market_Research', 'Analyses market size and competitors', 'Active'),
 ('PlanSmith',     'Business_Plan',   'Drafts the structured business plan', 'Active'),
 ('FinModeler',    'Financial_Model', 'Builds revenue and cost projections', 'Active'),
 ('BrandForge',    'Brand_Assets',    'Creates name, tagline and voice', 'Active'),
 ('PageBuilder',   'Landing_Page',    'Writes launch page content', 'Active'),
 ('GTM Navigator', 'GTM_Plan',        'Plans channels and launch timeline', 'Active'),
 ('LegalGuard',    'Legal_Checklist', 'Lists registration and compliance', 'Active');

-- 5. Tasks, deliverables, revision requests
INSERT INTO AGENT_TASK (Run_ID, Agent_ID, Task_Status, Started_On, Completed_On) VALUES
 (1, 1, 'Completed', '2026-11-01 10:00:00', '2026-11-01 10:15:00'),
 (1, 2, 'Completed', '2026-11-01 10:15:00', '2026-11-01 10:30:00'),
 (1, 3, 'Completed', '2026-11-01 10:30:00', '2026-11-01 10:42:00'),
 (2, 1, 'Completed', '2026-11-08 16:00:00', '2026-11-08 16:12:00'),
 (2, 4, 'Failed',    '2026-11-08 16:12:00', '2026-11-08 16:30:00'),
 (3, 1, 'Running',   '2026-11-10 09:00:00', NULL),
 (3, 2, 'Pending',   NULL, NULL);

INSERT INTO DELIVERABLE (Task_ID, Type_ID, Content_Reference, Version_No, Generated_On) VALUES
 (1, 1, 'files/idea1/market_research_v1.pdf',  1, '2026-11-01 10:15:00'),
 (2, 2, 'files/idea1/business_plan_v1.pdf',    1, '2026-11-01 10:30:00'),
 (3, 3, 'files/idea1/financial_model_v1.xlsx', 1, '2026-11-01 10:42:00'),
 (4, 1, 'files/idea1/market_research_v2.pdf',  2, '2026-11-08 16:12:00');

INSERT INTO REVISION_REQUEST (Deliverable_ID, Comment, Requested_On, Revision_Status) VALUES
 (1, 'Add competitor pricing comparison',      '2026-11-02 12:00:00', 'Resolved'),
 (3, 'Include a 3-year cash-flow projection',  '2026-11-04 15:20:00', 'Pending');

-- ################ PART 5: PHASE 3 EVIDENCE (01_phase3_evidence_queries.sql) ################
USE ai_startup_matrix;
-- ---------- 7.1  Tables created (Phase 3, Section 9.1) ----------
SHOW TABLES;
DESCRIBE REVISION_REQUEST;
SHOW CREATE TABLE DELIVERABLE;
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- V1. Row count of every table
SELECT 'SUBSCRIPTION_PLAN' AS table_name, COUNT(*) AS row_count FROM SUBSCRIPTION_PLAN
UNION ALL SELECT 'USER_ACCOUNT',     COUNT(*) FROM USER_ACCOUNT
UNION ALL SELECT 'BUSINESS_IDEA',    COUNT(*) FROM BUSINESS_IDEA
UNION ALL SELECT 'PIPELINE_RUN',     COUNT(*) FROM PIPELINE_RUN
UNION ALL SELECT 'AGENT',            COUNT(*) FROM AGENT
UNION ALL SELECT 'AGENT_TASK',       COUNT(*) FROM AGENT_TASK
UNION ALL SELECT 'DELIVERABLE_TYPE', COUNT(*) FROM DELIVERABLE_TYPE
UNION ALL SELECT 'DELIVERABLE',      COUNT(*) FROM DELIVERABLE
UNION ALL SELECT 'REVISION_REQUEST', COUNT(*) FROM REVISION_REQUEST;

-- ---------- 7.2  Constraint tests T1-T8 (each must FAIL) ----------
-- NOTE: with the Phase 4 trigger active, T5 stops earlier with ERROR 1644
-- (task 5 is Failed). T4 still gives ERROR 1062.
INSERT INTO BUSINESS_IDEA (Account_ID, Idea_Title, Idea_Summary, Industry) VALUES (99, 'Ghost idea', 'x', 'y');   -- T1 FK  (1452)
DELETE FROM SUBSCRIPTION_PLAN WHERE Plan_ID = 1;                                                                -- T2 RESTRICT (1451)
INSERT INTO AGENT_TASK (Run_ID, Agent_ID) VALUES (1, 1);                                                        -- T3 UNIQUE (1062)
INSERT INTO DELIVERABLE (Task_ID, Type_ID, Content_Reference) VALUES (1, 1, 'files/dup.pdf');                   -- T4 1:1 UNIQUE (1062)
INSERT INTO DELIVERABLE (Task_ID, Type_ID, Content_Reference, Version_No) VALUES (5, 1, 'files/bad.pdf', 0);   -- T5 (trigger 1644 / CHECK 3819)
INSERT INTO DELIVERABLE_TYPE (Type_Name) VALUES ('Podcast');                                                    -- T6 CHECK (3819)
INSERT INTO PIPELINE_RUN (Idea_ID, Started_On, Completed_On)
VALUES (1, '2026-11-02 10:00:00', '2026-11-02 09:00:00');                                                       -- T7 CHECK (3819)
INSERT INTO REVISION_REQUEST (Deliverable_ID, Comment) VALUES (99, 'x');                                        -- T8 FK (1452)

-- ---------- 7.3  JOIN queries J1-J4 ----------
-- J1. Deliverables with type, agent, idea and owner (7-table JOIN)
SELECT d.Deliverable_ID, dt.Type_Name, d.Version_No, ag.Agent_Name,
       i.Idea_Title, ua.Full_Name AS Owner
FROM DELIVERABLE d
JOIN DELIVERABLE_TYPE dt ON dt.Type_ID = d.Type_ID
JOIN AGENT_TASK t        ON t.Task_ID  = d.Task_ID
JOIN AGENT ag            ON ag.Agent_ID = t.Agent_ID
JOIN PIPELINE_RUN r      ON r.Run_ID   = t.Run_ID
JOIN BUSINESS_IDEA i     ON i.Idea_ID  = r.Idea_ID
JOIN USER_ACCOUNT ua     ON ua.Account_ID = i.Account_ID
ORDER BY d.Deliverable_ID;

-- J2. Revision requests with requester (view), plan and deliverable type
SELECT v.Revision_ID, v.Requester_Name, sp.Plan_Name, dt.Type_Name,
       v.Comment, v.Revision_Status
FROM vw_revision_requester v
JOIN DELIVERABLE d        ON d.Deliverable_ID = v.Deliverable_ID
JOIN DELIVERABLE_TYPE dt  ON dt.Type_ID = d.Type_ID
JOIN USER_ACCOUNT ua      ON ua.Account_ID = v.Requester_Account_ID
JOIN SUBSCRIPTION_PLAN sp ON sp.Plan_ID = ua.Plan_ID
ORDER BY v.Revision_ID;

-- J3. Every task, including tasks without a deliverable (LEFT JOIN)
SELECT t.Task_ID, t.Run_ID, ag.Agent_Name, t.Task_Status, d.Deliverable_ID
FROM AGENT_TASK t
JOIN AGENT ag ON ag.Agent_ID = t.Agent_ID
LEFT JOIN DELIVERABLE d ON d.Task_ID = t.Task_ID
ORDER BY t.Task_ID;

-- J4. Derived attribute Deliverable_Count per idea
SELECT i.Idea_ID, i.Idea_Title, COUNT(d.Deliverable_ID) AS Deliverable_Count
FROM BUSINESS_IDEA i
LEFT JOIN PIPELINE_RUN r ON r.Idea_ID = i.Idea_ID
LEFT JOIN AGENT_TASK t   ON t.Run_ID  = r.Run_ID
LEFT JOIN DELIVERABLE d  ON d.Task_ID = t.Task_ID
GROUP BY i.Idea_ID, i.Idea_Title
ORDER BY i.Idea_ID;

-- ---------- 7.4  Phase 2 derived-attribute / rule queries ----------
-- Quota remaining this month
SELECT a.Account_ID, a.Full_Name,
       p.Monthly_Deliverable_Limit - COUNT(d.Deliverable_ID) AS Quota_Remaining
FROM USER_ACCOUNT a
JOIN SUBSCRIPTION_PLAN p ON p.Plan_ID = a.Plan_ID
LEFT JOIN BUSINESS_IDEA i ON i.Account_ID = a.Account_ID
LEFT JOIN PIPELINE_RUN r  ON r.Idea_ID = i.Idea_ID
LEFT JOIN AGENT_TASK t    ON t.Run_ID = r.Run_ID
LEFT JOIN DELIVERABLE d   ON d.Task_ID = t.Task_ID
     AND d.Generated_On >= DATE_FORMAT(CURDATE(), '%Y-%m-01')
     AND d.Generated_On <  DATE_FORMAT(CURDATE(), '%Y-%m-01') + INTERVAL 1 MONTH
GROUP BY a.Account_ID, a.Full_Name, p.Monthly_Deliverable_Limit;

-- Run duration and average run time (minutes)
SELECT Run_ID, TIMESTAMPDIFF(MINUTE, Started_On, Completed_On) AS Run_Duration_Min
FROM PIPELINE_RUN WHERE Run_Status = 'Completed';

SELECT AVG(TIMESTAMPDIFF(MINUTE, Started_On, Completed_On)) AS Avg_Run_Time_Min
FROM PIPELINE_RUN WHERE Run_Status = 'Completed';

-- Rule 9 check: run may be closed only when Open_Tasks = 0
SELECT COUNT(*) AS Open_Tasks
FROM AGENT_TASK WHERE Run_ID = 1 AND Task_Status NOT IN ('Completed', 'Failed');

-- Rules 12/14 ownership check (returns a row only if account 1 owns deliverable 3)
SELECT 1
FROM DELIVERABLE d
JOIN AGENT_TASK t    ON t.Task_ID = d.Task_ID
JOIN PIPELINE_RUN r  ON r.Run_ID  = t.Run_ID
JOIN BUSINESS_IDEA i ON i.Idea_ID = r.Idea_ID
WHERE d.Deliverable_ID = 3 AND i.Account_ID = 1;

-- L1. Lossless-join test (rebuilt_rows = distinct_revisions = original_rows)
SELECT COUNT(*) AS rebuilt_rows,
       COUNT(DISTINCT rr.Revision_ID) AS distinct_revisions,
       (SELECT COUNT(*) FROM REVISION_REQUEST) AS original_rows
FROM REVISION_REQUEST rr
JOIN DELIVERABLE d        ON d.Deliverable_ID = rr.Deliverable_ID
JOIN DELIVERABLE_TYPE dt  ON dt.Type_ID = d.Type_ID
JOIN AGENT_TASK t         ON t.Task_ID = d.Task_ID
JOIN AGENT ag             ON ag.Agent_ID = t.Agent_ID
JOIN PIPELINE_RUN r       ON r.Run_ID = t.Run_ID
JOIN BUSINESS_IDEA i      ON i.Idea_ID = r.Idea_ID
JOIN USER_ACCOUNT ua      ON ua.Account_ID = i.Account_ID
JOIN SUBSCRIPTION_PLAN sp ON sp.Plan_ID = ua.Plan_ID;

-- L2. F16 check: must return 0 rows
SELECT r.Idea_ID, d.Type_ID, d.Version_No, COUNT(*) AS how_many
FROM DELIVERABLE d
JOIN AGENT_TASK t   ON t.Task_ID = d.Task_ID
JOIN PIPELINE_RUN r ON r.Run_ID  = t.Run_ID
GROUP BY r.Idea_ID, d.Type_ID, d.Version_No
HAVING COUNT(*) > 1;

-- Who owns deliverable 3 (Rules 12 and 14)
SELECT Requester_Account_ID, Requester_Name
FROM vw_revision_requester WHERE Deliverable_ID = 3;


-- ################ PART 6: PHASE 4 DEMOS (03_phase4_demo_queries.sql) ################
USE ai_startup_matrix;
-- Phase 4 demos. Run section by section and take a screenshot of each.
-- Sections (c), (d), (e) CHANGE data. Run 00_reset_data.sql to go back to the starting state.
-- (a) Functions
SELECT Account_ID, Full_Name,
       fn_quota_remaining(Account_ID, '2026-11-15') AS Quota_Remaining
FROM USER_ACCOUNT;
SELECT Run_ID, Run_Status, fn_run_duration_minutes(Run_ID) AS Run_Duration_Min FROM PIPELINE_RUN;
SELECT fn_quota_remaining(99, '2026-11-15');      -- error: account does not exist
SELECT fn_run_duration_minutes(99);               -- error: pipeline run does not exist
SELECT fn_quota_remaining(NULL, '2026-11-15');    -- error: NULL not allowed

-- (b) Cursor 1: monthly quota report
CALL sp_cur_monthly_quota_report('2026-11-01');
CALL sp_cur_monthly_quota_report(NULL);           -- handled error message

-- (g) Cursor 2: finalize runs (demo inside a transaction, then ROLLBACK)
START TRANSACTION;
UPDATE AGENT_TASK SET Task_Status='Completed', Completed_On='2026-11-10 09:20:00' WHERE Task_ID = 6;
UPDATE AGENT_TASK SET Task_Status='Failed', Started_On='2026-11-10 09:20:00', Completed_On='2026-11-10 09:30:00' WHERE Task_ID = 7;
CALL sp_cur_finalize_runs(@n, @msg);
SELECT @n AS p_updated, @msg AS p_message;
SELECT Run_ID, Idea_ID, Run_Status, Completed_On, fn_run_duration_minutes(Run_ID) AS Duration_Min
FROM PIPELINE_RUN ORDER BY Run_ID;
ROLLBACK;

-- (c) Procedure 1: start a pipeline run
CALL sp_start_pipeline_run(3, 4, @run, @msg);
SELECT @run AS p_run_id, @msg AS p_message;
SELECT Run_ID, Idea_ID, Run_Status FROM PIPELINE_RUN WHERE Run_ID = @run;
SELECT COUNT(*) AS tasks_created FROM AGENT_TASK WHERE Run_ID = @run;
SELECT Idea_ID, Idea_Status FROM BUSINESS_IDEA WHERE Idea_ID = 4;
CALL sp_start_pipeline_run(3, 4, @run, @msg);     -- fails: active run exists
SELECT @run AS p_run_id, @msg AS p_message;
CALL sp_start_pipeline_run(1, 2, @run, @msg);     -- fails: idea of another account
SELECT @run AS p_run_id, @msg AS p_message;
CALL sp_start_pipeline_run(1, 99, @run, @msg);    -- fails: idea does not exist
SELECT @run AS p_run_id, @msg AS p_message;

-- (d) Trigger 1 demo (trg_deliverable_before_insert)
SELECT Task_ID, Task_Status FROM AGENT_TASK WHERE Task_ID IN (5, 6);
INSERT INTO DELIVERABLE (Task_ID, Type_ID, Content_Reference) VALUES (5, 4, 'files/idea1/brand_v1.pdf');         -- fails: task Failed
INSERT INTO DELIVERABLE (Task_ID, Type_ID, Content_Reference) VALUES (6, 1, 'files/idea2/market_research.pdf'); -- fails: task Running
UPDATE AGENT_TASK SET Task_Status='Completed', Completed_On='2026-11-10 09:20:00' WHERE Task_ID = 6;
INSERT INTO DELIVERABLE (Task_ID, Type_ID, Content_Reference) VALUES (6, 2, 'files/idea2/wrong_type.pdf');     -- fails: wrong type
INSERT INTO DELIVERABLE (Task_ID, Type_ID, Content_Reference, Version_No)
VALUES (6, 1, 'files/idea2/market_research.pdf', 7);                                                           -- stored as version 1
SELECT Deliverable_ID, Task_ID, Type_ID, Version_No FROM DELIVERABLE ORDER BY Deliverable_ID;

-- (e) Trigger 2 demo (trg_revision_before_update)
SELECT Revision_ID, Revision_Status FROM REVISION_REQUEST;
UPDATE REVISION_REQUEST SET Revision_Status='Resolved'    WHERE Revision_ID = 2;   -- fails: Pending -> Resolved
UPDATE REVISION_REQUEST SET Revision_Status='In_Progress' WHERE Revision_ID = 2;   -- ok
UPDATE REVISION_REQUEST SET Revision_Status='Pending'     WHERE Revision_ID = 2;   -- fails: cannot go back
UPDATE REVISION_REQUEST SET Deliverable_ID = 1            WHERE Revision_ID = 2;   -- fails: cannot move
UPDATE REVISION_REQUEST SET Revision_Status='Resolved'    WHERE Revision_ID = 2;   -- ok
UPDATE REVISION_REQUEST SET Revision_Status='Pending'     WHERE Revision_ID = 1;   -- fails: closed
SELECT Revision_ID, Deliverable_ID, Revision_Status FROM REVISION_REQUEST;

-- (f) Procedure 2: register a deliverable (test setup: new run 4 + completed task)
-- Use a fresh copy of the Section 8 data. If you already ran (c) or (d), the IDs below will differ.
START TRANSACTION;
INSERT INTO PIPELINE_RUN (Idea_ID, Started_On, Run_Status) VALUES (1, '2026-11-20 10:00:00', 'Running');
INSERT INTO AGENT_TASK (Run_ID, Agent_ID, Task_Status, Started_On, Completed_On)
VALUES (LAST_INSERT_ID(), 1, 'Completed', '2026-11-20 10:00:00', '2026-11-20 10:10:00');
SET @new_task = LAST_INSERT_ID();
CALL sp_register_deliverable(@new_task, 'files/idea1/market_research_v3.pdf', @id, @ver, @msg);
SELECT @id AS p_deliverable_id, @ver AS p_version_no, @msg AS p_message;   -- OK, version 3
CALL sp_register_deliverable(@new_task, 'files/idea1/again.pdf', @id, @ver, @msg);
SELECT @id AS p_deliverable_id, @ver AS p_version_no, @msg AS p_message;   -- fails: one deliverable per task
CALL sp_register_deliverable(99, 'files/x.pdf', @id, @ver, @msg);
SELECT @id AS p_deliverable_id, @ver AS p_version_no, @msg AS p_message;   -- fails: task does not exist
CALL sp_register_deliverable(@new_task, '  ', @id, @ver, @msg);
SELECT @id AS p_deliverable_id, @ver AS p_version_no, @msg AS p_message;   -- fails: empty content
ROLLBACK;

-- ---------- 7.6  Listing the stored programs ----------
SHOW FUNCTION STATUS  WHERE Db = 'ai_startup_matrix';
SHOW PROCEDURE STATUS WHERE Db = 'ai_startup_matrix';
SHOW TRIGGERS FROM ai_startup_matrix;
