-- =====================================================
-- Script: Create Development User with Full Permissions
-- Description: Creates a development user with all privileges
--              and a test database/schema for development
-- =====================================================

-- Connect to the PDB
ALTER SESSION SET CONTAINER = FREEPDB1;

-- =====================================================
-- 1. Create Development User
-- =====================================================
DECLARE
    user_exists NUMBER;
BEGIN
    -- Check if user already exists
    SELECT COUNT(*) INTO user_exists FROM dba_users WHERE username = 'DEVUSER';
    
    IF user_exists > 0 THEN
        DBMS_OUTPUT.PUT_LINE('User DEVUSER already exists, dropping...');
        EXECUTE IMMEDIATE 'DROP USER DEVUSER CASCADE';
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('Creating user DEVUSER...');
END;
/

-- Create development user with password
CREATE USER DEVUSER IDENTIFIED BY DevPassword123
    DEFAULT TABLESPACE USERS
    TEMPORARY TABLESPACE TEMP
    QUOTA UNLIMITED ON USERS;

-- =====================================================
-- 2. Grant All Necessary Privileges
-- =====================================================

-- Basic connection and session privileges
GRANT CONNECT TO DEVUSER;
GRANT RESOURCE TO DEVUSER;
GRANT CREATE SESSION TO DEVUSER;
GRANT UNLIMITED TABLESPACE TO DEVUSER;

-- Object creation privileges
GRANT CREATE TABLE TO DEVUSER;
GRANT CREATE VIEW TO DEVUSER;
GRANT CREATE SEQUENCE TO DEVUSER;
GRANT CREATE PROCEDURE TO DEVUSER;
GRANT CREATE TRIGGER TO DEVUSER;
GRANT CREATE TYPE TO DEVUSER;
GRANT CREATE SYNONYM TO DEVUSER;
GRANT CREATE DATABASE LINK TO DEVUSER;
GRANT CREATE MATERIALIZED VIEW TO DEVUSER;
GRANT CREATE JOB TO DEVUSER;

-- Administrative privileges (for development)
GRANT SELECT ANY TABLE TO DEVUSER;
GRANT INSERT ANY TABLE TO DEVUSER;
GRANT UPDATE ANY TABLE TO DEVUSER;
GRANT DELETE ANY TABLE TO DEVUSER;
GRANT EXECUTE ANY PROCEDURE TO DEVUSER;
GRANT CREATE ANY TABLE TO DEVUSER;
GRANT ALTER ANY TABLE TO DEVUSER;
GRANT DROP ANY TABLE TO DEVUSER;

-- Query rewrite and optimizer privileges
GRANT QUERY REWRITE TO DEVUSER;
GRANT GLOBAL QUERY REWRITE TO DEVUSER;

-- Debug privileges
GRANT DEBUG CONNECT SESSION TO DEVUSER;
GRANT DEBUG ANY PROCEDURE TO DEVUSER;

-- DBA roles for development (use with caution in production!)
-- GRANT DBA TO DEVUSER; -- Uncomment only if absolutely necessary

-- =====================================================
-- 3. Create Test Database Schema Objects
-- =====================================================

-- Create sample tables for testing
BEGIN
    DBMS_OUTPUT.PUT_LINE('Creating test schema objects...');
END;
/

-- Connect as DEVUSER to create test objects
ALTER SESSION SET CURRENT_SCHEMA = DEVUSER;

-- Sample table: DEPARTMENTS
CREATE TABLE DEVUSER.DEPARTMENTS (
    DEPT_ID NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    DEPT_NAME VARCHAR2(100) NOT NULL,
    LOCATION VARCHAR2(100),
    CREATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UPDATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sample table: EMPLOYEES
CREATE TABLE DEVUSER.EMPLOYEES (
    EMP_ID NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    FIRST_NAME VARCHAR2(50) NOT NULL,
    LAST_NAME VARCHAR2(50) NOT NULL,
    EMAIL VARCHAR2(100) UNIQUE NOT NULL,
    PHONE VARCHAR2(20),
    HIRE_DATE DATE DEFAULT SYSDATE,
    SALARY NUMBER(10,2),
    DEPT_ID NUMBER(10),
    CREATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UPDATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT FK_EMP_DEPT FOREIGN KEY (DEPT_ID) REFERENCES DEVUSER.DEPARTMENTS(DEPT_ID)
);

-- Sample table: PROJECTS
CREATE TABLE DEVUSER.PROJECTS (
    PROJECT_ID NUMBER(10) GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    PROJECT_NAME VARCHAR2(200) NOT NULL,
    DESCRIPTION CLOB,
    START_DATE DATE,
    END_DATE DATE,
    STATUS VARCHAR2(20) DEFAULT 'ACTIVE',
    BUDGET NUMBER(15,2),
    CREATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UPDATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT CHK_STATUS CHECK (STATUS IN ('ACTIVE', 'COMPLETED', 'ON_HOLD', 'CANCELLED'))
);

-- Sample table: EMPLOYEE_PROJECTS (many-to-many relationship)
CREATE TABLE DEVUSER.EMPLOYEE_PROJECTS (
    EMP_ID NUMBER(10),
    PROJECT_ID NUMBER(10),
    ROLE VARCHAR2(100),
    ASSIGNED_DATE DATE DEFAULT SYSDATE,
    PRIMARY KEY (EMP_ID, PROJECT_ID),
    CONSTRAINT FK_EP_EMP FOREIGN KEY (EMP_ID) REFERENCES DEVUSER.EMPLOYEES(EMP_ID),
    CONSTRAINT FK_EP_PROJ FOREIGN KEY (PROJECT_ID) REFERENCES DEVUSER.PROJECTS(PROJECT_ID)
);

-- =====================================================
-- 4. Create Sequences
-- =====================================================

CREATE SEQUENCE DEVUSER.SEQ_CUSTOM_ID
    START WITH 1000
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;

-- =====================================================
-- 5. Create Views
-- =====================================================

CREATE OR REPLACE VIEW DEVUSER.V_EMPLOYEE_DETAILS AS
SELECT 
    e.EMP_ID,
    e.FIRST_NAME,
    e.LAST_NAME,
    e.EMAIL,
    e.PHONE,
    e.HIRE_DATE,
    e.SALARY,
    d.DEPT_NAME,
    d.LOCATION
FROM DEVUSER.EMPLOYEES e
LEFT JOIN DEVUSER.DEPARTMENTS d ON e.DEPT_ID = d.DEPT_ID;

CREATE OR REPLACE VIEW DEVUSER.V_PROJECT_ASSIGNMENTS AS
SELECT 
    p.PROJECT_NAME,
    p.STATUS,
    e.FIRST_NAME || ' ' || e.LAST_NAME AS EMPLOYEE_NAME,
    ep.ROLE,
    ep.ASSIGNED_DATE
FROM DEVUSER.PROJECTS p
JOIN DEVUSER.EMPLOYEE_PROJECTS ep ON p.PROJECT_ID = ep.PROJECT_ID
JOIN DEVUSER.EMPLOYEES e ON ep.EMP_ID = e.EMP_ID;

-- =====================================================
-- 6. Insert Sample Data
-- =====================================================

-- Insert departments
INSERT INTO DEVUSER.DEPARTMENTS (DEPT_NAME, LOCATION) VALUES ('Engineering', 'Building A');
INSERT INTO DEVUSER.DEPARTMENTS (DEPT_NAME, LOCATION) VALUES ('Sales', 'Building B');
INSERT INTO DEVUSER.DEPARTMENTS (DEPT_NAME, LOCATION) VALUES ('Marketing', 'Building C');
INSERT INTO DEVUSER.DEPARTMENTS (DEPT_NAME, LOCATION) VALUES ('Human Resources', 'Building D');

-- Insert employees
INSERT INTO DEVUSER.EMPLOYEES (FIRST_NAME, LAST_NAME, EMAIL, PHONE, SALARY, DEPT_ID) 
VALUES ('John', 'Doe', 'john.doe@company.com', '555-0001', 75000, 1);

INSERT INTO DEVUSER.EMPLOYEES (FIRST_NAME, LAST_NAME, EMAIL, PHONE, SALARY, DEPT_ID) 
VALUES ('Jane', 'Smith', 'jane.smith@company.com', '555-0002', 80000, 1);

INSERT INTO DEVUSER.EMPLOYEES (FIRST_NAME, LAST_NAME, EMAIL, PHONE, SALARY, DEPT_ID) 
VALUES ('Bob', 'Johnson', 'bob.johnson@company.com', '555-0003', 65000, 2);

INSERT INTO DEVUSER.EMPLOYEES (FIRST_NAME, LAST_NAME, EMAIL, PHONE, SALARY, DEPT_ID) 
VALUES ('Alice', 'Williams', 'alice.williams@company.com', '555-0004', 70000, 3);

-- Insert projects
INSERT INTO DEVUSER.PROJECTS (PROJECT_NAME, DESCRIPTION, START_DATE, STATUS, BUDGET) 
VALUES ('Database Migration', 'Migrate legacy database to Oracle 26ai', SYSDATE - 30, 'ACTIVE', 100000);

INSERT INTO DEVUSER.PROJECTS (PROJECT_NAME, DESCRIPTION, START_DATE, STATUS, BUDGET) 
VALUES ('Mobile App Development', 'Develop customer-facing mobile application', SYSDATE - 60, 'ACTIVE', 150000);

INSERT INTO DEVUSER.PROJECTS (PROJECT_NAME, DESCRIPTION, START_DATE, STATUS, BUDGET) 
VALUES ('Cloud Migration', 'Move infrastructure to cloud', SYSDATE - 90, 'ON_HOLD', 200000);

-- Insert employee-project assignments
INSERT INTO DEVUSER.EMPLOYEE_PROJECTS (EMP_ID, PROJECT_ID, ROLE) VALUES (1, 1, 'Lead Developer');
INSERT INTO DEVUSER.EMPLOYEE_PROJECTS (EMP_ID, PROJECT_ID, ROLE) VALUES (2, 1, 'Database Architect');
INSERT INTO DEVUSER.EMPLOYEE_PROJECTS (EMP_ID, PROJECT_ID, ROLE) VALUES (1, 2, 'Technical Consultant');
INSERT INTO DEVUSER.EMPLOYEE_PROJECTS (EMP_ID, PROJECT_ID, ROLE) VALUES (3, 2, 'Sales Lead');

COMMIT;

-- =====================================================
-- 7. Create Stored Procedures
-- =====================================================

CREATE OR REPLACE PROCEDURE DEVUSER.ADD_EMPLOYEE (
    p_first_name VARCHAR2,
    p_last_name VARCHAR2,
    p_email VARCHAR2,
    p_dept_id NUMBER DEFAULT NULL,
    p_salary NUMBER DEFAULT NULL
) AS
BEGIN
    INSERT INTO DEVUSER.EMPLOYEES (FIRST_NAME, LAST_NAME, EMAIL, DEPT_ID, SALARY)
    VALUES (p_first_name, p_last_name, p_email, p_dept_id, p_salary);
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Employee ' || p_first_name || ' ' || p_last_name || ' added successfully');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error adding employee: ' || SQLERRM);
        RAISE;
END;
/

CREATE OR REPLACE FUNCTION DEVUSER.GET_EMPLOYEE_COUNT 
RETURN NUMBER
AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM DEVUSER.EMPLOYEES;
    RETURN v_count;
END;
/

-- =====================================================
-- 8. Create Triggers
-- =====================================================

CREATE OR REPLACE TRIGGER DEVUSER.TRG_EMPLOYEES_UPDATE
BEFORE UPDATE ON DEVUSER.EMPLOYEES
FOR EACH ROW
BEGIN
    :NEW.UPDATED_DATE := CURRENT_TIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER DEVUSER.TRG_DEPARTMENTS_UPDATE
BEFORE UPDATE ON DEVUSER.DEPARTMENTS
FOR EACH ROW
BEGIN
    :NEW.UPDATED_DATE := CURRENT_TIMESTAMP;
END;
/

CREATE OR REPLACE TRIGGER DEVUSER.TRG_PROJECTS_UPDATE
BEFORE UPDATE ON DEVUSER.PROJECTS
FOR EACH ROW
BEGIN
    :NEW.UPDATED_DATE := CURRENT_TIMESTAMP;
END;
/

-- =====================================================
-- 9. Create Indexes for Performance
-- =====================================================

CREATE INDEX DEVUSER.IDX_EMP_EMAIL ON DEVUSER.EMPLOYEES(EMAIL);
CREATE INDEX DEVUSER.IDX_EMP_DEPT ON DEVUSER.EMPLOYEES(DEPT_ID);
CREATE INDEX DEVUSER.IDX_PROJ_STATUS ON DEVUSER.PROJECTS(STATUS);
CREATE INDEX DEVUSER.IDX_EP_EMP ON DEVUSER.EMPLOYEE_PROJECTS(EMP_ID);
CREATE INDEX DEVUSER.IDX_EP_PROJ ON DEVUSER.EMPLOYEE_PROJECTS(PROJECT_ID);

-- =====================================================
-- 10. Grant Public Synonyms (Optional)
-- =====================================================

-- Switch back to privileged user for synonym creation
ALTER SESSION SET CURRENT_SCHEMA = SYS;

-- Create public synonyms for easier access (optional)
-- CREATE PUBLIC SYNONYM DEPARTMENTS FOR DEVUSER.DEPARTMENTS;
-- CREATE PUBLIC SYNONYM EMPLOYEES FOR DEVUSER.EMPLOYEES;
-- CREATE PUBLIC SYNONYM PROJECTS FOR DEVUSER.PROJECTS;

-- =====================================================
-- 11. Display Summary
-- =====================================================

SET SERVEROUTPUT ON
BEGIN
    DBMS_OUTPUT.PUT_LINE('=================================================');
    DBMS_OUTPUT.PUT_LINE('Development User Setup Complete!');
    DBMS_OUTPUT.PUT_LINE('=================================================');
    DBMS_OUTPUT.PUT_LINE('User: DEVUSER');
    DBMS_OUTPUT.PUT_LINE('Password: DevPassword123');
    DBMS_OUTPUT.PUT_LINE('Container: FREEPDB1');
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Connection Strings:');
    DBMS_OUTPUT.PUT_LINE('  CDB: devuser/DevPassword123@//localhost:1521/FREE');
    DBMS_OUTPUT.PUT_LINE('  PDB: devuser/DevPassword123@//localhost:1521/FREEPDB1');
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Sample Tables Created:');
    DBMS_OUTPUT.PUT_LINE('  - DEPARTMENTS');
    DBMS_OUTPUT.PUT_LINE('  - EMPLOYEES');
    DBMS_OUTPUT.PUT_LINE('  - PROJECTS');
    DBMS_OUTPUT.PUT_LINE('  - EMPLOYEE_PROJECTS');
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Sample Data Inserted: ✓');
    DBMS_OUTPUT.PUT_LINE('Views Created: ✓');
    DBMS_OUTPUT.PUT_LINE('Stored Procedures: ✓');
    DBMS_OUTPUT.PUT_LINE('Triggers: ✓');
    DBMS_OUTPUT.PUT_LINE('Indexes: ✓');
    DBMS_OUTPUT.PUT_LINE('=================================================');
END;
/

-- Verify user and privileges
SELECT 'User created: ' || username AS STATUS FROM dba_users WHERE username = 'DEVUSER';

SELECT 'Total privileges granted: ' || COUNT(*) AS PRIVILEGE_COUNT 
FROM dba_sys_privs WHERE grantee = 'DEVUSER';

SELECT 'Total tables created: ' || COUNT(*) AS TABLE_COUNT 
FROM dba_tables WHERE owner = 'DEVUSER';
