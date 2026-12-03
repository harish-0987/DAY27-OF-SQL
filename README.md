# 📘 Day 27 of SQL: Essential Remaining SQL Topics

Welcome to **Day 27 of SQL**! 🚀

To round out our SQL journey, today's module covers **4 essential, high-impact SQL topics** commonly tested in technical interviews and used daily in production data engineering and backend development:

1. **Common Table Expressions (CTEs – `WITH` Clause)**
2. **Window Functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`)**
3. **Stored Procedures & Triggers**
4. **DCL (Data Control Language – `GRANT` & `REVOKE`)**

---

## 📑 Table of Contents
1. [Topic 1: Common Table Expressions (CTEs)](#1-topic-1-common-table-expressions-ctes)
2. [Topic 2: Window Functions](#2-topic-2-window-functions)
3. [Topic 3: Stored Procedures & Triggers](#3-topic-3-stored-procedures--triggers)
4. [Topic 4: DCL (Data Control Language)](#4-topic-4-dcl-data-control-language)
5. [Hands-on Practice Script](#5-hands-on-practice-script)
6. [Summary Cheat Sheet](#6-summary-cheat-sheet)

---

## 1. Topic 1: Common Table Expressions (CTEs)

A **CTE (Common Table Expression)** creates a temporary, named result set using the `WITH` keyword that exists only for the duration of a single SQL statement.

### Why Use CTEs?
- **Clean Readability**: Replaces deeply nested, hard-to-read subqueries with clean top-to-bottom modular steps.
- **Reusability**: A CTE can be referenced multiple times in the main query.
- **Recursion**: `WITH RECURSIVE` can traverse hierarchical data (org charts, category trees, number sequences).

```sql
WITH dept_avg AS (
    SELECT department, ROUND(AVG(salary), 2) AS avg_salary
    FROM employees
    GROUP BY department
)
SELECT e.emp_name, e.department, e.salary, d.avg_salary
FROM employees e
JOIN dept_avg d ON e.department = d.department
WHERE e.salary > d.avg_salary;
```

---

## 2. Topic 2: Window Functions

Unlike `GROUP BY` (which collapses rows into one summary row per group), **Window Functions** perform calculations across a set of rows related to the current row **while keeping every individual row intact**.

### Key Clauses:
- `OVER (...)`: Defines the "window" of rows.
- `PARTITION BY col`: Splits rows into groups (like `GROUP BY`, but without collapsing rows).
- `ORDER BY col`: Orders rows inside each partition.

### Ranking Functions Comparison (`95k, 95k, 78k`):
| Function | Output for `95k, 95k, 78k` | Behavior on Ties |
| :--- | :--- | :--- |
| **`ROW_NUMBER()`** | `1, 2, 3` | Always assigns unique sequential integers |
| **`RANK()`** | `1, 1, 3` | Same rank for ties; **skips** next rank (`2` skipped) |
| **`DENSE_RANK()`** | `1, 1, 2` | Same rank for ties; **no gaps** in ranking |

### Value Functions:
- **`LAG(col, n)`**: Fetches a value from `n` rows **before** the current row.
- **`LEAD(col, n)`**: Fetches a value from `n` rows **after** the current row.

```sql
SELECT 
    emp_name,
    department,
    salary,
    RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_rank,
    DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dept_dense_rank
FROM employees;
```

---

## 3. Topic 3: Stored Procedures & Triggers

### Stored Procedures
A **Stored Procedure** is a compiled, reusable block of SQL statements saved in the database and executed using `CALL`. It accepts `IN`, `OUT`, or `INOUT` parameters.

```sql
DELIMITER //
CREATE PROCEDURE sp_get_dept_employees(IN dept_name_param VARCHAR(50))
BEGIN
    SELECT emp_id, emp_name, salary
    FROM employees
    WHERE department = dept_name_param;
END //
DELIMITER ;

CALL sp_get_dept_employees('Engineering');
```

### Triggers
A **Trigger** is an automated SQL block that fires automatically (`BEFORE` or `AFTER`) whenever an `INSERT`, `UPDATE`, or `DELETE` event occurs on a table. Commonly used for **audit logging** and automated validation.

```sql
CREATE TRIGGER trg_audit_salary_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    IF OLD.salary <> NEW.salary THEN
        INSERT INTO salary_audit_log (emp_id, old_salary, new_salary)
        VALUES (NEW.emp_id, OLD.salary, NEW.salary);
    END IF;
END;
```

---

## 4. Topic 4: DCL (Data Control Language)

**DCL** commands control user permissions, security, and access rights on database objects:

- **`GRANT`**: Gives specific privileges (`SELECT`, `INSERT`, `UPDATE`, `ALL PRIVILEGES`) to a user or role.
- **`REVOKE`**: Removes previously granted privileges.

```sql
-- Grant read-only permission
GRANT SELECT ON day27_db.employees TO 'analyst_user'@'localhost';

-- Revoke write permission
REVOKE UPDATE ON day27_db.employees FROM 'hr_manager'@'localhost';
```

---

## 5. Hands-on Practice Script

Run [day27_remaining_topics.sql](day27_remaining_topics.sql) to practice:
1. Standard & Recursive CTEs (`WITH`, `WITH RECURSIVE`)
2. Ranking & Value Window Functions (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `LAG`, `LEAD`)
3. Creating and invoking a Stored Procedure (`CALL sp_get_dept_employees(...)`)
4. Creating and testing an Audit Trigger (`AFTER UPDATE`)
5. DCL permission templates (`GRANT`, `REVOKE`)

---

## 6. Summary Cheat Sheet

```
+-------------------------------------------------------------------------------+
| Remaining SQL Topics Quick Reference                                          |
+-------------------------------------------------------------------------------+
| CTE               | WITH cte AS (SELECT ...) SELECT * FROM cte;               |
| Recursive CTE     | WITH RECURSIVE cte AS (base UNION ALL recursive_step)...  |
| Window Ranking    | ROW_NUMBER() / RANK() / DENSE_RANK() OVER (PARTITION BY..)  |
| Window Offset     | LAG(col, 1) / LEAD(col, 1) OVER (ORDER BY ...)            |
| Stored Procedure  | CREATE PROCEDURE name(IN p INT) BEGIN ... END; / CALL ... |
| Trigger           | CREATE TRIGGER name AFTER UPDATE ON tbl FOR EACH ROW ...  |
| DCL Permissions   | GRANT SELECT ON db.tbl TO 'user'; / REVOKE ... FROM ...;  |
+-------------------------------------------------------------------------------+
```

---

🎉 **Congratulations on completing 27 Days of SQL!** Keep building projects and sharpening your query skills.
