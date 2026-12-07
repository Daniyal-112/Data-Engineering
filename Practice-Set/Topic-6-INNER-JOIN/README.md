# MySQL Practice — Topic 6: INNER JOIN

Part of my topic-by-topic MySQL practice series. This is the first topic with **more than one table**. It uses a new 4-table dataset and 25 questions, starting with simple two-table joins and building up to four-table joins combined with `WHERE`, `GROUP BY`, `HAVING` and `ORDER BY` from Topics 1–5.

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
    ├── Topic-6-INNER-JOIN/          ← you are here
    │   ├── README.md
    │   ├── inner_join_practice.sql
    │   └── inner_join_dataset.sql
    └── ...
```

| File         | Path                                                                                                                                |
| ------------ | ----------------------------------------------------------------------------------------------------------------------------------- |
| This README  | `Data-Engineering/Practice-Set/Topic-6-INNER-JOIN/README.md`                                                                        |
| Queries      | [`inner_join_practice.sql`](./inner_join_practice.sql) → `Data-Engineering/Practice-Set/Topic-6-INNER-JOIN/inner_join_practice.sql` |
| Dataset only | [`inner_join_dataset.sql`](./inner_join_dataset.sql) → `Data-Engineering/Practice-Set/Topic-6-INNER-JOIN/inner_join_dataset.sql`    |

## Roadmap

| #   | Topic                        | Folder                                   | Status  |
| --- | ---------------------------- | ---------------------------------------- | ------- |
| 1   | WHERE clause                 | `Practice-Set/Topic-1-WHERE/`            | ✅ Done |
| 2   | ORDER BY / LIMIT / DISTINCT  | `Practice-Set/Topic-2-ORDER-BY-LIMIT/`   | ✅ Done |
| 3   | Aggregate functions          | `Practice-Set/Topic-3-AGGREGATE/`        | ✅ Done |
| 4   | GROUP BY                     | `Practice-Set/Topic-4-GROUP-BY/`         | ✅ Done |
| 5   | HAVING                       | `Practice-Set/Topic-5-HAVING/`           | ✅ Done |
| R1  | Revision: Topics 1–5         | `Practice-Set/Revision-1-Topics-1-to-5/` | ✅ Done |
| 6   | **INNER JOIN**               | `Practice-Set/Topic-6-INNER-JOIN/`       | ✅ Done |
| 7   | LEFT JOIN                    | `Practice-Set/Topic-7-LEFT-JOIN/`        | ⏳ Next |
| 8   | RIGHT JOIN                   | `Practice-Set/Topic-8-RIGHT-JOIN/`       | —       |
| 9   | Subqueries                   | —                                        | —       |
| 10  | CASE + string/date functions | —                                        | —       |
| 11  | Window functions             | —                                        | —       |

## Dataset

Database: `practice_6`. Four related tables:

```
departments ──< employees ──< assignments >── projects
     │                                           │
     └─────────────────<─────────────────────────┘
```

| Table         | Rows | Columns                                                                       | Notes                                                                   |
| ------------- | ---- | ----------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| `departments` | 6    | dept_id (PK), dept_name, location, budget                                     | **Legal** has no employees                                              |
| `employees`   | 12   | emp_id (PK), name, dept_id (FK), salary, age, join_date                       | **Kashif Iqbal** has `dept_id = NULL`                                   |
| `projects`    | 7    | project_id (PK), project_name, dept_id (FK = owning dept), budget, start_date | **Contract Review** has no one assigned                                 |
| `assignments` | 17   | emp_id (FK), project_id (FK), hours                                           | Junction table for the many-to-many link between employees and projects |

The NULL and "no match" rows are there on purpose, to show which rows an INNER JOIN drops.

## Concepts Covered

- **Why data is split into tables:** avoiding repeated data and update problems
- **Primary key / foreign key:** a FK column points to another table's PK
- **`INNER JOIN ... ON`:** keeps only rows that have a match in **both** tables
- **NULL never matches** in a join condition (`NULL = 1` and `NULL = NULL` are not true)
- **Table aliases** (`employees e`) and column prefixes (`e.name`, `d.dept_name`)
- **"Ambiguous column" error** when a column exists in more than one table
- **One-to-many results:** a parent row repeats once for every matching child row
- **Many-to-many via a junction table** (`assignments`)
- **Chaining joins:** N tables need N − 1 `JOIN`s, each with its own `ON`
- **Joins + Topics 1–5:** `WHERE`, `DISTINCT`, `ORDER BY`, `LIMIT`, aggregates, `GROUP BY`, `HAVING`
- **Choosing the right join path:** employee's department (`e.dept_id`) vs project owner's department (`p.dept_id`)
- **Comparing columns from two tables:** `WHERE e.dept_id <> p.dept_id`
- **Joining the same table twice** with two aliases (preview of self joins)

## Questions

### Part A — Two tables: employees + departments

| Q   | Question                                                      | Concept                       |
| --- | ------------------------------------------------------------- | ----------------------------- |
| 1   | Each employee's name with their department name               | Basic `INNER JOIN`            |
| 2   | Name, salary, department name and location                    | Columns from both tables      |
| 3   | Employees in Karachi-based departments                        | `JOIN` + `WHERE`              |
| 4   | Finance employees, sorted alphabetically                      | `JOIN` + `WHERE` + `ORDER BY` |
| 5   | Lahore-based employees earning more than 50,000               | `JOIN` + `WHERE ... AND`      |
| 6   | Top 3 highest-paid employees with department                  | `JOIN` + `ORDER BY` + `LIMIT` |
| 7   | Unique locations where at least one employee works            | `JOIN` + `DISTINCT`           |
| 8   | Employees who joined on/after 2021-01-01, sorted by join date | `JOIN` + date filter          |

### Part B — Joins with aggregates

| Q   | Question                                                      | Concept                          |
| --- | ------------------------------------------------------------- | -------------------------------- |
| 9   | Employees per department, most first                          | `JOIN` + `GROUP BY` + `COUNT`    |
| 10  | Total salary per department, highest first                    | `JOIN` + `SUM`                   |
| 11  | Average salary per location                                   | `GROUP BY d.location`            |
| 12  | Departments with more than 2 employees                        | `JOIN` + `HAVING COUNT`          |
| 13  | Departments with average salary above 70,000                  | `JOIN` + `HAVING AVG`            |
| 14  | Departments whose total salary is more than half their budget | `HAVING SUM(...) > d.budget / 2` |

### Part C — projects + departments

| Q   | Question                                                    | Concept                       |
| --- | ----------------------------------------------------------- | ----------------------------- |
| 15  | Each project with its owning department                     | `JOIN` on `projects.dept_id`  |
| 16  | Projects owned by Karachi departments, highest budget first | `JOIN` + `WHERE` + `ORDER BY` |
| 17  | Number of projects and total project budget per department  | `JOIN` + `COUNT` + `SUM`      |

### Part D — Three and four tables

| Q   | Question                                                        | Concept                                   |
| --- | --------------------------------------------------------------- | ----------------------------------------- |
| 18  | Each employee with every project they work on                   | 3 tables via junction table               |
| 19  | Employees on 'Mobile App' with hours                            | 3 tables + `WHERE`                        |
| 20  | Total hours per employee                                        | `JOIN` + `GROUP BY e.emp_id, e.name`      |
| 21  | Number of employees per project                                 | `JOIN` + `COUNT` (only the needed tables) |
| 22  | Projects with more than 250 total hours, with owning department | 3 tables + `HAVING`                       |
| 23  | Employee, their department, project and hours                   | 4 tables, 3 `JOIN`s                       |
| 24  | Total project hours per department (by employee's department)   | 3 tables + `GROUP BY`                     |
| 25  | Employees working on another department's project               | `WHERE e.dept_id <> p.dept_id`            |

**Thinking question:** Q18 returns 17 rows but Q23 returns 16. Kashif Iqbal has an assignment, so he appears in Q18. In Q23, the extra join to `departments` drops him because his `dept_id` is NULL. In an INNER JOIN chain, failing **any one** join removes the row.

## Key Takeaways

- INNER JOIN keeps only matched rows. Unmatched rows (Kashif, Legal, Contract Review) disappear from both sides.
- Always join **FK = PK**. Joining the wrong columns (e.g. `e.emp_id = d.dept_id`) gives no error, just wrong data.
- A `JOIN` without `ON` pairs every row with every row (Cartesian product: 12 × 6 = 72 rows).
- Prefix every column in a join query. Columns like `dept_id` exist in several tables and cause "ambiguous" errors.
- Join only the tables you need. Q21 needs `projects` + `assignments`, not `employees`.
- The join path decides the meaning: `e.dept_id = d.dept_id` gives the employee's department, `p.dept_id = d.dept_id` gives the project owner's department (Q22 vs Q23/Q24).
- Group by a unique key (`e.emp_id`), not just a name, so two people with the same name don't merge.
- Filter `HAVING` on the real aggregate (`AVG(e.salary)`), not a rounded alias, or edge values can be dropped.
- Comparing with NULL (`NULL <> 5`) is never true, so rows with NULL are filtered out by `WHERE`.
- In MySQL, don't put a space between an aggregate and its bracket: `SUM(e.salary)`, not `SUM (e.salary)`.
- For INNER JOIN, table order doesn't change the result. It matters for LEFT / RIGHT JOIN (next topics).

## Clause Order

**Writing order:**

```sql
SELECT columns, AGG(column)
FROM table1 t1
JOIN table2 t2 ON t1.key = t2.key
JOIN table3 t3 ON t2.key = t3.key
WHERE row_condition
GROUP BY columns
HAVING group_condition
ORDER BY column
LIMIT n;
```

**Execution order:** `FROM` + `JOIN ... ON` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `DISTINCT` → `ORDER BY` → `LIMIT`

## How to Run

1. Open MySQL Workbench or the MySQL CLI.
2. Run `inner_join_practice.sql`. It creates the database and all four tables (parent tables first, because of the foreign keys), inserts the data, then runs all 25 queries.

From the CLI, run this from the `Data-Engineering` folder:

```bash
mysql -u root -p < Practice-Set/Topic-6-INNER-JOIN/inner_join_practice.sql
```
