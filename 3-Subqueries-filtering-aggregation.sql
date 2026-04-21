/*
This data comes from a LinkedIn Learning training called Intermediate SQL for Data Scientists
This script refers to the 'Filtering and Aggregation' module
*/

/******************************************************************
--- Subgroups and subqueries
*******************************************************************/

-- Count employees per department (no specific ordering)
SELECT cd.department_name, COUNT(*)
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY  cd.department_name

-- Count employees per department, ordered alphabetically by department name
SELECT cd.department_name, COUNT(*)
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY cd.department_name
ORDER BY cd.department_name

-- Count employees per department, ordered by headcount ascending (smallest first)
SELECT cd.department_name, COUNT(*)
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY cd.department_name
ORDER BY COUNT(*)

-- Count employees per department, ordered by headcount descending (largest first)
SELECT cd.department_name, COUNT(*)
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY cd.department_name
ORDER BY COUNT(*) DESC

-- Same as above but uses column position (1) instead of name — orders by department_name DESC
SELECT cd.department_name, COUNT(*)
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY cd.department_name
ORDER BY 1 DESC

-- Same as above but uses column position (2) instead of COUNT() — orders by headcount DESC
SELECT cd.department_name, COUNT(*)
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY cd.department_name
ORDER BY 2 DESC

-- This will generate an error:
-- WHERE cannot filter on aggregate functions like COUNT(*).
-- Use HAVING instead (see final query below).
SELECT cd.department_name, COUNT(*)
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
WHERE COUNT(*) > 50 -- invalid: WHERE runs before aggregation
GROUP BY cd.department_name
ORDER BY cd.department_name

-- Correct approach: use HAVING to filter on aggregates after grouping.
-- Returns only departments with more than 50 employees, alphabetically ordered.
SELECT cd.department_name, COUNT(*)
FROM data_sci.employees e
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY cd.department_name
HAVING COUNT(*) > 50 -- valid: HAVING runs after aggregation
ORDER BY cd.department_name

-- For each employee, show their name, salary, and department,
-- alongside the average salary of their department.
--
-- This uses a CORRELATED SUBQUERY in the SELECT clause:
-- For every single row (employee) in the outer query,
-- the inner query runs separately to calculate that employee's
-- department average. This is why there are TWO aliases:
-- e1 = the current employee row being looked at (outer query)
-- e2 = all employees being averaged within that department (inner query)
-- Example result:
-- | last_name | salary | department_id | avg(salary) |
-- | Smith     | 50000  | 3             | 62000       |
-- | Jones     | 74000  | 3             | 62000       |
-- This lets you easily see if an employee earns above or below their dept average.

SELECT
   e1.last_name,
   e1.salary,
   e1.department_id,
   (
      SELECT AVG(salary) -- calculate the average salary...
      FROM data_sci.employees e2
      WHERE e1.department_id = e2.department_id  -- ...but only for employees in the SAME department as e1
   )
FROM data_sci.employees e1 -- e1 is the "current employee" we are looking at

-- Calculate the average salary of ALL employees, rounded to 2 decimal places
SELECT
   ROUND(AVG(salary), 2)
FROM
   data_sci.employees

-- Calculate the average salary of only employees earning over £100,000
-- using a SUBQUERY (inline view) in the FROM clause.
-- The inner query first filters employees with salary > 100000,
-- and the outer query then averages that already-filtered result set.
-- The subquery is given the alias e1 so the outer query can reference it.
SELECT ROUND(AVG(e1.salary), 2)
FROM
   (
      SELECT * 
      FROM data_sci.employees
      WHERE salary > 100000   -- step 1: filter high earners first
   ) e1                       -- step 2: treat that filtered result as a temporary table called e1

-- Produces the SAME result as the query above, but simpler.
-- Instead of using a subquery, it filters directly in the WHERE clause.
-- Both approaches are valid, but this one is cleaner and easier to read.
SELECT ROUND(AVG(e1.salary), 2)
FROM data_sci.employees e1
WHERE salary > 100000 -- filter to high earners before averaging

-- Find which department(s) contain the employee with the highest salary in the company.
-- This uses a CORRELATED SUBQUERY in the WHERE clause:
-- The inner query finds the single highest salary across ALL employees,
-- then the outer query checks each employee to see if their salary matches that maximum.
-- Any employee whose salary matches gets their department_id returned.
-- e1 = the current employee row being checked (outer query)
-- e2 = all employees used to calculate the company-wide max salary (inner query)
-- Note: if two employees share the same top salary in different departments,
-- both department_ids would be returned.
SELECT department_id
FROM data_sci.employees e1
WHERE
   (
      SELECT MAX(salary) -- step 1: find the highest salary in the whole company
      FROM data_sci.employees e2
   ) = e1.salary -- step 2: only keep the employee(s) whose salary matches that maximum

-- Count the number of employees in each region, broken down by country and region name.
-- Simple GROUP BY with two columns — one row per unique country/region combination.
-- e.g:
-- | country_name | region_name | count |
-- | USA          | West        | 45    |
-- | USA          | East        | 30    |
-- | UK           | North       | 20    |
SELECT cr.country_name, cr.region_name, COUNT(e.*)
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id
GROUP BY cr.country_name, cr.region_name

-- Same as above but uses ROLLUP to automatically add subtotal and grand total rows.
-- ROLLUP generates three levels of grouping:
--   1. country + region (the detailed rows, same as above)
--   2. country only     (a subtotal row per country, region_name will be NULL)
--   3. no grouping      (a grand total row, both columns will be NULL)
-- e.g:
-- | country_name | region_name | count |
-- | USA          | West        | 45    |  <- detail row
-- | USA          | East        | 30    |  <- detail row
-- | USA          | NULL        | 75    |  <- USA subtotal
-- | UK           | North       | 20    |  <- detail row
-- | UK           | NULL        | 20    |  <- UK subtotal
-- | NULL         | NULL        | 95    |  <- grand total
SELECT cr.country_name, cr.region_name, COUNT(e.*)
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id
GROUP BY ROLLUP(cr.country_name, cr.region_name) -- automatically generates subtotals and grand total

-- Same as above with ROLLUP, but results are sorted alphabetically by country
-- then by region. Note that NULL subtotal/grand total rows may appear at the
-- top or bottom depending on how your database handles NULL sorting.
SELECT cr.country_name, cr.region_name, COUNT(e.*)
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id
GROUP BY ROLLUP(cr.country_name, cr.region_name) -- generates subtotals and grand total
ORDER BY cr.country_name, cr.region_name -- sorts detail rows alphabetically; NULLs (subtotals) may sort first or last

-- Count employees broken down by country, region, and department.
-- Three-way GROUP BY gives one row per unique combination of all three columns.
-- Results are sorted alphabetically by country, then region, then department.
-- e.g:
-- | country_name | region_name | department_name | count |
-- | UK           | North       | Engineering     | 10    |
-- | UK           | North       | Marketing       | 5     |
-- | USA          | West        | Engineering     | 20    |
SELECT
   cr.country_name,
   cr.region_name,
   cd.department_name,
   COUNT(e.*)
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY
   cr.country_name,
   cr.region_name,
   cd.department_name
ORDER BY
   cr.country_name,
   cr.region_name,
   cd.department_name

-- Same as above but uses CUBE instead of plain GROUP BY or ROLLUP.
-- CUBE generates ALL possible combinations of subtotals across the three columns:
--   1. country + region + department  (full detail rows)
--   2. country + region               (subtotal, department is NULL)
--   3. country + department           (subtotal, region is NULL)
--   4. region  + department           (subtotal, country is NULL)
--   5. country only                   (subtotal, region and department are NULL)
--   6. region  only                   (subtotal, country and department are NULL)
--   7. department only                (subtotal, country and region are NULL)
--   8. no grouping                    (grand total, all three columns are NULL)
--
-- With 3 columns, CUBE produces 2³ = 8 grouping combinations.
-- Compare to ROLLUP which only goes "top down" in one direction.
-- CUBE goes every direction, making it ideal for pivot-table style analysis.
--
-- e.g:
-- | country_name | region_name | department_name | count |
-- | UK           | North       | Engineering     | 10    |  <- full detail
-- | UK           | North       | NULL            | 15    |  <- UK + North subtotal
-- | UK           | NULL        | Engineering     | 25    |  <- UK + Engineering subtotal
-- | NULL         | NULL        | NULL            | 95    |  <- grand total
SELECT
   cr.country_name,
   cr.region_name,
   cd.department_name,
   COUNT(e.*)
FROM data_sci.employees e
JOIN data_sci.company_regions cr
ON e.region_id = cr.id
JOIN data_sci.company_departments cd
ON e.department_id = cd.id
GROUP BY
   CUBE(cr.country_name,
        cr.region_name,
        cd.department_name) -- generates all 8 possible grouping combinations
ORDER BY
   cr.country_name,
   cr.region_name,
   cd.department_name -- NULLs (subtotals) may sort first or last depending on your database

-- Retrieve the top 10 highest paid employees across all columns.
-- ORDER BY salary DESC sorts from highest to lowest first,
-- then LIMIT 10 stops the result after the first 10 rows.
--
-- LIMIT is supported in: PostgreSQL, MySQL, SQLite
-- NOT supported in: Oracle, SQL Server (use FETCH or TOP instead)
SELECT *
FROM data_sci.employees e
ORDER BY salary DESC -- sort highest salary first
LIMIT 10 -- then only return the first 10 rows

-- Produces the EXACT same result as the query above.
-- FETCH FIRST n ROWS ONLY is the official SQL standard syntax,
-- and is more widely supported across different databases.
-- FETCH is supported in: PostgreSQL, Oracle, SQL Server, DB2
-- NOT supported in: MySQL, SQLite (use LIMIT instead)
-- Both queries are equivalent — the choice comes down to
-- which database you are using.
SELECT *
FROM data_sci.employees e
ORDER BY salary DESC -- sort highest salary first
FETCH FIRST 10 ROWS ONLY -- then only return the first 10 rows

-- Find departments with a total salary bill exceeding £5,000,000,
-- showing the highest spending departments first.
-- The order of operations here is important to understand:
--   1. FROM        — get all employees
--   2. GROUP BY    — group them by department
--   3. SUM(salary) — calculate total salary per department
--   4. HAVING      — filter OUT any departments where total is £5,000,000 or under
--   5. ORDER BY    — sort the remaining departments highest total first
-- WHY HAVING and not WHERE?
-- WHERE runs BEFORE grouping, so it cannot see aggregated values like SUM().
-- HAVING runs AFTER grouping, so it can filter on SUM(), COUNT(), AVG() etc.
-- e.g:
-- | department_id | sum(salary)  |
-- | 8             | 9,450,000    |  <- kept, over £5m
-- | 3             | 7,200,000    |  <- kept, over £5m
-- | 11            | 5,100,000    |  <- kept, over £5m
-- | 5             | 4,800,000    |  <- filtered out by HAVING, under £5m

SELECT department_id, SUM(salary)
FROM data_sci.employees
GROUP BY department_id -- group all employees by their department
HAVING SUM(salary) > 5000000 -- only keep departments whose total salary exceeds £5,000,000
ORDER BY SUM(salary) DESC -- show the highest spending departments first
   