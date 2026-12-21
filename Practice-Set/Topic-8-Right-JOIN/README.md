# MySQL Practice — Topic 8: RIGHT JOIN

Part of my topic-by-topic MySQL practice series. RIGHT JOIN is the mirror image of LEFT JOIN (Topic 7), so this topic uses the same dataset and shows how every LEFT JOIN rule flips to the other side. It has 15 questions: basic RIGHT JOINs, rewriting RIGHT ↔ LEFT, anti-joins, zero counts, ON conditions, a RIGHT JOIN chain and a HAVING query.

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
    ├── Topic-7-LEFT-JOIN/
    ├── Topic-8-RIGHT-JOIN/          ← you are here
    │   ├── README.md
    │   ├── right_join_practice.sql
    │   └── right_join_dataset.sql
    └── ...
```

| File         | Path                                                                                                                                |
| ------------ | ----------------------------------------------------------------------------------------------------------------------------------- |
| This README  | `Data-Engineering/Practice-Set/Topic-8-RIGHT-JOIN/README.md`                                                                        |
| Queries      | [`right_join_practice.sql`](./right_join_practice.sql) → `Data-Engineering/Practice-Set/Topic-8-RIGHT-JOIN/right_join_practice.sql` |
| Dataset only | [`right_join_dataset.sql`](./right_join_dataset.sql) → `Data-Engineering/Practice-Set/Topic-8-RIGHT-JOIN/right_join_dataset.sql`    |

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
| 7   | LEFT JOIN                                      | `Practice-Set/Topic-7-LEFT-JOIN/`        | ✅ Done |
| 8   | **RIGHT JOIN**                                 | `Practice-Set/Topic-8-RIGHT-JOIN/`       | ✅ Done |
| 9   | FULL OUTER JOIN (via UNION)                    | —                                        | ⏳ Next |
| 10  | SELF JOIN                                      | —                                        | —       |
| 11  | CROSS JOIN                                     | —                                        | —       |
| —   | Subqueries, CASE + functions, Window functions | —                                        | —       |

## Dataset

Database: `practice_8`. Same data as Topic 7 (LEFT JOIN).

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

Rows with no match, on purpose:

| Row             | What has no match     |
| --------------- | --------------------- |
| Kashif Iqbal    | no department         |
| Rabia Saleem    | no project assignment |
| Legal           | no employees          |
| Contract Review | no one assigned       |

## Concepts Covered

- **`RIGHT JOIN`** (same as `RIGHT OUTER JOIN`): keeps **every row of the right table** (the one after `RIGHT JOIN`). Where there is no match, the **left** table's columns are `NULL`
- **RIGHT ↔ LEFT rewrite:** `A RIGHT JOIN B` gives the same result as `B LEFT JOIN A`
- **The "NULL side" rule:** all the LEFT JOIN rules now apply to the left table:
  - anti-join checks the left table's key (`e.emp_id IS NULL`)
  - zero counts use a left-table column (`COUNT(e.emp_id)`)
  - conditions on the left table go in `ON ... AND`
- **RIGHT JOIN chains:** keep the whole chain in one direction
- **Replacing NULL** with `COALESCE`
- **RIGHT JOIN + GROUP BY + HAVING** including zero-count groups

## Questions

### Part A — Basic RIGHT JOIN

| Q   | Question                                                   | Concept                            |
| --- | ---------------------------------------------------------- | ---------------------------------- |
| 1   | All departments with employee names (`employees` in FROM)  | `employees RIGHT JOIN departments` |
| 2   | All employees with department name (`departments` in FROM) | `departments RIGHT JOIN employees` |
| 3   | Rewrite Q1 using LEFT JOIN                                 | RIGHT → LEFT by swapping tables    |
| 4   | Departments with no employees                              | Anti-join, `e.emp_id IS NULL`      |
| 5   | Employees with no department                               | Anti-join, `d.dept_id IS NULL`     |

### Part B — Counts and totals

| Q   | Question                                             | Concept                            |
| --- | ---------------------------------------------------- | ---------------------------------- |
| 6   | Every department with employee count, including 0    | `COUNT(e.emp_id)`                  |
| 7   | Total salary for every department, 0 instead of NULL | `COALESCE(SUM(...), 0)`            |
| 8   | Every project with number of employees, including 0  | `assignments RIGHT JOIN projects`  |
| 9   | Projects with no one assigned                        | Anti-join                          |
| 10  | Every employee with number of projects, including 0  | `assignments RIGHT JOIN employees` |

### Part C — ON conditions

| Q   | Question                                                     | Concept                      |
| --- | ------------------------------------------------------------ | ---------------------------- |
| 11  | Every department with its employees earning more than 60,000 | Left-table condition in `ON` |
| 12  | Every department with its employees younger than 27          | Left-table condition in `ON` |

### Part D — Chains, rewrites and HAVING

| Q   | Question                                                                               | Concept                                           |
| --- | -------------------------------------------------------------------------------------- | ------------------------------------------------- |
| 13  | Every project with the employees working on it, using only RIGHT JOINs                 | `employees → assignments → projects` chain        |
| 14  | Rewrite a LEFT JOIN location-count query as RIGHT JOIN                                 | LEFT → RIGHT by swapping tables                   |
| 15  | Departments with fewer than 3 employees (including 0), with total salary, fewest first | RIGHT JOIN + `COUNT` + `COALESCE(SUM)` + `HAVING` |

## Key Takeaways

- RIGHT JOIN keeps the table **after** `RIGHT JOIN`. LEFT JOIN keeps the table **after** `FROM`.
- Every RIGHT JOIN can be written as a LEFT JOIN by swapping the tables. Most people write LEFT JOIN because it reads more naturally.
- Find the **NULL side** first. In a RIGHT JOIN it is the left table, so `IS NULL` checks, zero counts and extra `ON` conditions all go on the left table.
- Checking the preserved table for NULL (`d.dept_id IS NULL` in `employees RIGHT JOIN departments`) returns 0 rows.
- For anti-joins, check the NULL side's primary key. Any of its columns works when there is no match, but the PK is the only one guaranteed never to be NULL in real data.
- Join on the real relationship. `e.dept_id = p.dept_id` means "same department", not "works on this project". The employee–project link is only in `assignments` (Q13).
- `COUNT` returns 0 when nothing matches. `SUM` returns NULL, so wrap it in `COALESCE(..., 0)`.
- Don't mix LEFT and RIGHT in one query. Joins run top to bottom, so a later RIGHT JOIN can drop rows that an earlier LEFT JOIN kept.

## LEFT vs RIGHT

|                             | LEFT JOIN             | RIGHT JOIN                      |
| --------------------------- | --------------------- | ------------------------------- |
| Keeps all rows of           | the `FROM` table      | the `RIGHT JOIN` table          |
| NULL appears in             | right table's columns | left table's columns            |
| `employees` ⟷ `departments` | Kashif ✅, Legal ❌   | Legal ✅, Kashif ❌             |
| Same as                     | `B RIGHT JOIN A`      | `B LEFT JOIN A`                 |
| Used in practice            | very common           | rare, usually rewritten as LEFT |

## How to Run

1. Open MySQL Workbench or the MySQL CLI.
2. Run `right_join_practice.sql`. It creates the database and all four tables (parent tables first, because of the foreign keys), inserts the data, then runs all 15 queries.

From the CLI, run this from the `Data-Engineering` folder:

```bash
mysql -u root -p < Practice-Set/Topic-8-RIGHT-JOIN/right_join_practice.sql
```
