-- Q1 Using RIGHT JOIN with employees in the FROM clause, show all departments with their employees' names, including departments with no employees.
SELECT
  d.dept_name,
  COALESCE(e.name, 'No Employee') AS emp_name
FROM
  employees e
  RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- Q2 Using RIGHT JOIN with departments in the FROM clause, show all employees with their department name, including employees without a department.
SELECT
  e.name,
  COALESCE(d.dept_name, 'No Department') AS dept_name
FROM
  departments d
  RIGHT JOIN employees e ON d.dept_id = e.dept_id;

-- Q3 Rewrite Q1 using LEFT JOIN. The result must be the same.
SELECT
  d.dept_name,
  COALESCE(e.name, 'No Employee') AS emp_name
FROM
  departments d
  LEFT JOIN employees e ON d.dept_id = e.dept_id;

-- Q4 Using RIGHT JOIN, show the departments that have no employees.
SELECT
  d.dept_name
FROM
  employees e
  RIGHT JOIN departments d ON d.dept_id = e.dept_id
WHERE
  e.emp_id IS NULL;

-- Q5 Using RIGHT JOIN, show the employees who do not belong to any department.
SELECT
  e.name
FROM
  departments d
  RIGHT JOIN employees e ON d.dept_id = e.dept_id
WHERE
  d.dept_id IS NULL;

-- Q6 Using RIGHT JOIN, show every department with its number of employees, including 0, most first.
SELECT
  d.dept_name,
  COUNT(e.emp_id) AS no_of_emp
FROM
  employees e
  RIGHT JOIN departments d ON e.dept_id = d.dept_id
GROUP BY
  d.dept_name
ORDER BY
  no_of_emp DESC;

-- Q7 Using RIGHT JOIN, show the total salary for every department, 0 instead of NULL, highest first.
SELECT
  d.dept_name,
  COALESCE(SUM(e.salary), 0) AS total_salary
FROM
  employees e
  RIGHT JOIN departments d ON e.dept_id = d.dept_id
GROUP BY
  d.dept_name
ORDER BY
  total_salary DESC;

-- Q8 Using RIGHT JOIN with assignments in the FROM clause, show every project with the number of employees assigned, including 0, most first.
SELECT
  p.project_name,
  COUNT(a.emp_id) AS no_of_emp
FROM
  assignments a
  RIGHT JOIN projects p ON a.project_id = p.project_id
GROUP BY
  p.project_name
ORDER BY
  no_of_emp DESC;

-- Q9 Using RIGHT JOIN, show the projects that have no one assigned.
-- ANTI-JOIN
SELECT
  p.project_name
FROM
  assignments a
  RIGHT JOIN projects p ON a.project_id = p.project_id
WHERE
  a.emp_id IS NULL;

-- Q10 Using RIGHT JOIN with assignments in the FROM clause, show every employee with the number of projects they work on, including 0, most first.
SELECT
  e.name,
  COUNT(a.project_id) AS no_of_project
FROM
  assignments a
  RIGHT JOIN employees e ON a.emp_id = e.emp_id
GROUP BY
  e.emp_id,
  e.name
ORDER BY
  no_of_project DESC;

-- Q11 Using RIGHT JOIN, show every department and its employees who earn more than 60,000. Departments with no such employee must still appear.
SELECT
  d.dept_name,
  e.name
FROM
  employees e
  RIGHT JOIN departments d ON e.dept_id = d.dept_id
  AND e.salary > 60000;

-- Q12 Using RIGHT JOIN, show every department and its employees younger than 27 (name and age). Departments with no such employee must still appear.
SELECT
  d.dept_name,
  e.name,
  e.age
FROM
  employees e
  RIGHT JOIN departments d ON e.dept_id = d.dept_id
  AND e.age < 27;

-- Q13 Using only RIGHT JOINs, show every project with the names of the employees working on it, including projects with no one assigned.
SELECT
  p.project_name,
  COALESCE(e.name, 'Not Assigned') AS emp_name
FROM
  employees e
  RIGHT JOIN assignments a ON e.emp_id = a.emp_id
  RIGHT JOIN projects p ON a.project_id = p.project_id;

-- Q14 Rewrite this LEFT JOIN query as a RIGHT JOIN query. The result must be the same:

-- SELECT d.location, COUNT(e.emp_id) AS total_emp
-- FROM departments d
-- LEFT JOIN employees e ON d.dept_id = e.dept_id
-- GROUP BY d.location
-- ORDER BY total_emp DESC;

SELECT
  d.location,
  COUNT(e.emp_id) AS total_emp
FROM
  employees e
  RIGHT JOIN departments d ON e.dept_id = d.dept_id
GROUP BY
  d.location
ORDER BY
  total_emp DESC;

-- Q15 Using RIGHT JOIN, show every department with its number of employees and total salary (0 instead of NULL),
-- but only departments with fewer than 3 employees, including those with 0. Show the fewest employees first.
SELECT
  d.dept_name,
  COUNT(e.emp_id) AS no_of_emp,
  COALESCE(SUM(e.salary), 0) AS total_salary
FROM
  employees e
  RIGHT JOIN departments d ON e.dept_id = d.dept_id
GROUP BY
  d.dept_name
HAVING
  COUNT(e.emp_id) < 3
ORDER BY
  no_of_emp;