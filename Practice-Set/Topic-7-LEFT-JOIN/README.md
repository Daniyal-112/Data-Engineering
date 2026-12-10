# MySQL Practice — Topic 7: LEFT JOIN

Part of my topic-by-topic MySQL practice series. This topic uses the same 4-table dataset as Topic 6 (INNER JOIN) plus one new employee, so the difference between INNER and LEFT JOIN is easy to see. It has 24 questions plus two thinking questions, covering basic LEFT JOINs, anti-joins, zero counts, the ON vs WHERE trap, multi-table LEFT JOIN chains and the fan-out problem.

## File Location

```
Data-Engineering/
├── Day-1/
├── Day-2/
├── ...
└── Practice-Set/
    ├── Topic-1-WHERE/
    ├── Topic-2-ORDER-BY-LIMIT/
    ├── Topic-3-AGGREGATE/
    ├── Topic-4-GROUP-BY/
    ├── Topic-5-HAVING/
    ├── Revision-1-Topics-1-to-5/
    ├── Topic-6-INNER-JOIN/
    ├── Topic-7-LEFT-JOIN/           ← you are here
    │   ├── README.md
    │   ├── left_join_practice.sql
    │   └── left_join_dataset.sql
    └── ...
```

| File         | Path                                                                                                                            |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------- |
| This README  | `Data-Engineering/Practice-Set/Topic-7-LEFT-JOIN/README.md`                                                                     |
| Queries      | [`left_join_practice.sql`](./left_join_practice.sql) → `Data-Engineering/Practice-Set/Topic-7-LEFT-JOIN/left_join_practice.sql` |
| Dataset only | [`left_join_dataset.sql`](./left_join_dataset.sql) → `Data-Engineering/Practice-Set/Topic-7-LEFT-JOIN/left_join_dataset.sql`    |

## Roadmap

| #   | Topic                                          | Folder                                   | Status  |
| --- | ---------------------------------------------- | ---------------------------------------- | ------- |
| 1   | WHERE clause                                   | `Practice-Set/Topic-1-WHERE/`            | ✅ Done |
| 2   | ORDER BY / LIMIT / DISTINCT                    | `Practice-Set/Topic-2-ORDER-BY-LIMIT/`   | ✅ Done |
| 3   | Aggregate functions                            | `Practice-Set/Topic-3-AGGREGATE/`        | ✅ Done |
| 4   | GROUP BY                                       | `Practice-Set/Topic-4-GROUP-BY/`         | ✅ Done |
| 5   | HAVING                                         | `Practice-Set/Topic-5-HAVING/`           | ✅ Done |
| R1  | Revision: Topics 1–5                           | `Practice-Set/Revision-1-Topics-1-to-5/` | ✅ Done |
| 6   | INNER JOIN                                     | `Practice-Set/Topic-6-INNER-JOIN/`       | ✅ Done |
| 7   | **LEFT JOIN**                                  | `Practice-Set/Topic-7-LEFT-JOIN/`        | ✅ Done |
| 8   | RIGHT JOIN                                     | `Practice-Set/Topic-8-RIGHT-JOIN/`       | ⏳ Next |
| 9   | FULL OUTER JOIN (via UNION)                    | —                                        | —       |
| 10  | SELF JOIN                                      | —                                        | —       |
| 11  | CROSS JOIN                                     | —                                        | —       |
| —   | Subqueries, CASE + functions, Window functions | —                                        | —       |

## Dataset

Database: `practice_7`. Same tables as Topic 6, plus **Rabia Saleem** (employee 13, HR), who is not assigned to any project.

```
departments ──< employees ──< assignments >── projects
     │                                           │
     └─────────────────<─────────────────────────┘
```

| Table         | Rows | Columns                                                                       |
| ------------- | ---- | ----------------------------------------------------------------------------- |
| `departments` | 6    | dept_id (PK), dept_name, location, budget                                     |
| `employees`   | 13   | emp_id (PK), name, dept_id (FK), salary, age, join_date                       |
| `projects`    | 7    | project_id (PK), project_name, dept_id (FK = owning dept), budget, start_date |
| `assignments` | 17   | emp_id (FK), project_id (FK), hours                                           |

Every table has one row with **no match**, on purpose:

| Row             | What has no match                |
| --------------- | -------------------------------- |
| Kashif Iqbal    | no department (`dept_id = NULL`) |
| Rabia Saleem    | no project assignment            |
| Legal           | no employees                     |
| Contract Review | no one assigned                  |

INNER JOIN drops these rows. LEFT JOIN keeps them.

## Concepts Covered

- **`LEFT JOIN`** (same as `LEFT OUTER JOIN`): keeps **every row of the left table** (the one after `FROM`). Where there is no match, the right table's columns are `NULL`
- **Table order matters:** `employees LEFT JOIN departments` keeps all employees, `departments LEFT JOIN employees` keeps all departments
- **Replacing NULL:** `IFNULL(x, 'No Department')` and `COALESCE(x, 0)`
- **Anti-join:** `LEFT JOIN ... WHERE right_table.pk IS NULL` finds rows with no match
- **Zero counts:** `COUNT(right_table.column)` gives 0, `COUNT(*)` wrongly gives 1
- **`SUM` / `AVG` return NULL** when there is nothing to add, so wrap them in `COALESCE(..., 0)`. `COUNT` already returns 0
- **ON vs WHERE:** a condition on the right table goes in `ON ... AND`, otherwise `WHERE` removes the NULL rows and the query behaves like an INNER JOIN
- **LEFT JOIN chains:** once a chain starts with LEFT JOIN, every later join must also be LEFT
- **Fan-out:** joining one table to two different one-to-many tables multiplies rows, so counts need `COUNT(DISTINCT ...)`
- **Preview of `CASE`** to label why a row has no match

## Questions

### Part A — Basic LEFT JOIN

| Q   | Question                                                        | Concept                           |
| --- | --------------------------------------------------------------- | --------------------------------- |
| 1   | All employees with department name, including those without one | `employees LEFT JOIN departments` |
| 2   | Same as Q1, with 'No Department' instead of NULL                | `IFNULL` / `COALESCE`             |
| 3   | All departments with employee names, including empty ones       | `departments LEFT JOIN employees` |
| 4   | Employees with no department                                    | Anti-join (`d.dept_id IS NULL`)   |
| 5   | Departments with no employees                                   | Anti-join (`e.emp_id IS NULL`)    |

### Part B — Counts and totals, including zero

| Q   | Question                                                       | Concept                                 |
| --- | -------------------------------------------------------------- | --------------------------------------- |
| 6   | Every department with location and employee count, including 0 | `COUNT(e.emp_id)`                       |
| 7   | Total salary for every department, 0 instead of NULL           | `COALESCE(SUM(...), 0)`                 |
| 8   | Every Karachi department with employee count, including 0      | Filter on the **left** table in `WHERE` |
| 9   | Departments with fewer than 2 employees, including 0           | LEFT JOIN + `HAVING`                    |

### Part C — ON vs WHERE

| Q   | Question                                                        | Concept                       |
| --- | --------------------------------------------------------------- | ----------------------------- |
| 10  | Every department with its employees earning more than 80,000    | Right-table condition in `ON` |
| 11  | Every department's count of employees earning more than 60,000  | `ON` condition + `COUNT`      |
| 12  | Every department with its employees who joined in 2022 or later | Date condition in `ON`        |

### Part D — Projects

| Q   | Question                                                    | Concept                          |
| --- | ----------------------------------------------------------- | -------------------------------- |
| 13  | Every project with number of employees, including 0         | `projects LEFT JOIN assignments` |
| 14  | Projects with no one assigned                               | Anti-join                        |
| 15  | Total hours for every project, 0 where none                 | `COALESCE(SUM(...), 0)`          |
| 16  | Every project with employee names, including empty projects | 3-table LEFT JOIN chain          |

### Part E — Employees and projects

| Q   | Question                                                           | Concept                         |
| --- | ------------------------------------------------------------------ | ------------------------------- |
| 17  | Every employee with number of projects, including 0                | `COUNT(a.project_id)`           |
| 18  | Employees not assigned to any project                              | Anti-join                       |
| 19  | Total hours for every employee, 0 where none                       | `COALESCE(SUM(...), 0)`         |
| 20  | Every employee with department ('No Department') and project count | Two LEFT JOINs from `employees` |

### Part F — Harder

| Q   | Question                                                                          | Concept                                 |
| --- | --------------------------------------------------------------------------------- | --------------------------------------- |
| 21  | Employees with no department **or** no project, with department and project names | Two anti-joins with `OR` + 3 LEFT JOINs |
| 22  | Number of departments and employees per location                                  | `COUNT(DISTINCT d.dept_id)`             |
| 23  | Number of employees and projects for every department                             | Fan-out + `COUNT(DISTINCT ...)`         |
| 24  | Total project hours for every department (by employee's department)               | 3-table LEFT JOIN chain + `COALESCE`    |

### Thinking questions

- **A)** `employees LEFT JOIN assignments` returns 18 rows, INNER JOIN returns 17. The extra row is **Rabia Saleem**, kept by the LEFT JOIN with `NULL` project and hours.
- **B)** Moving Q10's condition from `ON` to `WHERE` returns only **5 rows** (IT and Finance). **HR, Sales, Marketing and Legal** disappear, because `WHERE` runs after the join and removes rows where `e.salary` is NULL or not above 80,000.

## Key Takeaways

- The table after `FROM` keeps all its rows. Pick it by asking which table the words "all / every / each" refer to.
- Anti-join: check the **right** table's primary key (`d.dept_id IS NULL`), not a column of the left table (`e.dept_id IS NULL`).
- With LEFT JOIN, count a column of the right table: `COUNT(e.emp_id)` gives 0, `COUNT(*)` gives 1.
- `COUNT` never returns NULL. `SUM`, `AVG`, `MIN`, `MAX` do, so they need `COALESCE(..., 0)`.
- Conditions on the **left** table go in `WHERE`. Conditions on the **right** table go in `ON ... AND`, unless the goal is an `IS NULL` anti-join.
- After a LEFT JOIN, a later INNER JOIN on the NULL side removes the unmatched rows again. Keep the whole chain LEFT.
- Joining one table to two separate one-to-many tables (departments → employees and departments → projects) multiplies rows: IT shows 4 × 2 = 8 rows. Use `COUNT(DISTINCT ...)`. `SUM` cannot be fixed this way; it needs subqueries.
- A straight chain (departments → employees → assignments) does not fan out, so `SUM` stays correct.
- Every non-aggregated column in `SELECT`, even inside `COALESCE`, must be in `GROUP BY`.

## INNER vs LEFT

|                             | INNER JOIN                   | LEFT JOIN                    |
| --------------------------- | ---------------------------- | ---------------------------- |
| Returns                     | only matched rows            | all left rows + matches      |
| No match                    | row removed                  | right columns are NULL       |
| Table order                 | doesn't matter               | matters                      |
| `employees` → `departments` | 12 rows (Kashif ❌)          | 13 rows (Kashif ✅)          |
| `departments` → `employees` | 12 rows (Legal ❌)           | 13 rows (Legal ✅)           |
| Right-table filter          | `ON` or `WHERE`, same result | `ON`, or it turns into INNER |

## How to Run

1. Open MySQL Workbench or the MySQL CLI.
2. Run `left_join_practice.sql`. It creates the database and all four tables (parent tables first, because of the foreign keys), inserts the data, then runs all 24 queries.

From the CLI, run this from the `Data-Engineering` folder:

```bash
mysql -u root -p < Practice-Set/Topic-7-LEFT-JOIN/left_join_practice.sql
```
