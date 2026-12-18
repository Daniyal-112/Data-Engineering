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