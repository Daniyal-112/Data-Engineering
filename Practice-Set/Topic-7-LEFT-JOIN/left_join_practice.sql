-- Topic 7: LEFT JOIN dataset (same as Topic 6 + one new employee, Rabia Saleem)
CREATE DATABASE IF NOT EXISTS practice_7;

USE practice_7;

-- 1) departments  (parent table, create first)
CREATE TABLE
  IF NOT EXISTS departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(30),
    location VARCHAR(30),
    budget INT
  );

-- 2) employees  (dept_id -> departments)
CREATE TABLE
  IF NOT EXISTS employees (
    emp_id INT PRIMARY KEY,
    name VARCHAR(50),
    dept_id INT,
    salary INT,
    age INT,
    join_date DATE,
    FOREIGN KEY (dept_id) REFERENCES departments (dept_id)
  );

-- 3) projects  (dept_id -> departments: which department owns the project)
CREATE TABLE
  IF NOT EXISTS projects (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(50),
    dept_id INT,
    budget INT,
    start_date DATE,
    FOREIGN KEY (dept_id) REFERENCES departments (dept_id)
  );

-- 4) assignments  (which employee works on which project, and for how many hours)
CREATE TABLE
  IF NOT EXISTS assignments (
    emp_id INT,
    project_id INT,
    hours INT,
    PRIMARY KEY (emp_id, project_id),
    FOREIGN KEY (emp_id) REFERENCES employees (emp_id),
    FOREIGN KEY (project_id) REFERENCES projects (project_id)
  );

INSERT IGNORE INTO departments (dept_id, dept_name, location, budget)
VALUES
  (1, 'IT', 'Karachi', 500000),
  (2, 'HR', 'Lahore', 200000),
  (3, 'Finance', 'Karachi', 350000),
  (4, 'Sales', 'Islamabad', 300000),
  (5, 'Marketing', 'Lahore', 250000),
  (6, 'Legal', 'Karachi', 150000);

-- no employees in this department
INSERT IGNORE INTO employees (emp_id, name, dept_id, salary, age, join_date)
VALUES
  (1, 'Ali Khan', 1, 85000, 28, '2021-03-15'),
  (2, 'Sara Ahmed', 2, 60000, 32, '2019-07-01'),
  (3, 'Usman Tariq', 1, 120000, 35, '2018-01-10'),
  (4, 'Ayesha Malik', 3, 95000, 30, '2020-11-20'),
  (5, 'Bilal Hussain', 4, 45000, 24, '2023-02-05'),
  (6, 'Fatima Noor', 1, 70000, 26, '2022-06-18'),
  (7, 'Hamza Sheikh', 4, 52000, 29, '2021-09-12'),
  (8, 'Zainab Raza', 2, 58000, 27, '2022-01-25'),
  (9, 'Omar Farooq', 3, 110000, 40, '2016-05-30'),
  (10, 'Hina Aslam', 5, 48000, 23, '2024-03-01'),
  (11, 'Kashif Iqbal', NULL, 65000, 33, '2019-12-15'), -- no department
  (12, 'Mariam Javed', 1, 98000, 31, '2020-04-08'),
  (13, 'Rabia Saleem', 2, 55000, 25, '2025-08-10');

-- NEW: not assigned to any project
INSERT IGNORE INTO projects (
  project_id,
  project_name,
  dept_id,
  budget,
  start_date
)
VALUES
  (101, 'Website Revamp', 1, 200000, '2025-01-10'),
  (102, 'Payroll System', 3, 150000, '2025-02-15'),
  (103, 'Hiring Drive', 2, 50000, '2025-03-01'),
  (104, 'Mobile App', 1, 300000, '2025-04-20'),
  (105, 'Ad Campaign', 5, 120000, '2025-05-05'),
  (106, 'Sales Dashboard', 4, 80000, '2025-06-12'),
  (107, 'Contract Review', 6, 40000, '2025-07-01');

-- nobody assigned yet
INSERT IGNORE INTO assignments (emp_id, project_id, hours)
VALUES
  (1, 101, 120),
  (3, 101, 80),
  (6, 101, 150),
  (3, 104, 200),
  (12, 104, 160),
  (1, 104, 60),
  (4, 102, 90),
  (9, 102, 110),
  (12, 102, 30),
  (2, 103, 70),
  (8, 103, 100),
  (10, 105, 140),
  (7, 105, 30),
  (11, 105, 60),
  (5, 106, 90),
  (7, 106, 120),
  (12, 106, 50);

-- Q1 Show all employees with their department name, including employees without a department.
SELECT
  e.name,
  d.dept_name
FROM
  employees e
  LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- Q2 Same as Q1, but show 'No Department' instead of NULL.
-- Using IFNULL
SELECT
  e.name,
  IFNULL (d.dept_name, 'No Department') AS dept_name
FROM
  employees e
  LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- Using COALESCE
SELECT
  e.name,
  COALESCE(d.dept_name, 'No Department') AS dept_name
FROM
  employees e
  LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- Q3 Show all departments with their employees' names, including departments with no employees.
SELECT
  d.dept_name,
  COALESCE(e.name, 'No Employee') AS emp_name
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id;

-- Q4 Show the employees who do not belong to any department.
SELECT
  e.name
FROM
  employees e
  LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE
  d.dept_id IS NULL;

-- Q5 Show the departments that have no employees.
SELECT
  d.dept_name
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
WHERE
  e.emp_id IS NULL;

-- Q6 Show every department with its location and number of employees, including 0, most first.
SELECT
  d.dept_name,
  d.location,
  COUNT(e.emp_id) AS no_of_emp
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY
  d.dept_name,
  d.location
ORDER BY
  no_of_emp DESC;

-- Q7 Show the total salary for every department, showing 0 instead of NULL, highest first.
SELECT
  d.dept_name,
  COALESCE(SUM(e.salary), 0) AS total_salary
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY
  d.dept_name
ORDER BY
  total_salary DESC;

-- Q8 Show every Karachi-based department with its number of employees, including 0.
SELECT
  d.dept_name,
  COUNT(e.emp_id) AS no_of_emp
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
WHERE
  d.location = 'Karachi'
GROUP BY
  d.dept_name;

-- Q9 Show the departments that have fewer than 2 employees, including those with 0.
SELECT
  d.dept_name,
  COUNT(e.emp_id) AS no_of_emp
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY
  d.dept_name
HAVING
  COUNT(e.emp_id) < 2;

-- Q10 Show every department and its employees who earn more than 80,000. Departments with no such employee must still appear (with NULL).
SELECT
  d.dept_name,
  e.name
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
  AND e.salary > 80000;

-- Q11 For every department, count the employees earning more than 60,000, showing 0 where there are none, highest count first.
SELECT
  d.dept_name,
  COUNT(e.emp_id) AS total_emp
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
  AND e.salary > 60000
GROUP BY
  d.dept_name
ORDER BY
  total_emp DESC;

-- Q12 Show every department and its employees who joined on or after Jan 1, 2022 (name and join date). Departments with no such employee must still appear.
SELECT
  d.dept_name,
  e.name,
  e.join_date
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
  AND e.join_date >= '2022-01-01';

-- Q13 Show every project with the number of employees assigned, including 0, most first.
SELECT
  p.project_name,
  COUNT(a.emp_id) AS no_of_emp
FROM
  projects p
  LEFT JOIN assignments a ON p.project_id = a.project_id
GROUP BY
  p.project_name
ORDER BY
  no_of_emp DESC;

-- Q14 Show the projects that have no one assigned.
SELECT
  p.project_name
FROM
  projects p
  LEFT JOIN assignments a ON p.project_id = a.project_id
WHERE
  a.emp_id IS NULL;

-- Q15 Show the total hours for every project, showing 0 where there are none, most first.
SELECT
  p.project_name,
  COALESCE(SUM(a.hours), 0) AS total_hours
FROM
  projects p
  LEFT JOIN assignments a ON p.project_id = a.project_id
GROUP BY
  p.project_name
ORDER BY
  total_hours DESC;

-- Q16 Show every project with the names of the employees working on it, including projects with no one assigned.
SELECT
  p.project_name,
  e.name
FROM
  projects p
  LEFT JOIN assignments a ON p.project_id = a.project_id
  LEFT JOIN employees e ON e.emp_id = a.emp_id;

-- Q17 Show every employee with the number of projects they work on, including 0, most first.
SELECT
  e.name,
  COUNT(a.project_id) AS total_project
FROM
  employees e
  LEFT JOIN assignments a ON e.emp_id = a.emp_id
GROUP BY
  e.name,
  e.emp_id
ORDER BY
  total_project DESC;

-- Q18 Show the employees who are not assigned to any project.
SELECT
  e.name
FROM
  employees e
  LEFT JOIN assignments a ON e.emp_id = a.emp_id
WHERE
  a.project_id IS NULL;

-- Q19 Show the total hours for every employee, showing 0 where there are none, most first.
SELECT
  e.name,
  COALESCE(SUM(a.hours), 0) AS total_hours
FROM
  employees e
  LEFT JOIN assignments a ON e.emp_id = a.emp_id
GROUP BY
  e.name,
  e.emp_id
ORDER BY
  total_hours DESC;

-- Q20 For every employee, show their name, department name ('No Department' if NULL), and number of projects, sorted by name.
SELECT
  e.name,
  COALESCE(d.dept_name, 'No Department') AS department,
  COUNT(a.project_id) AS total_project
FROM
  employees e
  LEFT JOIN departments d ON e.dept_id = d.dept_id
  LEFT JOIN assignments a ON e.emp_id = a.emp_id
GROUP BY
  e.emp_id,
  e.name,
  d.dept_name
ORDER BY
  e.name;

-- Q21 Show the employees who have either no department or no project.
SELECT
  e.name,
  COALESCE(d.dept_name, 'No Department') AS dept_name,
  COALESCE(p.project_name, 'No Project') AS project_name
FROM
  employees e
  LEFT JOIN departments d ON e.dept_id = d.dept_id
  LEFT JOIN assignments a ON e.emp_id = a.emp_id
  LEFT JOIN projects p ON p.project_id = a.project_id
WHERE
  d.dept_id IS NULL
  OR a.emp_id IS NULL;

-- Q22 For each location, show the number of departments and the number of employees, most employees first.
SELECT
  d.location,
  COUNT(DISTINCT d.dept_id) AS no_of_dept,
  COUNT(e.emp_id) AS total_emp
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY
  d.location
ORDER BY
  total_emp DESC;

-- Q23 For every department, show the number of employees and the number of projects it owns.
-- Hint: departments → employees aur departments → projects, dono LEFT. Pehle bina DISTINCT chala kar IT ki ginti dekho
SELECT
  d.dept_name,
  COUNT(DISTINCT e.emp_id) AS total_emp,
  COUNT(DISTINCT p.project_id) AS total_project
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
  LEFT JOIN projects p ON d.dept_id = p.dept_id
GROUP BY
  d.dept_name;

-- Q24 Show the total project hours for every department (by the employee's department), showing 0 where there are none, most first.
SELECT
  d.dept_name,
  COALESCE(SUM(a.hours), 0) AS total_hours
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id
  LEFT JOIN assignments a ON a.emp_id = e.emp_id
GROUP BY
  d.dept_name
ORDER BY
  total_hours DESC;