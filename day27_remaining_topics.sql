-- ====================================================================
-- DAY 27 OF SQL: ESSENTIAL REMAINING TOPICS IN SQL
-- Topics Covered:
--   1. CTEs (Common Table Expressions - WITH Clause)
--   2. Window Functions (ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD)
--   3. Stored Procedures & Triggers
--   4. DCL (Data Control Language - GRANT & REVOKE)
-- ====================================================================

-- --------------------------------------------------------------------
-- SETUP: DATABASE & SAMPLE TABLES
-- --------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS day27_db;
USE day27_db;

DROP TRIGGER IF EXISTS trg_audit_salary_update;
DROP PROCEDURE IF EXISTS sp_get_dept_employees;
DROP TABLE IF EXISTS salary_audit_log;
DROP TABLE IF EXISTS employees;

CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(50) NOT NULL,
    department VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL
);

CREATE TABLE salary_audit_log (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT NOT NULL,
    old_salary DECIMAL(10, 2) NOT NULL,
    new_salary DECIMAL(10, 2) NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO employees (emp_name, department, salary) VALUES
('Harish', 'Engineering', 95000.00),
('Amit',   'Engineering', 95000.00), -- Tied salary for RANK vs DENSE_RANK demo
('Rahul',  'Engineering', 78000.00),
('Sneha',  'Finance',     82000.00),
('Ananya', 'Finance',     71000.00),
('Priya',  'HR',          60000.00);


-- ====================================================================
-- TOPIC 1: COMMON TABLE EXPRESSIONS (CTE - WITH CLAUSE)
-- ====================================================================

-- Query 1: Standard CTE to find employees earning above their department's average
WITH dept_avg AS (
    SELECT department, ROUND(AVG(salary), 2) AS avg_salary
    FROM employees
    GROUP BY department
)
SELECT 
    e.emp_name,
    e.department,
    e.salary,
    d.avg_salary
FROM employees e
INNER JOIN dept_avg d ON e.department = d.department
WHERE e.salary > d.avg_salary;

-- Query 2: Recursive CTE (Generate a number sequence 1 to 5 without a table)
WITH RECURSIVE number_series AS (
    SELECT 1 AS num
    UNION ALL
    SELECT num + 1 FROM number_series WHERE num < 5
)
SELECT * FROM number_series;


-- ====================================================================
-- TOPIC 2: WINDOW FUNCTIONS (OVER, PARTITION BY, RANKING & VALUE)
-- ====================================================================

-- Query 3: ROW_NUMBER(), RANK(), DENSE_RANK() partitioned by department
-- Preserves every individual row while computing rankings within each dept
SELECT 
    emp_name,
    department,
    salary,
    ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS row_num,
    RANK()       OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank,
    DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_dense_rank
FROM employees;

-- Query 4: LAG() & LEAD() - Compare each employee's salary to adjacent peers
SELECT 
    emp_name,
    department,
    salary,
    LAG(salary, 1)  OVER (PARTITION BY department ORDER BY salary DESC) AS higher_peer_salary,
    LEAD(salary, 1) OVER (PARTITION BY department ORDER BY salary DESC) AS lower_peer_salary
FROM employees;


-- ====================================================================
-- TOPIC 3: STORED PROCEDURES & TRIGGERS
-- ====================================================================

-- 3A. Stored Procedure: Reusable parameterized query
DELIMITER //

CREATE PROCEDURE sp_get_dept_employees(IN dept_name_param VARCHAR(50))
BEGIN
    SELECT emp_id, emp_name, salary
    FROM employees
    WHERE department = dept_name_param
    ORDER BY salary DESC;
END //

-- 3B. Trigger: Automatically log every salary update into salary_audit_log
CREATE TRIGGER trg_audit_salary_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO salary_audit_log (emp_id, old_salary, new_salary)
        VALUES (NEW.emp_id, OLD.salary, NEW.salary);
    END IF;
END //

DELIMITER ;

-- Execute the Stored Procedure:
CALL sp_get_dept_employees('Engineering');

-- Test the Trigger by updating Rahul's salary:
UPDATE employees SET salary = 84000.00 WHERE emp_name = 'Rahul';

-- Verify the audit log was populated automatically by the Trigger:
SELECT * FROM salary_audit_log;


-- ====================================================================
-- TOPIC 4: DCL (DATA CONTROL LANGUAGE - GRANT & REVOKE)
-- Note: Requires admin privileges to execute on a live server
-- ====================================================================
-- Grant read-only SELECT access on employees to an analyst user:
-- GRANT SELECT ON day27_db.employees TO 'analyst_user'@'localhost';

-- Grant INSERT and UPDATE permissions:
-- GRANT INSERT, UPDATE ON day27_db.employees TO 'hr_manager'@'localhost';

-- Revoke UPDATE permission when no longer needed:
-- REVOKE UPDATE ON day27_db.employees FROM 'hr_manager'@'localhost';
